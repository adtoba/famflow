import 'dart:async';

import 'package:famflow/app/router.dart';
import 'package:famflow/app/theme.dart';
import 'package:famflow/app/theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'package:famflow/app/providers.dart';


class FamFlowApp extends ConsumerStatefulWidget {
  const FamFlowApp({super.key});

  @override
  ConsumerState<FamFlowApp> createState() => _FamFlowAppState();
}

class _FamFlowAppState extends ConsumerState<FamFlowApp> {
  late StreamSubscription _intentSub;

  void _openSharedFlow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = ref.read(routerProvider);
      router.push("/event/new");
    });
  }

  @override
  void initState() { 
    super.initState();
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen((value) {
      ref.read(sharedMediaProvider.notifier).state = value;
      _openSharedFlow();

    }, onError: (err) {
      debugPrint("getIntentDataStream error: $err");
    });


    // Get the media sharing coming from outside the app while the app is closed.
    ReceiveSharingIntent.instance.getInitialMedia().then((value) {
      if (!mounted) return;
      if (value.isNotEmpty) {
        ref.read(sharedMediaProvider.notifier).state = value;
        _openSharedFlow();
      }

      // Tell the library that we are done processing the intent.
      ReceiveSharingIntent.instance.reset();
    });
  }

  @override
  void dispose() {
    _intentSub.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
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
        final base = (brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: base,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}