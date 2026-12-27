import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.gen.dart';

export 'tokens.gen.dart';

extension ThemeX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
  AppText get t => AppText(c);
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

/// Type scale. Numbers that change use tabular figures so they never jitter.
class AppText {
  const AppText(this.c);
  final AppColors c;

  static const _tab = [FontFeature.tabularFigures()];

  TextStyle _d(double size, FontWeight w, double height, [double spacing = -0.2]) =>
      TextStyle(fontFamily: Fonts.display, fontSize: size, fontWeight: w, height: height, letterSpacing: spacing, color: c.text);
  TextStyle _t(double size, FontWeight w, double height, [Color? color]) =>
      TextStyle(fontFamily: Fonts.text, fontSize: size, fontWeight: w, height: height, letterSpacing: 0, color: color ?? c.text);

  TextStyle get hero => _d(44, FontWeight.w700, 1.05, -0.6);
  TextStyle get title => _d(30, FontWeight.w700, 1.12, -0.35);
  TextStyle get headline => _d(23, FontWeight.w700, 1.18, -0.2);
  TextStyle get section => _d(18, FontWeight.w700, 1.25, -0.1);
  TextStyle get bodyStrong => _t(16, FontWeight.w600, 1.35);
  TextStyle get body => _t(16, FontWeight.w400, 1.42);
  TextStyle get secondary => _t(14, FontWeight.w400, 1.4, c.textMuted);
  TextStyle get label => _t(14, FontWeight.w600, 1.3);
  TextStyle get caption => _t(12.5, FontWeight.w500, 1.3, c.textMuted);
  TextStyle get button => _t(16, FontWeight.w700, 1.2);
  TextStyle number(double size) => _d(size, FontWeight.w700, 1, size > 40 ? -0.6 : -0.2).copyWith(fontFeatures: _tab);
}

/// Accent overrides sold in the shop. Only the primary family changes, so contrast stays checked.
class AccentTheme {
  const AccentTheme(this.key, this.primary, this.pressed, this.on, this.softDark, this.softLight, this.textDark, this.textLight);
  final String key;
  final Color primary, pressed, on, softDark, softLight, textDark, textLight;

  static const all = <AccentTheme>[
    AccentTheme(
      'signal',
      Color(0xFFFF8A4C),
      Color(0xFFF07835),
      Color(0xFF24140A),
      Color(0xFF3A2A2C),
      Color(0xFFFFE9DC),
      Color(0xFFFFA069),
      Color(0xFFA8430F),
    ),
    AccentTheme(
      'tide',
      Color(0xFF63C5CF),
      Color(0xFF4DB3BE),
      Color(0xFF08201F),
      Color(0xFF1C3540),
      Color(0xFFDCF2F4),
      Color(0xFF86D5DD),
      Color(0xFF1B6B75),
    ),
    AccentTheme(
      'moss',
      Color(0xFF9CC76B),
      Color(0xFF88B556),
      Color(0xFF17210A),
      Color(0xFF2B3630),
      Color(0xFFEAF4DD),
      Color(0xFFB3D889),
      Color(0xFF4B6E1C),
    ),
    AccentTheme(
      'sunrise',
      Color(0xFFF59AA0),
      Color(0xFFE6838A),
      Color(0xFF2B0E12),
      Color(0xFF3B2935),
      Color(0xFFFCE6E7),
      Color(0xFFF8B3B7),
      Color(0xFFA23A46),
    ),
    AccentTheme(
      'saffron',
      Color(0xFFF2C14E),
      Color(0xFFE0AE38),
      Color(0xFF271C03),
      Color(0xFF37301F),
      Color(0xFFFCF1D3),
      Color(0xFFF5CD70),
      Color(0xFF7E5A00),
    ),
  ];
  static AccentTheme byKey(String? k) => all.firstWhere((a) => a.key == k, orElse: () => all.first);

  AppColors apply(AppColors base, Brightness b) => base.copyWith(
    primary: primary,
    primaryPressed: pressed,
    onPrimary: on,
    primarySoft: b == Brightness.dark ? softDark : softLight,
    primaryText: b == Brightness.dark ? textDark : textLight,
  );
}

ThemeData buildTheme(Brightness brightness, {String? accent}) {
  final dark = brightness == Brightness.dark;
  final c = AccentTheme.byKey(accent).apply(dark ? AppColors.dark : AppColors.light, brightness);
  final t = AppText(c);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.onPrimary,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.primaryText,
    secondary: c.calm,
    onSecondary: c.onCalm,
    secondaryContainer: c.calmSoft,
    onSecondaryContainer: c.calmText,
    error: c.danger,
    onError: c.onDanger,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.textMuted,
    outline: c.lineStrong,
    outlineVariant: c.line,
    surfaceContainerHighest: c.surfaceRaised,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainer: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainerLowest: c.bg,
    scrim: c.scrim,
  );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: Fonts.text,
    extensions: [c],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: c.line,
    textTheme: TextTheme(
      displaySmall: t.hero,
      headlineMedium: t.title,
      headlineSmall: t.headline,
      titleLarge: t.section,
      titleMedium: t.bodyStrong,
      bodyLarge: t.body,
      bodyMedium: t.body,
      bodySmall: t.secondary,
      labelLarge: t.label,
      labelSmall: t.caption,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: c.scrim,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      titleTextStyle: t.headline,
      contentTextStyle: t.body.copyWith(color: c.textMuted),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: c.primary.withValues(alpha: 0.3),
      selectionHandleColor: c.primary,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      inactiveTrackColor: c.surfaceSunken,
      thumbColor: c.primary,
      overlayColor: c.primary.withValues(alpha: 0.14),
      trackHeight: 6,
    ),
  );
}
