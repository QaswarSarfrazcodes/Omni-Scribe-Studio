import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/services/ai_model_config.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/theme_bloc.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  late String _defaultTone;
  late String _selectedModelId;
  late String _coverStyle;
  late double _creativityLevel;

  final _geminiKeyCtrl = TextEditingController();
  final _groqKeyCtrl = TextEditingController();
  bool _obscureGemini = true;
  bool _obscureGroq = true;

  @override
  void initState() {
    super.initState();
    final storage = sl<StorageService>();
    _defaultTone = storage.defaultTone;
    _selectedModelId = storage.selectedModelId;
    _coverStyle = storage.coverArtStyle;
    _creativityLevel = storage.creativityLevel;
    _loadApiKeys();
  }

  Future<void> _loadApiKeys() async {
    final storage = sl<StorageService>();
    final gKey = await storage.getGeminiApiKey();
    final grKey = await storage.getGroqApiKey();
    if (mounted) {
      setState(() {
        if (gKey != null) _geminiKeyCtrl.text = gKey;
        if (grKey != null) _groqKeyCtrl.text = grKey;
      });
    }
  }

  @override
  void dispose() {
    _geminiKeyCtrl.dispose();
    _groqKeyCtrl.dispose();
    super.dispose();
  }

  void _saveApiKey(String provider, String key) {
    final storage = sl<StorageService>();
    if (provider == 'gemini') {
      storage.setGeminiApiKey(key.trim());
    } else {
      storage.setGroqApiKey(key.trim());
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✨ Custom $provider API key saved securely!'),
        backgroundColor: FreshMint.accentDeep,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showModelPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Active AI Engine', style: AppTextStyles.h2),
                IconButton(
                  icon: const Icon(Icons.close, color: FreshMint.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...AIModelRegistry.availableModels.map((m) {
              final selected = _selectedModelId == m.id;
              return ListTile(
                leading: Icon(m.icon, color: m.accentColor),
                title: Text(m.displayName, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Text(m.speedTag, style: AppTextStyles.caption),
                trailing: selected
                    ? const Icon(Icons.check_circle_rounded, color: FreshMint.accentDeep)
                    : null,
                onTap: () {
                  setState(() => _selectedModelId = m.id);
                  sl<StorageService>().setSelectedModelId(m.id);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showTonePickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Default Voice Tone', style: AppTextStyles.h2),
                IconButton(
                  icon: const Icon(Icons.close, color: FreshMint.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...['Developer', 'Executive', 'Casual', 'Viral Thread', 'Academic'].map((t) {
              final selected = _defaultTone == t;
              return ListTile(
                title: Text(t, style: AppTextStyles.bodyMedium),
                trailing: selected
                    ? const Icon(Icons.check_circle_rounded, color: FreshMint.accentDeep)
                    : null,
                onTap: () {
                  setState(() => _defaultTone = t);
                  sl<StorageService>().setDefaultTone(t);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Sign Out', style: AppTextStyles.h2),
        content: const Text('Are you sure you want to sign out of OmniScribe Studio?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FreshMint.error),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(const AuthSignOutRequested());
              context.go('/auth');
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeModel = AIModelRegistry.findById(_selectedModelId);

    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                    onPressed: () => context.go('/studio'),
                  ),
                  Expanded(
                    child: Text(
                      'Settings & AI Config',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h2.copyWith(fontSize: 18),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.go('/profile'),
                    child: const CircleAvatar(
                      radius: 16,
                      backgroundColor: FreshMint.bgSurfaceWarm,
                      child: Icon(Icons.person, size: 16, color: FreshMint.accentDeep),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // User Profile Glass Header
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  String name = 'Qaswar Sarfraz';
                  String email = 'creator@omniscribe.studio';
                  if (state is AuthAuthenticated) {
                    name = state.user.fullName;
                    email = state.user.email;
                  }

                  return GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: 24,
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: FreshMint.bgSurfaceWarm,
                          child: Icon(Icons.person_rounded, size: 30, color: FreshMint.accentDeep),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: AppTextStyles.h2.copyWith(fontSize: 16)),
                              const SizedBox(height: 2),
                              Text(email, style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  gradient: FreshMint.primaryGradient,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'PRO SUITE ACTIVE',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: FreshMint.accentDeepDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // SECTION 1: AI Engines & Multi-Model Config
              Text('AI Multi-Model Suite', style: AppTextStyles.h2.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: FreshMint.bgSurfaceWarm,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: FreshMint.accentDeep.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded, color: FreshMint.accentDeep, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Built-In Developer Groq Engine is Active. No API key needed to start!',
                              style: AppTextStyles.caption.copyWith(
                                color: FreshMint.accentDeepDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: activeModel.accentColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(activeModel.icon, color: activeModel.accentColor),
                      ),
                      title: Text('Active AI Model', style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text('${activeModel.displayName} • ${activeModel.speedTag}', style: AppTextStyles.caption),
                      trailing: const Icon(Icons.chevron_right_rounded, color: FreshMint.accentDeep),
                      onTap: () => _showModelPickerSheet(context),
                    ),
                    const Divider(height: 24),
                    // Groq API Key Input
                    TextField(
                      controller: _groqKeyCtrl,
                      obscureText: _obscureGroq,
                      decoration: InputDecoration(
                        labelText: 'Groq Cloud API Key (Optional BYOK)',
                        labelStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                        hintText: 'Default key pre-configured & ready',
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(_obscureGroq ? Icons.visibility_off : Icons.visibility, size: 18),
                              onPressed: () => setState(() => _obscureGroq = !_obscureGroq),
                            ),
                            IconButton(
                              icon: const Icon(Icons.save_rounded, color: FreshMint.accentDeep, size: 20),
                              onPressed: () => _saveApiKey('groq', _groqKeyCtrl.text),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Gemini API Key Input
                    TextField(
                      controller: _geminiKeyCtrl,
                      obscureText: _obscureGemini,
                      decoration: InputDecoration(
                        labelText: 'Google Gemini API Key (Optional BYOK)',
                        labelStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                        hintText: 'AIzaSy...',
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(_obscureGemini ? Icons.visibility_off : Icons.visibility, size: 18),
                              onPressed: () => setState(() => _obscureGemini = !_obscureGemini),
                            ),
                            IconButton(
                              icon: const Icon(Icons.save_rounded, color: FreshMint.accentDeep, size: 20),
                              onPressed: () => _saveApiKey('gemini', _geminiKeyCtrl.text),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Creativity Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Creativity / Temperature', style: AppTextStyles.bodyMedium),
                        Text(_creativityLevel.toStringAsFixed(2), style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    Slider(
                      value: _creativityLevel,
                      min: 0.1,
                      max: 1.0,
                      divisions: 9,
                      activeColor: FreshMint.accentDeep,
                      onChanged: (val) {
                        setState(() => _creativityLevel = val);
                        sl<StorageService>().setCreativityLevel(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 2: Generation Defaults
              Text('Content & Voice Defaults', style: AppTextStyles.h2.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.record_voice_over_rounded, color: FreshMint.accentDeep),
                      title: Text('Default Voice Tone', style: AppTextStyles.bodyMedium),
                      subtitle: Text(_defaultTone, style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showTonePickerSheet(context),
                    ),
                    const Divider(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.palette_rounded, color: FreshMint.accentDeep),
                      title: Text('Default Cover Art Style', style: AppTextStyles.bodyMedium),
                      subtitle: Text(_coverStyle, style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        // Quick style selector sheet
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // SECTION 3: Appearance & Theme
              Text('App Preferences', style: AppTextStyles.h2.copyWith(fontSize: 16)),
              const SizedBox(height: 12),
              GlassContainer(
                padding: const EdgeInsets.all(16),
                borderRadius: 22,
                child: Column(
                  children: [
                    BlocBuilder<ThemeBloc, ThemeState>(
                      builder: (context, themeState) {
                        final isDark = themeState.themeMode == ThemeMode.dark;
                        return SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Holographic OLED Dark Mode', style: AppTextStyles.bodyMedium),
                          subtitle: Text(isDark ? 'Enabled' : 'Fresh Mint Light Active', style: AppTextStyles.caption),
                          value: isDark,
                          activeTrackColor: FreshMint.accentDeep,
                          onChanged: (val) {
                            context.read<ThemeBloc>().add(
                                  ThemeModeToggled(val),
                                );
                          },
                        );
                      },
                    ),
                    const Divider(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Push Notifications', style: AppTextStyles.bodyMedium),
                      subtitle: Text('Generation completions & weekly digests', style: AppTextStyles.caption),
                      value: _pushNotifications,
                      activeTrackColor: FreshMint.accentDeep,
                      onChanged: (val) => setState(() => _pushNotifications = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sign Out Button
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor: FreshMint.errorBg,
                  foregroundColor: FreshMint.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => _confirmSignOut(context),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Sign Out of Studio', style: TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
