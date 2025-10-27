import '../storage/storage_bootstrap.dart';
import '../storage/storage.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/goal.dart';

/// Adapter that provides repository interface over the new storage system
/// Temporary bridge until repositories are fully updated
class StorageRepositoryAdapter {
  static AppStorage get _storage => StorageBootstrap.instance;

  // Transaction methods
  static Future<List<Transaction>> getTransactionsByMonth(int year, int month) async {
    final maps = await _storage.listTxByMonth(year, month);
    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  static Future<int> insertTransaction(Transaction transaction) async {
    return await _storage.insertTx(transaction.toMap());
  }

  static Future<void> updateTransaction(Transaction transaction) async {
    await _storage.updateTx(transaction.id!, transaction.toMap());
  }

  static Future<void> deleteTransaction(int id) async {
    await _storage.deleteTx(id);
  }

  static Future<List<Transaction>> getRecentTransactions(int limit) async {
    final maps = await _storage.getRecentTx(limit);
    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  static Future<Transaction?> getTransactionById(int id) async {
    final map = await _storage.getTxById(id);
    return map != null ? Transaction.fromMap(map) : null;
  }

  // Category methods
  static Future<List<Category>> getAllCategories() async {
    final maps = await _storage.listCategories();
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  static Future<List<Category>> getCategoriesByType(bool isIncome) async {
    final maps = await _storage.listCategories(type: isIncome ? 'income' : 'expense');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  static Future<int> insertCategory(Category category) async {
    return await _storage.upsertCategory(category.toMap());
  }

  static Future<void> updateCategory(Category category) async {
    await _storage.upsertCategory(category.toMap());
  }

  static Future<void> deleteCategory(int id) async {
    await _storage.deleteCategory(id);
  }

  // Goal methods
  static Future<List<Goal>> getAllGoals() async {
    final maps = await _storage.listGoals();
    return maps.map((map) => Goal.fromMap(map)).toList();
  }

  static Future<int> insertGoal(Goal goal) async {
    return await _storage.insertGoal(goal.toMap());
  }

  static Future<void> updateGoal(Goal goal) async {
    await _storage.updateGoal(goal.id!, goal.toMap());
  }

  static Future<void> deleteGoal(int id) async {
    await _storage.deleteGoal(id);
  }

  // Utility methods
  static Future<void> ensureCategoriesSeeded() async {
    await _storage.ensureSeedCategories();
  }

  // Summary methods
  static Future<double> getMonthlyIncomeSum(int year, int month) async {
    return await _storage.sumTxByType(year, month, 'income');
  }

  static Future<double> getMonthlyExpenseSum(int year, int month) async {
    return await _storage.sumTxByType(year, month, 'expense');
  }
}