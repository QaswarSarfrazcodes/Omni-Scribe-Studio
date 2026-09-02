import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../bloc/admin_bloc.dart';
import '../widgets/admin_web_scaffold.dart';

class AdminGenerationLogsScreen extends StatelessWidget {
  const AdminGenerationLogsScreen({super.key});

  void _showPayloadDialog(BuildContext context, AdminGenLogItem log) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Telemetry: ${log.id}', style: AppTextStyles.h2),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('User: ${log.user}', style: AppTextStyles.bodyMedium),
              Text('Duration: ${log.duration} • Latency: ${log.latency}', style: AppTextStyles.caption),
              const SizedBox(height: 12),
              const Text('Raw Request Envelope:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1B15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '{\n  "project_id": "${log.id}",\n  "tone": "${log.tone}",\n  "model": "gemini-2.0-flash",\n  "status": "${log.status}"\n}',
                  style: const TextStyle(color: Color(0xFFD4FFE7), fontSize: 12, fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminWebScaffold(
      currentRoute: '/admin/logs',
      child: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: BlocBuilder<AdminBloc, AdminState>(
          builder: (context, state) {
            List<AdminGenLogItem> logs = [];
            String currentFilter = 'All';

            if (state is AdminDashboardLoaded) {
              logs = state.filteredLogs;
              currentFilter = state.currentLogFilter;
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
                        Text('Generation Logs', style: AppTextStyles.h1.copyWith(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text('Real-time multimodal synthesis pipeline traces', style: AppTextStyles.caption),
                      ],
                    ),
                    Row(
                      children: ['All', 'Success', 'Failed'].map((f) {
                        final sel = currentFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: sel,
                            selectedColor: FreshMint.accentFill,
                            onSelected: (_) => context.read<AdminBloc>().add(AdminLogFilterChanged(f)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                AppCard(
                  padding: const EdgeInsets.all(0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 800),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(FreshMint.bgSurfaceWarm.withValues(alpha: 0.5)),
                        columns: const [
                          DataColumn(label: Text('Log ID', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Creator', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Tone', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Video Length', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Inference Latency', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Timestamp', style: TextStyle(fontWeight: FontWeight.w800))),
                          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.w800))),
                        ],
                        rows: logs.map((l) {
                          final isSuccess = l.status == 'Success';
                          return DataRow(
                            cells: [
                              DataCell(Text(l.id, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w700))),
                              DataCell(Text(l.user)),
                              DataCell(Text(l.tone)),
                              DataCell(Text(l.duration)),
                              DataCell(Text(l.latency)),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isSuccess ? FreshMint.accentFill : FreshMint.errorBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    l.status,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: isSuccess ? FreshMint.accentDeepDark : FreshMint.error,
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(Text(l.time)),
                              DataCell(
                                TextButton(
                                  onPressed: () => _showPayloadDialog(context, l),
                                  child: const Text('Payload'),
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
