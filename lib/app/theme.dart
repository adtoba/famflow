import 'package:flutter/material.dart';

@immutable
class AppThemePalette {
  final String name;
  final Color seed;

  /// Used for scaffold background, not necessarily `ColorScheme.surface`.
  final Color lightBackground;
  final Color lightSurface;

  /// Used for scaffold background, not necessarily `ColorScheme.surface`.
  final Color darkBackground;
  final Color darkSurface;

  const AppThemePalette({
    required this.name,
    required this.seed,
    required this.lightBackground,
    required this.lightSurface,
    required this.darkBackground,
    required this.darkSurface,
  });

  /// Friendly, trustworthy, “family calendar” feel.
  static const calmSky = AppThemePalette(
    name: 'Calm Sky',
    seed: Color(0xFF3B82F6), // sky blue
    lightBackground: Color(0xFFF8FAFF),
    lightSurface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF0B1220),
    darkSurface: Color(0xFF111B2F),
  );

  /// Neutral + restrained accent. “Professional SaaS” vibe.
  static const slateBlue = AppThemePalette(
    name: 'Slate Blue',
    seed: Color(0xFF1D4ED8), // restrained blue
    lightBackground: Color(0xFFF6F7F9), // cool near-white
    lightSurface: Color(0xFFFCFCFD), // subtle separation from background
    darkBackground: Color(0xFF0A0F1A), // deep slate
    darkSurface: Color(0xFF111827), // slate-900-ish
  );

  /// Cozy and playful without being “kids-only”.
  static const warmBerry = AppThemePalette(
    name: 'Warm Berry',
    seed: Color(0xFF7C3AED), // violet
    lightBackground: Color(0xFFFFFBFF),
    lightSurface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF120A18),
    darkSurface: Color(0xFF1A1124),
  );

  /// Natural, grounded, slightly premium.
  static const evergreenClay = AppThemePalette(
    name: 'Evergreen & Clay',
    seed: Color(0xFF0F766E), // evergreen teal
    lightBackground: Color(0xFFF9FBFA),
    lightSurface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF071A17),
    darkSurface: Color(0xFF0D2420),
  );
}

/// Pick the app’s palette here.
const _palette = AppThemePalette.slateBlue;

ThemeData buildLightTheme() {
  return _buildTheme(Brightness.light, _palette);
}

ThemeData buildDarkTheme() {
  return _buildTheme(Brightness.dark, _palette);
}

ThemeData _buildTheme(Brightness brightness, AppThemePalette palette) {
  final isDark = brightness == Brightness.dark;
  final background = isDark ? palette.darkBackground : palette.lightBackground;
  final surface = isDark ? palette.darkSurface : palette.lightSurface;

  const radius = 16.0;
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
  );

  final surfaceContainerLow = isDark ? _mix(surface, Colors.white, 0.06) : _mix(surface, Colors.black, 0.02);
  final surfaceContainer = isDark ? _mix(surface, Colors.white, 0.10) : _mix(surface, Colors.black, 0.04);
  final surfaceContainerHigh = isDark ? _mix(surface, Colors.white, 0.14) : _mix(surface, Colors.black, 0.06);
  final surfaceContainerHighest = isDark ? _mix(surface, Colors.white, 0.18) : _mix(surface, Colors.black, 0.08);

  final scheme = ColorScheme.fromSeed(
    seedColor: palette.seed,
    brightness: brightness,
  ).copyWith(
    surface: surface,
    surfaceTint: Colors.transparent,
    surfaceContainer: surfaceContainer,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainerLowest: surface,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
  );

  final fieldBorderRadius = BorderRadius.circular(14);
  final fieldBaseBorder = OutlineInputBorder(
    borderRadius: fieldBorderRadius,
    borderSide: BorderSide(color: scheme.outlineVariant),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.75),
      thickness: 1,
      space: 24,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: rounded,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(
        color: scheme.onSurfaceVariant,
        fontSize: 14,
        height: 1.35,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: scheme.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      actionTextColor: scheme.primary,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      helperStyle: TextStyle(color: scheme.onSurfaceVariant),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
      enabledBorder: fieldBaseBorder,
      border: fieldBaseBorder,
      focusedBorder: fieldBaseBorder.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      errorBorder: fieldBaseBorder.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: fieldBaseBorder.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 1.6),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(60)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),

    switchTheme: SwitchThemeData(
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return scheme.onSurface.withValues(alpha: 0.12);
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return scheme.outlineVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return scheme.onSurface.withValues(alpha: 0.12);
        if (states.contains(WidgetState.selected)) return scheme.primary.withValues(alpha: isDark ? 0.55 : 0.35);
        return scheme.surfaceContainerHighest;
      }),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return scheme.onSurface.withValues(alpha: 0.38);
        if (states.contains(WidgetState.selected)) return scheme.primary;
        return scheme.onSurfaceVariant.withValues(alpha: 0.85);
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return scheme.primary.withValues(alpha: 0.12);
        return scheme.onSurface.withValues(alpha: 0.08);
      }),
    ),

    tabBarTheme: TabBarThemeData(
      labelColor: scheme.onSurface,
      unselectedLabelColor: scheme.onSurfaceVariant,
      indicatorColor: scheme.primary,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered)) {
          return scheme.primary.withValues(alpha: 0.10);
        }
        return null;
      }),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      elevation: 0,
      indicatorColor: scheme.secondaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final color = states.contains(WidgetState.selected) ? scheme.onSurface : scheme.onSurfaceVariant;
        return TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final color = states.contains(WidgetState.selected) ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
        return IconThemeData(color: color, size: 24);
      }),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 0,
      shape: const CircleBorder(),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      textColor: scheme.onSurface,
      titleTextStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      subtitleTextStyle: TextStyle(color: scheme.onSurfaceVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      selectedColor: scheme.secondaryContainer,
      disabledColor: scheme.onSurface.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
      secondaryLabelStyle: TextStyle(color: scheme.onSecondaryContainer, fontWeight: FontWeight.w600),
      side: BorderSide(color: scheme.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
  );
}

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t) ?? a;