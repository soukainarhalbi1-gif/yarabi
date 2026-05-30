import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/conversion_repository.dart';

class _ConversionUiColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFF9F9FC);
  static const surfaceCard = Color(0xB3FFFFFF);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F3F6);
  static const surfaceHigh = Color(0xFFE8E8EA);
  static const outline = Color(0xFF75777E);
  static const outlineVariant = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryContainer = Color(0xFF2E3A59);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF5FFBD6);
  static const secondaryDim = Color(0xFF38DEBB);
  static const text = Color(0xFF1A1C1E);
  static const textMuted = Color(0xFF45464E);
  static const error = Color(0xFFBA1A1A);
  static const warning = Color(0xFFE6A400);
}

class VoiceConversionScreen extends StatefulWidget {
  const VoiceConversionScreen({super.key});

  @override
  State<VoiceConversionScreen> createState() => _VoiceConversionScreenState();
}

class _VoiceConversionScreenState extends State<VoiceConversionScreen>
    with TickerProviderStateMixin {
  bool _isPlayingOriginal = false;
  bool _isPlayingClarified = false;
  bool _isConverting = false;
  bool _conversionDone = false;
  bool _sessionSaved = false;

  String? selectedAudioPath;
  String? selectedAudioName;
  String? audioSource;
  String? processedAudioPath;

  int _regenerationCount = 0;
  int _recordingDurationSeconds = 0;
  int _lastRecordedDurationSeconds = 0;

  late List<AnimationController> _barControllers;
  late AnimationController _loadingController;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final _repo = ConversionRepository();
  bool _isRecording = false;
  Directory? _recordingDirectory;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _initializeRecordingDirectory();

    _barControllers = List.generate(
      40,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 500 + (index * 50)),
      )..repeat(reverse: true),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  Future<void> _initializeRecordingDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/clearvoice_recordings');

      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      _recordingDirectory = dir;
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation du dossier audio : $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    for (var controller in _barControllers) {
      controller.dispose();
    }
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    setState(() => _recordingDurationSeconds = 0);
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _recordingDurationSeconds++);
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _showSnack(String message, {Color color = AppColors.primary}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  void _playOriginal() {
    if (selectedAudioPath != null) {
      _audioPlayer.play(DeviceFileSource(selectedAudioPath!));
      setState(() => _isPlayingOriginal = true);
      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) setState(() => _isPlayingOriginal = false);
      });
    }
  }

  void _playConverted() {
    if (processedAudioPath != null) {
      _audioPlayer.play(DeviceFileSource(processedAudioPath!));
      setState(() => _isPlayingClarified = true);
      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) setState(() => _isPlayingClarified = false);
      });
    }
  }

  void _startConversion() async {
    if (selectedAudioPath == null) {
      _showSnack(
        'Veuillez enregistrer votre voix ou importer un audio',
        color: AppColors.warning,
      );
      return;
    }

    setState(() => _isConverting = true);

    final file = File(selectedAudioPath!);
    final result = await _repo.convertAudio(file);

    if (!mounted) return;

    if (result['success'] == true) {
      final appDir = await getApplicationDocumentsDirectory();
      final outputPath =
          '${appDir.path}/converted_${DateTime.now().millisecondsSinceEpoch}.wav';
      await File(outputPath).writeAsBytes(result['bytes'] as List<int>);

      setState(() {
        _isConverting = false;
        _conversionDone = true;
        processedAudioPath = outputPath;
      });

      _showSnack('Conversion reussie !', color: AppColors.primary);
    } else {
      setState(() => _isConverting = false);
      _showSnack(
        result['message'] ?? 'Erreur inconnue',
        color: AppColors.warning,
      );
    }
  }

  Future<void> _recordVoice() async {
    final status = await Permission.microphone.request();

    if (!status.isGranted) {
      _showSnack('Permission microphone refusee', color: AppColors.warning);
      return;
    }

    try {
      if (!_isRecording) {
        final hasRecorderPermission = await _audioRecorder.hasPermission();
        if (!hasRecorderPermission) {
          _showSnack(
            'Permission microphone non disponible',
            color: AppColors.warning,
          );
          return;
        }

        if (_recordingDirectory == null) {
          await _initializeRecordingDirectory();
        }

        final directory = _recordingDirectory;
        if (directory == null) {
          _showSnack(
            'Impossible de preparer le dossier audio',
            color: AppColors.warning,
          );
          return;
        }

        final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.wav';
        final recordingPath = '${directory.path}/$fileName';

        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 16000,
            numChannels: 1,
          ),
          path: recordingPath,
        );

        _startRecordingTimer();

        if (!mounted) return;
        setState(() {
          _isRecording = true;
          selectedAudioPath = null;
          selectedAudioName = null;
          audioSource = null;
          _conversionDone = false;
          _sessionSaved = false;
        });

        _showSnack('Enregistrement en cours...', color: AppColors.primary);
      } else {
        final recordedDuration = _recordingDurationSeconds;
        final path = await _audioRecorder.stop();
        _stopRecordingTimer();

        if (path != null && path.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _isRecording = false;
            _lastRecordedDurationSeconds = recordedDuration;
            selectedAudioPath = path;
            selectedAudioName = path.split('/').last;
            audioSource = 'recorded';
            _conversionDone = false;
            _sessionSaved = false;
          });

          _showSnack(
            'Voix enregistree (${_formatDuration(_lastRecordedDurationSeconds)})',
            color: AppColors.primary,
          );
        } else {
          if (!mounted) return;
          setState(() => _isRecording = false);
          _showSnack(
            "Erreur lors de l'arret de l'enregistrement",
            color: AppColors.warning,
          );
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      if (!mounted) return;
      setState(() => _isRecording = false);
      _showSnack("Erreur d'enregistrement: $e", color: AppColors.warning);
    }
  }

  Future<void> pickAudioFile() async {
    if (_isRecording) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.single;

    setState(() {
      selectedAudioPath = file.path ?? file.name;
      selectedAudioName = file.name;
      audioSource = 'imported';
      _lastRecordedDurationSeconds = 0;
      _conversionDone = false;
      _sessionSaved = false;
    });

    _showSnack('Audio importe : ${file.name}', color: AppColors.cyan);
  }

  void _regenerateConversion() {
    if (selectedAudioPath == null) {
      _showSnack(
        'Veuillez choisir un audio avant de regenerer',
        color: AppColors.warning,
      );
      return;
    }

    setState(() {
      _conversionDone = false;
      _sessionSaved = false;
      _regenerationCount++;
    });

    _startConversion();
  }

  void _shareClarifiedVoice() async {
    if (!_conversionDone || processedAudioPath == null) {
      _showSnack(
        'Veuillez convertir un audio avant le partage',
        color: AppColors.warning,
      );
      return;
    }

    try {
      final File originalFile = File(processedAudioPath!);
      final int originalSize = await originalFile.length();
      debugPrint('Fichier original : $originalSize bytes');

      if (originalSize < 10000) {
        _showSnack(
          'Fichier audio trop petit. Veuillez reconvertir.',
          color: AppColors.warning,
        );
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/clearvoice_shared_${DateTime.now().millisecondsSinceEpoch}.wav',
      );

      await originalFile.copy(tempFile.path);
      final tempSize = await tempFile.length();
      debugPrint('Fichier temporaire : $tempSize bytes');

      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: 'Voix clarifiee generee avec ClearVoice\n\n'
            'Source : ${selectedAudioName ?? 'audio_original'}\n'
            'Duree : ${_formatDuration(_lastRecordedDurationSeconds)}\n\n'
            'Application ClearVoice - Aide aux personnes dysarthriques',
        subject: 'ClearVoice - Voix clarifiee',
      );
    } catch (e) {
      debugPrint('Erreur partage: $e');
      _showSnack('Erreur lors du partage : $e', color: AppColors.warning);
    }
  }

  Future<void> _saveSession() async {
    if (selectedAudioPath == null || processedAudioPath == null) {
      _showSnack('Fichiers audio introuvables', color: AppColors.warning);
      return;
    }

    final saved = await _repo.saveSession(
      originalFile: File(selectedAudioPath!),
      convertedFile: File(processedAudioPath!),
      dureeSeconds: _lastRecordedDurationSeconds.toDouble(),
    );

    if (!mounted) return;
    setState(() => _sessionSaved = saved);

    _showSnack(
      saved
          ? 'Session sauvegardee avec succes !'
          : 'Erreur lors de la sauvegarde',
      color: saved ? AppColors.cyan : AppColors.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ConversionUiColors.background,
      body: SafeArea(
        child: _isConverting ? _buildLoadingScreen() : _buildStitchPage(),
      ),
    );
  }

  Widget _buildStitchPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
      child: Column(
        children: [
          _buildTopAppBar(),
          const SizedBox(height: 28),
          _buildWaveformHero(),
          const SizedBox(height: 24),
          _buildSourceSection(),
          if (selectedAudioName != null) ...[
            const SizedBox(height: 16),
            _buildSelectedAudioCard(),
          ],
          const SizedBox(height: 24),
          if (!_conversionDone) _buildConvertButton(),
          if (_conversionDone) ...[
            _buildResultSection(),
            const SizedBox(height: 24),
            _buildBeforeAfterSection(),
            const SizedBox(height: 24),
            _buildActionsGrid(),
          ],
        ],
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: _ConversionUiColors.surface.withValues(alpha: 0.70),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: _ConversionUiColors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.graphic_eq_rounded,
              color: _ConversionUiColors.secondaryContainer,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ClearVoice',
              style: AppTypography.headingSmall.copyWith(
                color: _ConversionUiColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
            color: _ConversionUiColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildWaveformHero() {
    return Column(
      children: [
        _GlassPanel(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              SizedBox(
                height: 192,
                width: double.infinity,
                child: CustomPaint(
                  painter: _WaveformPainter(
                    active: _isRecording || selectedAudioName != null,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _ConversionUiColors.secondaryContainer
                        .withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _ConversionUiColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _conversionDone ? 'Conversion terminee' : 'Analyse active',
                        style: AppTypography.caption.copyWith(
                          color: _ConversionUiColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Conversion Vocale IA',
          textAlign: TextAlign.center,
          style: AppTypography.headingMedium.copyWith(
            color: _ConversionUiColors.primary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Transformez une voix dysarthrique en voix claire.',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: _ConversionUiColors.textMuted,
            height: 1.42,
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: _recordVoice,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isRecording
                    ? [
                        _ConversionUiColors.error,
                        _ConversionUiColors.warning,
                      ]
                    : [
                        _ConversionUiColors.secondaryContainer,
                        _ConversionUiColors.secondary,
                      ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _ConversionUiColors.secondary.withValues(alpha: 0.24),
                  blurRadius: 26,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isRecording
              ? _formatDuration(_recordingDurationSeconds)
              : 'Appuyez sur le micro pour commencer',
          style: AppTypography.body.copyWith(
            color: _isRecording
                ? _ConversionUiColors.error
                : _ConversionUiColors.textMuted,
            fontWeight: _isRecording ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildSourceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Choisir une source audio',
            style: AppTypography.title.copyWith(
              color: _ConversionUiColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SourceButton(
                icon: _isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                label: _isRecording ? 'Arreter' : 'Enregistrer ma voix',
                selected: audioSource == 'recorded' || _isRecording,
                onTap: _recordVoice,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SourceButton(
                icon: Icons.upload_file_rounded,
                label: 'Importer un audio',
                selected: audioSource == 'imported',
                onTap: _isRecording ? null : pickAudioFile,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSelectedAudioCard() {
    return _GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  _ConversionUiColors.secondaryContainer.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              audioSource == 'recorded'
                  ? Icons.mic_rounded
                  : Icons.audio_file_rounded,
              color: _ConversionUiColors.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Audio selectionne',
                  style: AppTypography.body.copyWith(
                    color: _ConversionUiColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  selectedAudioName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: _ConversionUiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            color: _ConversionUiColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildConvertButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isRecording ? null : _startConversion,
        icon: const Icon(Icons.auto_awesome_rounded),
        label: const Text('Convertir avec IA'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _ConversionUiColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _ConversionUiColors.surfaceHigh,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTypography.body.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    return _GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _ConversionUiColors.secondaryContainer
                      .withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'RESULTAT',
                  style: AppTypography.caption.copyWith(
                    color: _ConversionUiColors.secondary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _regenerationCount == 0
                    ? 'Version IA generee'
                    : 'Version ${_regenerationCount + 1}',
                style: AppTypography.caption.copyWith(
                  color: _ConversionUiColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Voix clarifiee prete',
            style: AppTypography.headingSmall.copyWith(
              color: _ConversionUiColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Votre audio a ete transforme par le modele IA ClearVoice.',
            style: AppTypography.body.copyWith(
              color: _ConversionUiColors.textMuted,
              height: 1.42,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBeforeAfterSection() {
    return _GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Comparaison A/B',
            style: AppTypography.headingSmall.copyWith(
              color: _ConversionUiColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _CompareRow(
            title: 'Avant',
            subtitle: 'Audio original',
            icon: Icons.volume_off_rounded,
            buttonColor: _ConversionUiColors.primary,
            playing: _isPlayingOriginal,
            onTap: _playOriginal,
          ),
          const SizedBox(height: 12),
          _CompareRow(
            title: 'Apres IA',
            subtitle: 'Audio clarifie',
            icon: Icons.volume_up_rounded,
            buttonColor: _ConversionUiColors.secondary,
            playing: _isPlayingClarified,
            onTap: _playConverted,
            highlighted: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: 'Ecouter',
                icon: Icons.play_arrow_rounded,
                filled: true,
                onTap: _playConverted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                label: _sessionSaved ? 'Telecharge' : 'Telecharger',
                icon: _sessionSaved
                    ? Icons.check_circle_rounded
                    : Icons.download_rounded,
                onTap: _sessionSaved ? null : _saveSession,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: 'Partager',
                icon: Icons.share_rounded,
                onTap: _shareClarifiedVoice,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                label: 'Refaire',
                icon: Icons.refresh_rounded,
                onTap: _regenerateConversion,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _loadingController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _loadingController.value * 2 * math.pi,
                child: Container(
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _ConversionUiColors.secondaryContainer
                          .withValues(alpha: 0.34),
                      width: 3,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _ConversionUiColors.primary,
                        width: 3,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Analyse du signal vocal...',
            style: AppTypography.bodyLarge.copyWith(
              color: _ConversionUiColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Conversion IA en cours...',
            style: AppTypography.body.copyWith(
              color: _ConversionUiColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Generation de la voix clarifiee...',
            style: AppTypography.body.copyWith(
              color: _ConversionUiColors.textMuted,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            width: 210,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: _ConversionUiColors.surfaceHigh,
            ),
            child: AnimatedBuilder(
              animation: _loadingController,
              builder: (context, child) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: _loadingController.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _ConversionUiColors.secondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassPanel({
    required this.child,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _ConversionUiColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: _ConversionUiColors.primaryContainer.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _SourceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? _ConversionUiColors.secondaryContainer.withValues(alpha: 0.16)
              : _ConversionUiColors.surfaceLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? _ConversionUiColors.secondaryContainer
                : _ConversionUiColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? _ConversionUiColors.secondary
                  : _ConversionUiColors.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: _ConversionUiColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color buttonColor;
  final bool playing;
  final VoidCallback onTap;
  final bool highlighted;

  const _CompareRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonColor,
    required this.playing,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlighted
            ? _ConversionUiColors.secondaryContainer.withValues(alpha: 0.10)
            : _ConversionUiColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? _ConversionUiColors.secondaryContainer.withValues(alpha: 0.30)
              : _ConversionUiColors.outlineVariant.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: buttonColor.withValues(alpha: highlighted ? 1 : 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: highlighted ? Colors.white : buttonColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(icon, color: buttonColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(
                    color: _ConversionUiColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: _ConversionUiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (highlighted)
            const Icon(
              Icons.auto_awesome_rounded,
              color: _ConversionUiColors.secondary,
              size: 18,
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: filled
          ? ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 20),
              label: Text(label, overflow: TextOverflow.ellipsis),
              style: ElevatedButton.styleFrom(
                backgroundColor: _ConversionUiColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 20),
              label: Text(label, overflow: TextOverflow.ellipsis),
              style: OutlinedButton.styleFrom(
                foregroundColor: _ConversionUiColors.primary,
                side: const BorderSide(
                  color: _ConversionUiColors.primary,
                  width: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final bool active;

  const _WaveformPainter({required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final primaryPaint = Paint()
      ..color = _ConversionUiColors.secondaryDim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final secondaryPaint = Paint()
      ..color = _ConversionUiColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final pathOne = Path();
    final pathTwo = Path();
    pathOne.moveTo(0, centerY);
    pathTwo.moveTo(0, centerY);

    for (double x = 0; x <= size.width; x += 8) {
      final amp = active ? 38.0 : 24.0;
      pathOne.lineTo(x, centerY + math.sin(x / 24) * amp);
      pathTwo.lineTo(x, centerY + math.cos(x / 26) * (amp * 0.75));
    }

    canvas.drawPath(pathOne, primaryPaint);
    canvas.drawPath(pathTwo, secondaryPaint);
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.active != active;
  }
}
