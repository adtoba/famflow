import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class AppThemePalette {
  final String name;
  final Color primary;
  final Color secondary;

  /// Used for scaffold background, not necessarily `ColorScheme.surface`.
  final Color lightBackground;
  final Color lightSurface;

  /// Used for scaffold background, not necessarily `ColorScheme.surface`.
  final Color darkBackground;
  final Color darkSurface;

  const AppThemePalette({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.lightBackground,
    required this.lightSurface,
    required this.darkBackground,
    required this.darkSurface,
  });

  /// PRD palette: modern, calm, family-friendly.
  static const familyLogistics = AppThemePalette(
    name: 'Family Logistics',
    primary: Color(0xFF4F7DF3), // soft blue
    secondary: Color(0xFF7C5CFF), // purple
    lightBackground: Color(0xFFFFFFFF),
    lightSurface: Color(0xFFFFFFFF),
    darkBackground: Color(0xFF0F1115),
    darkSurface: Color(0xFF1A1D24),
  );
}

/// Pick the app’s palette here.
const _palette = AppThemePalette.familyLogistics;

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

  final surfaceContainerLow = isDark ? _mix(surface, Colors.white, 0.05) : _mix(surface, Colors.black, 0.03);
  final surfaceContainer = isDark ? _mix(surface, Colors.white, 0.08) : _mix(surface, Colors.black, 0.05);
  final surfaceContainerHigh = isDark ? _mix(surface, Colors.white, 0.12) : _mix(surface, Colors.black, 0.07);
  final surfaceContainerHighest = isDark ? _mix(surface, Colors.white, 0.16) : _mix(surface, Colors.black, 0.10);

  final baseScheme = isDark
      ? ColorScheme.dark(
          primary: palette.primary,
          secondary: palette.secondary,
          surface: surface,
          onSurface: const Color(0xFFF3F4F6),
          onSurfaceVariant: const Color(0xFF9CA3AF),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        )
      : ColorScheme.light(
          primary: palette.primary,
          secondary: palette.secondary,
          surface: surface,
          onSurface: const Color(0xFF1F2937),
          onSurfaceVariant: const Color(0xFF6B7280),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        );

  final scheme = baseScheme.copyWith(
    surfaceTint: Colors.transparent,
    outlineVariant: isDark ? const Color(0xFF2B3240) : const Color(0xFFE5E7EB),
    surfaceContainer: surfaceContainer,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainerLowest: surface,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
  );

  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: isDark ? BorderSide.none : BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.85), width: 1),
  );

  final controlBorderRadius = BorderRadius.circular(12);
  final fieldEnabledSide = BorderSide(
    color: scheme.outlineVariant.withValues(alpha: isDark ? 0.60 : 0.80),
    width: 1,
  );
  final fieldFocusedSide = BorderSide(color: scheme.primary, width: 2);
  final fieldErrorSide = BorderSide(color: scheme.error, width: 1.6);

  final fieldBaseBorder = OutlineInputBorder(
    borderRadius: controlBorderRadius,
    borderSide: fieldEnabledSide,
  );
  final fieldFocusedBorder = fieldBaseBorder.copyWith(borderSide: fieldFocusedSide);
  final fieldErrorBorder = fieldBaseBorder.copyWith(borderSide: fieldErrorSide);
  final fieldFocusedErrorBorder = fieldBaseBorder.copyWith(borderSide: fieldErrorSide.copyWith(width: 2));

  // On pure-white backgrounds, use a soft fill so inputs read as interactive.
  final fieldFill = isDark ? scheme.surfaceContainerHigh : const Color(0xFFF7F8FC);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    canvasColor: background,
    fontFamily: 'Urbanist',
    textTheme: ThemeData(brightness: brightness).textTheme.copyWith(
      headlineLarge: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
      headlineMedium: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      titleMedium: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      bodyLarge: const TextStyle(fontSize: 16),
      bodyMedium: const TextStyle(fontSize: 16),
      bodySmall: const TextStyle(fontSize: 13),
      labelLarge: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: (brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: isDark ? 0.45 : 0.75),
      thickness: 1,
      space: 24,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: isDark ? 0.5 : 0.8,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.20 : 0.10),
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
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
      fillColor: fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.75)),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.85)),
      floatingLabelStyle: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
      helperStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.85)),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
      enabledBorder: fieldBaseBorder,
      border: fieldBaseBorder,
      focusedBorder: fieldFocusedBorder,
      errorBorder: fieldErrorBorder,
      focusedErrorBorder: fieldFocusedErrorBorder,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        minimumSize: const Size(48, 56),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: controlBorderRadius),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return scheme.onPrimary.withValues(alpha: 0.12);
          if (states.contains(WidgetState.hovered)) return scheme.onPrimary.withValues(alpha: 0.08);
          return null;
        }),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        minimumSize: const Size(48, 56),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: controlBorderRadius),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return scheme.onPrimary.withValues(alpha: 0.12);
          if (states.contains(WidgetState.hovered)) return scheme.onPrimary.withValues(alpha: 0.08);
          return null;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        minimumSize: const Size(48, 56),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: controlBorderRadius),
      ).copyWith(
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide(color: scheme.onSurface.withValues(alpha: 0.12), width: 1);
          }
          if (states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
            return BorderSide(color: scheme.primary.withValues(alpha: 0.50), width: 1.3);
          }
          return BorderSide(color: scheme.outlineVariant.withValues(alpha: isDark ? 0.65 : 0.85), width: 1);
        }),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return scheme.primary.withValues(alpha: 0.10);
          if (states.contains(WidgetState.hovered)) return scheme.primary.withValues(alpha: 0.06);
          return null;
        }),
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
      height: 70,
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
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: isDark ? 0 : 2,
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