import 'package:flutter/material.dart';

/// Design tokens. The brand colour is a deep orange chosen so white text on it
/// keeps readable contrast (about 4.8:1).
class AppColors {
  static const brand = Color(0xFFC8450F);
  static const ink = Color(0xFF1F2430);
  static const muted = Color(0xFF5F6673);
  static const line = Color(0xFFE6E8EC);
  static const background = Color(0xFFF7F7F9);
  static const success = Color(0xFF1E8E52);
  static const danger = Color(0xFFC93636);
  static const warning = Color(0xFFD98A00);
  static const info = Color(0xFF2A6FD0);
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

class AppRadius {
  static const card = 16.0;
  static const field = 14.0;
}

/// Neutral colours that change with the active light/dark theme. Accent colours
/// stay on [AppColors] because they are used for semantic highlights.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.ink,
    required this.muted,
    required this.line,
    required this.surface,
    required this.background,
    required this.raised,
  });

  final Color ink;
  final Color muted;
  final Color line;
  final Color surface;
  final Color background;
  final Color raised;

  static const light = AppPalette(
    ink: Color(0xFF1F2430),
    muted: Color(0xFF5F6673),
    line: Color(0xFFE6E8EC),
    surface: Colors.white,
    background: Color(0xFFF7F7F9),
    raised: Color(0xFFF1F2F4),
  );

  static const dark = AppPalette(
    ink: Color(0xFFF5F1EC),
    muted: Color(0xFFB9B1A8),
    line: Color(0xFF3B3530),
    surface: Color(0xFF211D19),
    background: Color(0xFF141210),
    raised: Color(0xFF2A2521),
  );

  @override
  AppPalette copyWith({
    Color? ink,
    Color? muted,
    Color? line,
    Color? surface,
    Color? background,
    Color? raised,
  }) =>
      AppPalette(
        ink: ink ?? this.ink,
        muted: muted ?? this.muted,
        line: line ?? this.line,
        surface: surface ?? this.surface,
        background: background ?? this.background,
        raised: raised ?? this.raised,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      background: Color.lerp(background, other.background, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppPalette.dark
          : AppPalette.light);

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

ThemeData buildTheme([Brightness brightness = Brightness.light]) {
  final dark = brightness == Brightness.dark;
  final palette = dark ? AppPalette.dark : AppPalette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
  ).copyWith(
    primary: AppColors.brand,
    onPrimary: Colors.white,
    error: AppColors.danger,
    surface: palette.surface,
    onSurface: palette.ink,
    onSurfaceVariant: palette.muted,
    outline: palette.line,
    outlineVariant: palette.line,
    surfaceContainerHighest: palette.raised,
  );
  final base = ThemeData(colorScheme: scheme, brightness: brightness);
  final text =
      base.textTheme.apply(bodyColor: palette.ink, displayColor: palette.ink);
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: c, width: w),
      );
  return base.copyWith(
    scaffoldBackgroundColor: palette.background,
    canvasColor: palette.background,
    cardColor: palette.surface,
    dividerColor: palette.line,
    splashFactory: InkSparkle.splashFactory,
    extensions: [palette],
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontWeight: FontWeight.w800),
      headlineMedium:
          text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
          color: palette.ink, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(palette.line),
      enabledBorder: border(palette.line),
      focusedBorder: border(AppColors.brand, 2),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        elevation: 0,
        animationDuration: const Duration(milliseconds: 140),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        foregroundColor: palette.ink,
        animationDuration: const Duration(milliseconds: 140),
        side: BorderSide(color: palette.line),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.brand.withAlpha(36),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surface,
      selectedColor: AppColors.brand.withAlpha(36),
      side: BorderSide(color: palette.line),
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(backgroundColor: palette.surface),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFF342D27) : null,
      contentTextStyle: dark ? TextStyle(color: palette.ink) : null,
    ),
    dividerTheme: DividerThemeData(color: palette.line, space: 1),
    iconTheme: IconThemeData(color: palette.ink),
    listTileTheme: ListTileThemeData(iconColor: palette.muted),
  );
}

ThemeData buildLightTheme() => buildTheme(Brightness.light);

ThemeData buildDarkTheme() => buildTheme(Brightness.dark);
