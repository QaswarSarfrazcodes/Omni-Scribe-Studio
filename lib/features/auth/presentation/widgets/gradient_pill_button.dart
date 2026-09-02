import 'package:flutter/material.dart';
import '../../../../core/constants/app_theme.dart';

class GradientPillButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onTap;
  const GradientPillButton({super.key, required this.label, required this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: FreshMint.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: const [
            BoxShadow(
              color: FreshMint.shadow,
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: onTap,
            child: Center(
              child: loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: FreshMint.accentDeepDark,
                      ),
                    )
                  : Text(
                      label,
                      style: AppTextStyles.button.copyWith(color: FreshMint.accentDeepDark),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
