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

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../data/detection_static_data.dart';
import '../../../voice_conversion/data/conversion_repository.dart';

class _DetectionUiColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFF9F9FC);
  static const surfaceCard = Color(0xB3FFFFFF);
  static const surfaceContainerLow = Color(0xFFF3F3F6);
  static const surfaceContainerHigh = Color(0xFFE8E8EA);
  static const surfaceContainerHighest = Color(0xFFE2E2E5);
  static const outline = Color(0xFF75777E);
  static const outlineVariant = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryContainer = Color(0xFF2E3A59);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF5FFBD6);
  static const secondaryFixedDim = Color(0xFF38DEBB);
  static const text = Color(0xFF1A1C1E);
  static const textMuted = Color(0xFF45464E);
  static const success = Color(0xFF16A34A);
  static const error = Color(0xFFBA1A1A);
}

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen>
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
    setState(() {
      _recordingDurationSeconds = 0;
    });
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _recordingDurationSeconds++;
      });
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez enregistrer votre voix ou importer un audio'),
          backgroundColor: AppColors.warning,
        ),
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Analyse reussie !'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else {
      setState(() => _isConverting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Erreur inconnue'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  Future<void> _recordVoice() async {
    final status = await Permission.microphone.request();

    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permission microphone refusee'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    try {
      if (!_isRecording) {
        final hasRecorderPermission = await _audioRecorder.hasPermission();
        if (!hasRecorderPermission) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permission microphone non disponible'),
              backgroundColor: AppColors.warning,
            ),
          );
          return;
        }

        if (_recordingDirectory == null) {
          await _initializeRecordingDirectory();
        }

        final directory = _recordingDirectory;
        if (directory == null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Impossible de preparer le dossier audio'),
              backgroundColor: AppColors.warning,
            ),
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

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enregistrement en cours...'),
            backgroundColor: AppColors.primary,
          ),
        );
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

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Voix enregistree (${_formatDuration(_lastRecordedDurationSeconds)})',
              ),
              backgroundColor: AppColors.primary,
            ),
          );
        } else {
          if (!mounted) return;
          setState(() {
            _isRecording = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Erreur lors de l'arret de l'enregistrement"),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur d'enregistrement: $e"),
          backgroundColor: AppColors.warning,
        ),
      );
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

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Audio importe : ${file.name}'),
        backgroundColor: AppColors.cyan,
      ),
    );
  }

  void _regenerateConversion() {
    if (selectedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir un audio avant de regenerer'),
          backgroundColor: AppColors.warning,
        ),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez analyser un audio avant le partage'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    try {
      final File originalFile = File(processedAudioPath!);
      final int originalSize = await originalFile.length();

      if (originalSize < 10000) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fichier audio trop petit. Veuillez recommencer.'),
          ),
        );
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/clearvoice_shared_${DateTime.now().millisecondsSinceEpoch}.wav',
      );

      await originalFile.copy(tempFile.path);

      await Share.shareXFiles(
        [XFile(tempFile.path)],
        text: 'Resultat ClearVoice\n\n'
            'Source : ${selectedAudioName ?? 'audio_original'}\n'
            'Duree : ${_formatDuration(_lastRecordedDurationSeconds)}',
        subject: 'ClearVoice - Analyse vocale',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du partage : $e'),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  Future<void> _saveSession() async {
    if (selectedAudioPath == null || processedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fichiers audio introuvables'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final saved = await _repo.saveSession(
      originalFile: File(selectedAudioPath!),
      convertedFile: File(processedAudioPath!),
      dureeSeconds: _lastRecordedDurationSeconds.toDouble(),
    );

    if (!mounted) return;
    setState(() => _sessionSaved = saved);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved
            ? 'Session sauvegardee avec succes !'
            : 'Erreur lors de la sauvegarde'),
        backgroundColor: saved ? AppColors.cyan : AppColors.warning,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _DetectionUiColors.background,
      body: SafeArea(
        child: _isConverting ? _buildLoadingScreen() : _buildStitchPage(),
      ),
    );
  }

  Widget _buildStitchPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopAppBar(),
          const SizedBox(height: 24),
          _buildHeroCopy(),
          const SizedBox(height: 24),
          _buildAudioGrid(),
          const SizedBox(height: 24),
          _buildResultsArea(),
        ],
      ),
    );
  }

  Widget _buildTopAppBar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: _DetectionUiColors.surface.withValues(alpha: 0.70),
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
              color: _DetectionUiColors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_rounded,
              color: _DetectionUiColors.secondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ClearVoice',
              style: AppTypography.headingSmall.copyWith(
                color: _DetectionUiColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: _DetectionUiColors.textMuted,
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _DetectionUiColors.surfaceContainerLow,
              shape: BoxShape.circle,
              border: Border.all(
                color: _DetectionUiColors.secondaryContainer,
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: _DetectionUiColors.primary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCopy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DetectionStaticData.screenTitle,
          style: AppTypography.headingMedium.copyWith(
            color: _DetectionUiColors.primary,
            fontSize: 24,
            height: 1.33,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          DetectionStaticData.screenSubtitle,
          style: AppTypography.bodyLarge.copyWith(
            color: _DetectionUiColors.textMuted,
            height: 1.5,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildAudioGrid() {
    return Column(
      children: [
        _buildRecordingCard(),
        const SizedBox(height: 16),
        _buildReadTextCard(),
      ],
    );
  }

  Widget _buildRecordingCard() {
    return _GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            DetectionStaticData.audioInputTitle,
            style: AppTypography.body.copyWith(
              color: _DetectionUiColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            DetectionStaticData.audioInputDescription,
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(
              color: _DetectionUiColors.outline,
              height: 1.42,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(10, (index) {
                final staticHeights = [16.0, 32.0, 48.0, 24.0, 56.0, 40.0, 16.0, 36.0, 48.0, 24.0];
                final animatedHeight = 12.0 +
                    (_barControllers[index].value * 44.0);
                final height = _isRecording ? animatedHeight : staticHeights[index];

                return AnimatedBuilder(
                  animation: _barControllers[index],
                  builder: (context, child) {
                    final activeHeight = _isRecording
                        ? 12.0 + (_barControllers[index].value * 44.0)
                        : height;
                    return Container(
                      width: 4,
                      height: activeHeight,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: index.isEven
                            ? _DetectionUiColors.secondaryContainer
                            : _DetectionUiColors.secondary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundIconButton(
                icon: _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: _isRecording
                    ? _DetectionUiColors.error
                    : _DetectionUiColors.secondary,
                foreground: Colors.white,
                onTap: _recordVoice,
              ),
              const SizedBox(width: 16),
              _RoundIconButton(
                icon: Icons.upload_file_rounded,
                color: _DetectionUiColors.surfaceContainerHigh,
                foreground: _DetectionUiColors.primary,
                onTap: _isRecording ? null : pickAudioFile,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _isRecording
                ? '00:${_formatDuration(_recordingDurationSeconds)}'
                : '00:00:00',
            style: AppTypography.bodyLarge.copyWith(
              color: _DetectionUiColors.secondary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (selectedAudioName != null) ...[
            const SizedBox(height: 18),
            _SelectedFilePill(
              label: selectedAudioName!,
              source: audioSource == 'recorded' ? 'Audio enregistre' : 'Audio importe',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadTextCard() {
    return _GlassPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DetectionStaticData.readTextTitle,
            style: AppTypography.body.copyWith(
              color: _DetectionUiColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _DetectionUiColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _DetectionUiColors.outlineVariant.withValues(alpha: 0.30),
              ),
            ),
            child: Text(
              DetectionStaticData.readText,
              style: AppTypography.bodyLarge.copyWith(
                color: _DetectionUiColors.textMuted,
                height: 1.5,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: _DetectionUiColors.secondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DetectionStaticData.readTextTip,
                  style: AppTypography.body.copyWith(
                    color: _DetectionUiColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isRecording ? null : _startConversion,
              style: ElevatedButton.styleFrom(
                backgroundColor: _DetectionUiColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _DetectionUiColors.surfaceContainerHigh,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                DetectionStaticData.launchAnalysisLabel,
                style: AppTypography.body.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsArea() {
    if (!_conversionDone) {
      return const SizedBox.shrink();
    }

    const result = DetectionStaticData.result;

    return _GlassPanel(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _DetectionUiColors.secondaryContainer.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _DetectionUiColors.secondaryContainer.withValues(alpha: 0.30),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: _DetectionUiColors.secondary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DetectionStaticData.analysisCompleteLabel,
                      style: AppTypography.caption.copyWith(
                        color: _DetectionUiColors.secondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Flexible(
                child: Text(
                  result.modelLabel,
                  textAlign: TextAlign.end,
                  style: AppTypography.caption.copyWith(
                    color: _DetectionUiColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            result.detectedLevel,
            style: AppTypography.headingLarge.copyWith(
              color: _DetectionUiColors.primary,
              fontSize: 40,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            result.description,
            style: AppTypography.bodyLarge.copyWith(
              color: _DetectionUiColors.textMuted,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 32),
          _buildConfidenceBlock(result),
          const SizedBox(height: 24),
          Container(
            height: 1,
            color: _DetectionUiColors.outlineVariant.withValues(alpha: 0.30),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: result.chips
                .map(
                  (chip) => _InfoChip(
                    icon: _iconForChip(chip.iconKey),
                    label: chip.label,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _SessionButton(
                  label: _sessionSaved
                      ? DetectionStaticData.savedSessionLabel
                      : DetectionStaticData.saveSessionLabel,
                  icon: _sessionSaved ? Icons.check_circle_rounded : Icons.save_alt_rounded,
                  onTap: _sessionSaved ? null : _saveSession,
                  filled: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SessionButton(
                  label: DetectionStaticData.reanalyzeLabel,
                  icon: Icons.refresh_rounded,
                  onTap: _regenerateConversion,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SessionButton(
                  label: DetectionStaticData.shareLabel,
                  icon: Icons.share_rounded,
                  onTap: _shareClarifiedVoice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceBlock(DetectionResultStaticData result) {
    final classDetails = result.classDetails;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DetectionStaticData.confidenceLabel,
              style: AppTypography.caption.copyWith(
                color: _DetectionUiColors.textMuted,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              '${result.confidencePercent}%',
              style: AppTypography.headingSmall.copyWith(
                color: _DetectionUiColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: result.confidencePercent / 100,
            minHeight: 6,
            backgroundColor: _DetectionUiColors.surfaceContainerHighest,
            valueColor: const AlwaysStoppedAnimation<Color>(
              _DetectionUiColors.secondary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          DetectionStaticData.probabilityLabel,
          style: AppTypography.caption.copyWith(
            color: _DetectionUiColors.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: classDetails
                .map(
                  (item) => _DistributionSegment(
                    label: item.percent >= 15 ? '${item.percent}%' : '',
                    flex: item.percent,
                    color: _classColor(item.label),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...classDetails.map(
          (item) => _ClassDetailRow(
            label: item.label,
            percent: item.percent,
            color: _classColor(item.label),
          ),
        ),
      ],
    );
  }

  Color _classColor(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('ger')) {
      return _DetectionUiColors.secondary;
    }
    if (normalized.contains('mod')) {
      return const Color(0xFFE07B53);
    }
    return _DetectionUiColors.error;
  }

  IconData _iconForChip(String key) {
    switch (key) {
      case 'ai':
        return Icons.psychology_rounded;
      case 'waves':
      default:
        return Icons.waves_rounded;
    }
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
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _DetectionUiColors.secondaryContainer.withOpacity(0.35),
                      width: 2,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _DetectionUiColors.primary,
                        width: 2,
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
              color: _DetectionUiColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Detection IA en cours...',
            style: AppTypography.body.copyWith(
              color: _DetectionUiColors.textMuted,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            width: 200,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: _DetectionUiColors.surfaceContainerHigh,
            ),
            child: AnimatedBuilder(
              animation: _loadingController,
              builder: (context, child) {
                return FractionallySizedBox(
                  widthFactor: _loadingController.value,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: _DetectionUiColors.secondary,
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
        color: _DetectionUiColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: _DetectionUiColors.primaryContainer.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color foreground;
  final VoidCallback? onTap;

  const _RoundIconButton({
    required this.icon,
    required this.color,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.24),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, color: foreground, size: 30),
      ),
    );
  }
}

class _SelectedFilePill extends StatelessWidget {
  final String label;
  final String source;

  const _SelectedFilePill({
    required this.label,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _DetectionUiColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _DetectionUiColors.outlineVariant.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: _DetectionUiColors.secondary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  source,
                  style: AppTypography.caption.copyWith(
                    color: _DetectionUiColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: _DetectionUiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassDetailRow extends StatelessWidget {
  final String label;
  final int percent;
  final Color color;

  const _ClassDetailRow({
    required this.label,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body.copyWith(
                color: _DetectionUiColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$percent%',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body.copyWith(
              color: _DetectionUiColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionSegment extends StatelessWidget {
  final String label;
  final int flex;
  final Color color;

  const _DistributionSegment({
    required this.label,
    required this.flex,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 32,
        color: color,
        alignment: Alignment.center,
        child: Text(
          label,
          overflow: TextOverflow.clip,
          maxLines: 1,
          style: AppTypography.caption.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: _DetectionUiColors.textMuted),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.body.copyWith(
            color: _DetectionUiColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SessionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _SessionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    if (filled) {
      return SizedBox(
        height: 48,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 19),
          label: Text(label, overflow: TextOverflow.ellipsis),
          style: ElevatedButton.styleFrom(
            backgroundColor: _DetectionUiColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(label, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          foregroundColor: _DetectionUiColors.primary,
          side: const BorderSide(color: _DetectionUiColors.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
