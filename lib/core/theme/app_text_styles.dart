import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale matching MASTER_UI_UX_DESIGN_SYSTEM.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle metricValue(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? colors.heading,
    );
  }

  static TextStyle etaMetric(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? colors.heading,
    );
  }

  static TextStyle displayLarge(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.4,
      color: color ?? colors.textPrimary,
    );
  }

  static TextStyle headerTitle(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.3,
      color: color ?? colors.textOnDark,
    );
  }

  static TextStyle headingMedium(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.30,
      letterSpacing: -0.2,
      color: color ?? colors.heading,
    );
  }

  static TextStyle cardTitle(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.30,
      letterSpacing: 0,
      color: color ?? colors.textPrimary,
    );
  }

  static TextStyle bodyLarge(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 15,
      fontWeight: fontWeight,
      height: 1.45,
      letterSpacing: 0,
      color: color ?? colors.textPrimary,
    );
  }

  static TextStyle buttonLabel(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.20,
      letterSpacing: 0.1,
      color: color ?? colors.textOnDark,
    );
  }

  static TextStyle bodyMedium(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      letterSpacing: 0,
      color: color ?? colors.textPrimary,
    );
  }

  static TextStyle tabularMeta(
    BuildContext context, {
    Color? color,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.35,
      letterSpacing: 0,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? colors.textPrimary,
    );
  }

  static TextStyle bodyMuted(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.40,
      letterSpacing: 0,
      color: color ?? colors.textSecondary,
    );
  }

  static TextStyle headerGreeting(BuildContext context, {Color? color}) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.30,
      letterSpacing: 0,
      color: color ?? colors.textOnDarkMuted,
    );
  }

  static TextStyle caption(
    BuildContext context, {
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: 12,
      fontWeight: fontWeight,
      height: 1.35,
      letterSpacing: 0,
      color: color ?? colors.textSecondary,
    );
  }

  static TextStyle labelBadge(
    BuildContext context, {
    Color? color,
    bool compact = false,
  }) {
    final colors = AppColors.of(context);
    return TextStyle(
      fontSize: compact ? 11.5 : 12,
      fontWeight: FontWeight.w600,
      height: 1.20,
      letterSpacing: 0.1,
      color: color ?? colors.textOnDark,
    );
  }
}
