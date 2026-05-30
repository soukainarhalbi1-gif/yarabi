import 'package:flutter/material.dart';

import '../../../core/theme/app_typography.dart';
import '../../home/presentation/home_screen.dart';
import '../data/auth_repository.dart';

class _AuthStitchColors {
  static const background = Color(0xFFF9F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F3F6);
  static const surfaceContainer = Color(0xFFEEEFF2);
  static const outline = Color(0xFF75777E);
  static const outlineVariant = Color(0xFFC6C6CE);
  static const primary = Color(0xFF182442);
  static const primaryFixed = Color(0xFFDAE2FF);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF5FFBD6);
  static const secondaryDim = Color(0xFF38DEBB);
  static const textMuted = Color(0xFF45464E);
  static const error = Color(0xFFBA1A1A);
  static const success = Color(0xFF16A34A);
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _ageController = TextEditingController();
  final _originController = TextEditingController();

  String _selectedSex = 'femme';

  final _repo = AuthRepository();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmPasswordController.dispose();
    _ageController.dispose();
    _originController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    final result = await _repo.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnack(result['message'], isError: false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    } else {
      _showSnack(result['message'], isError: true);
    }
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_passwordController.text.trim() !=
        _confirmPasswordController.text.trim()) {
      _showSnack('Les mots de passe ne correspondent pas.', isError: true);
      return;
    }

    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age < 1 || age > 120) {
      _showSnack('Veuillez entrer un age valide.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final result = await _repo.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      nom: _nameController.text.trim(),
      age: age,
      sexe: _selectedSex,
      origine: _originController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      _showSnack(result['message'], isError: false, duration: 4);
      setState(() {
        _isLogin = true;
        _nameController.clear();
        _ageController.clear();
        _originController.clear();
        _confirmPasswordController.clear();
        _passwordController.clear();
      });
    } else {
      _showSnack(result['message'], isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false, int duration = 3}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? _AuthStitchColors.error : _AuthStitchColors.success,
        duration: Duration(seconds: duration),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _handleGoogleSignIn() {
    _showSnack('Connexion Google non encore configurée');
  }

  void _handleAppleSignIn() {
    _showSnack('Connexion Apple non encore configurée');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AuthStitchColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: -90,
              top: 30,
              child: _SoftGlow(color: _AuthStitchColors.secondaryContainer),
            ),
            Positioned(
              right: -100,
              bottom: 80,
              child: _SoftGlow(color: _AuthStitchColors.primaryFixed),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildLogoHeader(),
                    const SizedBox(height: 24),
                    _buildAuthCard(),
                    const SizedBox(height: 20),
                    _buildSwitchLink(),
                    const SizedBox(height: 18),
                    Text(
                      'ClearVoice Health AI',
                      style: AppTypography.caption.copyWith(
                        color: _AuthStitchColors.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoHeader() {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _AuthStitchColors.secondary,
                _AuthStitchColors.secondaryContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _AuthStitchColors.secondaryDim.withValues(alpha: 0.28),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.graphic_eq_rounded,
            color: Colors.white,
            size: 34,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'ClearVoice',
          style: AppTypography.headingLarge.copyWith(
            color: _AuthStitchColors.primary,
            fontSize: 32,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _isLogin
              ? 'Rehabilitation vocale assistee par IA'
              : 'Creez votre profil therapeutique personnalise',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: _AuthStitchColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildAuthCard() {
    return _GlassAuthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isLogin ? 'Bienvenue' : 'Commencez votre voyage',
            textAlign: TextAlign.center,
            style: AppTypography.headingSmall.copyWith(
              color: _AuthStitchColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          _buildToggle(),
          const SizedBox(height: 24),
          if (_isLogin) ...[
            _buildField(
              controller: _emailController,
              label: 'Email',
              placeholder: 'nom@exemple.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 16),
            _buildField(
              controller: _passwordController,
              label: 'Mot de passe',
              placeholder: '********',
              icon: Icons.lock_outlined,
              obscure: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              validator: _validatePassword,
            ),
          ] else ...[
            _buildSignupProgress(),
            const SizedBox(height: 18),
            _buildField(
              controller: _nameController,
              label: 'Nom complet',
              placeholder: 'Jean Dupont',
              icon: Icons.person_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
            ),
            const SizedBox(height: 16),
            _buildField(
              controller: _emailController,
              label: 'Email',
              placeholder: 'jean.dupont@exemple.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 16),
            _buildField(
              controller: _passwordController,
              label: 'Mot de passe',
              placeholder: '********',
              icon: Icons.lock_outlined,
              obscure: _obscurePassword,
              onToggleObscure: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              validator: _validatePassword,
            ),
            const SizedBox(height: 16),
            _buildField(
              controller: _confirmPasswordController,
              label: 'Confirmer le mot de passe',
              placeholder: '********',
              icon: Icons.lock_outlined,
              obscure: _obscureConfirmPassword,
              onToggleObscure: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Confirmation requise' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    controller: _ageController,
                    label: 'Age',
                    placeholder: '25',
                    icon: Icons.cake_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 1 || n > 120) {
                        return 'Age invalide';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildSexDropdown()),
              ],
            ),
            const SizedBox(height: 16),
            _buildField(
              controller: _originController,
              label: 'Origine',
              placeholder: 'Votre origine',
              icon: Icons.public_outlined,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Origine requise' : null,
            ),
            const SizedBox(height: 12),
            Text(
              "En creant un compte, vous acceptez nos Conditions d'utilisation et notre Politique de confidentialite.",
              style: AppTypography.caption.copyWith(
                color: _AuthStitchColors.textMuted,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 24),
          _buildSubmitButton(),
          if (_isLogin) ...[
            const SizedBox(height: 22),
            _buildDivider(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SocialButton(
                    label: 'Google',
                    onPressed: _isLoading ? null : _handleGoogleSignIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SocialButton(
                    label: 'Apple',
                    onPressed: _isLoading ? null : _handleAppleSignIn,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSignupProgress() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 8,
          decoration: BoxDecoration(
            color: _AuthStitchColors.secondary,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: _AuthStitchColors.surfaceContainer,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: _AuthStitchColors.surfaceContainer,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }

  Widget _buildToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _AuthStitchColors.surfaceLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: _AuthStitchColors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          _toggleTab(
            label: 'Connexion',
            selected: _isLogin,
            onTap: () => setState(() {
              _isLogin = true;
              _formKey.currentState?.reset();
            }),
          ),
          _toggleTab(
            label: 'Inscription',
            selected: !_isLogin,
            onTap: () => setState(() {
              _isLogin = false;
              _formKey.currentState?.reset();
            }),
          ),
        ],
      ),
    );
  }

  Widget _toggleTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? _AuthStitchColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color:
                          _AuthStitchColors.primary.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.body.copyWith(
                color: selected
                    ? _AuthStitchColors.primary
                    : _AuthStitchColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: _AuthStitchColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: _AuthStitchColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _AuthStitchColors.outlineVariant,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Icon(
                  icon,
                  color: _AuthStitchColors.outline,
                  size: 20,
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  validator: validator,
                  style: AppTypography.bodyLarge.copyWith(
                    color: _AuthStitchColors.primary,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: AppTypography.body.copyWith(
                      color: _AuthStitchColors.outline,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    errorStyle: const TextStyle(fontSize: 10, height: 0.7),
                  ),
                ),
              ),
              if (onToggleObscure != null)
                IconButton(
                  onPressed: onToggleObscure,
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: _AuthStitchColors.outline,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSexDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sexe',
          style: AppTypography.caption.copyWith(
            color: _AuthStitchColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _AuthStitchColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _AuthStitchColors.outlineVariant,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wc_outlined,
                color: _AuthStitchColors.outline,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSex,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    style: AppTypography.bodyLarge.copyWith(
                      color: _AuthStitchColors.primary,
                      fontSize: 14,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'femme', child: Text('Femme')),
                      DropdownMenuItem(value: 'homme', child: Text('Homme')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedSex = v);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : (_isLogin ? _handleLogin : _handleSignUp),
        style: ElevatedButton.styleFrom(
          backgroundColor: _AuthStitchColors.secondary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _AuthStitchColors.surfaceContainer,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          shadowColor: _AuthStitchColors.primary.withValues(alpha: 0.20),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                _isLogin ? 'Se connecter' : 'Creer un compte',
                style: AppTypography.button.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: _AuthStitchColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'ou',
            style: AppTypography.caption.copyWith(
              color: _AuthStitchColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: _AuthStitchColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchLink() {
    return Center(
      child: GestureDetector(
        onTap: () => setState(() {
          _isLogin = !_isLogin;
          _formKey.currentState?.reset();
        }),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: _isLogin ? 'Pas encore de compte ? ' : 'Deja inscrit ? ',
                style: AppTypography.caption.copyWith(
                  color: _AuthStitchColors.textMuted,
                ),
              ),
              TextSpan(
                text: _isLogin ? 'Inscrivez-vous' : 'Connectez-vous',
                style: AppTypography.caption.copyWith(
                  color: _AuthStitchColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email requis';
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(v.trim())) return 'Email invalide';
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Mot de passe requis';
    if (!_isLogin && v.length < 6) return 'Minimum 6 caracteres';
    return null;
  }
}

class _GlassAuthCard extends StatelessWidget {
  final Widget child;

  const _GlassAuthCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
        boxShadow: [
          BoxShadow(
            color: _AuthStitchColors.primary.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SoftGlow extends StatelessWidget {
  final Color color;

  const _SoftGlow({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.18),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: 120,
            spreadRadius: 30,
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _SocialButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _AuthStitchColors.primary,
          disabledForegroundColor: _AuthStitchColors.primary.withValues(
            alpha: 0.45,
          ),
          side: const BorderSide(
            color: _AuthStitchColors.outlineVariant,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: _AuthStitchColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
