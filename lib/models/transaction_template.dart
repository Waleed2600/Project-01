import 'transaction.dart';

/// Template for quick transaction entry
class TransactionTemplate {

  const TransactionTemplate({
    required this.title,
    this.defaultAmount,
    required this.type,
    required this.categoryId,
    this.note,
  });
  final String title;
  final double? defaultAmount;
  final TransactionType type;
  final int categoryId;
  final String? note;

  /// Convenience getter for income type
  bool get isIncome => type == TransactionType.income;

  /// Convenience getter for expense type  
  bool get isExpense => type == TransactionType.expense;

  @override
  String toString() {
    return 'TransactionTemplate(title: $title, amount: $defaultAmount, type: $type, categoryId: $categoryId)';
  }
}