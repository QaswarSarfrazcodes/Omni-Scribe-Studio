import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../bloc/admin_bloc.dart';
import '../widgets/admin_web_scaffold.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  void _showUserDetail(BuildContext context, AdminUserItem u) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: FreshMint.bgSurfaceWarm,
              child: Icon(Icons.person, color: FreshMint.accentDeep),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(u.email, style: AppTextStyles.h2.copyWith(fontSize: 16))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Subscription Plan', u.plan),
            _infoRow('Total Generations', '${u.generations} syntheses'),
            _infoRow('Last Active', u.lastActive),
            _infoRow('Account Status', u.status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: FreshMint.accentDeep,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Granted 50 bonus credits to ${u.email}'),
                  backgroundColor: FreshMint.accentDeep,
                ),
              );
            },
            child: const Text('Add 50 Credits'),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
          Text(val, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminWebScaffold(
      currentRoute: '/admin/users',
      child: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            List<AdminUserItem> users = [];
            if (state is AdminDashboardLoaded) {
              users = state.filteredUsers;
            }

            return ListView(
              padding: const EdgeInsets.all(28),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Users Directory', style: AppTextStyles.h1.copyWith(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text('Manage registered creators and subscription tiers', style: AppTextStyles.caption),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Search Bar
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    style: AppTextStyles.body,
                    onChanged: (v) => context.read<AdminBloc>().add(AdminUsersSearchChanged(v)),
                    decoration: InputDecoration(
                      hintText: 'Filter creators by email or plan...',
                      hintStyle: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                      prefixIcon: const Icon(Icons.search_rounded, color: FreshMint.accentDeep),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Table
                AppCard(
                  padding: const EdgeInsets.all(0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 800),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(FreshMint.bgSurfaceWarm.withValues(alpha: 0.5)),
                        columns: const [
                          DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Tier', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Generations', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Last Active', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.w800))),
                        ],
                        rows: users.map((u) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 12,
                                      backgroundColor: FreshMint.bgSurfaceWarm,
                                      child: Icon(Icons.person, size: 14, color: FreshMint.accentDeep),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(u.email, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: u.plan.contains('Pro') ? FreshMint.accentFill : FreshMint.bgSurfaceWarm,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    u.plan,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: u.plan.contains('Pro') ? FreshMint.accentDeepDark : FreshMint.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(Text('${u.generations}')),
                              DataCell(Text(u.lastActive)),
                              DataCell(
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: u.status == 'Active' ? FreshMint.success : FreshMint.dotInactive,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(u.status),
                                  ],
                                ),
                              ),
                              DataCell(
                                TextButton(
                                  onPressed: () => _showUserDetail(context, u),
                                  child: const Text('Inspect', style: TextStyle(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
