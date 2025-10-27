import '../models/transaction_template.dart';
import '../models/transaction.dart';

/// Predefined transaction templates for quick entry
class Templates {
  static const List<TransactionTemplate> all = [
    // Expense templates
    TransactionTemplate(
      title: 'Rent',
      defaultAmount: 1000.0,
      type: TransactionType.expense,
      categoryId: 5, // Rent category ID from seeded data
      note: 'Monthly rent payment',
    ),
    TransactionTemplate(
      title: 'Groceries',
      defaultAmount: 60.0,
      type: TransactionType.expense,
      categoryId: 7, // Groceries category ID from seeded data
    ),
    TransactionTemplate(
      title: 'Transport',
      defaultAmount: 20.0,
      type: TransactionType.expense,
      categoryId: 6, // Transport category ID from seeded data
    ),
    TransactionTemplate(
      title: 'Lunch',
      defaultAmount: 12.0,
      type: TransactionType.expense,
      categoryId: 4, // Food category ID from seeded data
    ),
    
    // Income templates
    TransactionTemplate(
      title: 'Salary',
      defaultAmount: 2500.0,
      type: TransactionType.income,
      categoryId: 1, // Salary category ID from seeded data
      note: 'Monthly salary',
    ),
    TransactionTemplate(
      title: 'Gift',
      defaultAmount: 50.0,
      type: TransactionType.income,
      categoryId: 3, // Gift category ID from seeded data
    ),
  ];

  /// Get templates by type
  static List<TransactionTemplate> byType(TransactionType type) {
    return all.where((template) => template.type == type).toList();
  }

  /// Get expense templates
  static List<TransactionTemplate> get expenses => byType(TransactionType.expense);

  /// Get income templates
  static List<TransactionTemplate> get income => byType(TransactionType.income);
}