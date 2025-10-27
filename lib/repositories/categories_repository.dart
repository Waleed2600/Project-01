import 'dart:async';
import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../db/categories_dao.dart';
import '../models/models.dart';

/// Repository for category data operations with caching
/// Provides clean business logic API over the CategoriesDAO
class CategoriesRepository {

  CategoriesRepository(this._database) {
    _initializeDao();
  }
  final AppDatabase _database;
  late final CategoriesDao _dao;
  
  // Stream controller for reactive updates
  final StreamController<List<Category>> _categoriesController = StreamController<List<Category>>.broadcast();
  
  // Cache for categories
  List<Category> _cachedCategories = [];
  DateTime? _lastCacheUpdate;
  static const Duration _cacheValidDuration = Duration(minutes: 10);
  
  /// Initialize DAO when database is ready
  Future<void> _initializeDao() async {
    final db = await _database.database;
    _dao = CategoriesDao(db);
  }
  
  /// Stream of all categories
  Stream<List<Category>> get categories => _categoriesController.stream;
  
  /// Get cached categories if available and fresh
  List<Category> get cachedCategories => List.unmodifiable(_cachedCategories);

  // Core CRUD operations
  Future<int> upsert(Category category) async {
    await _initializeDao();
    final id = await _dao.upsert(category);
    await _refreshCache();
    return id;
  }

  Future<bool> delete(int id) async {
    await _initializeDao();
    final success = await _dao.deleteIfUnused(id);
    if (success) {
      await _refreshCache();
    }
    return success;
  }

  Future<Category?> getById(int id) async {
    await _initializeDao();
    return await _dao.getById(id);
  }

  // Query operations
  Future<List<Category>> getAll({bool forceRefresh = false}) async {
    await _initializeDao();
    
    // Check if cache is valid and not forced refresh
    if (!forceRefresh && _isCacheValid()) {
      return _cachedCategories;
    }
    
    await _refreshCache();
    return _cachedCategories;
  }

  Future<List<Category>> getByType(String type) async {
    await _initializeDao();
    return await _dao.listAll(type: type);
  }

  Future<List<Category>> getIncomeCategories() async {
    return await getByType('income');
  }

  Future<List<Category>> getExpenseCategories() async {
    return await getByType('expense');
  }

  // Business logic operations
  Future<void> seedDefaultCategories() async {
    await _initializeDao();
    await _dao.seedDefaults();
    await _refreshCache();
  }

  /// Ensure categories are seeded (only if empty)
  Future<void> ensureSeeded() async {
    await _initializeDao();
    final count = await _dao.count();
    if (count == 0) {
      await _dao.seedDefaults();
      await _refreshCache();
    }
  }

  Future<bool> canDeleteCategory(int id) async {
    await _initializeDao();
    // Check if category is used by any transactions
    final transactionCounts = await _dao.getTransactionCounts();
    return (transactionCounts[id] ?? 0) == 0;
  }

  Future<int> reassignTransactions(int fromCategoryId, int toCategoryId) async {
    await _initializeDao();
    return await _dao.reassignTransactions(fromId: fromCategoryId, toId: toCategoryId);
  }

  Future<bool> deleteWithReassignment(int categoryId, int newCategoryId) async {
    await _initializeDao();
    
    // First reassign transactions
    await reassignTransactions(categoryId, newCategoryId);
    
    // Then delete the category
    final success = await _dao.deleteIfUnused(categoryId);
    
    if (success) {
      await _refreshCache();
    }
    
    return success;
  }

  // Utility methods
  Future<Category?> findByName(String name, String type) async {
    final categories = await getByType(type);
    try {
      return categories.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<Category>> searchCategories(String query) async {
    final allCategories = await getAll();
    return allCategories.where((category) =>
      category.name.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<Map<String, List<Category>>> getCategoriesGroupedByType() async {
    final allCategories = await getAll();
    
    final Map<String, List<Category>> grouped = {
      'income': [],
      'expense': [],
    };
    
    for (final category in allCategories) {
      if (category.isIncome) {
        grouped['income']?.add(category);
      } else {
        grouped['expense']?.add(category);
      }
    }
    
    // Sort within each group
    grouped['income']?.sort((a, b) => a.name.compareTo(b.name));
    grouped['expense']?.sort((a, b) => a.name.compareTo(b.name));
    
    return grouped;
  }

  Future<Category> getOrCreateCategory(String name, String type, {String? colorHex, int? iconCodePoint}) async {
    // Try to find existing category
    final existing = await findByName(name, type);
    if (existing != null) {
      return existing;
    }
    
    // Create new category using the actual Category constructor
    final newCategory = Category(
      name: name,
      color: _parseColor(colorHex ?? _getDefaultColorForType(type)),
      isIncome: type == 'income',
      icon: _parseIcon(iconCodePoint ?? _getDefaultIconForType(type)),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    final id = await upsert(newCategory);
    return newCategory.copyWith(id: id);
  }

  // Statistics and analytics
  Future<Map<String, dynamic>> getCategoryStats() async {
    final categories = await getAll();
    final incomeCategories = categories.where((c) => c.isIncome).length;
    final expenseCategories = categories.where((c) => !c.isIncome).length;
    
    return {
      'total': categories.length,
      'income': incomeCategories,
      'expense': expenseCategories,
      'lastUpdate': _lastCacheUpdate,
    };
  }

  /// Check if cached data is still valid
  bool _isCacheValid() {
    if (_lastCacheUpdate == null || _cachedCategories.isEmpty) {
      return false;
    }
    
    final now = DateTime.now();
    return now.difference(_lastCacheUpdate!) < _cacheValidDuration;
  }

  /// Refresh category cache and notify listeners
  Future<void> _refreshCache() async {
    _cachedCategories = await _dao.listAll();
    _lastCacheUpdate = DateTime.now();
    _categoriesController.add(_cachedCategories);
  }

  /// Get default color for category type
  String _getDefaultColorForType(String type) {
    switch (type) {
      case 'income':
        return '#4CAF50'; // Green
      case 'expense':
        return '#F44336'; // Red
      default:
        return '#757575'; // Gray
    }
  }

  /// Get default icon for category type
  int _getDefaultIconForType(String type) {
    switch (type) {
      case 'income':
        return 0xe227; // Icons.attach_money
      case 'expense':
        return 0xe25c; // Icons.shopping_cart
      default:
        return 0xe22c; // Icons.category
    }
  }

  /// Parse color from hex string
  Color _parseColor(String colorHex) {
    try {
      final hex = colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (e) {
      return const Color(0xFF757575); // Default gray
    }
  }

  /// Parse icon from code point
  IconData _parseIcon(int codePoint) {
    return IconData(codePoint, fontFamily: 'MaterialIcons');
  }

  /// Force refresh cache from database
  Future<void> refreshCache() async {
    await _refreshCache();
  }

  /// Clear cache (useful for testing)
  void clearCache() {
    _cachedCategories.clear();
    _lastCacheUpdate = null;
  }

  /// Dispose resources
  void dispose() {
    _categoriesController.close();
  }
}