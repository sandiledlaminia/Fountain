import 'package:flutter/material.dart';

const Color fountainBlue = Color(0xFF2F7DB8);

ThemeData buildTheme(Brightness brightness) {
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
    surfaceContainerLow: dark ? const Color(0xFF0C0C0D) : const Color(0xFFFCFCFC),
    surfaceContainer: dark ? const Color(0xFF111113) : const Color(0xFFF0F0F2),
    surfaceContainerHigh: dark ? const Color(0xFF17171A) : const Color(0xFFEBEBED),
    surfaceContainerHighest:
        dark ? const Color(0xFF1E1E22) : const Color(0xFFE5E5E8),
    outlineVariant: dark ? const Color(0xFF232326) : const Color(0xFFE4E4E7),
    primaryContainer: dark ? const Color(0xFF0B2A44) : const Color(0xFFE4EEF6),
    onPrimaryContainer: dark ? const Color(0xFFD3E8F8) : const Color(0xFF0F3A5C),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 22,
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
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primary.withValues(alpha: 0.16),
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
