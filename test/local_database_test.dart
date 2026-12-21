import 'package:flutter_test/flutter_test.dart';
import 'package:hey_you/model/mbti_data.dart';
import 'package:hey_you/service/local_database.dart';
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
}
