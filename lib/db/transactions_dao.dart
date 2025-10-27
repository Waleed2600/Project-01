import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import '../models/models.dart' as models;

/// Data access object for transactions
class TransactionsDao {
  
  TransactionsDao(this._db);
  final Database _db;
  
  /// Insert a new transaction
  Future<int> insert(models.Transaction transaction) async {
    final map = transaction.toInsertMap();
    map['createdAt'] = DateTime.now().millisecondsSinceEpoch;
    map['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    return await _db.insert('transactions', map);
  }
  
  /// Update an existing transaction
  Future<int> update(models.Transaction transaction) async {
    final map = transaction.toMap();
    map['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    return await _db.update(
      'transactions',
      map,
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }
  
  /// Delete a transaction by ID
  Future<int> delete(int id) async {
    return await _db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  /// Get transaction by ID
  Future<models.Transaction?> getById(int id) async {
    final results = await _db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (results.isEmpty) return null;
    return models.Transaction.fromMap(results.first);
  }
  
  /// List transactions by month with optional filters
  Future<List<models.Transaction>> listByMonth(
    int year,
    int month, {
    String? type,
    int? categoryId,
    String? search,
    int? limit,
    int? offset,
  }) async {
    // Calculate month range using milliseconds (consistent with storage)
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1); // First day of next month
    
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;
    
    // Use >= start AND < end for proper month boundaries
    String whereClause = 'date >= ? AND date < ?';
    List<dynamic> whereArgs = [startMs, endMs];
    
    if (kDebugMode) {
      print('Querying transactions for $year-$month: $startMs to $endMs');
    }
    
    // Add type filter
    if (type != null) {
      whereClause += ' AND type = ?';
      whereArgs.add(type);
    }
    
    // Add category filter
    if (categoryId != null) {
      whereClause += ' AND categoryId = ?';
      whereArgs.add(categoryId);
    }
    
    // Add search filter
    if (search != null && search.isNotEmpty) {
      whereClause += ' AND (note LIKE ? OR CAST(amount AS TEXT) LIKE ?)';
      final searchPattern = '%$search%';
      whereArgs.add(searchPattern);
      whereArgs.add(searchPattern);
    }
    
    final results = await _db.query(
      'transactions',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'date DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    
    if (kDebugMode) {
      print('month query ${results.length} rows start=$startMs end=$endMs');
    }
    
    return results.map((map) => models.Transaction.fromMap(map)).toList();
  }
  
  /// Sum transactions by type for a specific month
  Future<double> sumByType(int year, int month, String type) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1); // First day of next month
    
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;
    
    if (kDebugMode) {
      print('Summing $type transactions for $year-$month: $startMs to $endMs');
    }
    
    final result = await _db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) as total
      FROM transactions
      WHERE date >= ? AND date < ? AND type = ?
    ''', [startMs, endMs, type]);
    
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
  
  /// Sum transactions by category for a specific month
  Future<List<models.CategorySum>> sumByCategory(
    int year,
    int month, {
    String type = 'expense',
  }) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1); // First day of next month
    
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;
    
    final results = await _db.rawQuery('''
      SELECT 
        c.id as categoryId,
        c.name as categoryName,
        c.colorHex as categoryColor,
        COALESCE(SUM(t.amount), 0) as total,
        COUNT(t.id) as transactionCount
      FROM categories c
      LEFT JOIN transactions t ON c.id = t.categoryId 
        AND t.date >= ? AND t.date < ? AND t.type = ?
      WHERE c.isIncome = ?
      GROUP BY c.id, c.name, c.colorHex
      HAVING total > 0
      ORDER BY total DESC
    ''', [startMs, endMs, type, type == 'income' ? 1 : 0]);
    
    return results.map((map) => models.CategorySum.fromMap(map)).toList();
  }
  
  /// Get transaction count for a specific month
  Future<int> getCountByMonth(int year, int month) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1); // First day of next month
    
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;
    
    final result = await _db.rawQuery('''
      SELECT COUNT(*) as count
      FROM transactions
      WHERE date >= ? AND date < ?
    ''', [startMs, endMs]);
    
    return (result.first['count'] as int?) ?? 0;
  }
  
  /// Get balance trend for last N months
  Future<List<Map<String, dynamic>>> getBalanceTrend(int months) async {
    final now = DateTime.now();
    final results = <Map<String, dynamic>>[];
    
    for (int i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final income = await sumByType(date.year, date.month, 'income');
      final expense = await sumByType(date.year, date.month, 'expense');
      
      results.add({
        'month': date.month,
        'year': date.year,
        'monthName': _getMonthName(date.month),
        'income': income,
        'expense': expense,
        'balance': income - expense,
      });
    }
    
    return results;
  }
  
  /// Get recent transactions (last N)
  Future<List<models.Transaction>> getRecent(int limit) async {
    final results = await _db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );
    
    return results.map((map) => models.Transaction.fromMap(map)).toList();
  }
  
  /// Get transactions by date range
  Future<List<models.Transaction>> getByDateRange(DateTime start, DateTime end) async {
    final results = await _db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
      orderBy: 'date DESC, id DESC',
    );
    
    return results.map((map) => models.Transaction.fromMap(map)).toList();
  }
  
  /// Helper to get month name
  String _getMonthName(int month) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month];
  }
  
  /// Debug method to check transaction count and date ranges
  Future<Map<String, dynamic>> debugTransactionData(int year, int month) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 1);
    final startMs = startDate.millisecondsSinceEpoch;
    final endMs = endDate.millisecondsSinceEpoch;
    
    // Count all transactions
    final totalResult = await _db.rawQuery('SELECT COUNT(*) as count FROM transactions');
    final totalCount = (totalResult.first['count'] as int?) ?? 0;
    
    // Count transactions in date range
    final monthResult = await _db.rawQuery('''
      SELECT COUNT(*) as count FROM transactions WHERE date >= ? AND date < ?
    ''', [startMs, endMs]);
    final monthCount = (monthResult.first['count'] as int?) ?? 0;
    
    // Get some sample transaction dates
    final sampleResult = await _db.rawQuery('''
      SELECT date, amount, type FROM transactions ORDER BY date DESC LIMIT 5
    ''');
    
    return {
      'totalTransactions': totalCount,
      'monthTransactions': monthCount,
      'startMs': startMs,
      'endMs': endMs,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'sampleTransactions': sampleResult,
    };
  }
}