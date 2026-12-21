import 'package:material_ui/material_ui.dart';

/// Shared color palette for Smart Student Companion light and dark themes.
class AppColors {
  AppColors._();

  // Light palette
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Dark palette (matches the dark dashboard mockup)
  static const Color darkBackground = Color(0xFF0E1320);
  static const Color darkSurface = Color(0xFF192132);
  static const Color darkNavBackground = Color(0xFF121826);
  static const Color darkBorder = Color(0xFF263046);
  static const Color darkDivider = Color(0xFF1F293D);

  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF8E9AB0);

  // Brand & semantic accents
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF9D95FF);
  static const Color primarySoft = Color(0xFFE0DCFF);
  static const Color primarySurface = Color(0xFFEEF2FF);
  static const Color primaryDark = Color(0xFF1E1B4B);

  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentTealLight = Color(0xFF4FD9C7);
  static const Color accentTealSoft = Color(0xFFCCFBF1);
  static const Color accentTealDark = Color(0xFF065F46);

  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentPurpleSoft = Color(0xFFF3E8FF);

  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFF92400E);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color dangerSurface = Color(0xFFFEECEC);
  static const Color dangerDark = Color(0xFF991B1B);

  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color successDark = Color(0xFF166534);
}

extension ThemeColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get bgColor =>
      isDark ? AppColors.darkBackground : AppColors.background;

  Color get surfaceColor =>
      isDark ? AppColors.darkSurface : AppColors.surface;

  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.border;

  Color get dividerColor =>
      isDark ? AppColors.darkDivider : AppColors.divider;

  Color get textPrimary =>
      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

  Color get textSecondary =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color get primaryColor =>
      isDark ? AppColors.primaryLight : AppColors.primary;

  Color get navBgColor =>
      isDark ? AppColors.darkNavBackground : AppColors.surface;
}
