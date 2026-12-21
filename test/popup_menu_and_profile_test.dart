import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/core/app_colors.dart';
import 'package:hey_you/model/mbti_data.dart';
import 'package:hey_you/pages/home_page.dart';
import 'package:hey_you/pages/profile_page.dart';
import 'package:hey_you/pages/test_mbti_page.dart';
import 'package:hey_you/service/audio_manager.dart';
import 'package:hey_you/service/local_database.dart';
import 'package:hey_you/utils/mbti_layout.dart';
import 'package:hey_you/widgets/app_popup_menu.dart';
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

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    testAudioManager = AudioManager.forTesting(_NoopAudioBackend());
    AudioManager.setInstanceForTesting(testAudioManager);
  });

  tearDownAll(() async {
    await testAudioManager.disposeForTesting();
  });

  late LocalDatabase db;

  setUp(() {
    db = LocalDatabase.forTesting(pathOverride: inMemoryDatabasePath);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> waitForProfileLoaded(WidgetTester tester) async {
    for (int i = 0; i < 60; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
        return;
      }
    }
  }

  Future<Size> openMenuAndMeasureSize(WidgetTester tester) async {
    final menuButton = find.byType(AppPopupMenuButton);
    expect(menuButton, findsOneWidget);

    await tester.tap(menuButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final menuMaterial = find.byWidgetPredicate(
      (widget) =>
          widget is Material &&
          widget.color == AppColors.cream &&
          widget.elevation == AppPopupMenuStyle.menuElevation,
    );
    expect(menuMaterial, findsOneWidget);

    final size = tester.getSize(menuMaterial);

    // Tutup popup menu.
    await tester.tapAt(const Offset(5, 5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    return size;
  }

  testWidgets('ukuran popup menu kanan atas identik di Home, MBTI, dan Profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pump(const Duration(milliseconds: 100));
    final homeMenuSize = await openMenuAndMeasureSize(tester);

    await tester.pumpWidget(
      MaterialApp(home: TestMbtiPage(database: db)),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    final mbtiMenuSize = await openMenuAndMeasureSize(tester);

    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(database: db)),
    );
    await waitForProfileLoaded(tester);
    final profileMenuSize = await openMenuAndMeasureSize(tester);

    expect(homeMenuSize.width, AppPopupMenuStyle.menuWidth);
    expect(mbtiMenuSize, homeMenuSize);
    expect(profileMenuSize, homeMenuSize);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('ProfilePage menampilkan akun dummy dan history Test MBTI dari SQLite', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: ProfilePage(database: db)),
    );
    await waitForProfileLoaded(tester);

    expect(find.text('Pren HeYou'), findsOneWidget);
    expect(find.text('@heyou_pren'), findsOneWidget);
    expect(find.text('DUMMY'), findsOneWidget);
    expect(find.text('Belum ada history Test MBTI'), findsOneWidget);

    await tester.runAsync(
      () => db.saveMbtiOutcome(
        const MbtiOutcome('INFP', [0.25, 0.2, 0.35, 0.4]),
        takenAt: DateTime(2026, 12, 21, 14, 30),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProfilePage(
          key: const ValueKey('profile-after-save'),
          database: db,
        ),
      ),
    );
    await waitForProfileLoaded(tester);

    expect(find.text('INFP'), findsAtLeastNWidgets(1));
    expect(find.text('Sang Mediator'), findsOneWidget);
    expect(find.text('21 Des 2026 · 14:30'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('menyelesaikan TestMbtiPage otomatis menyimpan hasil ke LocalDatabase', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TestMbtiPage(database: db)),
    );
    await tester.pump(const Duration(milliseconds: 1500));

    await tester.tap(find.text(MbtiConfig.startLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    for (int i = 0; i < mbtiQuestions.length; i++) {
      await tester.tap(find.text(MbtiConfig.answerLabels.first));
      await tester.pump();

      final isLast = i == mbtiQuestions.length - 1;
      await tester.tap(
        find.text(isLast ? MbtiConfig.finishLabel : MbtiConfig.nextLabel),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      if (!isLast && (i + 1) % MbtiConfig.restEvery == 0) {
        await tester.tap(find.text(MbtiConfig.restLabel));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    for (int i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.text('Hasil tersimpan di History Profile').evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.text('Hasil tersimpan di History Profile'), findsOneWidget);

    final history = await tester.runAsync(() => db.getMbtiHistory());
    expect(history, hasLength(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
