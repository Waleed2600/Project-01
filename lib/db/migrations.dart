import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

/// Database migrations and schema creation for all platforms
class DatabaseMigrations {
  /// Run version 1 migration - create initial tables
  static Future<void> runV1(Database db) async {
    if (kDebugMode) {
      print('Creating database schema v1...');
    }
    
    // Categories table - stores income and expense categories
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        isIncome INTEGER NOT NULL,
        colorHex TEXT
      )
    ''');

    // Transactions table - stores all financial transactions
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('income','expense')),
        categoryId INTEGER NOT NULL,
        date INTEGER NOT NULL,
        note TEXT,
        FOREIGN KEY(categoryId) REFERENCES categories(id) ON DELETE RESTRICT
      )
    ''');

    // Create performance indices
    await db.execute('CREATE INDEX idx_txn_date ON transactions(date)');
    await db.execute('CREATE INDEX idx_txn_category ON transactions(categoryId)');
    
    // Seed default categories
    await _seedDefaultCategories(db);
    
    if (kDebugMode) {
      print('Database schema v1 created successfully');
    }
  }

  /// Seed default categories for first-time setup
  static Future<void> _seedDefaultCategories(Database db) async {
    if (kDebugMode) {
      print('Seeding default categories...');
    }
    
    // Income categories
    await db.insert('categories', {'name': 'Salary', 'isIncome': 1, 'colorHex': '#4CAF50'});
    await db.insert('categories', {'name': 'Freelance', 'isIncome': 1, 'colorHex': '#8BC34A'});
    await db.insert('categories', {'name': 'Investment', 'isIncome': 1, 'colorHex': '#CDDC39'});
    await db.insert('categories', {'name': 'Gift', 'isIncome': 1, 'colorHex': '#FFC107'});
    
    // Expense categories
    await db.insert('categories', {'name': 'Food', 'isIncome': 0, 'colorHex': '#FF5722'});
    await db.insert('categories', {'name': 'Rent', 'isIncome': 0, 'colorHex': '#795548'});
    await db.insert('categories', {'name': 'Transport', 'isIncome': 0, 'colorHex': '#2196F3'});
    await db.insert('categories', {'name': 'Groceries', 'isIncome': 0, 'colorHex': '#FF9800'});
    await db.insert('categories', {'name': 'Utilities', 'isIncome': 0, 'colorHex': '#9C27B0'});
    await db.insert('categories', {'name': 'Entertainment', 'isIncome': 0, 'colorHex': '#E91E63'});
    await db.insert('categories', {'name': 'Health', 'isIncome': 0, 'colorHex': '#F44336'});
    await db.insert('categories', {'name': 'Other', 'isIncome': 0, 'colorHex': '#607D8B'});
    
    if (kDebugMode) {
      print('Default categories seeded successfully');
    }
  }
}