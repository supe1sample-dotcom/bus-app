import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Centralized theme constants & MaterialApp theme builder matching the Parent App.
class AppTheme {
  const AppTheme._();

  static const double headerRadius = 24.0;
  static const double dialogRadius = 20.0;
  static const double cardRadius = 18.0;
  static const double buttonRadius = 14.0;
  static const double innerRadius = 12.0;
  static const double badgeRadius = 10.0;
  static const double microTagRadius = 6.0;

  static const double screenHorizontalPadding = 16.0;
  static const double cardPadding = 16.0;
  static const double cardGap = 14.0;
  static const double sectionGap = 22.0;

  static const double minTouchTarget = 48.0;
  static const double bottomNavHeight = 66.0;
  static const double primaryButtonHeight = 50.0;

  static ThemeData light() => _buildTheme(Brightness.light, AppColorPalette.light);

  static ThemeData dark() => _buildTheme(Brightness.dark, AppColorPalette.dark);

  static ThemeData _buildTheme(Brightness brightness, AppColorPalette colors) {
    final isDark = brightness == Brightness.dark;
    final primaryActionBg = isDark ? colors.secondary : colors.primary;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      primaryColor: colors.primary,
      extensions: <ThemeExtension<dynamic>>[colors],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.textOnDark,
        secondary: colors.secondary,
        onSecondary: colors.textOnDark,
        error: colors.errorFg,
        onError: colors.textOnDark,
        surface: colors.card,
        onSurface: colors.textPrimary,
      ),
      splashFactory: InkRipple.splashFactory,
      splashColor: colors.primary.withValues(alpha: isDark ? 0.14 : 0.08),
      highlightColor: colors.primary.withValues(alpha: isDark ? 0.08 : 0.04),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.primary,
        foregroundColor: colors.textOnDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: colors.textOnDark,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: colors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryActionBg,
          foregroundColor: colors.textOnDark,
          disabledBackgroundColor: colors.border,
          disabledForegroundColor: colors.textSecondary,
          elevation: 0,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: colors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? colors.secondaryLight : colors.secondary,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(innerRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(fontSize: 13, color: colors.textSecondary),
        hintStyle: TextStyle(fontSize: 13, color: colors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(innerRadius),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(innerRadius),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(innerRadius),
          borderSide: BorderSide(color: colors.secondary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(innerRadius),
          borderSide: BorderSide(color: colors.errorFg),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(innerRadius),
          borderSide: BorderSide(color: colors.errorFg, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? colors.surfaceSubtle : colors.primary,
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: colors.textOnDark,
        ),
        actionTextColor: colors.secondaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogRadius),
          side: BorderSide(color: colors.border),
        ),
      ),
    );
  }
}

/// Global scroll behavior hiding scrollbars while preserving smooth inertial bouncing.
class SoothingScrollBehavior extends MaterialScrollBehavior {
  const SoothingScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      decelerationRate: ScrollDecelerationRate.normal,
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
