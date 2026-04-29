import 'package:flutter/material.dart';
import '../services/auth_service.dart';

// ─── Reuse AppTheme from home_screen.dart ─────────────────────────────────────
// If you have AppTheme in a separate theme.dart, remove this and import it.
class AppTheme {
  static const Color bg         = Color(0xFF0E0F17);
  static const Color surface    = Color(0xFF1C1E2A);
  static const Color surfaceAlt = Color(0xFF13141F);
  static const Color border     = Color(0xFF2A2D3D);
  static const Color accent     = Color(0xFF6C63FF);
  static const Color accentSoft = Color(0xFFA78BFA);
  static const Color textPri    = Color(0xFFE5E7EB);
  static const Color textSec    = Color(0xFF6B7280);
  static const Color textMuted  = Color(0xFF4B5563);
  static const Color success    = Color(0xFF10B981);
  static const Color danger     = Color(0xFFEF4444);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final emailController    = TextEditingController();
  final passwordController = TextEditingController();
  final AuthService authService = AuthService();

  bool loading         = false;
  bool obscurePassword = true;
  String? errorMessage;

  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Login logic ───────────────────────────────────────────────────────────────
  Future<void> login() async {
    setState(() {
      loading      = true;
      errorMessage = null;
    });

    final userId = await authService.login(
      emailController.text.trim(),
      passwordController.text,
    );

    if (!mounted) return;
    setState(() => loading = false);

    if (userId != null) {
      Navigator.pushReplacementNamed(context, '/');
    } else {
      setState(() => errorMessage = 'Incorrect email or password. Please try again.');
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 56),
                _buildBrand(),
                const SizedBox(height: 48),
                _buildForm(),
                const SizedBox(height: 28),
                _buildLoginButton(),
                if (errorMessage != null) ...[
                  const SizedBox(height: 14),
                  _buildError(),
                ],
                const SizedBox(height: 24),
                _buildDivider(),
                const SizedBox(height: 24),
                _buildSignUpRow(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Brand header ──────────────────────────────────────────────────────────────
  Widget _buildBrand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.accent.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.accent.withOpacity(0.35),
              width: 0.5,
            ),
          ),
          child: const Icon(
            Icons.check_rounded,
            color: AppTheme.accent,
            size: 26,
          ),
        ),
        const SizedBox(height: 20),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: Colors.white,
            ),
            children: [
              TextSpan(text: 'Plan'),
              TextSpan(
                text: 'Smart',
                style: TextStyle(color: AppTheme.accent),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Welcome back — sign in to continue.',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textSec,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ── Form ──────────────────────────────────────────────────────────────────────
  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Email address'),
        const SizedBox(height: 8),
        _inputField(
          controller: emailController,
          hint: 'you@example.com',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _fieldLabel('Password'),
        const SizedBox(height: 8),
        _inputField(
          controller: passwordController,
          hint: '••••••••',
          icon: Icons.lock_outline_rounded,
          obscure: obscurePassword,
          suffix: GestureDetector(
            onTap: () => setState(() => obscurePassword = !obscurePassword),
            child: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: AppTheme.textMuted,
              size: 18,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {
              // Hook up forgot password route here
            },
            child: const Text(
              'Forgot password?',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.accentSoft,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppTheme.textSec,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: AppTheme.textPri,
          fontSize: 15,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 15,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Icon(icon, color: AppTheme.textMuted, size: 18),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: suffix != null
              ? Padding(
            padding: const EdgeInsets.only(right: 14),
            child: suffix,
          )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  // ── Login button ──────────────────────────────────────────────────────────────
  Widget _buildLoginButton() {
    return GestureDetector(
      onTap: loading ? null : login,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: loading
              ? AppTheme.accent.withOpacity(0.5)
              : AppTheme.accent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: loading
              ? []
              : [
            BoxShadow(
              color: AppTheme.accent.withOpacity(0.30),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
              : const Text(
            'Sign in',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }

  // ── Error message ─────────────────────────────────────────────────────────────
  Widget _buildError() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.danger.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.danger.withOpacity(0.30),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppTheme.danger,
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              errorMessage!,
              style: const TextStyle(
                color: AppTheme.danger,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Divider ───────────────────────────────────────────────────────────────────
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 0.5, color: AppTheme.border)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'or',
            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
        ),
        Expanded(child: Container(height: 0.5, color: AppTheme.border)),
      ],
    );
  }

  // ── Sign up row ───────────────────────────────────────────────────────────────
  Widget _buildSignUpRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account?  ",
          style: TextStyle(fontSize: 14, color: AppTheme.textSec),
        ),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/signup'),
          child: const Text(
            'Sign up',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}