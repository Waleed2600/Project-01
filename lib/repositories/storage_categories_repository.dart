import 'dart:async';
import 'package:flutter/material.dart';
import '../storage/storage.dart';
import '../models/models.dart';

/// Repository adapter for category data operations using AppStorage interface
/// Provides clean business logic API over the storage abstraction
class StorageCategoriesRepository {

  StorageCategoriesRepository(this._storage);
  final AppStorage _storage;
  
  // Stream controller for reactive updates
  final StreamController<List<Category>> _categoriesController = StreamController<List<Category>>.broadcast();
  
  // Cache for categories
  List<Category> _cachedCategories = [];
  DateTime? _lastCacheUpdate;
  static const Duration _cacheValidDuration = Duration(minutes: 10);
  
  /// Stream of all categories
  Stream<List<Category>> get categories => _categoriesController.stream;
  
  /// Get cached categories if available and fresh
  List<Category> get cachedCategories => List.unmodifiable(_cachedCategories);

  // Core CRUD operations
  Future<int> upsert(Category category) async {
    final catMap = _categoryToMap(category);
    final id = await _storage.upsertCategory(catMap);
    await _refreshCache();
    return id;
  }

  Future<bool> delete(int id) async {
    final rowsAffected = await _storage.deleteCategory(id);
    if (rowsAffected > 0) {
      await _refreshCache();
      return true;
    }
    return false;
  }

  Future<Category?> getById(int id) async {
    final categories = await getAll();
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Query operations
  Future<List<Category>> getAll({bool forceRefresh = false}) async {
    // Check if cache is valid and not forced refresh
    if (!forceRefresh && _isCacheValid()) {
      return _cachedCategories;
    }
    
    await _refreshCache();
    return _cachedCategories;
  }

  Future<List<Category>> getByType(String type) async {
    final catMaps = await _storage.listCategories(type: type);
    return catMaps.map(_mapToCategory).toList();
  }

  Future<List<Category>> getIncomeCategories() async {
    return await getByType('income');
  }

  Future<List<Category>> getExpenseCategories() async {
    return await getByType('expense');
  }

  // Business logic operations
  Future<void> seedDefaultCategories() async {
    await _storage.ensureSeedCategories();
    await _refreshCache();
  }

  /// Ensure categories are seeded (only if empty)
  Future<void> ensureSeeded() async {
    final count = await _storage.getCategoryCount();
    if (count == 0) {
      await _storage.ensureSeedCategories();
      await _refreshCache();
    }
  }

  Future<bool> canDeleteCategory(int id) async {
    // For now, assume category can be deleted if it exists
    // TODO: Check transaction usage when available
    final category = await getById(id);
    return category != null;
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
    final catMaps = await _storage.listCategories();
    _cachedCategories = catMaps.map(_mapToCategory).toList();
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
    // Use constant IconData for release builds
    switch (codePoint) {
      case 0xe227: return Icons.attach_money;
      case 0xe25c: return Icons.shopping_cart;
      case 0xe22c: return Icons.category;
      default: return Icons.category;
    }
  }

  /// Convert Category to Map for storage
  Map<String, Object?> _categoryToMap(Category category) {
    return {
      if (category.id != null) 'id': category.id,
      'name': category.name,
      'color': '#${category.color.value.toRadixString(16).substring(2)}',
      'isIncome': category.isIncome,
      'icon': category.icon.codePoint,
      'createdAt': category.createdAt.millisecondsSinceEpoch,
      'updatedAt': category.updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Convert Map from storage to Category
  Category _mapToCategory(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      color: _parseColor(map['color'] as String? ?? '#757575'),
      isIncome: map['isIncome'] as bool? ?? false,
      icon: _parseIcon((map['icon'] as num?)?.toInt() ?? 0xe22c),
      createdAt: DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
    );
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