import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../bloc/notifications_bloc.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FreshMint.bgPrimary,
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: AppAmbientBackground(
        variant: AmbientVariant.glowTop,
        child: SafeArea(
          child: BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) {
              List<NotificationItem> items = [];
              if (state is NotificationsLoaded) {
                items = state.items;
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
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
                          'Notifications',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.h2.copyWith(fontSize: 18),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.done_all_rounded, color: FreshMint.accentDeep),
                        tooltip: 'Mark all as read',
                        onPressed: () {
                          context.read<NotificationsBloc>().add(const NotificationsMarkAllReadRequested());
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All notifications marked as read'),
                              backgroundColor: FreshMint.accentDeep,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (items.isEmpty) ...[
                    const SizedBox(height: 80),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: FreshMint.bgSurfaceWarm,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.notifications_none_rounded, size: 36, color: FreshMint.accentDeep),
                          ),
                          const SizedBox(height: 16),
                          Text("You're all caught up 🎉", style: AppTextStyles.h2),
                          const SizedBox(height: 4),
                          Text('No new alerts or project notifications right now.', style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                  ] else ...[
                    _sectionHeader('RECENT ACTIVITY (FR-71)'),
                    ...items.map((n) => _notificationCard(context, n)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          fontSize: 11,
          color: FreshMint.accentDeep,
        ),
      ),
    );
  }

  Widget _notificationCard(BuildContext context, NotificationItem n) {
    return GestureDetector(
      onTap: () {
        context.read<NotificationsBloc>().add(NotificationTapped(n.id));
        context.go('/dashboard/${n.projectId}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: n.isUnread ? Colors.white : Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: n.isUnread ? FreshMint.accentDeep.withValues(alpha: 0.35) : FreshMint.inputBorder,
            width: n.isUnread ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: FreshMint.shadow,
              blurRadius: 14,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: n.accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(n.icon, color: n.accentColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        n.title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: n.isUnread ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(n.time, style: AppTextStyles.caption.copyWith(fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n.body,
                    style: AppTextStyles.body.copyWith(
                      color: FreshMint.textSecondary,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (n.isUnread) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: FreshMint.accentDeep,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
