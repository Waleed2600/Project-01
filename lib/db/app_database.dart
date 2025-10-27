import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart' as p;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'dart:io' show Platform;
import 'migrations.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  sqflite.Database? _db;
  Future<sqflite.Database>? _opening;

  Future<sqflite.Database> get database async {
    if (_db != null) return _db!;
    _opening ??= _open();
    _db = await _opening!;
    return _db!;
  }

  Future<sqflite.Database> _open() async {
    final path = await _dbPath('ug26_finance.db');
    final db = await sqflite.databaseFactory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 1,
        onCreate: (db, v) async {
          await db.execute('PRAGMA foreign_keys = ON');
          await DatabaseMigrations.runV1(db);
        },
        onOpen: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
      ),
    );
    return db;
  }

  Future<String> _dbPath(String name) async {
    if (kIsWeb) return name; // IndexedDB uses a logical name
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final base = await sqflite.getDatabasesPath();
      return p.join(base, name);
    }
    final base = await sqflite.getDatabasesPath(); // Android/iOS
    return p.join(base, name);
  }

  /// Close the database
  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }

  /// Execute a raw query
  Future<List<Map<String, dynamic>>> query(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return await db.rawQuery(sql, arguments);
  }

  /// Execute a raw insert
  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(table, values);
  }

  /// Execute a raw update
  Future<int> update(String table, Map<String, dynamic> values, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.update(table, values, where: where, whereArgs: whereArgs);
  }

  /// Execute a raw delete
  Future<int> delete(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.delete(table, where: where, whereArgs: whereArgs);
  }
}