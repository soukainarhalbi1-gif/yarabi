import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../detection/data/detection_repository.dart';
import '../../detection/presentation/widgets/dysarthria_result_card.dart';

class _TrainingUiColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFF9F9FC);
  static const surfaceCard = Color(0xB3FFFFFF);
  static const surfaceLowest = Color(0xFFFFFFFF);
  static const surfaceContainer = Color(0xFFEEEFF2);
  static const surfaceHigh = Color(0xFFE8E8EA);
  static const outlineVariant = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryContainer = Color(0xFF2E3A59);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF5FFBD6);
  static const secondaryDim = Color(0xFF38DEBB);
  static const textMuted = Color(0xFF45464E);
  static const error = Color(0xFFBA1A1A);
  static const warning = Color(0xFFE6A400);
}

class VocalTrainingScreen extends StatefulWidget {
  const VocalTrainingScreen({super.key});

  @override
  State<VocalTrainingScreen> createState() => _VocalTrainingScreenState();
}

class _VocalTrainingScreenState extends State<VocalTrainingScreen> {
  bool _analysisDone = false;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  bool _isSaving = false;
  bool _sessionSaved = false;

  String? selectedAudioPath;
  String? selectedAudioName;
  String? audioSource;
  int _recordingDurationSeconds = 0;
  int _lastRecordedDurationSeconds = 0;

  String _niveau = '';
  String _description = '';
  double _score = 0;
  double _severityScore = 0;
  String _labelBrut = '';
  Map<String, dynamic> _toutesProbs = {};

  final AudioRecorder _audioRecorder = AudioRecorder();
  final _repo = DetectionRepository();
  Directory? _recordingDirectory;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    _initializeRecordingDirectory();
  }

  Future<void> _initializeRecordingDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${appDir.path}/clearvoice_recordings');
      if (!await dir.exists()) await dir.create(recursive: true);
      _recordingDirectory = dir;
    } catch (e) {
      debugPrint('Erreur init dossier audio : $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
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
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _recordVoice() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Permission microphone refusee'),
        backgroundColor: AppColors.warning,
      ));
      return;
    }

    try {
      if (!_isRecording) {
        if (_recordingDirectory == null) await _initializeRecordingDirectory();
        final directory = _recordingDirectory;
        if (directory == null) return;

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
          _analysisDone = false;
          _sessionSaved = false;
        });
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
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text('Voix enregistree (${_formatDuration(recordedDuration)})'),
            backgroundColor: AppColors.primary,
          ));
        } else {
          setState(() => _isRecording = false);
        }
      }
    } catch (e) {
      _stopRecordingTimer();
      if (!mounted) return;
      setState(() => _isRecording = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Erreur d'enregistrement: $e"),
        backgroundColor: AppColors.warning,
      ));
    }
  }

  Future<void> _pickAudio() async {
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
      _analysisDone = false;
      _sessionSaved = false;
      _lastRecordedDurationSeconds = 0;
    });
  }

  Future<void> _runAnalysis() async {
    if (selectedAudioPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Veuillez enregistrer ou importer un audio'),
        backgroundColor: AppColors.warning,
      ));
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisDone = false;
    });

    final result = await _repo.analyzeAudio(File(selectedAudioPath!));

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _isAnalyzing = false;
        _analysisDone = true;
        _severityScore = result['severity_score'] as double;
        _niveau = result['niveau'] as String;
        _description = result['description'] as String;
        _score = result['score'] as double;
        _labelBrut = result['label_brut'] as String;
        _toutesProbs = result['toutes_probs'] as Map<String, dynamic>;
      });
    } else {
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Erreur analyse'),
        backgroundColor: AppColors.warning,
      ));
    }
  }

  Future<void> _saveSession() async {
    if (!_analysisDone || selectedAudioPath == null) return;
    setState(() => _isSaving = true);

    final audioUrl = await _repo.uploadAudio(File(selectedAudioPath!));

    final saved = await _repo.saveSession(
      audioUrl: audioUrl ?? selectedAudioName ?? '',
      severityScore: _severityScore,
      niveau: _niveau,
      confidence: _score,
    );

    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _sessionSaved = saved;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved ? 'Session sauvegardee !' : 'Erreur sauvegarde'),
      backgroundColor: saved ? AppColors.primary : AppColors.warning,
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _TrainingUiColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 24),
              _buildHeader(),
              const SizedBox(height: 24),
              _buildProgressSection(),
              const SizedBox(height: 24),
              _buildExerciseList(),
              const SizedBox(height: 24),
              _buildAiEvaluation(),
              if (selectedAudioName != null) ...[
                const SizedBox(height: 16),
                _buildSelectedAudio(),
              ],
              if (_analysisDone) ...[
                const SizedBox(height: 24),
                _buildFeedbackSection(),
              ],
              const SizedBox(height: 24),
              _buildHistoryPreview(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: _TrainingUiColors.surface.withValues(alpha: 0.70),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
        ),
      ),
      child: Row(
        children: [
          const Expanded(child: SizedBox()),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: _TrainingUiColors.textMuted,
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _TrainingUiColors.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: _TrainingUiColors.secondaryContainer
                    .withValues(alpha: 0.30),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reeducation Vocale',
          style: AppTypography.headingSmall.copyWith(
            color: _TrainingUiColors.primary,
            fontSize: 22,
            height: 1.27,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Exercices guides pour ameliorer votre articulation.',
          style: AppTypography.body.copyWith(
            color: _TrainingUiColors.textMuted,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: _GlassPanel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: _TrainingUiColors.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Progression',
                      style: AppTypography.body.copyWith(
                        color: _TrainingUiColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _WeekGrid(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _LegendDot(color: _TrainingUiColors.surfaceContainer),
                    const SizedBox(width: 6),
                    _LegendDot(
                      color: _TrainingUiColors.secondaryContainer
                          .withValues(alpha: 0.40),
                    ),
                    const SizedBox(width: 6),
                    const _LegendDot(
                        color: _TrainingUiColors.secondaryContainer),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _TrainingUiColors.primary,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _TrainingUiColors.primary.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Objectif du jour',
                  style: AppTypography.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '75%',
                  style: AppTypography.headingMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.10),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      _TrainingUiColors.secondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Liste des exercices',
          style: AppTypography.headingSmall.copyWith(
            color: _TrainingUiColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        const _ExerciseCard(
          title: 'Articulations des Labiales',
          difficulty: 'DEBUTANT',
          description:
              "Exercices de base pour renforcer les levres et clarifier les sons p, b, m.",
          icon: Icons.record_voice_over_rounded,
          accent: _TrainingUiColors.secondary,
        ),
        const SizedBox(height: 14),
        const _ExerciseCard(
          title: "Controle de l'Expiration",
          difficulty: 'AVANCE',
          description:
              "Travail du souffle pour soutenir les phrases longues et regulieres.",
          icon: Icons.air_rounded,
          accent: _TrainingUiColors.primary,
        ),
      ],
    );
  }

  Widget _buildAiEvaluation() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _TrainingUiColors.primary,
            _TrainingUiColors.primaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _TrainingUiColors.primary.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feedback IA',
                      style: AppTypography.headingSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lancez une analyse instantanee de votre diction pour obtenir des conseils personnalises.',
                      style: AppTypography.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.70),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              _MiniWaveform(isRecording: _isRecording || _isAnalyzing),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  label: _isRecording ? 'Arreter' : 'Enregistrer',
                  icon: _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  onTap: _recordVoice,
                  filled: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PillButton(
                  label: 'Importer',
                  icon: Icons.upload_file_rounded,
                  onTap: _isRecording ? null : _pickAudio,
                  filled: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isRecording || _isAnalyzing ? null : _runAnalysis,
              icon: _isAnalyzing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _TrainingUiColors.primary,
                      ),
                    )
                  : const Icon(Icons.analytics_rounded),
              label: Text(_isAnalyzing ? 'Analyse en cours...' : 'Commencer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _TrainingUiColors.secondaryContainer,
                foregroundColor: _TrainingUiColors.secondary,
                disabledBackgroundColor: _TrainingUiColors.secondaryContainer
                    .withValues(alpha: 0.45),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                textStyle: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedAudio() {
    return _GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color:
                  _TrainingUiColors.secondaryContainer.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              audioSource == 'recorded'
                  ? Icons.mic_rounded
                  : Icons.audio_file_rounded,
              color: _TrainingUiColors.secondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  audioSource == 'recorded'
                      ? 'Audio enregistre'
                      : 'Audio importe',
                  style: AppTypography.body.copyWith(
                    color: _TrainingUiColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  selectedAudioName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: _TrainingUiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_rounded,
            color: _TrainingUiColors.secondary,
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection() {
    return Column(
      children: [
        DysarthriaResultCard(
          niveau: _niveau,
          description: _description,
          score: (_score * 100).round(),
          leger: (_probabilityValue('leger', 'lÃ©ger') * 100).round(),
          modere: (_probabilityValue('modere', 'modÃ©rÃ©') * 100).round(),
          severe: (_probabilityValue('severe', 'sÃ©vÃ¨re') * 100).round(),
          labelBrut: _labelBrut,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: _sessionSaved
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: _TrainingUiColors.secondaryContainer
                        .withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Center(
                    child: Text(
                      'Session sauvegardee',
                      style: AppTypography.body.copyWith(
                        color: _TrainingUiColors.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              : OutlinedButton.icon(
                  onPressed: _isSaving ? null : _saveSession,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _TrainingUiColors.secondary,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Sauvegarde...' : 'Sauvegarder'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _TrainingUiColors.secondary,
                    side: const BorderSide(color: _TrainingUiColors.secondary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildHistoryPreview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Historique',
                style: AppTypography.headingSmall.copyWith(
                  color: _TrainingUiColors.primary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              'Voir tout',
              style: AppTypography.caption.copyWith(
                color: _TrainingUiColors.secondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _HistoryRow(
            title: 'Labiales', subtitle: 'Score 82% • Aujourd hui'),
        const SizedBox(height: 10),
        const _HistoryRow(title: 'Expiration', subtitle: 'Score 76% • Hier'),
      ],
    );
  }

  double _probabilityValue(String normalizedKey, String legacyKey) {
    final value = _toutesProbs[normalizedKey] ?? _toutesProbs[legacyKey];
    if (value is num) return value.toDouble();
    return 0;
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
        color: _TrainingUiColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.40)),
        boxShadow: [
          BoxShadow(
            color: _TrainingUiColors.primaryContainer.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _WeekGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final values = [1, 2, 4, 0, 3, 4, 2, 1, 0, 4, 3, 2, 4, 1];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1.35,
      ),
      itemCount: values.length,
      itemBuilder: (context, index) {
        final value = values[index];
        final color = value == 0
            ? _TrainingUiColors.surfaceContainer
            : value < 3
                ? _TrainingUiColors.secondaryContainer.withValues(alpha: 0.40)
                : _TrainingUiColors.secondaryContainer;
        return Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;

  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final String title;
  final String difficulty;
  final String description;
  final IconData icon;
  final Color accent;

  const _ExerciseCard({
    required this.title,
    required this.difficulty,
    required this.description,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            height: 124,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.80),
                  _TrainingUiColors.primaryContainer,
                ],
              ),
            ),
            child: Center(
              child: Icon(icon, color: Colors.white, size: 46),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.bodyLarge.copyWith(
                          color: _TrainingUiColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: difficulty == 'DEBUTANT'
                            ? _TrainingUiColors.surfaceHigh
                            : _TrainingUiColors.secondaryContainer
                                .withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        difficulty,
                        style: AppTypography.caption.copyWith(
                          color: difficulty == 'DEBUTANT'
                              ? _TrainingUiColors.primary
                              : _TrainingUiColors.secondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    color: _TrainingUiColors.textMuted,
                    height: 1.35,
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

class _MiniWaveform extends StatelessWidget {
  final bool isRecording;

  const _MiniWaveform({required this.isRecording});

  @override
  Widget build(BuildContext context) {
    final heights = isRecording
        ? [42.0, 58.0, 74.0, 52.0, 36.0]
        : [32.0, 46.0, 58.0, 42.0, 28.0];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: heights
          .map(
            (height) => Container(
              width: 6,
              height: height,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _TrainingUiColors.secondaryContainer
                    .withValues(alpha: height > 55 ? 1 : 0.55),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          overflow: TextOverflow.ellipsis,
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final String title;
  final String subtitle;

  const _HistoryRow({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _TrainingUiColors.surfaceLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _TrainingUiColors.surfaceContainer),
        boxShadow: [
          BoxShadow(
            color: _TrainingUiColors.primary.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: _TrainingUiColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: _TrainingUiColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body.copyWith(
                    color: _TrainingUiColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption.copyWith(
                    color: _TrainingUiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: _TrainingUiColors.textMuted,
          ),
        ],
      ),
    );
  }
}
