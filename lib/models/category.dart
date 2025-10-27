import 'package:flutter/material.dart';

// TODO[Waleed]: Implement database operations and category management logic
class Category {

  /// Creates category from SQLite database Map
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      color: map['colorHex'] != null 
          ? Color(int.parse(map['colorHex'].substring(1), radix: 16))
          : Color(map['color'] ?? Colors.blue.value),
      isIncome: (map['isIncome'] ?? 0) == 1,
      icon: IconData(map['icon'] ?? 0xe22c, fontFamily: 'MaterialIcons'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Category({
    this.id,
    required this.name,
    required this.color,
    required this.isIncome,
    required this.icon,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Color as hex string for easier storage and transfer
  String get colorHex => '#${color.value.toRadixString(16).padLeft(8, '0')}';
  final int? id;
  final String name;
  final Color color;
  final bool isIncome;
  final IconData icon;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Creates a copy of this category with the given fields replaced
  Category copyWith({
    int? id,
    String? name,
    Color? color,
    bool? isIncome,
    IconData? icon,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      isIncome: isIncome ?? this.isIncome,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Converts category to Map for SQLite database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorHex': colorHex,
      'isIncome': isIncome ? 1 : 0,
      'icon': icon.codePoint,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Converts category to Map without id for insertion
  Map<String, dynamic> toInsertMap() {
    final map = toMap();
    map.remove('id');
    return map;
  }

  /// Validates category data
  bool isValid() {
    return name.trim().isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.id == id &&
        other.name == name &&
        other.color == color &&
        other.isIncome == isIncome &&
        other.icon == icon;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        color.hashCode ^
        isIncome.hashCode ^
        icon.hashCode;
  }

  @override
  String toString() {
    return 'Category(id: $id, name: $name, color: $color, isIncome: $isIncome, icon: $icon)';
  }

  /// Default expense categories
  static List<Category> get defaultExpenseCategories => [
        Category(
          id: 1,
          name: 'Food & Dining',
          color: Colors.orange,
          isIncome: false,
          icon: Icons.restaurant,
        ),
        Category(
          id: 2,
          name: 'Transportation',
          color: Colors.blue,
          isIncome: false,
          icon: Icons.directions_car,
        ),
        Category(
          id: 3,
          name: 'Entertainment',
          color: Colors.purple,
          isIncome: false,
          icon: Icons.movie,
        ),
        Category(
          id: 4,
          name: 'Utilities',
          color: Colors.red,
          isIncome: false,
          icon: Icons.flash_on,
        ),
        Category(
          id: 5,
          name: 'Rent/Housing',
          color: Colors.brown,
          isIncome: false,
          icon: Icons.home,
        ),
        Category(
          id: 6,
          name: 'Healthcare',
          color: Colors.pink,
          isIncome: false,
          icon: Icons.local_hospital,
        ),
        Category(
          id: 7,
          name: 'Shopping',
          color: Colors.green,
          isIncome: false,
          icon: Icons.shopping_bag,
        ),
        Category(
          id: 8,
          name: 'Other Expenses',
          color: Colors.grey,
          isIncome: false,
          icon: Icons.more_horiz,
        ),
      ];

  /// Default income categories
  static List<Category> get defaultIncomeCategories => [
        Category(
          id: 9,
          name: 'Salary',
          color: Colors.green,
          isIncome: true,
          icon: Icons.work,
        ),
        Category(
          id: 10,
          name: 'Freelance',
          color: Colors.teal,
          isIncome: true,
          icon: Icons.computer,
        ),
        Category(
          id: 11,
          name: 'Investment',
          color: Colors.indigo,
          isIncome: true,
          icon: Icons.trending_up,
        ),
        Category(
          id: 12,
          name: 'Gift/Bonus',
          color: Colors.amber,
          isIncome: true,
          icon: Icons.card_giftcard,
        ),
        Category(
          id: 13,
          name: 'Other Income',
          color: Colors.lightGreen,
          isIncome: true,
          icon: Icons.attach_money,
        ),
      ];

  /// All default categories
  static List<Category> get defaultCategories => [
        ...defaultExpenseCategories,
        ...defaultIncomeCategories,
      ];
}