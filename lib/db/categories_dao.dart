import 'package:sqflite/sqflite.dart';
import '../models/models.dart' as models;

/// Data access object for categories
class CategoriesDao {
  
  CategoriesDao(this._db);
  final Database _db;
  
  /// Get count of categories
  Future<int> count() async {
    final result = await _db.rawQuery('SELECT COUNT(*) as count FROM categories');
    return (result.first['count'] as int?) ?? 0;
  }

  /// Get all categories, optionally filtered by type (income/expense)
  Future<List<models.Category>> listAll({String? type}) async {
    String? whereClause;
    List<dynamic>? whereArgs;
    
    if (type != null) {
      whereClause = 'isIncome = ?';
      whereArgs = [type == 'income' ? 1 : 0];
    }
    
    final results = await _db.query(
      'categories',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    
    return results.map((map) => models.Category.fromMap(map)).toList();
  }
  
  /// Insert or update a category
  Future<int> upsert(models.Category category) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    
    if (category.id != null) {
      // Update existing
      final map = category.toMap();
      map['updatedAt'] = now;
      return await _db.update(
        'categories',
        map,
        where: 'id = ?',
        whereArgs: [category.id],
      );
    } else {
      // Insert new
      final map = category.toInsertMap();
      map['createdAt'] = now;
      map['updatedAt'] = now;
      return await _db.insert('categories', map);
    }
  }

  /// Seed default categories on first run
  Future<void> seedDefaults() async {
    // Check if categories already exist
    final existingCount = await _db.rawQuery('SELECT COUNT(*) as count FROM categories');
    final count = (existingCount.first['count'] as int?) ?? 0;
    
    if (count > 0) return; // Categories already seeded
    
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Default income categories
    final incomeCategories = [
      {'name': 'Salary', 'isIncome': 1, 'colorHex': '#4CAF50', 'icon': 57627, 'createdAt': now, 'updatedAt': now}, // Icons.work
      {'name': 'Refund', 'isIncome': 1, 'colorHex': '#8BC34A', 'icon': 57744, 'createdAt': now, 'updatedAt': now}, // Icons.refresh
      {'name': 'Gift', 'isIncome': 1, 'colorHex': '#FFC107', 'icon': 57547, 'createdAt': now, 'updatedAt': now}, // Icons.card_giftcard
    ];
    
    // Default expense categories
    final expenseCategories = [
      {'name': 'Food', 'isIncome': 0, 'colorHex': '#FF5722', 'icon': 57765, 'createdAt': now, 'updatedAt': now}, // Icons.restaurant
      {'name': 'Rent', 'isIncome': 0, 'colorHex': '#795548', 'icon': 58045, 'createdAt': now, 'updatedAt': now}, // Icons.home
      {'name': 'Transport', 'isIncome': 0, 'colorHex': '#2196F3', 'icon': 57399, 'createdAt': now, 'updatedAt': now}, // Icons.directions_car
      {'name': 'Groceries', 'isIncome': 0, 'colorHex': '#FF9800', 'icon': 59197, 'createdAt': now, 'updatedAt': now}, // Icons.shopping_cart
      {'name': 'Utilities', 'isIncome': 0, 'colorHex': '#9C27B0', 'icon': 57888, 'createdAt': now, 'updatedAt': now}, // Icons.flash_on
      {'name': 'Entertainment', 'isIncome': 0, 'colorHex': '#E91E63', 'icon': 57658, 'createdAt': now, 'updatedAt': now}, // Icons.movie
      {'name': 'Health', 'isIncome': 0, 'colorHex': '#F44336', 'icon': 57852, 'createdAt': now, 'updatedAt': now}, // Icons.local_hospital
      {'name': 'Education', 'isIncome': 0, 'colorHex': '#3F51B5', 'icon': 58105, 'createdAt': now, 'updatedAt': now}, // Icons.school
      {'name': 'Other', 'isIncome': 0, 'colorHex': '#607D8B', 'icon': 58095, 'createdAt': now, 'updatedAt': now}, // Icons.more_horiz
    ];
    
    // Insert all categories
    for (final category in [...incomeCategories, ...expenseCategories]) {
      await _db.insert('categories', category);
    }
  }
  
  /// Delete category if not used by any transactions
  Future<bool> deleteIfUnused(int id) async {
    // Check if category is used by any transactions
    final transactionCount = await _db.rawQuery('''
      SELECT COUNT(*) as count
      FROM transactions
      WHERE categoryId = ?
    ''', [id]);
    
    final count = (transactionCount.first['count'] as int?) ?? 0;
    
    if (count > 0) {
      return false; // Category is in use, cannot delete
    }
    
    // Safe to delete
    final deletedRows = await _db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    return deletedRows > 0;
  }
  
  /// Reassign transactions from one category to another
  Future<int> reassignTransactions({
    required int fromId,
    required int toId,
  }) async {
    return await _db.update(
      'transactions',
      {'categoryId': toId},
      where: 'categoryId = ?',
      whereArgs: [fromId],
    );
  }
  
  /// Get category by ID
  Future<models.Category?> getById(int id) async {
    final results = await _db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (results.isEmpty) return null;
    return models.Category.fromMap(results.first);
  }
  
  /// Get transaction count for each category
  Future<Map<int, int>> getTransactionCounts({
    int? year,
    int? month,
  }) async {
    String query = '''
      SELECT categoryId, COUNT(*) as count
      FROM transactions
    ''';
    
    List<dynamic> args = [];
    
    if (year != null && month != null) {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1).subtract(const Duration(microseconds: 1));
      
      query += ' WHERE date >= ? AND date <= ?';
      args.addAll([
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ]);
    }
    
    query += ' GROUP BY categoryId';
    
    final results = await _db.rawQuery(query, args);
    
    final counts = <int, int>{};
    for (final row in results) {
      final categoryId = row['categoryId'] as int;
      final count = row['count'] as int;
      counts[categoryId] = count;
    }
    
    return counts;
  }
  
  /// Get spending amounts for each category
  Future<Map<int, double>> getSpendingAmounts({
    int? year,
    int? month,
    String type = 'expense',
  }) async {
    String query = '''
      SELECT categoryId, SUM(amount) as total
      FROM transactions
      WHERE type = ?
    ''';
    
    List<dynamic> args = [type];
    
    if (year != null && month != null) {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 1).subtract(const Duration(microseconds: 1));
      
      query += ' AND date >= ? AND date <= ?';
      args.addAll([
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ]);
    }
    
    query += ' GROUP BY categoryId';
    
    final results = await _db.rawQuery(query, args);
    
    final amounts = <int, double>{};
    for (final row in results) {
      final categoryId = row['categoryId'] as int;
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      amounts[categoryId] = total;
    }
    
    return amounts;
  }
  
  /// Check if a category name already exists (for validation)
  Future<bool> nameExists(String name, {int? excludeId}) async {
    String whereClause = 'LOWER(name) = LOWER(?)';
    List<dynamic> whereArgs = [name];
    
    if (excludeId != null) {
      whereClause += ' AND id != ?';
      whereArgs.add(excludeId);
    }
    
    final results = await _db.query(
      'categories',
      where: whereClause,
      whereArgs: whereArgs,
      limit: 1,
    );
    
    return results.isNotEmpty;
  }
  
  /// Get default category for a type (first available)
  Future<models.Category?> getDefaultCategory(String type) async {
    final results = await _db.query(
      'categories',
      where: 'isIncome = ?',
      whereArgs: [type == 'income' ? 1 : 0],
      orderBy: 'name ASC',
      limit: 1,
    );
    
    if (results.isEmpty) return null;
    return models.Category.fromMap(results.first);
  }
}