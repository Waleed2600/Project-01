import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart' as models;

// TODO[Waleed]: Implement all database operations, DAOs, migrations, and error handling
class LocalDbService {
  static sqflite.Database? _database;
  static const String _databaseName = 'personal_finance.db';
  static const int _databaseVersion = 1;

  // Table names
  static const String _transactionsTable = 'transactions';
  static const String _categoriesTable = 'categories';
  static const String _savingsGoalsTable = 'savings_goals';

  /// Gets the database instance (singleton pattern)
  static Future<sqflite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the database
  static Future<sqflite.Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    
    return await sqflite.databaseFactory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  /// Creates database tables
  static Future<void> _onCreate(sqflite.Database db, int version) async {
    // Create categories table first (referenced by transactions)
    await db.execute('''
      CREATE TABLE $_categoriesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        isIncome INTEGER NOT NULL,
        icon INTEGER NOT NULL,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE $_transactionsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        type INTEGER NOT NULL,
        categoryId INTEGER NOT NULL,
        date INTEGER NOT NULL,
        note TEXT,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES $_categoriesTable (id) ON DELETE CASCADE
      )
    ''');

    // Create savings goals table
    await db.execute('''
      CREATE TABLE $_savingsGoalsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        currentAmount REAL NOT NULL DEFAULT 0.0,
        dueDate INTEGER NOT NULL,
        completedDate INTEGER,
        description TEXT,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    // Insert default categories
    await _insertDefaultCategories(db);
  }

  /// Handles database upgrades
  static Future<void> _onUpgrade(sqflite.Database db, int oldVersion, int newVersion) async {
    // TODO[Waleed]: Implement database migration logic for future versions
    if (oldVersion < 2) {
      // Future migrations will be added here
    }
  }

  /// Inserts default categories
  static Future<void> _insertDefaultCategories(sqflite.Database db) async {
    final categories = models.Category.defaultCategories;
    final batch = db.batch();
    
    for (final category in categories) {
      batch.insert(_categoriesTable, category.toMap());
    }
    
    await batch.commit();
  }

  // TRANSACTION OPERATIONS

  /// Inserts a new transaction
  static Future<int> insertTransaction(models.Transaction transaction) async {
    final db = await database;
    return await db.insert(_transactionsTable, transaction.toMap());
  }

  /// Gets all transactions with optional filters
  static Future<List<models.Transaction>> getTransactions({
    int? categoryId,
    models.TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    int? offset,
  }) async {
    final db = await database;
    List<dynamic> whereArgs = [];

    // Build WHERE clause
    List<String> conditions = [];
    
    if (categoryId != null) {
      conditions.add('categoryId = ?');
      whereArgs.add(categoryId);
    }
    
    if (type != null) {
      conditions.add('type = ?');
      whereArgs.add(type.index);
    }
    
    if (startDate != null) {
      conditions.add('date >= ?');
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }
    
    if (endDate != null) {
      conditions.add('date <= ?');
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }

    // Build WHERE clause for query

    final maps = await db.query(
      _transactionsTable,
      where: conditions.isNotEmpty ? conditions.join(' AND ') : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'date DESC',
      limit: limit,
      offset: offset,
    );

    return maps.map((map) => models.Transaction.fromMap(map)).toList();
  }

  /// Gets a transaction by ID
  static Future<models.Transaction?> getTransaction(int id) async {
    final db = await database;
    final maps = await db.query(
      _transactionsTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return models.Transaction.fromMap(maps.first);
    }
    return null;
  }

  /// Updates a transaction
  static Future<int> updateTransaction(models.Transaction transaction) async {
    final db = await database;
    return await db.update(
      _transactionsTable,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Deletes a transaction
  static Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete(
      _transactionsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Gets total balance
  static Future<double> getTotalBalance() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(CASE WHEN type = 0 THEN amount ELSE -amount END), 0) as balance
      FROM $_transactionsTable
    ''');
    
    return result.first['balance'] as double;
  }

  /// Gets monthly totals for income and expenses
  static Future<Map<String, double>> getMonthlyTotals(DateTime month) async {
    final db = await database;
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    
    final result = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(CASE WHEN type = 0 THEN amount ELSE 0 END), 0) as income,
        COALESCE(SUM(CASE WHEN type = 1 THEN amount ELSE 0 END), 0) as expense
      FROM $_transactionsTable
      WHERE date >= ? AND date <= ?
    ''', [startOfMonth.millisecondsSinceEpoch, endOfMonth.millisecondsSinceEpoch]);
    
    final row = result.first;
    return {
      'income': row['income'] as double,
      'expense': row['expense'] as double,
    };
  }

  // CATEGORY OPERATIONS

  /// Gets all categories
  static Future<List<models.Category>> getCategories({bool? isIncome}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    
    if (isIncome != null) {
      where = 'isIncome = ?';
      whereArgs = [isIncome ? 1 : 0];
    }
    
    final maps = await db.query(
      _categoriesTable,
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );

    return maps.map((map) => models.Category.fromMap(map)).toList();
  }

  /// Gets a category by ID
  static Future<models.Category?> getCategory(int id) async {
    final db = await database;
    final maps = await db.query(
      _categoriesTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return models.Category.fromMap(maps.first);
    }
    return null;
  }

  /// Inserts a new category
  static Future<int> insertCategory(models.Category category) async {
    final db = await database;
    return await db.insert(_categoriesTable, category.toMap());
  }

  /// Updates a category
  static Future<int> updateCategory(models.Category category) async {
    final db = await database;
    return await db.update(
      _categoriesTable,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  /// Deletes a category (if no transactions reference it)
  static Future<int> deleteCategory(int id) async {
    final db = await database;
    
    // Check if category is used in transactions
    final transactionCount = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_transactionsTable WHERE categoryId = ?',
      [id],
    );
    
    if ((transactionCount.first['count'] as int) > 0) {
      throw Exception('Cannot delete category with existing transactions');
    }
    
    return await db.delete(
      _categoriesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SAVINGS GOALS OPERATIONS

  /// Gets all savings goals
  static Future<List<models.SavingsGoal>> getSavingsGoals() async {
    final db = await database;
    final maps = await db.query(
      _savingsGoalsTable,
      orderBy: 'dueDate ASC',
    );

    return maps.map((map) => models.SavingsGoal.fromMap(map)).toList();
  }

  /// Gets a savings goal by ID
  static Future<models.SavingsGoal?> getSavingsGoal(int id) async {
    final db = await database;
    final maps = await db.query(
      _savingsGoalsTable,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return models.SavingsGoal.fromMap(maps.first);
    }
    return null;
  }

  /// Inserts a new savings goal
  static Future<int> insertSavingsGoal(models.SavingsGoal goal) async {
    final db = await database;
    return await db.insert(_savingsGoalsTable, goal.toMap());
  }

  /// Updates a savings goal
  static Future<int> updateSavingsGoal(models.SavingsGoal goal) async {
    final db = await database;
    return await db.update(
      _savingsGoalsTable,
      goal.toMap(),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  /// Deletes a savings goal
  static Future<int> deleteSavingsGoal(int id) async {
    final db = await database;
    return await db.delete(
      _savingsGoalsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Contributes to a savings goal
  static Future<void> contributeToGoal(int goalId, double amount) async {
    final goal = await getSavingsGoal(goalId);
    if (goal != null) {
      final updatedGoal = goal.copyWith(
        currentAmount: goal.currentAmount + amount,
        completedDate: (goal.currentAmount + amount) >= goal.targetAmount 
            ? DateTime.now() 
            : null,
      );
      await updateSavingsGoal(updatedGoal);
    }
  }

  /// Closes the database connection
  static Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}