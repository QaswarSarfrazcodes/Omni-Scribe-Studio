import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_theme.dart';

class AppTextStyles {
  // Static getters defaulting to FreshMint.textPrimary
  static TextStyle get display => GoogleFonts.spaceGrotesk(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: FreshMint.textPrimary,
        height: 1.2,
      );

  static TextStyle get h1 => GoogleFonts.spaceGrotesk(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: FreshMint.textPrimary,
        height: 1.25,
      );

  static TextStyle get h2 => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: FreshMint.textPrimary,
        height: 1.3,
      );

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: FreshMint.textPrimary,
        height: 1.5,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: FreshMint.textPrimary,
        height: 1.4,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: FreshMint.textSecondary,
      );

  static TextStyle get button => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: FreshMint.accentDeepDark,
      );

  static TextStyle get code => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: FreshMint.textPrimary,
        height: 1.5,
      );

  // Method overloads taking explicit color
  static TextStyle displayWithColor(Color color) => display.copyWith(color: color);
  static TextStyle h1WithColor(Color color) => h1.copyWith(color: color);
  static TextStyle h2WithColor(Color color) => h2.copyWith(color: color);
  static TextStyle bodyWithColor(Color color) => body.copyWith(color: color);
  static TextStyle bodyMediumWithColor(Color color) => bodyMedium.copyWith(color: color);
  static TextStyle captionWithColor(Color color) => caption.copyWith(color: color);
  static TextStyle buttonWithColor(Color color) => button.copyWith(color: color);
}
