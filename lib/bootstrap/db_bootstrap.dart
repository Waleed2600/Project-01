import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'dart:io' show Platform;

bool _dbFactoryInit = false;

Future<void> initDatabaseFactoryOnce() async {
  if (_dbFactoryInit) return;
  _dbFactoryInit = true;

  if (kIsWeb) {
    // IndexedDB backend for web
    sqflite.databaseFactory = databaseFactoryFfiWeb;
    return;
  }

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    // Native SQLite via FFI on desktop
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    return;
  }

  // Android/iOS -> keep default mobile sqflite factory (do nothing)
}