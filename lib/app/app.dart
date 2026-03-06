import 'package:famflow/app/router.dart';
import 'package:famflow/app/theme.dart';
import 'package:famflow/app/theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class FamFlowApp extends ConsumerWidget {
  const FamFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final mode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: "FamFlow",
      routerConfig: router,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: mode,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        final base = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          // Android:
          statusBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
          // iOS: reversed meaning (brightness of status bar background)
          statusBarBrightness: brightness == Brightness.dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: base,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}