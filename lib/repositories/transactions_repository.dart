import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../db/app_database.dart';
import '../db/transactions_dao.dart';
import '../models/models.dart';

/// Repository for transaction data operations with caching and reactive updates
/// Provides clean business logic API over the TransactionsDAO
class TransactionsRepository {

  TransactionsRepository(this._database) {
    _initializeDao();
  }
  final AppDatabase _database;
  late final TransactionsDao _dao;
  
  // Stream controllers for reactive updates
  final StreamController<List<Transaction>> _transactionsController = StreamController<List<Transaction>>.broadcast();
  final StreamController<Map<String, double>> _totalsController = StreamController<Map<String, double>>.broadcast();
  
  // Cache for current month data
  List<Transaction> _currentMonthTransactions = [];
  Map<String, double> _currentMonthTotals = {'income': 0.0, 'expense': 0.0};
  DateTime _cachedMonth = DateTime.now();
  
  /// Initialize DAO when database is ready
  Future<void> _initializeDao() async {
    final db = await _database.database;
    _dao = TransactionsDao(db);
  }
  
  /// Stream of current month transactions
  Stream<List<Transaction>> get currentMonthTransactions => _transactionsController.stream;
  
  /// Stream of current month totals
  Stream<Map<String, double>> get currentMonthTotals => _totalsController.stream;
  
  /// Get current cached transactions
  List<Transaction> get cachedTransactions => List.unmodifiable(_currentMonthTransactions);
  
  /// Get current cached totals
  Map<String, double> get cachedTotals => Map.unmodifiable(_currentMonthTotals);

  // Core CRUD operations
  Future<int> insert(Transaction transaction) async {
    await _initializeDao();
    final id = await _dao.insert(transaction);
    // Notify listeners immediately
    _transactionsController.add(await getCurrentMonthTransactions());
    return id;
  }

  /// Add transaction and return the inserted transaction with ID
  Future<Transaction> add(Transaction transaction) async {
    final id = await insert(transaction);
    final insertedTransaction = transaction.copyWith(id: id);
    
    if (kDebugMode) {
      print('inserted tx id=$id');
    }
    
    return insertedTransaction;
  }

  Future<int> update(Transaction transaction) async {
    await _initializeDao();
    final rowsAffected = await _dao.update(transaction);
    if (rowsAffected > 0) {
      await _refreshCurrentMonthData();
    }
    return rowsAffected;
  }

  Future<int> delete(int id) async {
    await _initializeDao();
    final rowsAffected = await _dao.delete(id);
    if (rowsAffected > 0) {
      await _refreshCurrentMonthData();
    }
    return rowsAffected;
  }

  Future<Transaction?> getById(int id) async {
    await _initializeDao();
    return await _dao.getById(id);
  }

  // Query operations
  Future<List<Transaction>> getTransactionsByMonth(int year, int month, {
    String? type,
    int? categoryId,
    String? search,
  }) async {
    await _initializeDao();
    return await _dao.listByMonth(
      year,
      month,
      type: type,
      categoryId: categoryId,
      search: search,
    );
  }

  Future<List<Transaction>> getCurrentMonthTransactions({bool forceRefresh = false}) async {
    final now = DateTime.now();
    return await getTransactionsByMonth(now.year, now.month);
  }

  Future<List<Transaction>> getRecentTransactions(int limit) async {
    await _initializeDao();
    return await _dao.getRecent(limit);
  }

  Future<List<Transaction>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    await _initializeDao();
    return await _dao.getByDateRange(start, end);
  }

  // Financial calculations
  Future<Map<String, double>> getMonthlyTotals(int year, int month) async {
    await _initializeDao();
    
    final income = await _dao.sumByType(year, month, 'income');
    final expense = await _dao.sumByType(year, month, 'expense');
    
    return {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
  }

  Future<Map<String, double>> getCurrentMonthTotals({bool forceRefresh = false}) async {
    final now = DateTime.now();
    
    if (forceRefresh || 
        _cachedMonth.year != now.year || 
        _cachedMonth.month != now.month) {
      await _refreshCurrentMonthData();
    }
    
    return _currentMonthTotals;
  }

  Future<List<CategorySum>> getCategorySpending(int year, int month, {String type = 'expense'}) async {
    await _initializeDao();
    return await _dao.sumByCategory(year, month, type: type);
  }

  Future<List<Map<String, dynamic>>> getBalanceTrend(int months) async {
    await _initializeDao();
    return await _dao.getBalanceTrend(months);
  }

  // Utility methods
  Future<Map<String, dynamic>> getMonthlyStats(int year, int month) async {
    final totals = await getMonthlyTotals(year, month);
    final transactions = await getTransactionsByMonth(year, month);
    final categorySpending = await getCategorySpending(year, month);

    // Find top spending category
    final topCategory = categorySpending.isNotEmpty
        ? categorySpending.reduce((a, b) => a.total > b.total ? a : b)
        : null;

    return {
      'totalIncome': totals['income']!,
      'totalExpense': totals['expense']!,
      'netIncome': totals['balance']!,
      'transactionCount': transactions.length,
      'categoryCount': categorySpending.length,
      'topSpendingCategory': topCategory,
      'avgTransactionAmount': transactions.isNotEmpty ? totals['expense']! / transactions.length : 0.0,
    };
  }

  Future<List<Transaction>> getTopTransactions(
    int year,
    int month, {
    int limit = 5,
    String sortBy = 'amount', // 'amount' or 'date'
  }) async {
    final transactions = await getTransactionsByMonth(year, month);
    
    // Sort transactions
    if (sortBy == 'amount') {
      transactions.sort((a, b) => b.amount.compareTo(a.amount));
    } else {
      transactions.sort((a, b) => b.date.compareTo(a.date));
    }

    return transactions.take(limit).toList();
  }

  /// Refresh current month data and notify listeners
  Future<void> _refreshCurrentMonthData() async {
    final now = DateTime.now();
    _cachedMonth = now;
    
    // Get transactions
    _currentMonthTransactions = await _dao.listByMonth(now.year, now.month);
    
    // Calculate totals
    final income = await _dao.sumByType(now.year, now.month, 'income');
    final expense = await _dao.sumByType(now.year, now.month, 'expense');
    
    _currentMonthTotals = {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
    
    // Notify listeners
    _transactionsController.add(_currentMonthTransactions);
    _totalsController.add(_currentMonthTotals);
  }

  /// Dispose resources
  void dispose() {
    _transactionsController.close();
    _totalsController.close();
  }
}