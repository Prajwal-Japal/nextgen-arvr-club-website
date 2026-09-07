import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();
  static TextStyle get display => GoogleFonts.orbitron(fontSize: 48, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.08, letterSpacing: -1.2);
  static TextStyle get h1 => GoogleFonts.spaceGrotesk(fontSize: 32, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.15, letterSpacing: -.5);
  static TextStyle get h2 => GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w500, color: AppColors.textPrimary, height: 1.2);
  static TextStyle get h3 => GoogleFonts.rajdhani(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: .3);
  static TextStyle get body => GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.55);
  static TextStyle get bodyStrong => GoogleFonts.rajdhani(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: .2);
  static TextStyle get caption => GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted, letterSpacing: .4);
  static TextStyle get overline => GoogleFonts.shareTechMono(fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.cyan, letterSpacing: 1.2);
  static TextStyle get numeric => GoogleFonts.orbitron(fontSize: 22, fontWeight: FontWeight.w500, color: AppColors.cyan, letterSpacing: .5);
}
