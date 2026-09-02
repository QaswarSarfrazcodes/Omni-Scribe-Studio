import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/widgets/app_ambient_background.dart';
import '../../../../core/widgets/app_card.dart';
import '../widgets/admin_web_scaffold.dart';

class AdminErrorLogsScreen extends StatelessWidget {
  const AdminErrorLogsScreen({super.key});

  static const _errors = [
    {
      'id': 'ERR-9021',
      'error': 'Render.com Cold-Start Timeout after 45000ms',
      'endpoint': 'POST /api/v1/generate-from-upload',
      'affected': 'marcus.vance@techmedia.co',
      'time': '1h ago',
      'stack': 'TimeoutException: Request exceeded 45000ms threshold on instance boot.\n  at DioClient.post (dio_client.dart:48)\n  at GenerationRemoteDataSource.generateFromUpload (generation_remote_data_source.dart:36)',
    },
    {
      'id': 'ERR-9018',
      'error': 'MediaValidationException: Video payload exceeds 200MB limit (248MB)',
      'endpoint': 'POST /api/v1/generate-from-upload',
      'affected': 'alex.turner@vids.io',
      'time': '4h ago',
      'stack': 'MediaValidationException: File size 248MB exceeds maximum allowed 200MB.\n  at StudioHomePage._uploadFile (studio_home_page.dart:42)',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AdminWebScaffold(
      currentRoute: '/admin/errors',
      child: AppAmbientBackground(
        variant: AmbientVariant.mesh,
        child: ListView(
          padding: const EdgeInsets.all(28),
          children: [
            Text('Error Logs & Exceptions', style: AppTextStyles.h1.copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text('Unhandled pipeline exceptions, 4xx/5xx responses and client timeouts', style: AppTextStyles.caption),
            const SizedBox(height: 20),
            ..._errors.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: FreshMint.errorBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  e['id']!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: FreshMint.error,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(e['endpoint']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            ],
                          ),
                          Text(e['time']!, style: AppTextStyles.caption),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(e['error']!, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, color: FreshMint.error)),
                      const SizedBox(height: 4),
                      Text('User: ${e['affected']}', style: AppTextStyles.caption),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1B15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          e['stack']!,
                          style: const TextStyle(color: Color(0xFFD4FFE7), fontSize: 11.5, fontFamily: 'monospace', height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${e['error']}\n\n${e['stack']}'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Stack trace copied to clipboard')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 14),
                          label: const Text('Copy Stack Trace'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
