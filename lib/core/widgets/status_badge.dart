import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

enum ProjectStatus { completed, processing, failed }

class StatusBadge extends StatelessWidget {
  final ProjectStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (status) {
      case ProjectStatus.completed:
        bg = FreshMint.successBg;
        fg = FreshMint.success;
        label = 'Completed';
        icon = Icons.check_circle_outline_rounded;
        break;
      case ProjectStatus.processing:
        bg = FreshMint.warningBg;
        fg = FreshMint.warning;
        label = 'Processing';
        icon = Icons.sync_rounded;
        break;
      case ProjectStatus.failed:
        bg = FreshMint.errorBg;
        fg = FreshMint.error;
        label = 'Failed';
        icon = Icons.error_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
