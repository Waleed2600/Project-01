import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../db/transactions_dao.dart';
import '../db/categories_dao.dart';
import '../db/goals_dao.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/goal.dart';
import 'storage.dart';

/// SQLite storage implementation for Mobile/Desktop platforms
/// Wraps existing DAOs and provides AppStorage interface
class SqliteStorage implements AppStorage {
  late final AppDatabase _database;
  late final TransactionsDao _txDao;
  late final CategoriesDao _catDao;
  late final GoalsDao _goalsDao;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;

    try {
      _database = AppDatabase.instance;
      final db = await _database.database;
      
      _txDao = TransactionsDao(db);
      _catDao = CategoriesDao(db);
      _goalsDao = GoalsDao(db);
      
      _initialized = true;
      
      if (kDebugMode) {
        print('SqliteStorage: SQLite database initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('SqliteStorage: Error initializing SQLite: $e');
      }
      rethrow;
    }
  }

  // Transaction operations
  @override
  Future<int> insertTx(Map<String, Object?> tx) async {
    await init();
    
    // Convert map to Transaction model and insert
    final transaction = _mapToTransaction(tx);
    final id = await _txDao.insert(transaction);
    
    if (kDebugMode) {
      print('SqliteStorage: inserted tx id=$id');
    }
    
    return id;
  }

  @override
  Future<List<Map<String, Object?>>> listTxByMonth(
    int year, 
    int month, {
    String? type,
    int? categoryId,
    String? search,
  }) async {
    await init();
    
    final transactions = await _txDao.listByMonth(
      year,
      month,
      type: type,
      categoryId: categoryId,
      search: search,
    );
    
    final results = transactions.map((tx) => tx.toMap()).toList();
    
    if (kDebugMode) {
      print('SqliteStorage: month query ${results.length} rows for $year-$month');
    }
    
    return results;
  }

  @override
  Future<int> updateTx(int id, Map<String, Object?> tx) async {
    await init();
    
    final txData = Map<String, Object?>.from(tx);
    txData['id'] = id;
    final transaction = _mapToTransaction(txData);
    
    return await _txDao.update(transaction);
  }

  @override
  Future<int> deleteTx(int id) async {
    await init();
    return await _txDao.delete(id);
  }

  @override
  Future<Map<String, Object?>?> getTxById(int id) async {
    await init();
    final transaction = await _txDao.getById(id);
    return transaction?.toMap();
  }

  @override
  Future<List<Map<String, Object?>>> getRecentTx(int limit) async {
    await init();
    final transactions = await _txDao.getRecent(limit);
    return transactions.map((tx) => tx.toMap()).toList();
  }

  @override
  Future<double> sumTxByType(int year, int month, String type) async {
    await init();
    return await _txDao.sumByType(year, month, type);
  }

  // Category operations
  @override
  Future<void> ensureSeedCategories() async {
    await init();
    
    final count = await getCategoryCount();
    if (count > 0) return; // Already seeded
    
    if (kDebugMode) {
      print('SqliteStorage: Seeding default categories...');
    }
    
    await _catDao.seedDefaults();
    
    if (kDebugMode) {
      print('SqliteStorage: Default categories seeded');
    }
  }

  @override
  Future<List<Map<String, Object?>>> listCategories({String? type}) async {
    await init();
    final categories = await _catDao.listAll(type: type);
    return categories.map((cat) => cat.toMap()).toList();
  }

  @override
  Future<int> upsertCategory(Map<String, Object?> cat) async {
    await init();
    final category = _mapToCategory(cat);
    return await _catDao.upsert(category);
  }

  @override
  Future<int> deleteCategory(int id) async {
    await init();
    final success = await _catDao.deleteIfUnused(id);
    return success ? 1 : 0;
  }

  @override
  Future<int> getCategoryCount() async {
    await init();
    return await _catDao.count();
  }

  // Goals operations
  @override
  Future<int> insertGoal(Map<String, Object?> goal) async {
    await init();
    final goalModel = _mapToGoal(goal);
    return await _goalsDao.insert(goalModel);
  }

  @override
  Future<List<Map<String, Object?>>> listGoals() async {
    await init();
    final goals = await _goalsDao.listAll();
    return goals.map((goal) => goal.toMap()).toList();
  }

  @override
  Future<int> updateGoal(int id, Map<String, Object?> goal) async {
    await init();
    final goalData = Map<String, Object?>.from(goal);
    goalData['id'] = id;
    final goalModel = _mapToGoal(goalData);
    return await _goalsDao.update(goalModel);
  }

  @override
  Future<int> deleteGoal(int id) async {
    await init();
    return await _goalsDao.delete(id);
  }

  @override
  Future<void> close() async {
    if (_initialized) {
      await _database.close();
      _initialized = false;
      
      if (kDebugMode) {
        print('SqliteStorage: Database closed');
      }
    }
  }

  // Helper methods to convert between maps and models
  Transaction _mapToTransaction(Map<String, Object?> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      categoryId: map['categoryId'] as int? ?? 0,
      date: map['date'] is int 
          ? DateTime.fromMillisecondsSinceEpoch(map['date'] as int)
          : map['date'] as DateTime? ?? DateTime.now(),
      note: map['note'] as String?,
      createdAt: map['createdAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : map['createdAt'] as DateTime? ?? DateTime.now(),
      updatedAt: map['updatedAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int)
          : map['updatedAt'] as DateTime? ?? DateTime.now(),
    );
  }

  Category _mapToCategory(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      color: map['colorHex'] is String 
          ? Color(int.parse((map['colorHex'] as String).replaceFirst('#', '0xFF')))
          : Color(map['color'] as int? ?? 0xFF000000),
      isIncome: (map['isIncome'] as int?) == 1,
      icon: map['icon'] is int 
          ? IconData(map['icon'] as int, fontFamily: 'MaterialIcons')
          : const IconData(57686, fontFamily: 'MaterialIcons'), // Default category icon
      createdAt: map['createdAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : map['createdAt'] as DateTime? ?? DateTime.now(),
      updatedAt: map['updatedAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int)
          : map['updatedAt'] as DateTime? ?? DateTime.now(),
    );
  }

  Goal _mapToGoal(Map<String, Object?> map) {
    return Goal(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      targetAmount: (map['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (map['currentAmount'] as num?)?.toDouble() ?? 0.0,
      dueDate: map['dueDate'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'] as int)
          : map['dueDate'] as DateTime?,
      createdAt: map['createdAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : map['createdAt'] as DateTime? ?? DateTime.now(),
      updatedAt: map['updatedAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int)
          : map['updatedAt'] as DateTime? ?? DateTime.now(),
    );
  }
}