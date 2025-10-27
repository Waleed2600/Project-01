import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_manager/db/app_database.dart';
import 'package:personal_finance_manager/db/transactions_dao.dart';
import 'package:personal_finance_manager/models/transaction.dart' as models;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  group('Transaction Persistence Tests', () {
    late AppDatabase database;
    late TransactionsDao transactionsDao;
    
    setUpAll(() {
      // Initialize sqflite for tests
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });
    
    setUp(() async {
      // Create a temporary database for each test
      database = AppDatabase.instance;
      final db = await database.database;
      transactionsDao = TransactionsDao(db);
      
      // Clear any existing data
      await db.delete('transactions');
    });
    
    test('should save and retrieve transactions with correct dates', () async {
      // Arrange
      final now = DateTime.now();
      final transaction = models.Transaction(
        amount: 25.50,
        type: models.TransactionType.expense,
        categoryId: 1,
        date: now,
        note: 'Test transaction',
      );
      
      // Act - Insert transaction
      final id = await transactionsDao.insert(transaction);
      
      // Assert transaction was saved
      expect(id, greaterThan(0));
      
      // Act - Retrieve transaction
      final savedTransaction = await transactionsDao.getById(id);
      
      // Assert
      expect(savedTransaction, isNotNull);
      expect(savedTransaction!.amount, equals(25.50));
      expect(savedTransaction.type, equals(models.TransactionType.expense));
      expect(savedTransaction.categoryId, equals(1));
      expect(savedTransaction.note, equals('Test transaction'));
      
      // Check date is stored and retrieved correctly (within 1 second tolerance)
      final dateDifference = savedTransaction.date.difference(now).inSeconds.abs();
      expect(dateDifference, lessThan(1));
    });
    
    test('should query transactions by month correctly', () async {
      final october2025 = DateTime(2025, 10, 15, 14, 30); // October 15, 2025
      final november2025 = DateTime(2025, 11, 5, 10, 0);  // November 5, 2025
      
      // Insert transactions in different months
      await transactionsDao.insert(models.Transaction(
        amount: 100.0,
        type: models.TransactionType.expense,
        categoryId: 1,
        date: october2025,
        note: 'October transaction',
      ));
      
      await transactionsDao.insert(models.Transaction(
        amount: 200.0,
        type: models.TransactionType.income,
        categoryId: 2,
        date: november2025,
        note: 'November transaction',
      ));
      
      // Query October transactions
      final octoberTransactions = await transactionsDao.listByMonth(2025, 10);
      expect(octoberTransactions.length, equals(1));
      expect(octoberTransactions.first.note, equals('October transaction'));
      
      // Query November transactions
      final novemberTransactions = await transactionsDao.listByMonth(2025, 11);
      expect(novemberTransactions.length, equals(1));
      expect(novemberTransactions.first.note, equals('November transaction'));
    });
    
    test('should calculate monthly totals correctly', () async {
      final october2025 = DateTime(2025, 10, 15);
      
      // Insert multiple transactions
      await transactionsDao.insert(models.Transaction(
        amount: 1000.0,
        type: models.TransactionType.income,
        categoryId: 1,
        date: october2025,
        note: 'Salary',
      ));
      
      await transactionsDao.insert(models.Transaction(
        amount: 200.0,
        type: models.TransactionType.expense,
        categoryId: 2,
        date: october2025,
        note: 'Groceries',
      ));
      
      await transactionsDao.insert(models.Transaction(
        amount: 50.0,
        type: models.TransactionType.expense,
        categoryId: 3,
        date: october2025,
        note: 'Gas',
      ));
      
      // Test income sum
      final incomeTotal = await transactionsDao.sumByType(2025, 10, 'income');
      expect(incomeTotal, equals(1000.0));
      
      // Test expense sum
      final expenseTotal = await transactionsDao.sumByType(2025, 10, 'expense');
      expect(expenseTotal, equals(250.0));
    });
    
    test('should debug transaction data correctly', () async {
      final now = DateTime.now();
      
      // Insert a test transaction
      await transactionsDao.insert(models.Transaction(
        amount: 42.0,
        type: models.TransactionType.expense,
        categoryId: 1,
        date: now,
        note: 'Debug test',
      ));
      
      // Get debug data
      final debugData = await transactionsDao.debugTransactionData(now.year, now.month);
      
      // Assert debug data structure
      expect(debugData['totalTransactions'], equals(1));
      expect(debugData['monthTransactions'], equals(1));
      expect(debugData['startMs'], isA<int>());
      expect(debugData['endMs'], isA<int>());
      expect(debugData['sampleTransactions'], isA<List>());
      expect(debugData['sampleTransactions'].length, equals(1));
    });
  });
}