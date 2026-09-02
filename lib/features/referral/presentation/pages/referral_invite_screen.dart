import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_studio/core/constants/app_assets.dart';
import 'package:omni_studio/core/constants/app_theme.dart';
import 'package:omni_studio/core/widgets/app_ambient_background.dart';
import 'package:omni_studio/core/widgets/app_pill_button.dart';

class ReferralEntry {
  const ReferralEntry({
    required this.initial,
    required this.name,
    required this.joined,
    required this.completed,
  });
  final String initial;
  final String name;
  final String joined;
  final bool completed;
}

class ReferralInviteScreen extends StatelessWidget {
  const ReferralInviteScreen({super.key});

  static const _referrals = [
    ReferralEntry(initial: 'S', name: 'Sarah Jenkins', joined: 'Joined today', completed: false),
    ReferralEntry(initial: 'M', name: 'Marcus Thorne', joined: 'Joined 2 days ago', completed: true),
    ReferralEntry(initial: 'E', name: 'Elena Rostova', joined: 'Joined last week', completed: true),
  ];

  void _copyCode(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: 'https://omniscribe.studio/r/SARAH99'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Referral link copied to clipboard!'),
        backgroundColor: FreshMint.accentDeep,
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // Top Bar
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: FreshMint.textPrimary),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/studio');
                      }
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Referral & Rewards',
                      style: AppTextStyles.h2.copyWith(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 12),

              // VIP Golden-Mint Pass Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE8FFF3), Color(0xFFC4F7DE), Color(0xFFFFF0E0)],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: FreshMint.accentDeep.withValues(alpha: 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: FreshMint.shadow,
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        AppAssets.referFriend,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.card_giftcard_rounded,
                          color: FreshMint.accentDeepDark,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Give 1 Month, Get 1 Month',
                      style: AppTextStyles.h1.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Invite creator friends to OmniScribe. They get a 30-day Pro trial, and you unlock 1 month of unlimited credits for every friend who joins.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: FreshMint.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Unique Referral Link Section
              Text('Your Referral Code', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: FreshMint.inputBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded, color: FreshMint.accentDeep, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'omniscribe.studio/r/SARAH99',
                        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FreshMint.accentFill,
                        foregroundColor: FreshMint.accentDeepDark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      onPressed: () => _copyCode(context),
                      child: const Text('Copy Link', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Impact Metrics
              Text('Your Referral Impact', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: _ImpactCard(
                      value: '3',
                      label: 'Friends Joined',
                      icon: Icons.group_rounded,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _ImpactCard(
                      value: '2 mos',
                      label: 'Pro Earned',
                      icon: Icons.diamond_rounded,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _ImpactCard(
                      value: '\$37.98',
                      label: 'Savings Value',
                      icon: Icons.savings_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Referrals List
              Text('Referral History', style: AppTextStyles.h2),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: FreshMint.inputBorder),
                ),
                child: Column(
                  children: _referrals.map((r) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: FreshMint.bgSurfaceWarm,
                            child: Text(
                              r.initial,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: FreshMint.accentDeep,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.name, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
                                Text(r.joined, style: AppTextStyles.caption.copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: r.completed ? FreshMint.successBg : FreshMint.warningBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r.completed ? 'Rewarded' : 'Pending',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: r.completed ? FreshMint.success : FreshMint.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Share CTA
              AppPillButton(
                label: 'Share with Creator Network',
                icon: Icons.share_rounded,
                style: PillButtonStyle.luxury,
                onPressed: () => _copyCode(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _ImpactCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: FreshMint.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: FreshMint.accentDeep),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.h1.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}
