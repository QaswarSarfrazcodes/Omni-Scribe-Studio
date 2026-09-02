import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_theme.dart';

class AdminSidebar extends StatelessWidget {
  final String currentRoute;

  const AdminSidebar({super.key, required this.currentRoute});

  static const _navItems = [
    (Icons.dashboard_rounded, 'Dashboard', '/admin/dashboard'),
    (Icons.people_alt_rounded, 'Users', '/admin/users'),
    (Icons.dynamic_feed_rounded, 'Generation Logs', '/admin/generation-logs'),
    (Icons.bug_report_rounded, 'Error Logs', '/admin/error-logs'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: FreshMint.bgSurface,
        border: Border(
          right: BorderSide(color: FreshMint.inputBorder, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: FreshMint.accentFill,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: FreshMint.accentDeepDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('OmniScribe', style: AppTextStyles.h2.copyWith(fontSize: 16)),
                    Text('Admin Console', style: AppTextStyles.caption.copyWith(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: FreshMint.inputBorder),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _navItems.map((item) {
                final (icon, label, route) = item;
                final active = currentRoute == route;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.go(route),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: active ? FreshMint.bgSurfaceAccent : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: active
                            ? const Border(left: BorderSide(color: FreshMint.accentDeep, width: 3.5))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            icon,
                            size: 18,
                            color: active ? FreshMint.accentDeepDark : FreshMint.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            label,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14,
                              color: active ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.go('/admin/login'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: FreshMint.errorBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, size: 18, color: FreshMint.error),
                    const SizedBox(width: 12),
                    Text(
                      'Sign Out',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 14,
                        color: FreshMint.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
