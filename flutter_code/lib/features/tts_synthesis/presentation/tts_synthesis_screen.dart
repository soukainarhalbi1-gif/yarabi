import 'package:flutter/material.dart';

import '../../../core/theme/app_typography.dart';

class _TtsUiColors {
  static const background = Color(0xFFF8F8FA);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF182442);
  static const primaryCircle = Color(0xFF2E3A59);
  static const secondary = Color(0xFF00725E);
  static const secondaryDark = Color(0xFF07866F);
  static const secondaryLight = Color(0xFF36D7B7);
  static const mintSoft = Color(0xFFD9FFF3);
  static const text = Color(0xFF202124);
  static const textMuted = Color(0xFF4E5158);
  static const tile = Color(0xFFFFFFFF);
  static const iconSoft = Color(0xFFF0F1F3);
  static const shadow = Color(0x142E3A59);
}

class TTSSynthesisScreen extends StatefulWidget {
  const TTSSynthesisScreen({super.key});

  @override
  State<TTSSynthesisScreen> createState() => _TTSSynthesisScreenState();
}

class _TTSSynthesisScreenState extends State<TTSSynthesisScreen> {
  final TextEditingController _messageController = TextEditingController();

  final List<String> quickPhrases = const [
    'Bonjour, comment allez-vous ?',
    "J'ai besoin d'aide.",
    'Merci beaucoup.',
    'Pouvez-vous repeter ?',
  ];

  bool _generated = false;
  bool _isGenerating = false;
  bool _isPlaying = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _generateVoice() {
    if (_messageController.text.trim().isEmpty || _isGenerating) return;
    setState(() {
      _isGenerating = true;
      _generated = false;
      _isPlaying = false;
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _generated = true;
      });
    });
  }

  void _resetGeneration() {
    setState(() {
      _generated = false;
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _TtsUiColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 132),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildVoiceProfile(),
                  const SizedBox(height: 36),
                  _buildTextComposer(),
                  const SizedBox(height: 32),
                  _buildQuickPhrases(),
                  const SizedBox(height: 24),
                  _buildRecentHeader(),
                  const SizedBox(height: 14),
                  _RecentSynthesisCard(
                    title: 'Rendez-vous chez le ...',
                    subtitle: "Aujourd'hui, 09:45",
                    onReplay: () => setState(() => _generated = true),
                  ),
                  const SizedBox(height: 20),
                  _RecentSynthesisCard(
                    title: 'Je voudrais une bagu...',
                    subtitle: 'Hier, 17:20',
                    onReplay: () => setState(() => _generated = true),
                  ),
                ],
              ),
            ),
            if (_generated) _buildFloatingPlayer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 76,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _TtsUiColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: _TtsUiColors.primaryCircle,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mic_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'ClearVoice',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headingMedium.copyWith(
                color: _TtsUiColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: _TtsUiColors.textMuted,
            iconSize: 26,
          ),
          const SizedBox(width: 8),
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFF263A50),
                  Color(0xFF0C1A27),
                ],
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceProfile() {
    return Container(
      height: 144,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: _TtsUiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _TtsUiColors.secondary,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _TtsUiColors.shadow,
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: _TtsUiColors.mintSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.record_voice_over_rounded,
                  color: _TtsUiColors.secondary,
                  size: 32,
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _TtsUiColors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ma Voix Personnalisee',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    color: _TtsUiColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Profil : Jean-Pierre\n(Actif)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyLarge.copyWith(
                    color: _TtsUiColors.textMuted,
                    fontSize: 16,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
            color: _TtsUiColors.secondary,
            iconSize: 26,
          ),
        ],
      ),
    );
  }

  Widget _buildTextComposer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      decoration: BoxDecoration(
        color: _TtsUiColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _TtsUiColors.shadow,
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: _messageController,
            minLines: 4,
            maxLines: 4,
            maxLength: 1000,
            style: AppTypography.bodyLarge.copyWith(
              color: _TtsUiColors.text,
              fontSize: 16,
              height: 1.45,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText:
                  'Saisissez ou collez le texte que vous souhaitez synthetiser ici...',
              hintStyle: AppTypography.bodyLarge.copyWith(
                color: _TtsUiColors.text,
                fontSize: 16,
                height: 1.45,
              ),
              border: InputBorder.none,
            ),
            onChanged: (_) {
              if (_generated) _resetGeneration();
              setState(() {});
            },
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.center,
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      _TtsUiColors.secondaryDark,
                      _TtsUiColors.secondaryLight,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: _TtsUiColors.secondary.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _messageController.text.trim().isEmpty ||
                          _isGenerating
                      ? null
                      : _generateVoice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: _isGenerating
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.4,
                          ),
                        )
                      : Text(
                          'GENERER LA PAROLE',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPhrases() {
    return Column(
      children: quickPhrases
          .map(
            (phrase) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _messageController.text = phrase;
                    _generated = false;
                    _isPlaying = false;
                  });
                },
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 54),
                  alignment: Alignment.centerLeft,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: _TtsUiColors.tile,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    '"$phrase"',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyLarge.copyWith(
                      color: _TtsUiColors.text,
                      fontSize: 16,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildRecentHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Syntheses Recentes',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.title.copyWith(
              color: _TtsUiColors.primary,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            'Tout voir',
            style: AppTypography.bodyLarge.copyWith(
              color: _TtsUiColors.secondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingPlayer() {
    return Positioned(
      left: 18,
      right: 18,
      bottom: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _TtsUiColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton.filled(
              onPressed: () => setState(() => _isPlaying = !_isPlaying),
              style: IconButton.styleFrom(
                backgroundColor: _TtsUiColors.secondary,
                foregroundColor: Colors.white,
              ),
              icon: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _isPlaying ? 'Lecture en cours' : 'Resultat audio genere',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(
                  color: _TtsUiColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.download_rounded),
              color: _TtsUiColors.textMuted,
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.share_rounded),
              color: _TtsUiColors.textMuted,
            ),
            IconButton(
              onPressed: _resetGeneration,
              icon: const Icon(Icons.refresh_rounded),
              color: _TtsUiColors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentSynthesisCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onReplay;

  const _RecentSynthesisCard({
    required this.title,
    required this.subtitle,
    required this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _TtsUiColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: _TtsUiColors.iconSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
              color: _TtsUiColors.text,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyLarge.copyWith(
                    color: _TtsUiColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: _TtsUiColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onReplay,
            icon: const Icon(Icons.replay_rounded),
            color: _TtsUiColors.secondary,
            iconSize: 26,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded),
            color: _TtsUiColors.textMuted,
            iconSize: 24,
          ),
        ],
      ),
    );
  }
}
