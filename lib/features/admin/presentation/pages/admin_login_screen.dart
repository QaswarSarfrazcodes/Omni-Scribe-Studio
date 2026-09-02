import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../bloc/admin_bloc.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailCtrl = TextEditingController(text: 'admin@omniscribe.studio');
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AdminBloc>().add(
          AdminLoginRequested(
            email: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: BlocConsumer<AdminBloc, AdminState>(
                  listener: (context, state) {
                    if (state is AdminAuthenticated || state is AdminDashboardLoaded) {
                      context.go('/admin/dashboard');
                    } else if (state is AdminAuthError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: FreshMint.error,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    final loading = state is AdminAuthLoading;

                    return AppCard(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: FreshMint.bgSurfaceWarm,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: FreshMint.accentDeep.withValues(alpha: 0.3)),
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 28,
                                color: FreshMint.accentDeep,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text('Admin Console', style: AppTextStyles.h1.copyWith(fontSize: 22)),
                            const SizedBox(height: 4),
                            Text(
                              'Operations, telemetry & user directory',
                              style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: _emailCtrl,
                              style: AppTextStyles.body,
                              decoration: InputDecoration(
                                labelText: 'Admin Email',
                                prefixIcon: const Icon(Icons.email_outlined, color: FreshMint.accentDeep),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              validator: (v) => v != null && v.contains('@') ? null : 'Valid email required',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: true,
                              style: AppTextStyles.body,
                              decoration: InputDecoration(
                                labelText: 'Password (min 6 chars)',
                                prefixIcon: const Icon(Icons.lock_outline_rounded, color: FreshMint.accentDeep),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              validator: (v) => v != null && v.length >= 6 ? null : 'Minimum 6 characters',
                            ),
                            const SizedBox(height: 24),
                            AppPillButton(
                              label: 'Sign In to Admin Panel',
                              style: PillButtonStyle.luxury,
                              loading: loading,
                              onPressed: loading ? null : () => _submit(context),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () => context.go('/studio'),
                              child: Text(
                                '← Return to Creator Studio',
                                style: AppTextStyles.caption.copyWith(
                                  color: FreshMint.accentDeep,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
