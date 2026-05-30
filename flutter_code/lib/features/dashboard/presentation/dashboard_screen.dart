import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_typography.dart';
import '../../detection/presentation/screens/detection_screen.dart' as detection;
import '../../history/presentation/history_screen.dart' as history_screen;
import '../../profile/presentation/profile_screen.dart';
import '../../tts_synthesis/presentation/tts_synthesis_screen.dart';
import '../../vocal_training/presentation/vocal_training_screen.dart'
    as vocal_training;
import '../data/dashboard_repository.dart';

class _StitchDashboardColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F3F6);
  static const surfaceHigh = Color(0xFFE8E8EA);
  static const outline = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryContainer = Color(0xFF2E3A59);
  static const primaryFixed = Color(0xFFDAE2FF);
  static const secondary = Color(0xFF38DEBB);
  static const secondaryFixed = Color(0xFF5FFBD6);
  static const text = Color(0xFF1A1C1E);
  static const textMuted = Color(0xFF45464E);
  static const success = Color(0xFF006B58);
  static const warning = Color(0xFFE6A400);
  static const error = Color(0xFFBA1A1A);
}

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onStartConversion;

  const DashboardScreen({super.key, this.onStartConversion});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final _repo = DashboardRepository();
  final _toolsSectionKey = GlobalKey();

  String _fullName = '';
  String _initial = '?';
  int? _intellScore;
  String? _trend;
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _loadData();
  }

  Future<void> _loadData() async {
    final userData = await _repo.getUserData();
    final intellData = await _repo.getIntelligibilityScore();

    if (!mounted) return;

    setState(() {
      _fullName = userData['fullName'] as String;
      _initial = userData['initial'] as String;
      _intellScore = intellData['score'] as int?;
      _trend = intellData['trend'] as String?;
      _loadingUser = false;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _intellLevelLabel(int score) {
    if (score >= 85) return 'Parole normale';
    if (score >= 65) return 'Dysarthrie legere';
    if (score >= 40) return 'Dysarthrie moderee';
    return 'Dysarthrie severe';
  }

  Color _intellLevelColor(int score) {
    if (score >= 85) return _StitchDashboardColors.success;
    if (score >= 65) return _StitchDashboardColors.warning;
    if (score >= 40) return const Color(0xFFE07B53);
    return _StitchDashboardColors.error;
  }

  void _scrollToTools() {
    final context = _toolsSectionKey.currentContext;
    if (context == null) return;

    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scoreText = _intellScore != null ? '$_intellScore%' : '--';
    final progress = _intellScore != null ? _intellScore! / 100.0 : 0.0;
    final firstName = _fullName.trim().isEmpty ? '' : _fullName.split(' ').first;

    return Scaffold(
      backgroundColor: _StitchDashboardColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 28),
              _buildHero(firstName),
              const SizedBox(height: 24),
              _buildScoreCard(scoreText, progress),
              const SizedBox(height: 24),
              _buildSectionTitle('Mes Outils ClearVoice', key: _toolsSectionKey),
              const SizedBox(height: 14),
              _buildPrimaryActions(),
              const SizedBox(height: 28),
              _buildRecentHeader(),
              const SizedBox(height: 14),
              const _RecentSessionsWidget(),
              const SizedBox(height: 24),
              _buildAdviceCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: _StitchDashboardColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.graphic_eq_rounded,
                color: _StitchDashboardColors.secondaryFixed,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'ClearVoice',
              style: AppTypography.title.copyWith(
                color: _StitchDashboardColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          ),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _StitchDashboardColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: _StitchDashboardColors.outline),
              boxShadow: [
                BoxShadow(
                  color: _StitchDashboardColors.primary.withValues(alpha: 0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: _loadingUser
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: _StitchDashboardColors.primary,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _initial,
                      style: AppTypography.title.copyWith(
                        color: _StitchDashboardColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHero(String firstName) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _StitchDashboardColors.primary,
            _StitchDashboardColors.primaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _StitchDashboardColors.primary.withValues(alpha: 0.16),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName',
                  style: AppTypography.headingMedium.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.18,
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) => Transform.scale(
                  scale: 1 + (_pulseController.value * 0.05),
                  child: Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: _StitchDashboardColors.secondaryFixed,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _StitchDashboardColors.secondaryFixed
                              .withValues(alpha: 0.34),
                          blurRadius: 26,
                          spreadRadius: 6 * _pulseController.value,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: _StitchDashboardColors.primary,
                      size: 36,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Retrouvez vos outils ClearVoice, vos dernieres sessions et votre progression vocale.',
            style: AppTypography.body.copyWith(
              color: Colors.white.withValues(alpha: 0.74),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          _WaveformStrip(animation: _pulseController),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _scrollToTools,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _StitchDashboardColors.secondaryFixed,
                      foregroundColor: _StitchDashboardColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      'DEMARRER',
                      style: AppTypography.button.copyWith(
                        color: _StitchDashboardColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActions() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.25,
      children: [
        _ActionCard(
          icon: Icons.mic_rounded,
          label: 'Conversion Vocale IA',
          subtitle: 'Voix clarifiee',
          onTap: widget.onStartConversion,
          highlighted: true,
        ),
        _ActionCard(
          icon: Icons.analytics_rounded,
          label: 'Detection Dysarthrie',
          subtitle: 'Analyse IA',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const detection.DetectionScreen()),
          ),
        ),
        _ActionCard(
          icon: Icons.record_voice_over_rounded,
          label: 'Reeducation Vocale',
          subtitle: 'Exercices',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const vocal_training.VocalTrainingScreen(),
            ),
          ),
        ),
        _ActionCard(
          icon: Icons.volume_up_rounded,
          label: 'Synthese Vocale',
          subtitle: 'TTS personnalise',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TTSSynthesisScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, {Key? key}) {
    return Text(
      title,
      key: key,
      style: AppTypography.title.copyWith(
        color: _StitchDashboardColors.primary,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildScoreCard(String scoreText, double progress) {
    final hasScore = _intellScore != null;
    final levelColor = hasScore
        ? _intellLevelColor(_intellScore!)
        : _StitchDashboardColors.textMuted;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _StitchDashboardColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: _StitchDashboardColors.outline.withValues(alpha: 0.62),
        ),
        boxShadow: [
          BoxShadow(
            color: _StitchDashboardColors.primary.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _StitchDashboardColors.primaryFixed,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'VOTRE PROGRESSION',
                    style: AppTypography.caption.copyWith(
                      color: _StitchDashboardColors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  scoreText,
                  style: AppTypography.headingLarge.copyWith(
                    color: _StitchDashboardColors.primary,
                    fontSize: 40,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  hasScore
                      ? _intellLevelLabel(_intellScore!)
                      : 'Faites une analyse pour obtenir votre score',
                  style: AppTypography.body.copyWith(
                    color: levelColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_trend != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: _StitchDashboardColors.success,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _trend!,
                          style: AppTypography.caption.copyWith(
                            color: _StitchDashboardColors.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          CustomPaint(
            size: const Size(104, 104),
            painter: CircularProgressPainter(progress: progress),
            child: SizedBox(
              width: 104,
              height: 104,
              child: Center(
                child: Text(
                  scoreText,
                  style: AppTypography.title.copyWith(
                    color: _StitchDashboardColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Historique recent',
          style: AppTypography.title.copyWith(
            color: _StitchDashboardColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const history_screen.HistoryScreen(),
            ),
          ),
          child: Text(
            'Tout voir',
            style: AppTypography.body.copyWith(
              color: _StitchDashboardColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdviceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _StitchDashboardColors.primary,
            _StitchDashboardColors.primaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _StitchDashboardColors.primary.withValues(alpha: 0.14),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: _StitchDashboardColors.secondaryFixed
                  .withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: _StitchDashboardColors.secondaryFixed,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conseil du jour',
                  style: AppTypography.title.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Prenez 3 respirations lentes avant chaque enregistrement pour stabiliser votre voix.',
                  style: AppTypography.body.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                    height: 1.45,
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

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;
  final bool highlighted;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: highlighted
                ? _StitchDashboardColors.primaryFixed
                : _StitchDashboardColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: highlighted
                  ? _StitchDashboardColors.secondaryFixed
                      .withValues(alpha: 0.70)
                  : _StitchDashboardColors.outline.withValues(alpha: 0.58),
            ),
            boxShadow: [
              BoxShadow(
                color: _StitchDashboardColors.primary.withValues(alpha: 0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _StitchDashboardColors.secondaryFixed
                      .withValues(alpha: highlighted ? 0.42 : 0.22),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: _StitchDashboardColors.primary,
                  size: 23,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyLarge.copyWith(
                      color: _StitchDashboardColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: _StitchDashboardColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaveformStrip extends StatelessWidget {
  final Animation<double> animation;

  const _WaveformStrip({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            children: List.generate(24, (index) {
              final wave = math.sin((animation.value * math.pi * 2) + index);
              final height = 14.0 + ((wave + 1) * 12);
              return Expanded(
                child: Center(
                  child: Container(
                    width: 4,
                    height: height,
                    decoration: BoxDecoration(
                      color: _StitchDashboardColors.secondaryFixed
                          .withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _RecentSessionsWidget extends StatefulWidget {
  const _RecentSessionsWidget();

  @override
  State<_RecentSessionsWidget> createState() => _RecentSessionsWidgetState();
}

class _RecentSessionsWidgetState extends State<_RecentSessionsWidget> {
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;

      if (userId == null) {
        setState(() => _loading = false);
        return;
      }

      final List<Map<String, dynamic>> all = [];

      try {
        final r = await supabase
            .from('conversion_sessions')
            .select('id, created_at, duree')
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(3);

        for (final s in r) {
          all.add({
            'type': 'conversion',
            'created_at': s['created_at'],
            'duree': s['duree'],
          });
        }
      } catch (_) {}

      try {
        final r = await supabase
            .from('detection_sessions')
            .select('id, created_at, niveau')
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(3);

        for (final s in r) {
          all.add({
            'type': 'detection',
            'created_at': s['created_at'],
            'niveau': s['niveau'],
          });
        }
      } catch (_) {}

      all.sort((a, b) => b['created_at'].compareTo(a['created_at']));

      if (mounted) {
        setState(() {
          _sessions = all.take(5).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: CircularProgressIndicator(
            color: _StitchDashboardColors.primary,
          ),
        ),
      );
    }

    if (_sessions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _StitchDashboardColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _StitchDashboardColors.outline.withValues(alpha: 0.58),
          ),
        ),
        child: Text(
          'Aucune session pour l\'instant',
          style: AppTypography.body.copyWith(
            color: _StitchDashboardColors.textMuted,
          ),
        ),
      );
    }

    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _sessions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final session = _sessions[index];
          final type = session['type'] as String;
          final raw = session['created_at'] as String;
          final dt =
              (DateTime.tryParse(raw.replaceFirst(' ', 'T')) ?? DateTime.now())
                  .toUtc();
          final timeStr =
              '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          final label =
              type == 'conversion' ? 'Converti' : (session['niveau'] ?? 'Analyse');

          return Container(
            width: 170,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _StitchDashboardColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _StitchDashboardColors.outline.withValues(alpha: 0.52),
              ),
              boxShadow: [
                BoxShadow(
                  color: _StitchDashboardColors.primary.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _StitchDashboardColors.secondaryFixed
                        .withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    type == 'conversion'
                        ? Icons.graphic_eq_rounded
                        : Icons.analytics_rounded,
                    color: _StitchDashboardColors.primary,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  type == 'conversion' ? 'Conversion vocale' : 'Analyse',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyLarge.copyWith(
                    color: _StitchDashboardColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timeStr,
                  style: AppTypography.caption.copyWith(
                    color: _StitchDashboardColors.textMuted,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _StitchDashboardColors.secondaryFixed
                        .withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    label.toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: _StitchDashboardColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CircularProgressPainter extends CustomPainter {
  final double progress;

  CircularProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _StitchDashboardColors.surfaceHigh
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              _StitchDashboardColors.secondaryFixed,
              _StitchDashboardColors.secondary,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
