import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_manager/models/models.dart';

// TODO[Waleed]: Implement comprehensive unit tests for Transaction model
void main() {
  group('Transaction Model Tests', () {
    test('should create a valid transaction', () {
      final transaction = Transaction(
        amount: 100.0,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime.now(),
        note: 'Test transaction',
      );

      expect(transaction.amount, 100.0);
      expect(transaction.type, TransactionType.expense);
      expect(transaction.categoryId, 1);
      expect(transaction.note, 'Test transaction');
      expect(transaction.isValid(), true);
    });

    test('should invalidate transaction with zero amount', () {
      final transaction = Transaction(
        amount: 0.0,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime.now(),
      );

      expect(transaction.isValid(), false);
    });

    test('should invalidate transaction with invalid category', () {
      final transaction = Transaction(
        amount: 100.0,
        type: TransactionType.expense,
        categoryId: 0,
        date: DateTime.now(),
      );

      expect(transaction.isValid(), false);
    });

    test('should create transaction from map', () {
      final map = {
        'id': 1,
        'amount': 50.0,
        'type': 1,
        'categoryId': 2,
        'date': DateTime.now().millisecondsSinceEpoch,
        'note': 'From map',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      final transaction = Transaction.fromMap(map);

      expect(transaction.id, 1);
      expect(transaction.amount, 50.0);
      expect(transaction.type, TransactionType.expense);
      expect(transaction.categoryId, 2);
      expect(transaction.note, 'From map');
    });

    test('should convert transaction to map', () {
      final transaction = Transaction(
        id: 1,
        amount: 75.0,
        type: TransactionType.income,
        categoryId: 3,
        date: DateTime.now(),
        note: 'To map',
      );

      final map = transaction.toMap();

      expect(map['id'], 1);
      expect(map['amount'], 75.0);
      expect(map['type'], 0); // TransactionType.income.index
      expect(map['categoryId'], 3);
      expect(map['note'], 'To map');
    });

    test('should copy transaction with updated fields', () {
      final original = Transaction(
        id: 1,
        amount: 100.0,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime.now(),
        note: 'Original',
      );

      final copied = original.copyWith(
        amount: 200.0,
        note: 'Updated',
      );

      expect(copied.id, original.id);
      expect(copied.amount, 200.0);
      expect(copied.type, original.type);
      expect(copied.categoryId, original.categoryId);
      expect(copied.note, 'Updated');
    });
  });

  group('TransactionType Extension Tests', () {
    test('should return correct display name', () {
      expect(TransactionType.income.displayName, 'Income');
      expect(TransactionType.expense.displayName, 'Expense');
    });

    test('should return correct boolean values', () {
      expect(TransactionType.income.isIncome, true);
      expect(TransactionType.income.isExpense, false);
      expect(TransactionType.expense.isIncome, false);
      expect(TransactionType.expense.isExpense, true);
    });
  });
}