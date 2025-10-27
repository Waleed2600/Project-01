import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';
import 'storage.dart';

/// Web storage implementation using sembast_web (IndexedDB)
/// Provides reliable data persistence for Flutter Web apps
class SembastStorage implements AppStorage {

  SembastStorage._();
  Database? _db;
  late final StoreRef<int, Map<String, Object?>> _storeTx;
  late final StoreRef<int, Map<String, Object?>> _storeCat;
  late final StoreRef<int, Map<String, Object?>> _storeGoals;

  /// Create and initialize a new SembastStorage instance
  static Future<SembastStorage> create() async {
    final storage = SembastStorage._();
    await storage.init();
    return storage;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;

    try {
      // Open IndexedDB database via sembast_web
      final factory = databaseFactoryWeb;
      _db = await factory.openDatabase('ug26_finance_web.db');

      // Initialize stores
      _storeTx = intMapStoreFactory.store('transactions');
      _storeCat = intMapStoreFactory.store('categories');
      _storeGoals = intMapStoreFactory.store('goals');

      if (kDebugMode) {
        print('SembastStorage: IndexedDB opened successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('SembastStorage: Error opening IndexedDB: $e');
      }
      rethrow;
    }
  }

  // Transaction operations
  @override
  Future<int> insertTx(Map<String, Object?> tx) async {
    await init();
    final txData = Map<String, Object?>.from(tx);
    final now = DateTime.now().millisecondsSinceEpoch;
    txData['createdAt'] = now;
    txData['updatedAt'] = now;
    
    final id = await _storeTx.add(_db!, txData);
    
    if (kDebugMode) {
      print('SembastStorage: inserted tx id=$id');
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
    
    // Calculate month boundaries in milliseconds
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(year, month + 1, 1).millisecondsSinceEpoch;
    
    // Build finder with filters
    final filters = <Filter>[
      Filter.greaterThanOrEquals('date', start),
      Filter.lessThan('date', end),
    ];
    
    if (type != null) {
      filters.add(Filter.equals('type', type));
    }
    
    if (categoryId != null) {
      filters.add(Filter.equals('categoryId', categoryId));
    }
    
    if (search != null && search.isNotEmpty) {
      // For search, we'll filter in memory since sembast doesn't support LIKE
      // This is acceptable for typical transaction volumes
    }
    
    final finder = Finder(
      filter: Filter.and(filters),
      sortOrders: [SortOrder('date', false), SortOrder(Field.key, false)], // desc
    );
    
    final records = await _storeTx.find(_db!, finder: finder);
    var results = records.map((record) {
      final data = Map<String, Object?>.from(record.value);
      data['id'] = record.key;
      return data;
    }).toList();
    
    // Apply search filter in memory if needed
    if (search != null && search.isNotEmpty) {
      final searchLower = search.toLowerCase();
      results = results.where((tx) {
        final note = tx['note']?.toString().toLowerCase() ?? '';
        final amount = tx['amount']?.toString() ?? '';
        return note.contains(searchLower) || amount.contains(searchLower);
      }).toList();
    }
    
    if (kDebugMode) {
      print('SembastStorage: month query ${results.length} rows start=$start end=$end');
    }
    
    return results;
  }

  @override
  Future<int> updateTx(int id, Map<String, Object?> tx) async {
    await init();
    final txData = Map<String, Object?>.from(tx);
    txData['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    final count = await _storeTx.record(id).update(_db!, txData);
    return count != null ? 1 : 0;
  }

  @override
  Future<int> deleteTx(int id) async {
    await init();
    final key = await _storeTx.record(id).delete(_db!);
    return key != null ? 1 : 0;
  }

  @override
  Future<Map<String, Object?>?> getTxById(int id) async {
    await init();
    final record = await _storeTx.record(id).get(_db!);
    if (record == null) return null;
    
    final data = Map<String, Object?>.from(record);
    data['id'] = id;
    return data;
  }

  @override
  Future<List<Map<String, Object?>>> getRecentTx(int limit) async {
    await init();
    
    final finder = Finder(
      sortOrders: [SortOrder('date', false), SortOrder(Field.key, false)],
      limit: limit,
    );
    
    final records = await _storeTx.find(_db!, finder: finder);
    return records.map((record) {
      final data = Map<String, Object?>.from(record.value);
      data['id'] = record.key;
      return data;
    }).toList();
  }

  @override
  Future<double> sumTxByType(int year, int month, String type) async {
    await init();
    
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(year, month + 1, 1).millisecondsSinceEpoch;
    
    final finder = Finder(
      filter: Filter.and([
        Filter.greaterThanOrEquals('date', start),
        Filter.lessThan('date', end),
        Filter.equals('type', type),
      ]),
    );
    
    final records = await _storeTx.find(_db!, finder: finder);
    double sum = 0.0;
    for (final record in records) {
      final amount = record.value['amount'] as num? ?? 0;
      sum += amount.toDouble();
    }
    
    if (kDebugMode) {
      print('SembastStorage: summing $type transactions for $year-$month: $sum');
    }
    
    return sum;
  }

  // Category operations
  @override
  Future<void> ensureSeedCategories() async {
    await init();
    
    final count = await getCategoryCount();
    if (count > 0) return; // Already seeded
    
    if (kDebugMode) {
      print('SembastStorage: Seeding default categories...');
    }
    
    final defaultCategories = [
      // Income categories
      {'name': 'Salary', 'isIncome': 1, 'colorHex': '#4CAF50'},
      {'name': 'Freelance', 'isIncome': 1, 'colorHex': '#8BC34A'},
      {'name': 'Investment', 'isIncome': 1, 'colorHex': '#CDDC39'},
      {'name': 'Refund', 'isIncome': 1, 'colorHex': '#FFC107'},
      
      // Expense categories
      {'name': 'Food & Dining', 'isIncome': 0, 'colorHex': '#FF5722'},
      {'name': 'Transportation', 'isIncome': 0, 'colorHex': '#FF9800'},
      {'name': 'Shopping', 'isIncome': 0, 'colorHex': '#F44336'},
      {'name': 'Entertainment', 'isIncome': 0, 'colorHex': '#E91E63'},
      {'name': 'Bills & Utilities', 'isIncome': 0, 'colorHex': '#9C27B0'},
      {'name': 'Healthcare', 'isIncome': 0, 'colorHex': '#673AB7'},
      {'name': 'Education', 'isIncome': 0, 'colorHex': '#3F51B5'},
      {'name': 'Travel', 'isIncome': 0, 'colorHex': '#2196F3'},
      {'name': 'Rent', 'isIncome': 0, 'colorHex': '#009688'},
      {'name': 'Other', 'isIncome': 0, 'colorHex': '#607D8B'},
    ];
    
    for (final category in defaultCategories) {
      await upsertCategory(category);
    }
    
    if (kDebugMode) {
      print('SembastStorage: Seeded ${defaultCategories.length} categories');
    }
  }

  @override
  Future<List<Map<String, Object?>>> listCategories({String? type}) async {
    await init();
    
    Finder? finder;
    if (type != null) {
      final isIncome = type == 'income' ? 1 : 0;
      finder = Finder(
        filter: Filter.equals('isIncome', isIncome),
        sortOrders: [SortOrder('name')],
      );
    } else {
      finder = Finder(sortOrders: [SortOrder('name')]);
    }
    
    final records = await _storeCat.find(_db!, finder: finder);
    return records.map((record) {
      final data = Map<String, Object?>.from(record.value);
      data['id'] = record.key;
      return data;
    }).toList();
  }

  @override
  Future<int> upsertCategory(Map<String, Object?> cat) async {
    await init();
    final catData = Map<String, Object?>.from(cat);
    final now = DateTime.now().millisecondsSinceEpoch;
    
    if (catData.containsKey('id') && catData['id'] != null) {
      // Update existing
      final id = catData['id'] as int;
      catData.remove('id');
      catData['updatedAt'] = now;
      await _storeCat.record(id).update(_db!, catData);
      return id;
    } else {
      // Insert new
      catData['createdAt'] = now;
      catData['updatedAt'] = now;
      return await _storeCat.add(_db!, catData);
    }
  }

  @override
  Future<int> deleteCategory(int id) async {
    await init();
    final key = await _storeCat.record(id).delete(_db!);
    return key != null ? 1 : 0;
  }

  @override
  Future<int> getCategoryCount() async {
    await init();
    return await _storeCat.count(_db!);
  }

  // Goals operations (basic implementation)
  @override
  Future<int> insertGoal(Map<String, Object?> goal) async {
    await init();
    final goalData = Map<String, Object?>.from(goal);
    final now = DateTime.now().millisecondsSinceEpoch;
    goalData['createdAt'] = now;
    goalData['updatedAt'] = now;
    
    return await _storeGoals.add(_db!, goalData);
  }

  @override
  Future<List<Map<String, Object?>>> listGoals() async {
    await init();
    
    final finder = Finder(
      sortOrders: [SortOrder('dueDate'), SortOrder('createdAt', false)],
    );
    
    final records = await _storeGoals.find(_db!, finder: finder);
    return records.map((record) {
      final data = Map<String, Object?>.from(record.value);
      data['id'] = record.key;
      return data;
    }).toList();
  }

  @override
  Future<int> updateGoal(int id, Map<String, Object?> goal) async {
    await init();
    final goalData = Map<String, Object?>.from(goal);
    goalData['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    final count = await _storeGoals.record(id).update(_db!, goalData);
    return count != null ? 1 : 0;
  }

  @override
  Future<int> deleteGoal(int id) async {
    await init();
    final key = await _storeGoals.record(id).delete(_db!);
    return key != null ? 1 : 0;
  }

  @override
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
      
      if (kDebugMode) {
        print('SembastStorage: Database closed');
      }
    }
  }
}