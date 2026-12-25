import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/mbti_data.dart';
import '../model/mbti_history_entry.dart';
import '../model/user_profile.dart';

/// Database SQLite lokal untuk akun dummy dan history Test MBTI.
class LocalDatabase {
  LocalDatabase._([this._pathOverride]);

  @visibleForTesting
  factory LocalDatabase.forTesting({required String pathOverride}) {
    return LocalDatabase._(pathOverride);
  }

  static final LocalDatabase instance = LocalDatabase._();

  static const String databaseName = 'hey_you_local.db';
  static const int databaseVersion = 2;

  static const int dummyUserId = 1;
  static const String dummyUsername = 'heyou_pren';
  static const String dummyDisplayName = 'Pren HeYou';
  static const String dummyBio =
      'Akun dummy sementara untuk menyimpan riwayat Test MBTI.';

  final String? _pathOverride;
  Database? _database;
  Future<Database>? _openingFuture;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final inFlight = _openingFuture;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _openDatabase();
    _openingFuture = future;
    try {
      final db = await future;
      _database = db;
      return db;
    } finally {
      _openingFuture = null;
    }
  }

  Future<Database> _openDatabase() async {
    final dbPath =
        _pathOverride ?? join(await getDatabasesPath(), databaseName);

    return openDatabase(
      dbPath,
      version: databaseVersion,
      singleInstance: _pathOverride == null,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        display_name TEXT NOT NULL,
        bio TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mbti_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        mbti_type TEXT NOT NULL,
        mbti_title TEXT NOT NULL,
        e_percent REAL NOT NULL,
        s_percent REAL NOT NULL,
        t_percent REAL NOT NULL,
        j_percent REAL NOT NULL,
        taken_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_mbti_history_user_taken_at
      ON mbti_history (user_id, taken_at DESC)
    ''');

    await _createSettingsTable(db);
    await _ensureDummyUser(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSettingsTable(db);
    }
  }

  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _ensureDummyUser(Database db) async {
    await db.insert(
      'users',
      {
        'id': dummyUserId,
        'username': dummyUsername,
        'display_name': dummyDisplayName,
        'bio': dummyBio,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<UserProfile> getActiveUser() async {
    final db = await database;
    await _ensureDummyUser(db);

    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [dummyUserId],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw StateError('Akun dummy tidak ditemukan di database lokal.');
    }

    return UserProfile.fromMap(rows.first);
  }

  Future<MbtiHistoryEntry> saveMbtiOutcome(
    MbtiOutcome outcome, {
    int userId = dummyUserId,
    DateTime? takenAt,
  }) async {
    final db = await database;
    if (userId == dummyUserId) {
      await _ensureDummyUser(db);
    }

    final entry = MbtiHistoryEntry.fromOutcome(
      userId: userId,
      outcome: outcome,
      takenAt: takenAt,
    );

    final id = await db.insert(
      'mbti_history',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return entry.copyWith(id: id);
  }

  Future<List<MbtiHistoryEntry>> getMbtiHistory({
    int userId = dummyUserId,
  }) async {
    final db = await database;
    final rows = await db.query(
      'mbti_history',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'taken_at DESC, id DESC',
    );

    return rows.map(MbtiHistoryEntry.fromMap).toList();
  }

  Future<void> deleteMbtiHistory(int id) async {
    final db = await database;
    await db.delete(
      'mbti_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearMbtiHistory({int userId = dummyUserId}) async {
    final db = await database;
    await db.delete(
      'mbti_history',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    final inFlight = _openingFuture;
    if (inFlight != null) {
      await inFlight;
    }

    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
