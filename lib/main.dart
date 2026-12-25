import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hey_you/core/app_theme.dart';
import 'package:hey_you/pages/splash_screen_page.dart';
import 'package:hey_you/service/audio_manager.dart';
import 'package:hey_you/service/theme_manager.dart';
import 'package:hey_you/widgets/theme_widgets/christmas_snow_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeManager.instance.loadSavedTheme();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final initialState = WidgetsBinding.instance.lifecycleState;
    if (initialState != null) {
      unawaited(AudioManager.instance.handleAppLifecycleState(initialState));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(AudioManager.instance.handleAppLifecycleState(state));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMode>(
      valueListenable: ThemeManager.instance.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'HeYou',
          theme: AppTheme.buildThemeData(mode),
          themeAnimationDuration: const Duration(milliseconds: 350),
          themeAnimationCurve: Curves.easeInOutCubic,
          builder: (context, child) {
            final palette = AppPalette.of(context);
            return Stack(
              children: [
                ?child,
                if (palette.isFestiveChristmas)
                  const Positioned.fill(
                    child: ChristmasSnowOverlay(),
                  ),
              ],
            );
          },
          home: const SplashScreenPage(),
        );
      },
    );
  }
}
