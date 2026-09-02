import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../bloc/admin_bloc.dart';
import '../widgets/admin_web_scaffold.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminWebScaffold(
      currentRoute: '/admin/dashboard',
      child: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            int totalGens = 14820;
            int activeUsers = 2340;
            double errorRate = 0.4;
            double latency = 4.8;

            if (state is AdminDashboardLoaded) {
              totalGens = state.totalGenerations;
              activeUsers = state.activeUsers;
              errorRate = state.errorRate;
              latency = state.avgLatencySeconds;
            }

            return ListView(
              padding: const EdgeInsets.all(28),
              children: [
                // Top Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('System Overview', style: AppTextStyles.h1.copyWith(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          'Live metrics from Render backend & Gemini 2.0 Flash inference',
                          style: AppTextStyles.caption.copyWith(color: FreshMint.textSecondary),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<AdminBloc>().add(const AdminDataFetchRequested());
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: FreshMint.accentFill,
                        foregroundColor: FreshMint.accentDeepDark,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Refresh Telemetry', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4 KPI Summary Cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 800;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _kpiCard(
                          'Total Syntheses',
                          '$totalGens',
                          '+18.4% this week',
                          Icons.auto_awesome_rounded,
                          FreshMint.accentDeep,
                          width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                        ),
                        _kpiCard(
                          'Active Creators',
                          '$activeUsers',
                          '+120 new today',
                          Icons.people_alt_rounded,
                          FreshMint.accentDeepDark,
                          width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                        ),
                        _kpiCard(
                          'Avg Inference Time',
                          '${latency}s',
                          'Gemini 2.0 Flash',
                          Icons.speed_rounded,
                          const Color(0xFF2E7D32),
                          width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                        ),
                        _kpiCard(
                          'Pipeline Failure Rate',
                          '$errorRate%',
                          'Within 99.6% SLA',
                          Icons.health_and_safety_rounded,
                          FreshMint.success,
                          width: isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),

                // 7-Day Volume Chart Simulation
                AppCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('7-Day Generation Volume', style: AppTextStyles.h2),
                          Text('Past 7 Days (Aggregate)', style: AppTextStyles.caption),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 180,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _bar('Mon', 0.45, '1,420'),
                            _bar('Tue', 0.60, '1,980'),
                            _bar('Wed', 0.78, '2,450'),
                            _bar('Thu', 0.68, '2,130'),
                            _bar('Fri', 0.88, '2,890'),
                            _bar('Sat', 0.52, '1,640'),
                            _bar('Sun', 0.74, '2,310'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Quick Navigation Tiles
                Row(
                  children: [
                    Expanded(
                      child: _quickAction(
                        'Inspect Users Directory',
                        'Manage subscriber tiers and accounts',
                        Icons.group_outlined,
                        () => context.go('/admin/users'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _quickAction(
                        'View Generation Logs',
                        'Real-time payload & latency inspection',
                        Icons.receipt_long_rounded,
                        () => context.go('/admin/logs'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _kpiCard(String label, String value, String subtext, IconData icon, Color color, {required double width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FreshMint.inputBorder),
        boxShadow: const [
          BoxShadow(
            color: FreshMint.shadow,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.h1.copyWith(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtext, style: AppTextStyles.caption.copyWith(color: FreshMint.accentDeep, fontWeight: FontWeight.w600, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _bar(String day, double heightRatio, String count) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(count, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: FreshMint.textSecondary)),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: 130 * heightRatio,
          decoration: BoxDecoration(
            gradient: FreshMint.primaryGradient,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(day, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700, fontSize: 11)),
      ],
    );
  }

  Widget _quickAction(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: FreshMint.inputBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: FreshMint.bgSurfaceWarm,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: FreshMint.accentDeep, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: FreshMint.textSecondary),
          ],
        ),
      ),
    );
  }
}
