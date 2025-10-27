import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import '../services/services.dart';
import '../models/models.dart';
import '../db/app_database.dart';
import '../repositories/transactions_repository.dart';
import '../repositories/categories_repository.dart';
import '../repositories/goals_repository.dart';

/// App state management with proper SQLite persistence
class AppState extends ChangeNotifier {

  AppState() {
    // Defer initialization until bootstrap is complete
    _loadInitialData();
  }
  // Repositories for SQLite data access
  late final TransactionsRepository _transactionsRepository;
  late final CategoriesRepository _categoriesRepository;
  late final GoalsRepository _goalsRepository;
  bool _repositoriesInitialized = false;
  
  // Theme settings
  String _themeMode = 'system';
  String get themeMode => _themeMode;

  // Currency settings
  String _currency = '\$';
  String get currency => _currency;

  // Budget alert settings
  bool _budgetAlertsEnabled = true;
  bool get budgetAlertsEnabled => _budgetAlertsEnabled;

  double _overallBudgetThreshold = 0.0;
  double get overallBudgetThreshold => _overallBudgetThreshold;

  // Data caches
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  List<Goal> _savingsGoals = [];
  List<Goal> get savingsGoals => _savingsGoals;

  double _totalBalance = 0.0;
  double get totalBalance => _totalBalance;

  // Current month for dashboard
  DateTime _currentMonth = DateTime.now();
  DateTime get currentMonth => _currentMonth;

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Initialize SQLite repositories (called lazily after bootstrap)
  Future<void> _ensureRepositoriesInitialized() async {
    if (_repositoriesInitialized) return;
    
    try {
      // Skip SQLite repositories on Web - use new storage system instead
      if (kIsWeb) {
        _repositoriesInitialized = true;
        if (kDebugMode) {
          print('Repositories skipped on Web - using StorageBootstrap system');
        }
        return;
      }
      
      final database = AppDatabase.instance;
      _transactionsRepository = TransactionsRepository(database);
      _categoriesRepository = CategoriesRepository(database);
      _goalsRepository = GoalsRepository(database);
      
      // Categories are seeded by StorageBootstrap now
      _repositoriesInitialized = true;
      
      if (kDebugMode) {
        print('Repositories initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing repositories: $e');
      }
      rethrow;
    }
  }

  /// Loads initial app data and settings
  Future<void> _loadInitialData() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Load settings
      await _loadSettings();

      // Load data
      await refreshData();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      
      if (kDebugMode) {
        print('Error loading initial data: $e');
      }
    }
  }

  /// Loads user settings from preferences
  Future<void> _loadSettings() async {
    _themeMode = PrefsService.getThemeMode();
    _currency = PrefsService.getCurrency();
    _budgetAlertsEnabled = PrefsService.getBudgetAlertsEnabled();
    _overallBudgetThreshold = PrefsService.getOverallBudgetThreshold();
  }

  /// Refreshes all data from database using SQLite repositories
  Future<void> refreshData() async {
    try {
      // Ensure repositories are initialized first
      await _ensureRepositoriesInitialized();
      
      // Load current month transactions using repository
      final now = DateTime.now();
      _transactions = await _transactionsRepository.getTransactionsByMonth(now.year, now.month);
      
      // Load categories
      _categories = await _categoriesRepository.getAll();
      
      // Load savings goals  
      _savingsGoals = await _goalsRepository.getAll();
      
      // Calculate total balance from current month totals
      final totals = await _transactionsRepository.getCurrentMonthTotals();
      _totalBalance = (totals['income'] ?? 0.0) - (totals['expense'] ?? 0.0);
      
      if (kDebugMode) {
        print('Refreshed data: ${_transactions.length} transactions, ${_categories.length} categories');
      }
      
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error refreshing data: $e');
      }
    }
  }

  /// Changes the current month for dashboard view
  void setCurrentMonth(DateTime month) {
    _currentMonth = month;
    notifyListeners();
  }

  /// Updates theme mode
  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
    await PrefsService.setThemeMode(mode);
    notifyListeners();
  }

  /// Updates currency
  Future<void> setCurrency(String currency) async {
    _currency = currency;
    await PrefsService.setCurrency(currency);
    notifyListeners();
  }

  /// Updates budget alerts enabled state
  Future<void> setBudgetAlertsEnabled(bool enabled) async {
    _budgetAlertsEnabled = enabled;
    await PrefsService.setBudgetAlertsEnabled(enabled);
    notifyListeners();
  }

  /// Updates overall budget threshold
  Future<void> setOverallBudgetThreshold(double threshold) async {
    _overallBudgetThreshold = threshold;
    await PrefsService.setOverallBudgetThreshold(threshold);
    notifyListeners();
  }

  /// Adds a new transaction using SQLite repository
  Future<Transaction> addTransaction(Transaction transaction) async {
    try {
      if (kDebugMode) {
        print('Adding transaction: ${transaction.amount} ${transaction.type} to category ${transaction.categoryId}');
      }
      
      final id = await _transactionsRepository.insert(transaction);
      final savedTransaction = transaction.copyWith(id: id);
      
      await refreshData(); // Refresh to get updated data
      
      if (kDebugMode) {
        print('Transaction saved with ID: $id');
      }
      
      return savedTransaction;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error adding transaction: $e');
      }
      
      rethrow;
    }
  }

  /// Updates a transaction using SQLite repository
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      if (kDebugMode) {
        print('Updating transaction ID: ${transaction.id}');
      }
      
      await _transactionsRepository.update(transaction);
      await refreshData(); // Refresh to get updated data
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error updating transaction: $e');
      }
      
      rethrow;
    }
  }

  /// Deletes a transaction using SQLite repository
  Future<void> deleteTransaction(int id) async {
    try {
      if (kDebugMode) {
        print('Deleting transaction ID: $id');
      }
      
      await _transactionsRepository.delete(id);
      await refreshData(); // Refresh to get updated data
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error deleting transaction: $e');
      }
      
      rethrow;
    }
  }

  /// Adds a new category using SQLite repository
  Future<void> addCategory(Category category) async {
    try {
      await _categoriesRepository.upsert(category);
      _categories = await _categoriesRepository.getAll();
      notifyListeners();
      
      if (kDebugMode) {
        print('Category added: ${category.name}');
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error adding category: $e');
      }
    }
  }

  /// Updates a category using SQLite repository
  Future<void> updateCategory(Category category) async {
    try {
      await _categoriesRepository.upsert(category);
      _categories = await _categoriesRepository.getAll();
      notifyListeners();
      
      if (kDebugMode) {
        print('Category updated: ${category.name}');
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error updating category: $e');
      }
    }
  }

  /// Deletes a category using SQLite repository
  Future<void> deleteCategory(int id) async {
    try {
      final success = await _categoriesRepository.delete(id);
      if (success) {
        _categories = await _categoriesRepository.getAll();
        await refreshData(); // Refresh transactions too
        
        if (kDebugMode) {
          print('Category deleted: $id');
        }
      } else {
        _error = 'Cannot delete category - it has associated transactions';
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      
      if (kDebugMode) {
        print('Error deleting category: $e');
      }
    }
  }

  /// Adds a new savings goal (TODO: Implement with SQLite repository)
  Future<void> addSavingsGoal(Goal goal) async {
    try {
      final id = await _goalsRepository.insert(goal);
      _savingsGoals = await _goalsRepository.getAll();
      notifyListeners();
      
      if (kDebugMode) {
        print('Goal added with ID: $id');
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Updates a savings goal (TODO: Implement with SQLite repository)
  Future<void> updateSavingsGoal(Goal goal) async {
    try {
      await _goalsRepository.update(goal);
      _savingsGoals = await _goalsRepository.getAll();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Deletes a savings goal (TODO: Implement with SQLite repository)
  Future<void> deleteSavingsGoal(int id) async {
    try {
      await _goalsRepository.delete(id);
      _savingsGoals = await _goalsRepository.getAll();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Contributes to a savings goal (TODO: Implement with SQLite repository)
  Future<void> contributeToGoal(int goalId, double amount) async {
    try {
      // For now, get the goal, update it, and save it back
      final goal = await _goalsRepository.getById(goalId);
      if (goal != null) {
        final updatedGoal = goal.copyWith(
          currentAmount: goal.currentAmount + amount,
          updatedAt: DateTime.now(),
        );
        await _goalsRepository.update(updatedGoal);
        _savingsGoals = await _goalsRepository.getAll();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Gets transactions for current month
  List<Transaction> get currentMonthTransactions {
    final startOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final endOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0, 23, 59, 59);
    
    return _transactions.where((transaction) =>
        transaction.date.isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
        transaction.date.isBefore(endOfMonth.add(const Duration(days: 1)))
    ).toList();
  }

  /// Gets monthly totals for current month
  Map<String, double> get currentMonthTotals {
    final monthlyTransactions = currentMonthTransactions;
    double income = 0;
    double expense = 0;
    
    for (final transaction in monthlyTransactions) {
      if (transaction.type.isIncome) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
      }
    }
    
    return {
      'income': income,
      'expense': expense,
    };
  }

  /// Gets current budget alert level
  BudgetAlertLevel get currentBudgetAlertLevel {
    if (!_budgetAlertsEnabled || _overallBudgetThreshold <= 0) {
      return BudgetAlertLevel.none;
    }
    
    final currentExpense = currentMonthTotals['expense'] ?? 0;
    return PrefsService.calculateBudgetAlertLevel(
      currentSpending: currentExpense,
      budgetThreshold: _overallBudgetThreshold,
    );
  }

  /// Clears any error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}