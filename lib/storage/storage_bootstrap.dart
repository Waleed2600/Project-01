import 'package:flutter/foundation.dart';
import 'storage.dart';
import 'sqlite_storage.dart';
import 'sembast_storage.dart';

/// Bootstraps storage based on platform and initializes the app storage system
class StorageBootstrap {
  static AppStorage? _instance;
  static bool _isInitialized = false;

  /// Gets the current storage instance
  /// Throws if bootstrap hasn't been called
  static AppStorage get instance {
    if (_instance == null) {
      throw StateError('StorageBootstrap.bootstrap() must be called before accessing storage');
    }
    return _instance!;
  }

  /// Checks if storage has been initialized
  static bool get isInitialized => _isInitialized;

  /// Bootstrap storage with platform detection and Web fallback
  /// 
  /// Returns the storage instance ready for use
  /// Handles timeout and initialization errors gracefully
  static Future<AppStorage> bootstrap({Duration timeout = const Duration(seconds: 10)}) async {
    if (_isInitialized) {
      return _instance!;
    }

    if (kDebugMode) {
      print('StorageBootstrap: Starting platform detection...');
    }

    try {
      _instance = await _initializeStorageWithTimeout(timeout);
      await _instance!.ensureSeedCategories();
      _isInitialized = true;
      
      if (kDebugMode) {
        print('StorageBootstrap: Successfully initialized ${_instance.runtimeType}');
      }
      
      return _instance!;
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('StorageBootstrap: Critical error during bootstrap: $e');
        print('StorageBootstrap: Stack trace: $stackTrace');
      }
      
      // Try one more time with Web fallback as last resort
      try {
        if (kDebugMode) {
          print('StorageBootstrap: Attempting Web-only fallback...');
        }
        _instance = await SembastStorage.create();
        await _instance!.ensureSeedCategories();
        _isInitialized = true;
        
        if (kDebugMode) {
          print('StorageBootstrap: Emergency Web fallback successful');
        }
        
        return _instance!;
      } catch (fallbackError) {
        if (kDebugMode) {
          print('StorageBootstrap: Emergency fallback failed: $fallbackError');
        }
        rethrow;
      }
    }
  }

  /// Initialize storage with timeout and platform detection
  static Future<AppStorage> _initializeStorageWithTimeout(Duration timeout) async {
    return await Future.any([
      _initializePlatformStorage(),
      Future.delayed(timeout, () => throw TimeoutException('Storage initialization timed out', timeout)),
    ]);
  }

  /// Platform-specific storage initialization
  static Future<AppStorage> _initializePlatformStorage() async {
    if (kIsWeb) {
      // Web: Use sembast with IndexedDB
      if (kDebugMode) {
        print('StorageBootstrap: Detected Web platform, using sembast_web');
      }
      return await SembastStorage.create();
    } else {
      // Mobile/Desktop: Try SQLite first, fallback to sembast
      if (kDebugMode) {
        print('StorageBootstrap: Detected native platform, trying SQLite...');
      }
      
      try {
        final storage = SqliteStorage();
        await storage.init();
        return storage;
      } catch (e) {
        if (kDebugMode) {
          print('StorageBootstrap: SQLite failed ($e), falling back to sembast');
        }
        return await SembastStorage.create();
      }
    }
  }

  /// Clear the storage instance (for testing)
  @visibleForTesting
  static void reset() {
    _instance = null;
    _isInitialized = false;
  }

  /// Get storage type description
  static String get storageType {
    if (!_isInitialized || _instance == null) return 'Not initialized';
    
    if (_instance is SqliteStorage) return 'SQLite';
    if (_instance is SembastStorage) return 'Sembast (Web)';
    return 'Unknown';
  }
}

/// Exception thrown when storage initialization times out
class TimeoutException implements Exception {

  TimeoutException(this.message, this.timeout);
  final String message;
  final Duration timeout;

  @override
  String toString() => 'TimeoutException: $message after ${timeout.inSeconds}s';
}