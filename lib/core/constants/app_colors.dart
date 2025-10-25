import 'package:flutter/material.dart';

/// App Colors - Theme Aware
/// These colors automatically adapt to light/dark mode
class AppColors {
  // Primary Colors (Stay consistent in both themes)
  static const Color primary = Color(0xFF2D7C3E);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF1B5E20);

  // Accent/Secondary
  static const Color accent = Color(0xFFFF6B6B);
  static const Color accentLight = Color(0xFFFF8A80);

  // Semantic Colors (Stay consistent)
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Theme-Aware Colors (Use with context)
  // Background
  static Color background(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF121212)
        : const Color(0xFFFFFFFF);
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF1E1E1E)
        : const Color(0xFFFFFFFF);
  }

  static Color surfaceVariant(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2C2C2C)
        : const Color(0xFFF5F5F5);
  }

  // Text Colors
  static Color textPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF000000);
  }

  static Color textSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB0B0B0)
        : const Color(0xFF666666);
  }

  static Color textTertiary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF808080)
        : const Color(0xFF999999);
  }

  // Border Colors
  static Color border(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFE0E0E0);
  }

  static Color divider(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFE0E0E0);
  }

  // Grey Scale (Theme Aware)
  static Color grey50(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFFAFAFA);
  }

  static Color grey100(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF2E2E2E)
        : const Color(0xFFF5F5F5);
  }

  static Color grey200(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF3A3A3A)
        : const Color(0xFFEEEEEE);
  }

  static Color grey300(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF4A4A4A)
        : const Color(0xFFE0E0E0);
  }

  static Color grey400(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF6A6A6A)
        : const Color(0xFFBDBDBD);
  }

  static Color grey500(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF8A8A8A)
        : const Color(0xFF9E9E9E);
  }

  static Color grey600(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFAAAAAA)
        : const Color(0xFF757575);
  }

  static Color grey700(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB0B0B0)
        : const Color(0xFF616161);
  }

  static Color grey800(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFD0D0D0)
        : const Color(0xFF424242);
  }

  static Color grey900(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFE0E0E0)
        : const Color(0xFF212121);
  }

  // Static Colors (Keep for backwards compatibility - but prefer theme-aware)
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // Old grey scale (deprecated - use theme-aware versions)
  static const Color grey50Static = Color(0xFFFAFAFA);
  static const Color grey100Static = Color(0xFFF5F5F5);
  static const Color grey200Static = Color(0xFFEEEEEE);
  static const Color grey300Static = Color(0xFFE0E0E0);
  static const Color grey400Static = Color(0xFFBDBDBD);
  static const Color grey500Static = Color(0xFF9E9E9E);
  static const Color grey600Static = Color(0xFF757575);
  static const Color grey700Static = Color(0xFF616161);
  static const Color grey800Static = Color(0xFF424242);
  static const Color grey900Static = Color(0xFF212121);
}