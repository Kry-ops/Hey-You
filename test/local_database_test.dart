import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/model/mbti_data.dart';
import 'package:hey_you/service/local_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late LocalDatabase db;

  setUp(() {
    db = LocalDatabase.forTesting(pathOverride: inMemoryDatabasePath);
  });

  tearDown(() async {
    await db.close();
  });

  test('menyediakan akun dummy secara otomatis saat pertama kali dibuka', () async {
    final user = await db.getActiveUser();

    expect(user.id, LocalDatabase.dummyUserId);
    expect(user.username, LocalDatabase.dummyUsername);
    expect(user.displayName, LocalDatabase.dummyDisplayName);
    expect(user.isDummy, isTrue);
  });

  test('menyimpan hasil MBTI beserta tanggal dan mengurutkan dari yang terbaru', () async {
    final olderDate = DateTime(2026, 12, 20, 9, 15);
    final newerDate = DateTime(2026, 12, 21, 21, 45);

    final firstSaved = await db.saveMbtiOutcome(
      const MbtiOutcome('INTJ', [0.3, 0.2, 0.8, 0.75]),
      takenAt: olderDate,
    );
    final secondSaved = await db.saveMbtiOutcome(
      const MbtiOutcome('ENFP', [0.82, 0.15, 0.25, 0.2]),
      takenAt: newerDate,
    );

    expect(firstSaved.id, isNotNull);
    expect(secondSaved.id, isNotNull);

    final history = await db.getMbtiHistory();
    expect(history, hasLength(2));

    expect(history.first.mbtiType, 'ENFP');
    expect(history.first.mbtiTitle, 'Sang Aktivis');
    expect(history.first.takenAt, newerDate);
    expect(history.first.ePercent, closeTo(0.82, 0.0001));

    expect(history.last.mbtiType, 'INTJ');
    expect(history.last.mbtiTitle, 'Sang Arsitek');
    expect(history.last.takenAt, olderDate);
  });

  test('menghapus satu item atau semua history tetap mempertahankan akun dummy', () async {
    final savedA = await db.saveMbtiOutcome(
      const MbtiOutcome('INFP', [0.2, 0.25, 0.3, 0.4]),
      takenAt: DateTime(2026, 12, 19, 10, 0),
    );
    final savedB = await db.saveMbtiOutcome(
      const MbtiOutcome('ISTJ', [0.1, 0.9, 0.8, 0.85]),
      takenAt: DateTime(2026, 12, 20, 10, 0),
    );

    await db.deleteMbtiHistory(savedA.id!);
    final afterDeleteOne = await db.getMbtiHistory();
    expect(afterDeleteOne, hasLength(1));
    expect(afterDeleteOne.single.id, savedB.id);

    await db.clearMbtiHistory();
    final afterClearAll = await db.getMbtiHistory();
    expect(afterClearAll, isEmpty);

    final user = await db.getActiveUser();
    expect(user.username, LocalDatabase.dummyUsername);
  });

  test('menyimpan dan memperbarui pengaturan di tabel app_settings', () async {
    expect(await db.getSetting('app_theme_mode'), isNull);

    await db.setSetting('app_theme_mode', 'dark');
    expect(await db.getSetting('app_theme_mode'), 'dark');

    await db.setSetting('app_theme_mode', 'christmas');
    expect(await db.getSetting('app_theme_mode'), 'christmas');
  });

  test('migrasi database v1 ke v2 mempertahankan history lama dan membuat app_settings', () async {
    final tempDir = Directory.systemTemp.createTempSync('hey_you_db_v1_test_');
    final dbPath = p.join(tempDir.path, 'legacy_v1.db');

    final v1Db = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: false,
        onCreate: (rawDb, _) async {
          await rawDb.execute('''
            CREATE TABLE users (
              id INTEGER PRIMARY KEY,
              username TEXT NOT NULL UNIQUE,
              display_name TEXT NOT NULL,
              bio TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
          await rawDb.execute('''
            CREATE TABLE mbti_history (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              user_id INTEGER NOT NULL,
              mbti_type TEXT NOT NULL,
              mbti_title TEXT NOT NULL,
              e_percent REAL NOT NULL,
              s_percent REAL NOT NULL,
              t_percent REAL NOT NULL,
              j_percent REAL NOT NULL,
              taken_at TEXT NOT NULL
            )
          ''');
          await rawDb.insert('users', {
            'id': 1,
            'username': LocalDatabase.dummyUsername,
            'display_name': LocalDatabase.dummyDisplayName,
            'bio': LocalDatabase.dummyBio,
            'created_at': DateTime(2026, 12, 21).toIso8601String(),
          });
          await rawDb.insert('mbti_history', {
            'user_id': 1,
            'mbti_type': 'INFJ',
            'mbti_title': 'Sang Advokat',
            'e_percent': 0.25,
            's_percent': 0.3,
            't_percent': 0.35,
            'j_percent': 0.7,
            'taken_at': DateTime(2026, 12, 21, 10, 0).toIso8601String(),
          });
        },
      ),
    );
    await v1Db.close();

    final upgradedDb = LocalDatabase.forTesting(pathOverride: dbPath);
    try {
      final history = await upgradedDb.getMbtiHistory();
      expect(history, hasLength(1));
      expect(history.single.mbtiType, 'INFJ');

      await upgradedDb.setSetting('app_theme_mode', 'christmas');
      expect(await upgradedDb.getSetting('app_theme_mode'), 'christmas');
    } finally {
      await upgradedDb.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  });
}
