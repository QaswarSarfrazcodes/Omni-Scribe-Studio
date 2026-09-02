import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/gradient_pill_button.dart';
import '../widgets/segmented_toggle.dart';

enum AuthTab { signUp, login }

class AuthPage extends StatefulWidget {
  final AuthTab initialTab;
  const AuthPage({super.key, this.initialTab = AuthTab.signUp});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthTab _tab = widget.initialTab;
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  bool get _isSignUp => _tab == AuthTab.signUp;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if (!_isSignUp) return null;
    if (v == null || v.trim().isEmpty) return 'Full name is required';
    if (v.trim().length < 2) return 'Enter your full name';
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w\.\-]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(v);
    return ok ? null : 'Enter a valid email address';
  }

  String? _validatePassword(String? v) {
    if (v == null || v.length < 8) return 'Use at least 8 characters';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(v);
    final hasNumber = RegExp(r'\d').hasMatch(v);
    if (!hasLetter || !hasNumber) return 'Include a letter and a number';
    return null;
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final bloc = context.read<AuthBloc>();
    if (_isSignUp) {
      bloc.add(
        AuthSignUpRequested(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          fullName: _nameCtrl.text.trim(),
        ),
      );
    } else {
      bloc.add(
        AuthLoginRequested(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: SafeArea(
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated) {
                context.go('/studio');
              } else if (state is AuthFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: FreshMint.error,
                  ),
                );
              } else if (state is AuthPasswordResetSent) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Password reset link sent to ${state.email}'),
                    backgroundColor: FreshMint.accentDeep,
                  ),
                );
              }
            },
            builder: (context, state) {
              final loading = state is AuthLoading;
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: const [
                          BoxShadow(
                            color: FreshMint.shadow,
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LogoMark(),
                            const SizedBox(height: 18),
                            Text(
                              _isSignUp ? 'Create your Studio' : 'Welcome back',
                              style: AppTextStyles.h1.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'AI-powered content repurposing suite',
                              style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                            ),
                            const SizedBox(height: 22),
                            SegmentedToggle(
                              leftLabel: 'Sign Up',
                              rightLabel: 'Log In',
                              isLeftActive: _isSignUp,
                              onChanged: (leftActive) => setState(
                                  () => _tab = leftActive ? AuthTab.signUp : AuthTab.login),
                            ),
                            const SizedBox(height: 22),
                            if (_isSignUp) ...[
                              AuthTextField(
                                controller: _nameCtrl,
                                hint: 'Full Name',
                                keyboardType: TextInputType.name,
                                validator: _validateName,
                              ),
                              const SizedBox(height: 14),
                            ],
                            AuthTextField(
                              controller: _emailCtrl,
                              hint: 'Email address',
                              keyboardType: TextInputType.emailAddress,
                              validator: _validateEmail,
                            ),
                            const SizedBox(height: 14),
                            AuthTextField(
                              controller: _passwordCtrl,
                              hint: 'Password (min 8 chars, 1 letter, 1 number)',
                              obscureText: _obscure,
                              validator: _validatePassword,
                              highlightBorder: true,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: FreshMint.accentDeep,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            if (!_isSignUp)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: TextButton(
                                    onPressed: () => _showResetDialog(context),
                                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                                    child: Text(
                                      'Forgot password?',
                                      style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 22),
                            GradientPillButton(
                              label: _isSignUp ? 'Create Account' : 'Log In',
                              loading: loading,
                              onTap: loading ? null : () => _submit(context),
                            ),
                            const SizedBox(height: 20),
                            const Row(
                              children: [
                                Expanded(child: Divider(color: FreshMint.inputBorder)),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'or',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: FreshMint.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: FreshMint.inputBorder)),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _GoogleButton(
                              onTap: loading
                                  ? null
                                  : () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
                            ),
                            const SizedBox(height: 18),
                            _FooterToggle(
                              isSignUp: _isSignUp,
                              onToggle: () => setState(
                                  () => _tab = _isSignUp ? AuthTab.login : AuthTab.signUp),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    final ctrl = TextEditingController(text: _emailCtrl.text);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Reset password', style: AppTextStyles.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your registered email address and we will send you a reset link.',
              style: AppTextStyles.body.copyWith(fontSize: 13, color: FreshMint.textSecondary),
            ),
            const SizedBox(height: 14),
            AuthTextField(controller: ctrl, hint: 'Email address'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FreshMint.accentDeep,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                context.read<AuthBloc>().add(AuthPasswordResetRequested(email: ctrl.text.trim()));
                Navigator.pop(context);
              }
            },
            child: const Text('Send Reset Link', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: FreshMint.primaryGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: FreshMint.accentDeep.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Icon(Icons.edit_note_rounded, color: FreshMint.accentDeepDark, size: 30),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _GoogleButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: FreshMint.inputBorder, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppAssets.googleIcon,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.g_mobiledata_rounded,
                size: 32,
                color: FreshMint.accentDeep,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Continue with Google',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(color: FreshMint.textPrimary, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterToggle extends StatelessWidget {
  final bool isSignUp;
  final VoidCallback onToggle;
  const _FooterToggle({required this.isSignUp, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: RichText(
          text: TextSpan(
            text: isSignUp ? 'Already have an account? ' : "Don't have an account? ",
            style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
            children: [
              TextSpan(
                text: isSignUp ? 'Log In' : 'Sign Up',
                style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
