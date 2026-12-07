import 'package:material_ui/material_ui.dart';

const Color fountainBlue = Color(0xFF2F7DB8);

/// Fonts the user can pick from in Settings.
const appFonts = ['Inter', 'Roboto', 'Poppins'];
const defaultFont = 'Inter';
const _textWeights = TextTheme(
  displayLarge: TextStyle(fontSize: 44, fontWeight: FontWeight.w800),
  displayMedium: TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
  displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
  headlineLarge: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
  headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
  headlineSmall: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
  titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
  titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
  bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
  labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
  labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
  labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
);

ThemeData buildTheme(Brightness brightness, {String fontFamily = defaultFont}) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: fountainBlue,
    brightness: brightness,
  );
  // True black in dark mode; a calm off-white with a touch of grey in light mode.
  final scheme = base.copyWith(
    primary: dark ? const Color(0xFF6AB7F0) : const Color(0xFF2468A0),
    surface: dark ? Colors.black : const Color(0xFFF5F5F6),
    surfaceContainerLowest: dark ? Colors.black : const Color(0xFFFFFFFF),
    surfaceContainerLow: dark
        ? const Color(0xFF0C0C0D)
        : const Color(0xFFFCFCFC),
    surfaceContainer: dark ? const Color(0xFF111113) : const Color(0xFFF0F0F2),
    surfaceContainerHigh: dark
        ? const Color(0xFF17171A)
        : const Color(0xFFEBEBED),
    surfaceContainerHighest: dark
        ? const Color(0xFF1E1E22)
        : const Color(0xFFE5E5E8),
    outlineVariant: dark ? const Color(0xFF232326) : const Color(0xFFE4E4E7),
    primaryContainer: dark ? const Color(0xFF0B2A44) : const Color(0xFFE4EEF6),
    onPrimaryContainer: dark
        ? const Color(0xFFD3E8F8)
        : const Color(0xFF0F3A5C),
  );

  return ThemeData(
    useMaterial3: true,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    ),
    colorScheme: scheme,
    fontFamily: fontFamily,
    textTheme: _textWeights,
    primaryTextTheme: _textWeights,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primary.withValues(alpha: 0.16),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surfaceContainer,
    ),
    dividerColor: scheme.outlineVariant,
  );
}
