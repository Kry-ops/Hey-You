import 'package:flutter/material.dart';

import '../utils/app_page_route.dart';

/// Pilihan tema aplikasi yang tersedia.
enum AppThemeMode {
  light(
    storageKey: 'light',
    label: 'Classic Cream',
    subtitle: 'Tema hangat klasik khas HeYou',
  ),
  dark(
    storageKey: 'dark',
    label: 'Dark Mode',
    subtitle: 'Tampilan gelap nyaman di mata',
  ),
  christmas(
    storageKey: 'christmas',
    label: 'Edisi Natal',
    subtitle: 'Edisi Spesial Natal dengan efek salju',
  );

  const AppThemeMode({
    required this.storageKey,
    required this.label,
    required this.subtitle,
  });

  final String storageKey;
  final String label;
  final String subtitle;

  static AppThemeMode fromStorageKey(String? raw) {
    for (final mode in values) {
      if (mode.storageKey == raw) return mode;
    }
    return AppThemeMode.light;
  }
}

/// Palet warna dinamis aplikasi yang mendukung interpolasi tema.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.scaffoldBackground,
    required this.surface,
    required this.surfaceBorder,
    required this.onBackground,
    required this.onSurface,
    required this.popupBackground,
    required this.popupBorder,
    required this.onPopup,
    required this.topButtonBg,
    required this.topButtonIcon,
    required this.overlayButtonBg,
    required this.overlayButtonIcon,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.tertiaryAccent,
    required this.onAccent,
    required this.navIndicator,
    required this.answerIdle,
    required this.progressTrack,
    required this.nextDisabled,
    required this.curtainRoller,
    required this.festiveGold,
    required this.splashGradientStart,
    required this.splashGradientEnd,
    required this.isFestiveChristmas,
  });

  final Color scaffoldBackground;
  final Color surface;
  final Color surfaceBorder;
  final Color onBackground;
  final Color onSurface;
  final Color popupBackground;
  final Color popupBorder;
  final Color onPopup;
  final Color topButtonBg;
  final Color topButtonIcon;
  final Color overlayButtonBg;
  final Color overlayButtonIcon;
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color tertiaryAccent;
  final Color onAccent;
  final Color navIndicator;
  final Color answerIdle;
  final Color progressTrack;
  final Color nextDisabled;
  final Color curtainRoller;
  final Color festiveGold;
  final Color splashGradientStart;
  final Color splashGradientEnd;
  final bool isFestiveChristmas;

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? AppTheme.lightPalette;
  }

  @override
  AppPalette copyWith({
    Color? scaffoldBackground,
    Color? surface,
    Color? surfaceBorder,
    Color? onBackground,
    Color? onSurface,
    Color? popupBackground,
    Color? popupBorder,
    Color? onPopup,
    Color? topButtonBg,
    Color? topButtonIcon,
    Color? overlayButtonBg,
    Color? overlayButtonIcon,
    Color? primaryAccent,
    Color? secondaryAccent,
    Color? tertiaryAccent,
    Color? onAccent,
    Color? navIndicator,
    Color? answerIdle,
    Color? progressTrack,
    Color? nextDisabled,
    Color? curtainRoller,
    Color? festiveGold,
    Color? splashGradientStart,
    Color? splashGradientEnd,
    bool? isFestiveChristmas,
  }) {
    return AppPalette(
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      surface: surface ?? this.surface,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      onBackground: onBackground ?? this.onBackground,
      onSurface: onSurface ?? this.onSurface,
      popupBackground: popupBackground ?? this.popupBackground,
      popupBorder: popupBorder ?? this.popupBorder,
      onPopup: onPopup ?? this.onPopup,
      topButtonBg: topButtonBg ?? this.topButtonBg,
      topButtonIcon: topButtonIcon ?? this.topButtonIcon,
      overlayButtonBg: overlayButtonBg ?? this.overlayButtonBg,
      overlayButtonIcon: overlayButtonIcon ?? this.overlayButtonIcon,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      tertiaryAccent: tertiaryAccent ?? this.tertiaryAccent,
      onAccent: onAccent ?? this.onAccent,
      navIndicator: navIndicator ?? this.navIndicator,
      answerIdle: answerIdle ?? this.answerIdle,
      progressTrack: progressTrack ?? this.progressTrack,
      nextDisabled: nextDisabled ?? this.nextDisabled,
      curtainRoller: curtainRoller ?? this.curtainRoller,
      festiveGold: festiveGold ?? this.festiveGold,
      splashGradientStart: splashGradientStart ?? this.splashGradientStart,
      splashGradientEnd: splashGradientEnd ?? this.splashGradientEnd,
      isFestiveChristmas: isFestiveChristmas ?? this.isFestiveChristmas,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      scaffoldBackground: Color.lerp(
        scaffoldBackground,
        other.scaffoldBackground,
        t,
      )!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceBorder: Color.lerp(surfaceBorder, other.surfaceBorder, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      popupBackground: Color.lerp(popupBackground, other.popupBackground, t)!,
      popupBorder: Color.lerp(popupBorder, other.popupBorder, t)!,
      onPopup: Color.lerp(onPopup, other.onPopup, t)!,
      topButtonBg: Color.lerp(topButtonBg, other.topButtonBg, t)!,
      topButtonIcon: Color.lerp(topButtonIcon, other.topButtonIcon, t)!,
      overlayButtonBg: Color.lerp(overlayButtonBg, other.overlayButtonBg, t)!,
      overlayButtonIcon: Color.lerp(
        overlayButtonIcon,
        other.overlayButtonIcon,
        t,
      )!,
      primaryAccent: Color.lerp(primaryAccent, other.primaryAccent, t)!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
      tertiaryAccent: Color.lerp(tertiaryAccent, other.tertiaryAccent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      navIndicator: Color.lerp(navIndicator, other.navIndicator, t)!,
      answerIdle: Color.lerp(answerIdle, other.answerIdle, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      nextDisabled: Color.lerp(nextDisabled, other.nextDisabled, t)!,
      curtainRoller: Color.lerp(curtainRoller, other.curtainRoller, t)!,
      festiveGold: Color.lerp(festiveGold, other.festiveGold, t)!,
      splashGradientStart: Color.lerp(
        splashGradientStart,
        other.splashGradientStart,
        t,
      )!,
      splashGradientEnd: Color.lerp(
        splashGradientEnd,
        other.splashGradientEnd,
        t,
      )!,
      isFestiveChristmas:
          t < 0.5 ? isFestiveChristmas : other.isFestiveChristmas,
    );
  }
}

/// Definisi seluruh palet dan ThemeData untuk Classic, Dark, dan Natal.
class AppTheme {
  const AppTheme._();

  static const AppPalette lightPalette = AppPalette(
    scaffoldBackground: Color(0xFFFCF1D0),
    surface: Color(0xFF4B4242),
    surfaceBorder: Color(0xFF4B4242),
    onBackground: Color(0xFF4B4242),
    onSurface: Color(0xFFFCF1D0),
    popupBackground: Color(0xFFFCF1D0),
    popupBorder: Color(0x00000000),
    onPopup: Color(0xFF4B4242),
    topButtonBg: Color(0xFF4B4242),
    topButtonIcon: Color(0xFFFCF1D0),
    overlayButtonBg: Color(0xFFFCF1D0),
    overlayButtonIcon: Color(0xFF4B4242),
    primaryAccent: Color(0xFF7C9A83),
    secondaryAccent: Color(0xFFD58A65),
    tertiaryAccent: Color(0xFF829AB1),
    onAccent: Color(0xFFFCF1D0),
    navIndicator: Color(0xFF8C8987),
    answerIdle: Color(0xFFB99B80),
    progressTrack: Color(0xFFE6D9B2),
    nextDisabled: Color(0xFFA7B5AB),
    curtainRoller: Color(0xFFB99B80),
    festiveGold: Color(0xFFD58A65),
    splashGradientStart: Color(0xFFFCF1D0),
    splashGradientEnd: Color(0xFFF2DFB1),
    isFestiveChristmas: false,
  );

  static const AppPalette darkPalette = AppPalette(
    scaffoldBackground: Color(0xFF181515),
    surface: Color(0xFF272222),
    surfaceBorder: Color(0xFF3E3636),
    onBackground: Color(0xFFF5EBD6),
    onSurface: Color(0xFFF5EBD6),
    popupBackground: Color(0xFF322B2B),
    popupBorder: Color(0xFF4A4040),
    onPopup: Color(0xFFF5EBD6),
    topButtonBg: Color(0xFF322B2B),
    topButtonIcon: Color(0xFFF5EBD6),
    overlayButtonBg: Color(0xFF272222),
    overlayButtonIcon: Color(0xFFF5EBD6),
    primaryAccent: Color(0xFF6F9E7D),
    secondaryAccent: Color(0xFFDF8E66),
    tertiaryAccent: Color(0xFF7FA1C3),
    onAccent: Color(0xFFFFF9EE),
    navIndicator: Color(0xFF4A4141),
    answerIdle: Color(0xFF4A3F3B),
    progressTrack: Color(0xFF332C2C),
    nextDisabled: Color(0xFF3E4641),
    curtainRoller: Color(0xFF5D504A),
    festiveGold: Color(0xFFDF8E66),
    splashGradientStart: Color(0xFF211C1C),
    splashGradientEnd: Color(0xFF120F0F),
    isFestiveChristmas: false,
  );

  static const AppPalette christmasPalette = AppPalette(
    scaffoldBackground: Color(0xFF10241B),
    surface: Color(0xFF1B3A2C),
    surfaceBorder: Color(0xFFD8A94A),
    onBackground: Color(0xFFFFF7E6),
    onSurface: Color(0xFFFFF7E6),
    popupBackground: Color(0xFF234736),
    popupBorder: Color(0xFFD8A94A),
    onPopup: Color(0xFFFFF7E6),
    topButtonBg: Color(0xFFB32E2E),
    topButtonIcon: Color(0xFFFFF7E6),
    overlayButtonBg: Color(0xFFB32E2E),
    overlayButtonIcon: Color(0xFFFFF7E6),
    primaryAccent: Color(0xFFC43636),
    secondaryAccent: Color(0xFFB87424),
    tertiaryAccent: Color(0xFF2E7A55),
    onAccent: Color(0xFFFFF9EE),
    navIndicator: Color(0xFFB32E2E),
    answerIdle: Color(0xFF2C5442),
    progressTrack: Color(0xFF214233),
    nextDisabled: Color(0xFF5E4242),
    curtainRoller: Color(0xFFD8A94A),
    festiveGold: Color(0xFFE6B84C),
    splashGradientStart: Color(0xFF0E231A),
    splashGradientEnd: Color(0xFF271418),
    isFestiveChristmas: true,
  );

  static AppPalette paletteFor(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return lightPalette;
      case AppThemeMode.dark:
        return darkPalette;
      case AppThemeMode.christmas:
        return christmasPalette;
    }
  }

  static ThemeData buildThemeData(AppThemeMode mode) {
    final palette = paletteFor(mode);
    final brightness =
        mode == AppThemeMode.light ? Brightness.light : Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.scaffoldBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primaryAccent,
        brightness: brightness,
        primary: palette.primaryAccent,
        secondary: palette.secondaryAccent,
        surface: palette.surface,
        onSurface: palette.onSurface,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.onBackground,
        selectionColor: palette.secondaryAccent,
        selectionHandleColor: palette.onBackground,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const AppPageTransitionsBuilder(),
        },
      ),
      extensions: [palette],
    );
  }
}
