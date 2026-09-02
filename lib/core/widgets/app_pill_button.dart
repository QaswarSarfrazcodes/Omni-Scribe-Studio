import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

enum PillButtonStyle { solid, gradient, outlined, secondary, luxury }

class AppPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillButtonStyle style;
  final bool loading;
  final double? width;
  final double height;

  const AppPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PillButtonStyle.solid,
    this.loading = false,
    this.width,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color iconColor;
    Decoration decoration;

    switch (style) {
      case PillButtonStyle.solid:
        textColor = FreshMint.accentDeepDark;
        iconColor = FreshMint.accentDeepDark;
        decoration = BoxDecoration(
          color: FreshMint.accentFill,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: FreshMint.accentDeep.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        );
        break;
      case PillButtonStyle.gradient:
        textColor = FreshMint.accentDeepDark;
        iconColor = FreshMint.accentDeepDark;
        decoration = BoxDecoration(
          gradient: FreshMint.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: FreshMint.accentDeep.withValues(alpha: 0.22),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        );
        break;
      case PillButtonStyle.luxury:
        textColor = FreshMint.accentDeepDark;
        iconColor = FreshMint.accentDeepDark;
        decoration = BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFC7F8DC), Color(0xFF86E6B4)],
          ),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: FreshMint.accentDeep.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            const BoxShadow(
              color: Colors.white,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        );
        break;
      case PillButtonStyle.outlined:
        textColor = FreshMint.textPrimary;
        iconColor = FreshMint.accentDeep;
        decoration = BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: FreshMint.inputBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: FreshMint.shadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        );
        break;
      case PillButtonStyle.secondary:
        textColor = FreshMint.accentDeep;
        iconColor = FreshMint.accentDeep;
        decoration = BoxDecoration(
          color: FreshMint.bgChipUnselected,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        );
        break;
    }

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: loading ? null : onPressed,
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: textColor,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 19, color: iconColor),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: AppTextStyles.button.copyWith(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
