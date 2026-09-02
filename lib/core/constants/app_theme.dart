import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

export '../theme/app_text_styles.dart';
export '../theme/app_colors.dart';

/// ============================================================
/// FRESH MINT THEME — Systematic Canonical Palette
/// This is the app's default (`AppTheme.light`).
/// ============================================================
class FreshMint {
  // Backgrounds
  static const bgPrimary = Color(0xFFE7FFF2); // Ice Mint — screen background
  static const bgSurface = Color(0xFFFFFFFF); // white cards
  static const bgSurfaceAccent = Color(0xFFB7F3D0); // Fresh Mint — hero panels, chips, illustration bg
  static const bgSurfaceWarm = Color(0xFFDFF7EA); // soft mint for avatar backgrounds & inactive chips
  static const bgSegmentTrack = Color(0xFFD3EFE0); // segmented control unselected track

  // Brand / accent
  static const accentFill = Color(0xFFB7F3D0); // Fresh Mint — primary button/pill FILL
  static const accentDeep = Color(0xFF12805A); // derived deep emerald — icons, links, focus rings, active tab underlines
  static const accentDeepDark = Color(0xFF0B3B2A); // text/icon color ON TOP of accentFill buttons
  static const accentPrimary = accentDeep; // primary accent

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB7F3D0), Color(0xFF8FE6B8)],
  );

  // Text
  static const textPrimary = Color(0xFF10241C);
  static const textSecondary = Color(0xFF5C7A6E);
  static const textOnCream = Color(0xFF10241C);
  static const textOnMaroon = Color(0xFF0B3B2A);

  // Borders / misc
  static const inputBorder = Color(0xFFCDEFDD);
  static const focusBorder = accentDeep;
  static const border = Color(0xFFCDEFDD);
  static const dotInactive = Color(0xFFD3EFE0);

  // Status & Surfacing
  static const success = Color(0xFF1F9D63);
  static const successBg = Color(0xFFD3F5E3);
  static const warning = Color(0xFFE0A73E);
  static const warningBg = Color(0xFFFDF0D5);
  static const error = Color(0xFFD9573F);
  static const errorBg = Color(0xFFFDE8E4);
  static const bgCodeBlock = Color(0xFFDFF7EA);
  static const bgChipUnselected = Color(0xFFDFF7EA);
  static const bgActiveRow = Color(0xFFF1FFF8);
  static const bgBottomNav = Color(0xFFFFFFFF);
  static const shadow = Color(0x0D0B3B2A);
  static const scrimVideoControls = Color(0xB3000000);
}

/// Backwards compatibility alias during theme migration
typedef BlushRose = FreshMint;

/// ============================================================
/// HOLOGRAPHIC OLED DARK THEME — from screens.md §0 / stitch.md.
/// Kept as the alternate theme (Settings → Dark Mode, FR-80).
/// ============================================================
class HoloDark {
  static const bgPrimary = Color(0xFF0B0F19);
  static const bgSurface = Color(0xFF141926);
  static const bgSurfaceElevated = Color(0xFF1C2233);
  static const accentPrimary = Color(0xFF7C5CFF);
  static const accentSecondary = Color(0xFF00E0C6);
  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentPrimary, accentSecondary],
  );
  static const textPrimary = Color(0xFFF5F6FA);
  static const textSecondary = Color(0xFF9AA1B5);
  static const border = Color(0xFF252B3D);
  static const error = Color(0xFFFF5C7A);
  static const success = Color(0xFF4ADE80);
}

/// Spacing scale — 8dp base unit (screens.md §0)
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const screenPadding = EdgeInsets.symmetric(horizontal: 24);
}

/// Radii — 16dp cards, 12dp buttons, 28dp pill CTAs (screens.md §0)
class AppRadius {
  static const card = 20.0;
  static const button = 12.0;
  static const pill = 28.0;
}

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: FreshMint.bgPrimary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: FreshMint.accentDeep,
      brightness: Brightness.light,
      primary: FreshMint.accentDeep,
      surface: FreshMint.bgSurface,
    ),
    fontFamily: GoogleFonts.inter().fontFamily,
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: HoloDark.bgPrimary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HoloDark.accentPrimary,
      brightness: Brightness.dark,
      primary: HoloDark.accentPrimary,
      surface: HoloDark.bgSurface,
    ),
    fontFamily: GoogleFonts.inter().fontFamily,
  );

  static ThemeData get lightTheme => light;
  static ThemeData get darkTheme => dark;
}
