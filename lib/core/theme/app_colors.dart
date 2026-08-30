import 'package:flutter/material.dart';

/// Central color palette. Change values here to re-theme the whole site.
class AppColors {
  AppColors._();

  static const background = Color(0xFF060911);
  static const surface = Color(0xFF0D1220);
  static const surfaceAlt = Color(0xFF11172A);
  static const border = Color(0xFF1E2740);

  static const textPrimary = Color(0xFFF5F7FA);
  static const textSecondary = Color(0xFF9AA5B8);
  static const textMuted = Color(0xFF6B7488);

  static const cyan = Color(0xFF22D3EE);
  static const purple = Color(0xFFA855F7);
  static const pink = Color(0xFFEC4899);
  static const green = Color(0xFF34D399);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFF87171);

  static const gradientPrimary = LinearGradient(
    colors: [cyan, purple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const gradientEsports = LinearGradient(
    colors: [pink, purple],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
