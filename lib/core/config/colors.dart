import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primarySeed = Color(0xFF3F51B5);
  static ColorScheme get colorScheme =>
      ColorScheme.fromSeed(seedColor: primarySeed);

  static const Color white = Color(0xFFFFFFFF);
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color transparent = Color(0x00000000);

  static const Color purple = Color(0xFF6750A4);
  static const Color purpleBright = Color(0xFF4F46E5);
  static const Color purpleDeep = Color(0xFF7C3AED);
  static const Color cyan = Color(0xFF0891B2);
  static const Color blue = Color(0xFF2563EB);
  static const Color teal = Color(0xFF176B87);
  static const Color navy = Color(0xFF123B5D);
  static const Color sun = Color(0xFFFFD166);
  static const Color brown = Color(0xFFAC7849);
  static const Color orange = Color(0xFFEA580C);
  static const Color pink = Color(0xFFDB2777);

  static const Color success = Color(0xFF176B3A);
  static const Color error = Color(0xFFB42318);
  static const Color warning = Color(0xFF8A5700);
  static const Color info = Color(0xFF175CD3);
}
