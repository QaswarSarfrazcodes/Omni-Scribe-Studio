import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';

class AdminWebScaffold extends StatelessWidget {
  final Widget child;
  final String currentRoute;

  const AdminWebScaffold({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: FreshMint.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: FreshMint.accentDeepDark, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'OmniScribe Admin',
              style: AppTextStyles.h2.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 24),
            _navItem(context, 'Dashboard', '/admin/dashboard', Icons.dashboard_outlined),
            _navItem(context, 'Users', '/admin/users', Icons.people_outline_rounded),
            _navItem(context, 'Gen Logs', '/admin/logs', Icons.receipt_long_outlined),
            _navItem(context, 'Errors', '/admin/errors', Icons.bug_report_outlined),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/studio'),
            icon: const Icon(Icons.exit_to_app_rounded, size: 16, color: FreshMint.accentDeep),
            label: Text('Back to Studio', style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: child,
    );
  }

  Widget _navItem(BuildContext context, String label, String route, IconData icon) {
    final active = currentRoute == route;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton.icon(
        onPressed: () => context.go(route),
        style: TextButton.styleFrom(
          backgroundColor: active ? FreshMint.accentFill : Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        icon: Icon(
          icon,
          size: 16,
          color: active ? FreshMint.accentDeepDark : FreshMint.textSecondary,
        ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? FreshMint.accentDeepDark : FreshMint.textSecondary,
          ),
        ),
      ),
    );
  }
}
