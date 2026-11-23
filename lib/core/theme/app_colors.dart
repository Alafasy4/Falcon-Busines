import 'package:flutter/material.dart';

class AppColors {
  // Main Palette
  static const Color navy = Color(0xFF0B2540);
  static const Color amber = Color(0xFFF5A524);
  static const Color background = Color(0xFFF3F5F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE3E8EE);
  static const Color inputTrack = Color(0xFFE3E8EE);

  // Text
  static const Color textPrimary = Color(0xFF0E1B2A);
  static const Color textMuted = Color(0xFF5B6B7C);
  static const Color textInactive = Color(0xFF3E4C5C);
  static const Color headerSecondary = Color(0xFFB8C7D9);

  // Components
  static const Color avatarBg = Color(0xFFE8EEF5);
  static const Color chartInactive = Color(0xFFC9D6E4);

  // Status
  static const Color successText = Color(0xFF0F6B45);
  static const Color successBg = Color(0xFFE3F4EC);
  static const Color warningText = Color(0xFF8A5A00);
  static const Color warningBg = Color(0xFFFFF1D6);
  static const Color dangerText = Color(0xFFA52A1F);
  static const Color dangerBg = Color(0xFFFDE8E6);

  // Connectivity
  static const Color online = Color(0xFF4ADE9A);
  static const Color offline = amber;

  // Aliases for compatibility
  static const Color primary = navy;
  static const Color textSecondary = textMuted;
  static const Color error = dangerText;
  static const Color success = successText;
  static const Color surfaceElevated = surface;
  static const Color divider = border;
  static const Color card = surface;
}
