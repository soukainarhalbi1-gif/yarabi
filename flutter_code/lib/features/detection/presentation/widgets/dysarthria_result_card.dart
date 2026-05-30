import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../shared/widgets/glass_card.dart';

class DysarthriaResultCard extends StatelessWidget {
  final String niveau;
  final String description;
  final int score;
  final int leger;
  final int modere;
  final int severe;
  final String labelBrut;

  const DysarthriaResultCard({
    super.key,
    required this.niveau,
    required this.description,
    required this.score,
    required this.leger,
    required this.modere,
    required this.severe,
    required this.labelBrut,
  });

  Color get _niveauColor {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger')) return AppColors.success;
    if (n.contains('modéré') || n.contains('modere')) return AppColors.warning;
    if (n.contains('sévère') || n.contains('severe')) return AppColors.error;
    return AppColors.primary;
  }

  Color get _bannerBg => _niveauColor.withValues(alpha: 0.12);

  List<Color> get _circleColors {
    final n = niveau.toLowerCase();
    if (n.contains('léger') || n.contains('leger')) {
      return [AppColors.success.withValues(alpha: 0.85), AppColors.cyan];
    }
    if (n.contains('modéré') || n.contains('modere')) {
      return [AppColors.warning, AppColors.primary];
    }
    if (n.contains('sévère') || n.contains('severe')) {
      return [AppColors.error, AppColors.primaryDark];
    }
    return AppColors.cyanGradient;
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFF8F5FF),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
            decoration: BoxDecoration(
              color: _bannerBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: _niveauColor,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  'Analyse terminée',
                  style: AppTypography.title.copyWith(
                    color: _niveauColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _circleColors,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _niveauColor.withValues(alpha: 0.22),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.analytics_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            niveau,
                            style: AppTypography.headingMedium.copyWith(
                              color: _niveauColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: AppTypography.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'Score de confiance',
                  style: AppTypography.title,
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 18,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(_niveauColor),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$score%',
                  style: AppTypography.headingSmall.copyWith(
                    color: _niveauColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'DÉTAIL PAR CLASSE',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 18),
                _ClassProgress(
                  label: 'léger',
                  value: leger,
                  color: AppColors.success,
                ),
                _ClassProgress(
                  label: 'modéré',
                  value: modere,
                  color: AppColors.warning,
                ),
                _ClassProgress(
                  label: 'sévère',
                  value: severe,
                  color: AppColors.error,
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                  ),
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.caption,
                      children: [
                        const TextSpan(text: 'Label modèle : '),
                        TextSpan(
                          text: labelBrut,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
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

class _ClassProgress extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _ClassProgress({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          SizedBox(
            width: 74,
            child: Text(
              label,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 12,
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 44,
            child: Text(
              '$value%',
              textAlign: TextAlign.right,
              style: AppTypography.bodyLarge.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
