import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/core/app_theme.dart';
import 'package:hey_you/main.dart';
import 'package:hey_you/pages/home_page.dart';
import 'package:hey_you/pages/splash_screen_page.dart';
import 'package:hey_you/service/audio_manager.dart';
import 'package:hey_you/service/theme_manager.dart';

class _NoopAudioBackend implements AudioPlaybackBackend {
  @override
  bool get isPaused => false;

  @override
  Stream<void> get onComplete => const Stream<void>.empty();

  @override
  Future<void> pause() async {}

  @override
  Future<void> playAsset(String asset, {required double volume}) async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}
}

void main() {
  late AudioManager testAudioManager;

  setUpAll(() {
    testAudioManager = AudioManager.forTesting(_NoopAudioBackend());
    AudioManager.setInstanceForTesting(testAudioManager);
  });

  setUp(() {
    ThemeManager.instance.themeMode.value = AppThemeMode.light;
  });

  tearDownAll(() async {
    await testAudioManager.disposeForTesting();
  });

  testWidgets('MyApp menampilkan SplashScreenPage lalu transisi halus ke HomePage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(SplashScreenPage), findsOneWidget);
    expect(find.text('HeYou'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(HomePage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
