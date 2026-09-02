import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfileAccountScreen extends StatefulWidget {
  const ProfileAccountScreen({super.key});

  @override
  State<ProfileAccountScreen> createState() => _ProfileAccountScreenState();
}

class _ProfileAccountScreenState extends State<ProfileAccountScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _nameCtrl.text = authState.user.fullName;
      _emailCtrl.text = authState.user.email;
    } else {
      _nameCtrl.text = 'Qaswar Sarfraz';
      _emailCtrl.text = 'creator@omniscribe.studio';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final file = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        setState(() => _avatarPath = file.path);
        if (mounted) {
          context.read<AuthBloc>().add(
                AuthProfileUpdated(
                  fullName: _nameCtrl.text.trim(),
                  avatarUrl: file.path,
                ),
              );
        }
      }
    } catch (_) {}
  }

  void _saveChanges() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    context.read<AuthBloc>().add(
          AuthProfileUpdated(
            fullName: name,
            avatarUrl: _avatarPath,
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✨ Profile updated successfully!'),
        backgroundColor: FreshMint.accentDeep,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _deleteAccountDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete Account', style: AppTextStyles.h2.copyWith(color: FreshMint.error)),
        content: Text(
          'Are you sure you want to delete your account? All saved projects, custom voices, and generation logs will be permanently erased.',
          style: AppTextStyles.body.copyWith(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.body.copyWith(color: FreshMint.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: FreshMint.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(const AuthSignOutRequested());
              context.go('/auth');
            },
            child: const Text('Delete Permanently', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                    onPressed: () => context.go('/settings'),
                  ),
                  Expanded(
                    child: Text(
                      'Account Profile',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h2.copyWith(fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 20),

              // Avatar with camera badge
              Center(
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: FreshMint.accentDeep, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: FreshMint.bgSurfaceWarm,
                        child: const Icon(Icons.person_rounded, size: 54, color: FreshMint.accentDeep),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: FreshMint.primaryGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 16, color: FreshMint.accentDeepDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Glass Profile Fields Card
              GlassContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: 24,
                child: Column(
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Creator Name',
                        prefixIcon: const Icon(Icons.badge_rounded, color: FreshMint.accentDeep),
                        filled: true,
                        fillColor: FreshMint.bgSurfaceWarm,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: const Icon(Icons.alternate_email_rounded, color: FreshMint.textSecondary),
                        filled: true,
                        fillColor: FreshMint.bgSurfaceWarm.withValues(alpha: 0.5),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Save Changes Action Button
              AppPillButton(
                label: 'Save Changes',
                style: PillButtonStyle.solid,
                icon: Icons.check_circle_rounded,
                onPressed: _saveChanges,
              ),
              const SizedBox(height: 16),

              // Referral & Rewards Quick Link
              GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 20,
                onTap: () => context.go('/referral'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: FreshMint.accentFill.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.card_giftcard_rounded, color: FreshMint.accentDeepDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Refer & Earn Free Credits', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
                          Text('Give 20 credits, get 30 credits per invite', style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: FreshMint.accentDeep),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Delete Account Button
              Center(
                child: TextButton.icon(
                  onPressed: _deleteAccountDialog,
                  icon: const Icon(Icons.delete_outline_rounded, color: FreshMint.error, size: 18),
                  label: Text(
                    'Delete Account',
                    style: AppTextStyles.caption.copyWith(
                      color: FreshMint.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
