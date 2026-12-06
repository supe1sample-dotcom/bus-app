import 'package:flutter/material.dart';

/// Brightness-aware color palette strictly matching MASTER_UI_UX_DESIGN_SYSTEM.
@immutable
class AppColorPalette extends ThemeExtension<AppColorPalette> {
  const AppColorPalette({
    required this.primary,
    required this.primaryLight,
    required this.primarySoft,
    required this.secondary,
    required this.secondaryLight,
    required this.secondarySoft,
    required this.background,
    required this.card,
    required this.surfaceSubtle,
    required this.heading,
    required this.textPrimary,
    required this.textSecondary,
    required this.textOnDark,
    required this.textOnDarkMuted,
    required this.border,
    required this.divider,
    required this.shadow,
    required this.successFg,
    required this.successBg,
    required this.successBorder,
    required this.infoFg,
    required this.infoBg,
    required this.infoBorder,
    required this.warningFg,
    required this.warningBg,
    required this.warningBorder,
    required this.errorFg,
    required this.errorBg,
    required this.errorBorder,
    required this.neutralFg,
    required this.neutralBg,
    required this.neutralBorder,
  });

  final Color primary;
  final Color primaryLight;
  final Color primarySoft;
  final Color secondary;
  final Color secondaryLight;
  final Color secondarySoft;
  final Color background;
  final Color card;
  final Color surfaceSubtle;
  final Color heading;
  final Color textPrimary;
  final Color textSecondary;
  final Color textOnDark;
  final Color textOnDarkMuted;
  final Color border;
  final Color divider;
  final Color shadow;

  final Color successFg;
  final Color successBg;
  final Color successBorder;

  final Color infoFg;
  final Color infoBg;
  final Color infoBorder;

  final Color warningFg;
  final Color warningBg;
  final Color warningBorder;

  final Color errorFg;
  final Color errorBg;
  final Color errorBorder;

  final Color neutralFg;
  final Color neutralBg;
  final Color neutralBorder;

  static const AppColorPalette light = AppColorPalette(
    primary: Color(0xFF173B57),
    primaryLight: Color(0xFF215176),
    primarySoft: Color(0xFFEAF0F5),
    secondary: Color(0xFF2878A5),
    secondaryLight: Color(0xFF3A92C2),
    secondarySoft: Color(0xFFE8F3FA),
    background: Color(0xFFF4F7FA),
    card: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF0F4F8),
    heading: Color(0xFF173B57),
    textPrimary: Color(0xFF263746),
    textSecondary: Color(0xFF718096),
    textOnDark: Color(0xFFFFFFFF),
    textOnDarkMuted: Color(0xFFC5D5E4),
    border: Color(0xFFE2E8F0),
    divider: Color(0xFFEDF2F7),
    shadow: Color(0x12173B57),
    successFg: Color(0xFF16A34A),
    successBg: Color(0xFFECFDF5),
    successBorder: Color(0xFFBBF7D0),
    infoFg: Color(0xFF2878A5),
    infoBg: Color(0xFFEFF6FF),
    infoBorder: Color(0xFFBFDBFE),
    warningFg: Color(0xFFD97706),
    warningBg: Color(0xFFFFFBEB),
    warningBorder: Color(0xFFFDE68A),
    errorFg: Color(0xFFDC2626),
    errorBg: Color(0xFFFEF2F2),
    errorBorder: Color(0xFFFECACA),
    neutralFg: Color(0xFF718096),
    neutralBg: Color(0xFFF0F4F8),
    neutralBorder: Color(0xFFE2E8F0),
  );

  static const AppColorPalette dark = AppColorPalette(
    primary: Color(0xFF132E47),
    primaryLight: Color(0xFF1E4466),
    primarySoft: Color(0xFF1A334A),
    secondary: Color(0xFF3A92C2),
    secondaryLight: Color(0xFF5EB0DE),
    secondarySoft: Color(0xFF16324A),
    background: Color(0xFF0B1520),
    card: Color(0xFF132232),
    surfaceSubtle: Color(0xFF1A2D42),
    heading: Color(0xFFE2ECF5),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textOnDark: Color(0xFFFFFFFF),
    textOnDarkMuted: Color(0xFFB8CCE0),
    border: Color(0xFF24394E),
    divider: Color(0xFF1E3246),
    shadow: Color(0x40000000),
    successFg: Color(0xFF4ADE80),
    successBg: Color(0xFF123225),
    successBorder: Color(0xFF1F533C),
    infoFg: Color(0xFF60B4E8),
    infoBg: Color(0xFF142D44),
    infoBorder: Color(0xFF234D73),
    warningFg: Color(0xFFFBBF24),
    warningBg: Color(0xFF332611),
    warningBorder: Color(0xFF5C421A),
    errorFg: Color(0xFFF87171),
    errorBg: Color(0xFF381A1D),
    errorBorder: Color(0xFF63292F),
    neutralFg: Color(0xFF94A3B8),
    neutralBg: Color(0xFF1A2D42),
    neutralBorder: Color(0xFF24394E),
  );

  @override
  AppColorPalette copyWith({
    Color? primary,
    Color? primaryLight,
    Color? primarySoft,
    Color? secondary,
    Color? secondaryLight,
    Color? secondarySoft,
    Color? background,
    Color? card,
    Color? surfaceSubtle,
    Color? heading,
    Color? textPrimary,
    Color? textSecondary,
    Color? textOnDark,
    Color? textOnDarkMuted,
    Color? border,
    Color? divider,
    Color? shadow,
    Color? successFg,
    Color? successBg,
    Color? successBorder,
    Color? infoFg,
    Color? infoBg,
    Color? infoBorder,
    Color? warningFg,
    Color? warningBg,
    Color? warningBorder,
    Color? errorFg,
    Color? errorBg,
    Color? errorBorder,
    Color? neutralFg,
    Color? neutralBg,
    Color? neutralBorder,
  }) {
    return AppColorPalette(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primarySoft: primarySoft ?? this.primarySoft,
      secondary: secondary ?? this.secondary,
      secondaryLight: secondaryLight ?? this.secondaryLight,
      secondarySoft: secondarySoft ?? this.secondarySoft,
      background: background ?? this.background,
      card: card ?? this.card,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      heading: heading ?? this.heading,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textOnDark: textOnDark ?? this.textOnDark,
      textOnDarkMuted: textOnDarkMuted ?? this.textOnDarkMuted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
      successFg: successFg ?? this.successFg,
      successBg: successBg ?? this.successBg,
      successBorder: successBorder ?? this.successBorder,
      infoFg: infoFg ?? this.infoFg,
      infoBg: infoBg ?? this.infoBg,
      infoBorder: infoBorder ?? this.infoBorder,
      warningFg: warningFg ?? this.warningFg,
      warningBg: warningBg ?? this.warningBg,
      warningBorder: warningBorder ?? this.warningBorder,
      errorFg: errorFg ?? this.errorFg,
      errorBg: errorBg ?? this.errorBg,
      errorBorder: errorBorder ?? this.errorBorder,
      neutralFg: neutralFg ?? this.neutralFg,
      neutralBg: neutralBg ?? this.neutralBg,
      neutralBorder: neutralBorder ?? this.neutralBorder,
    );
  }

  @override
  AppColorPalette lerp(ThemeExtension<AppColorPalette>? other, double t) {
    if (other is! AppColorPalette) return this;
    return AppColorPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryLight: Color.lerp(secondaryLight, other.secondaryLight, t)!,
      secondarySoft: Color.lerp(secondarySoft, other.secondarySoft, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textOnDark: Color.lerp(textOnDark, other.textOnDark, t)!,
      textOnDarkMuted: Color.lerp(textOnDarkMuted, other.textOnDarkMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      errorFg: Color.lerp(errorFg, other.errorFg, t)!,
      errorBg: Color.lerp(errorBg, other.errorBg, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      neutralFg: Color.lerp(neutralFg, other.neutralFg, t)!,
      neutralBg: Color.lerp(neutralBg, other.neutralBg, t)!,
      neutralBorder: Color.lerp(neutralBorder, other.neutralBorder, t)!,
    );
  }
}

class AppColors {
  const AppColors._();

  static AppColorPalette of(BuildContext context) {
    final extension = Theme.of(context).extension<AppColorPalette>();
    if (extension != null) return extension;
    return Theme.of(context).brightness == Brightness.dark
        ? AppColorPalette.dark
        : AppColorPalette.light;
  }
}
