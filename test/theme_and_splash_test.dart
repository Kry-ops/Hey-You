import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/core/app_theme.dart';
import 'package:hey_you/main.dart';
import 'package:hey_you/pages/home_page.dart';
import 'package:hey_you/pages/sementara.dart';
import 'package:hey_you/service/audio_manager.dart';
import 'package:hey_you/service/local_database.dart';
import 'package:hey_you/service/theme_manager.dart';
import 'package:hey_you/utils/app_page_route.dart';
import 'package:hey_you/widgets/app_popup_menu.dart';
import 'package:hey_you/widgets/theme_widgets/christmas_snow_overlay.dart';
import 'package:hey_you/widgets/theme_widgets/theme_popup.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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
  late LocalDatabase db;
  late ThemeManager testThemeManager;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    testAudioManager = AudioManager.forTesting(_NoopAudioBackend());
    AudioManager.setInstanceForTesting(testAudioManager);
  });

  setUp(() {
    db = LocalDatabase.forTesting(pathOverride: inMemoryDatabasePath);
    testThemeManager = ThemeManager.forTesting(database: db);
    ThemeManager.setInstanceForTesting(testThemeManager);
  });

  tearDown(() async {
    await db.close();
    testThemeManager.disposeForTesting();
  });

  tearDownAll(() async {
    await testAudioManager.disposeForTesting();
  });

  test('ThemeManager mengubah tema dan menyimpannya ke LocalDatabase', () async {
    expect(testThemeManager.themeMode.value, AppThemeMode.light);

    await testThemeManager.setTheme(AppThemeMode.dark);
    expect(testThemeManager.themeMode.value, AppThemeMode.dark);
    expect(await db.getSetting(ThemeManager.themeSettingKey), 'dark');

    await testThemeManager.setTheme(AppThemeMode.christmas);
    expect(testThemeManager.themeMode.value, AppThemeMode.christmas);

    final reloadedManager = ThemeManager.forTesting(database: db);
    await reloadedManager.loadSavedTheme();
    expect(reloadedManager.themeMode.value, AppThemeMode.christmas);
    reloadedManager.disposeForTesting();
  });

  testWidgets('ThemePopup mengganti tema ke Dark Mode dan Edisi Spesial Natal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Lewati SplashScreenPage menuju HomePage.
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(HomePage), findsOneWidget);

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.lightPalette.scaffoldBackground,
    );
    expect(find.byType(ChristmasSnowOverlay), findsNothing);

    // Buka menu kanan atas dan pilih "Tema Aplikasi".
    await tester.tap(find.byType(AppPopupMenuButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Tema Aplikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(ThemePopup), findsOneWidget);
    expect(find.text('SPECIAL EDITION'), findsOneWidget);

    // Pilih Dark Mode.
    await tester.tap(find.text('Dark Mode'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 450));

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.darkPalette.scaffoldBackground,
    );
    expect(find.byType(ChristmasSnowOverlay), findsNothing);

    // Pilih Edisi Natal (Special Edition).
    await tester.tap(find.text('Edisi Natal'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 450));

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.christmasPalette.scaffoldBackground,
    );
    expect(find.byType(ChristmasSnowOverlay), findsOneWidget);

    // Tutup popup dan cek pita Natal di HomePage.
    await tester.tap(find.text('Tutup'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Edisi Spesial Natal'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('AppPageRoute.smooth melakukan transisi masuk dan kembali dengan bersih', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      AppPageRoute.smooth(
                        page: const PlaceholderPage('Settings'),
                      ),
                    );
                  },
                  child: const Text('Buka'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Halaman Settings'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Halaman Settings'), findsNothing);
    expect(find.text('Buka'), findsOneWidget);
  });
}
