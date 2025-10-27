import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode;
import '../storage/storage.dart';
import '../models/models.dart';

/// Repository adapter for transaction data operations using AppStorage interface
/// Provides clean business logic API over the storage abstraction
class StorageTransactionsRepository {

  StorageTransactionsRepository(this._storage);
  final AppStorage _storage;
  
  // Stream controllers for reactive updates
  final StreamController<List<Transaction>> _transactionsController = StreamController<List<Transaction>>.broadcast();
  final StreamController<Map<String, double>> _totalsController = StreamController<Map<String, double>>.broadcast();
  
  // Cache for current month data
  List<Transaction> _currentMonthTransactions = [];
  Map<String, double> _currentMonthTotals = {'income': 0.0, 'expense': 0.0};
  DateTime _cachedMonth = DateTime.now();
  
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
    final txMap = _transactionToMap(transaction);
    final id = await _storage.insertTx(txMap);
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
    if (transaction.id == null) throw ArgumentError('Transaction ID is required for update');
    final txMap = _transactionToMap(transaction);
    final rowsAffected = await _storage.updateTx(transaction.id!, txMap);
    if (rowsAffected > 0) {
      await _refreshCurrentMonthData();
    }
    return rowsAffected;
  }

  Future<int> delete(int id) async {
    final rowsAffected = await _storage.deleteTx(id);
    if (rowsAffected > 0) {
      await _refreshCurrentMonthData();
    }
    return rowsAffected;
  }

  Future<Transaction?> getById(int id) async {
    final txMap = await _storage.getTxById(id);
    return txMap != null ? _mapToTransaction(txMap) : null;
  }

  // Query operations
  Future<List<Transaction>> getTransactionsByMonth(int year, int month, {
    String? type,
    int? categoryId,
    String? search,
  }) async {
    final txMaps = await _storage.listTxByMonth(
      year,
      month,
      type: type,
      categoryId: categoryId,
      search: search,
    );
    return txMaps.map(_mapToTransaction).toList();
  }

  Future<List<Transaction>> getCurrentMonthTransactions({bool forceRefresh = false}) async {
    final now = DateTime.now();
    return await getTransactionsByMonth(now.year, now.month);
  }

  Future<List<Transaction>> getRecentTransactions(int limit) async {
    final txMaps = await _storage.getRecentTx(limit);
    return txMaps.map(_mapToTransaction).toList();
  }

  Future<List<Transaction>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    // For now, get all transactions and filter by date range
    // This could be optimized with specific storage method if needed
    final now = DateTime.now();
    final transactions = await getTransactionsByMonth(now.year, now.month);
    return transactions.where((tx) => 
      tx.date.isAfter(start.subtract(const Duration(days: 1))) &&
      tx.date.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  // Financial calculations
  Future<Map<String, double>> getMonthlyTotals(int year, int month) async {
    final income = await _storage.sumTxByType(year, month, 'income');
    final expense = await _storage.sumTxByType(year, month, 'expense');
    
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
    // For now, calculate category sums manually
    // This could be optimized with specific storage method if needed
    final transactions = await getTransactionsByMonth(year, month, type: type);
    final Map<int, double> categoryTotals = {};
    final Map<int, String> categoryNames = {};
    
    for (final tx in transactions) {
      categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0) + tx.amount;
      categoryNames[tx.categoryId] = 'Category ${tx.categoryId}'; // TODO: Load category name
    }
    
    return categoryTotals.entries.map((entry) => CategorySum(
      categoryId: entry.key,
      categoryName: categoryNames[entry.key] ?? 'Unknown',
      categoryColor: '#607D8B', // Default color
      total: entry.value,
      transactionCount: transactions.where((tx) => tx.categoryId == entry.key).length,
    )).toList();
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
    final txMaps = await _storage.listTxByMonth(now.year, now.month);
    _currentMonthTransactions = txMaps.map(_mapToTransaction).toList();
    
    // Calculate totals
    final income = await _storage.sumTxByType(now.year, now.month, 'income');
    final expense = await _storage.sumTxByType(now.year, now.month, 'expense');
    
    _currentMonthTotals = {
      'income': income,
      'expense': expense,
      'balance': income - expense,
    };
    
    // Notify listeners
    _transactionsController.add(_currentMonthTransactions);
    _totalsController.add(_currentMonthTotals);
  }

  /// Convert Transaction to Map for storage
  Map<String, Object?> _transactionToMap(Transaction transaction) {
    return {
      if (transaction.id != null) 'id': transaction.id,
      'amount': transaction.amount,
      'type': transaction.type == TransactionType.income ? 'income' : 'expense',
      'categoryId': transaction.categoryId,
      'date': transaction.date.millisecondsSinceEpoch,
      'note': transaction.note,
      'createdAt': transaction.createdAt.millisecondsSinceEpoch,
      'updatedAt': transaction.updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Convert Map from storage to Transaction
  Transaction _mapToTransaction(Map<String, Object?> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      categoryId: (map['categoryId'] as num?)?.toInt() ?? 0,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] as num?)?.toInt() ?? 0),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  /// Dispose resources
  void dispose() {
    _transactionsController.close();
    _totalsController.close();
  }
}