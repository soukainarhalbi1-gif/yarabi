import 'package:flutter/material.dart';

import '../../../core/theme/app_typography.dart';

class _HistoryUiColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFF9F9FC);
  static const surfaceCard = Color(0xB3FFFFFF);
  static const surfaceLow = Color(0xFFF3F3F6);
  static const surfaceHigh = Color(0xFFE8E8EA);
  static const surfaceHighest = Color(0xFFE2E2E5);
  static const outline = Color(0xFF75777E);
  static const outlineVariant = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryContainer = Color(0xFF2E3A59);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF5FFBD6);
  static const tertiaryFixed = Color(0xFFDFE3E7);
  static const text = Color(0xFF1A1C1E);
  static const textMuted = Color(0xFF45464E);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'Tout';
  final TextEditingController _searchController = TextEditingController();

  final List<_HistoryItem> _items = const [
    _HistoryItem(
      type: _HistoryType.conversion,
      title: 'Conversion vocale',
      subtitle: 'Aujourd\'hui • Voix clarifiee',
      status: 'Complete',
      primaryAction: 'Ecouter',
      icon: Icons.graphic_eq_rounded,
    ),
    _HistoryItem(
      type: _HistoryType.analysis,
      title: 'Analyse de dysarthrie',
      subtitle: 'Hier • Evaluation clinique IA',
      status: 'Leger',
      primaryAction: 'Voir details',
      icon: Icons.analytics_rounded,
    ),
    _HistoryItem(
      type: _HistoryType.training,
      title: 'Entrainement vocal',
      subtitle: '12 Octobre • 4 exercices termines',
      status: '80%',
      primaryAction: 'Reprendre',
      icon: Icons.fitness_center_rounded,
    ),
    _HistoryItem(
      type: _HistoryType.tts,
      title: '"Bonjour, j\'aimerais..."',
      subtitle: '10 Octobre • Synthese Vocale',
      status: 'Genere',
      primaryAction: 'Lire',
      icon: Icons.volume_up_rounded,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_HistoryItem> get _visibleItems {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      final matchesFilter = _selectedFilter == 'Tout' ||
          item.type.label.toLowerCase() == _selectedFilter.toLowerCase();
      final matchesSearch = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _HistoryUiColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(),
              const SizedBox(height: 28),
              _buildHero(),
              const SizedBox(height: 22),
              _buildSearch(),
              const SizedBox(height: 16),
              _buildFilters(),
              const SizedBox(height: 22),
              ..._visibleItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _HistoryCard(
                    item: item,
                    onPrimary: () {},
                    onShare: () {},
                    onDownload: () {},
                    onDelete: () {},
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _buildInsightBanner(),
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
        color: _HistoryUiColors.surface.withValues(alpha: 0.70),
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
              color: _HistoryUiColors.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
              color: _HistoryUiColors.secondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ClearVoice',
              style: AppTypography.headingSmall.copyWith(
                color: _HistoryUiColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune_rounded),
            color: _HistoryUiColors.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des Sessions',
          style: AppTypography.headingLarge.copyWith(
            color: _HistoryUiColors.primary,
            fontSize: 32,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Consultez vos conversions et analyses precedentes.',
          style: AppTypography.bodyLarge.copyWith(
            color: _HistoryUiColors.textMuted,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: _HistoryUiColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _HistoryUiColors.outlineVariant,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16, right: 10),
            child: Icon(
              Icons.search_rounded,
              color: _HistoryUiColors.outline,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: AppTypography.bodyLarge.copyWith(
                color: _HistoryUiColors.text,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'Rechercher une session',
                hintStyle: AppTypography.body.copyWith(
                  color: _HistoryUiColors.outline.withValues(alpha: 0.70),
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['Tout', 'Conversion', 'Analyse', 'Entrainement', 'TTS'];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected = filter == _selectedFilter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? _HistoryUiColors.primary
                    : _HistoryUiColors.surfaceHigh,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                filter,
                style: AppTypography.body.copyWith(
                  color: selected ? Colors.white : _HistoryUiColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInsightBanner() {
    return Container(
      height: 192,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _HistoryUiColors.primary,
            _HistoryUiColors.primaryContainer,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: _HistoryUiColors.primary.withValues(alpha: 0.16),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _DashboardPatternPainter()),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progression vocale',
                  style: AppTypography.headingSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Vos donnees recentes aident ClearVoice a mieux suivre vos progres.',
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

class _HistoryCard extends StatelessWidget {
  final _HistoryItem item;
  final VoidCallback onPrimary;
  final VoidCallback onShare;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.item,
    required this.onPrimary,
    required this.onShare,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = item.type.colors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _HistoryUiColors.surfaceCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: _HistoryUiColors.primaryContainer.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(item.icon, color: colors.foreground, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyLarge.copyWith(
                        color: _HistoryUiColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: _HistoryUiColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: colors.foreground.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.status,
                  style: AppTypography.caption.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (item.type == _HistoryType.analysis) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _HistoryUiColors.surfaceLow.withValues(alpha: 0.50),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Metric(label: 'Score', value: '4.2'),
                  Container(width: 1, height: 42, color: _HistoryUiColors.outlineVariant),
                  _Metric(label: 'Confiance', value: '94%'),
                  Container(width: 1, height: 42, color: _HistoryUiColors.outlineVariant),
                  _Metric(label: 'Niveau', value: 'Leger'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onPrimary,
                    icon: Icon(
                      item.type == _HistoryType.analysis
                          ? Icons.visibility_rounded
                          : Icons.play_arrow_rounded,
                      size: 19,
                    ),
                    label: Text(item.primaryAction),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: item.type == _HistoryType.analysis
                          ? _HistoryUiColors.primary
                          : colors.foreground,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _IconAction(icon: Icons.download_rounded, onTap: onDownload),
              const SizedBox(width: 8),
              _IconAction(icon: Icons.share_rounded, onTap: onShare),
              const SizedBox(width: 8),
              _IconAction(
                icon: Icons.delete_outline_rounded,
                onTap: onDelete,
                danger: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  const _IconAction({
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: danger
                ? _HistoryUiColors.error.withValues(alpha: 0.20)
                : _HistoryUiColors.outlineVariant,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: danger ? _HistoryUiColors.error : _HistoryUiColors.textMuted,
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.bodyLarge.copyWith(
            color: _HistoryUiColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: _HistoryUiColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _DashboardPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = _HistoryUiColors.secondaryContainer.withValues(alpha: 0.28)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(24, size.height * 0.45)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.20,
        size.width * 0.48,
        size.height * 0.78,
        size.width - 24,
        size.height * 0.34,
      );
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 12; i++) {
      canvas.drawCircle(
        Offset(30 + (i * 28), 34 + ((i % 3) * 18)),
        3,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HistoryItem {
  final _HistoryType type;
  final String title;
  final String subtitle;
  final String status;
  final String primaryAction;
  final IconData icon;

  const _HistoryItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.primaryAction,
    required this.icon,
  });
}

enum _HistoryType {
  conversion('Conversion'),
  analysis('Analyse'),
  training('Entrainement'),
  tts('TTS');

  final String label;

  const _HistoryType(this.label);

  _TypeColors get colors {
    switch (this) {
      case _HistoryType.conversion:
        return _TypeColors(
          foreground: _HistoryUiColors.secondary,
          background: _HistoryUiColors.secondaryContainer.withValues(alpha: 0.30),
        );
      case _HistoryType.analysis:
        return _TypeColors(
          foreground: _HistoryUiColors.primary,
          background: _HistoryUiColors.primaryContainer.withValues(alpha: 0.10),
        );
      case _HistoryType.training:
        return _TypeColors(
          foreground: _HistoryUiColors.textMuted,
          background: _HistoryUiColors.tertiaryFixed.withValues(alpha: 0.40),
        );
      case _HistoryType.tts:
        return _TypeColors(
          foreground: _HistoryUiColors.secondary,
          background: _HistoryUiColors.secondaryContainer.withValues(alpha: 0.20),
        );
    }
  }
}

class _TypeColors {
  final Color foreground;
  final Color background;

  const _TypeColors({
    required this.foreground,
    required this.background,
  });
}
