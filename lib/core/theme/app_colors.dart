import 'package:flutter/material.dart';

/// Central color palette. Change values here to re-theme the whole site.
class AppColors {
  AppColors._();

  static const background = Color(0xFF080B12);
  static const backgroundAlt = Color(0xFF0C111A);
  static const surface = Color(0xFF111722);
  static const surfaceAlt = Color(0xFF172131);
  static const surfaceRaised = Color(0xFF1C293A);
  static const greyButton = Color(0xFF6F7B8B);
  static const greyButtonDark = Color(0xFF303946);
  static const border = Color(0xFF26364A);
  static const borderStrong = Color(0xFF38516B);

  static const textPrimary = Color(0xFFF5F7FA);
  static const textSecondary = Color(0xFF9AA5B8);
  static const textMuted = Color(0xFF6B7488);

  static const cyan = Color(0xFF35D7FF);
  static const cyanSoft = Color(0xFF83E8FF);
  static const purple = Color(0xFF8B6CFF);
  static const pink = Color(0xFFF05C9D);
  static const green = Color(0xFF3DDB9A);
  static const amber = Color(0xFFFFB84D);
  static const red = Color(0xFFFF5D73);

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

  static const rgbEdge = LinearGradient(
    colors: [cyan, purple, pink, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
