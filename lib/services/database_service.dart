import 'package:flutter/foundation.dart';
import '../db/app_database.dart';
import '../repositories/transactions_repository.dart';
import '../repositories/categories_repository.dart';
import '../repositories/goals_repository.dart';
import 'local_db_service.dart';

/// Service locator for database and repositories
/// Provides singleton access to database and repository instances
class DatabaseService {
  
  DatabaseService._();
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  
  // Database instance
  AppDatabase? _database;
  
  // Repository instances
  TransactionsRepository? _transactionsRepository;
  CategoriesRepository? _categoriesRepository;
  GoalsRepository? _goalsRepository;
  
  // Local database service for web fallback
  LocalDbService? _localDbService;
  
  /// Initialize the database service
  Future<void> initialize() async {
    _database ??= AppDatabase.instance;
    await _database!.database; // Ensure database is initialized
  }
  
  /// Get the database instance
  AppDatabase get database {
    if (kIsWeb) {
      throw UnsupportedError('Database not supported on web platform yet');
    }
    _database ??= AppDatabase.instance;
    return _database!;
  }
  
  /// Get the transactions repository
  TransactionsRepository get transactionsRepository {
    if (kIsWeb) {
      throw UnsupportedError('Database not supported on web platform yet');
    }
    _transactionsRepository ??= TransactionsRepository(database);
    return _transactionsRepository!;
  }
  
  /// Get the categories repository
  CategoriesRepository get categoriesRepository {
    if (kIsWeb) {
      throw UnsupportedError('Database not supported on web platform yet');
    }
    _categoriesRepository ??= CategoriesRepository(database);
    return _categoriesRepository!;
  }
  
  /// Get LocalDbService for web platform
  LocalDbService get localDbService {
    _localDbService ??= LocalDbService();
    return _localDbService!;
  }
  
  /// Check if we're on web platform
  bool get isWeb => kIsWeb;
  
  /// Get the goals repository
  GoalsRepository get goalsRepository {
    if (kIsWeb) {
      throw UnsupportedError('Database not supported on web platform yet');
    }
    _goalsRepository ??= GoalsRepository(database);
    return _goalsRepository!;
  }
  
  /// Dispose all resources
  void dispose() {
    _transactionsRepository?.dispose();
    _categoriesRepository?.dispose();
    _goalsRepository?.dispose();
  }
}