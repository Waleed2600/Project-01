import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/models.dart' as models;
import '../repositories/transactions_repository.dart';
import '../repositories/categories_repository.dart';
import '../repositories/goals_repository.dart';
import 'prefs_service.dart';

/// Service for exporting data to CSV files
class ExportService {
  
  ExportService(this._transactionsRepo, this._categoriesRepo, this._goalsRepo);
  final TransactionsRepository _transactionsRepo;
  final CategoriesRepository _categoriesRepo;
  final GoalsRepository _goalsRepo;
  static const String _csvDirectory = 'ExpenseTracker_Exports';
  
  /// Export transactions for a given date range to CSV
  Future<File> exportTransactionsToCSV({
    required DateTime startDate,
    required DateTime endDate,
    String? filename,
    List<int>? categoryIds,
    String? transactionType,
  }) async {
    // Get transactions in date range
    final transactions = await _transactionsRepo.getTransactionsByDateRange(startDate, endDate);
    
    // Filter by category and type if specified
    final filteredTransactions = transactions.where((transaction) {
      if (categoryIds != null && !categoryIds.contains(transaction.categoryId)) {
        return false;
      }
      if (transactionType != null && transaction.type != transactionType) {
        return false;
      }
      return true;
    }).toList();

    // Get categories for lookup
    final categories = await _categoriesRepo.getAll();
    final categoryMap = {for (var cat in categories) cat.id: cat};

    // Prepare CSV data
    final List<List<String>> csvData = [
      // Header row
      [
        'Date',
        'Description',
        'Amount',
        'Type',
        'Category Name',
        'Category Color',
        'Notes',
        'Created At',
      ],
    ];

    // Add transaction rows
    final dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    
    for (final transaction in filteredTransactions) {
      final category = categoryMap[transaction.categoryId];
      csvData.add([
        transaction.date.toIso8601String().split('T')[0], // Date only
        '', // description not available in this model
        transaction.amount.toString(),
        transaction.type.toString(),
        category?.name ?? 'Unknown',
        category?.color.toString() ?? '',
        transaction.note ?? '',
        dateTimeFormat.format(transaction.createdAt),
      ]);
    }

    // Convert to CSV string and save
    final csvString = const ListToCsvConverter().convert(csvData);
    final fileName = filename ?? _generateTransactionsCsvFileName(startDate, endDate);
    
    return await _saveToFile(content: csvString, fileName: fileName);
  }

  /// Export transactions for a specific month to CSV
  Future<File> exportMonthlyTransactions({
    required int year,
    required int month,
    String? filename,
  }) async {
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59); // Last day of month
    
    final defaultFilename = 'transactions_${year}_${month.toString().padLeft(2, '0')}.csv';
    
    return exportTransactionsToCSV(
      startDate: startDate,
      endDate: endDate,
      filename: filename ?? defaultFilename,
    );
  }

  /// Export spending summary by category to CSV
  Future<File> exportCategorySpendingSummary({
    required int year,
    required int month,
    String? filename,
  }) async {
    // Get category spending data
    final categorySums = await _transactionsRepo.getCategorySpending(year, month);

    // Prepare CSV data
    final List<List<String>> csvData = [
      // Header row
      [
        'Category Name',
        'Category Color',
        'Total Amount',
        'Transaction Count',
        'Average Transaction',
      ],
    ];

    // Add category rows
    for (final sum in categorySums) {
      final avgTransaction = sum.transactionCount > 0 
          ? (sum.total / sum.transactionCount).toStringAsFixed(2)
          : '0.00';
      
      csvData.add([
        sum.categoryName,
        sum.categoryColor,
        sum.total.toStringAsFixed(2),
        sum.transactionCount.toString(),
        avgTransaction,
      ]);
    }

    // Convert to CSV string and save
    final csvString = const ListToCsvConverter().convert(csvData);
    final fileName = filename ?? 'category_summary_${year}_${month.toString().padLeft(2, '0')}.csv';
    
    return await _saveToFile(content: csvString, fileName: fileName);
  }

  /// Export budget report with actuals vs. budgets
  Future<File> exportBudgetReport({
    required int year,
    required int month,
    String? filename,
  }) async {
    // Get category spending data
    final categorySums = await _transactionsRepo.getCategorySpending(year, month);
    final categories = await _categoriesRepo.getAll();

    // Prepare CSV data
    final List<List<String>> csvData = [
      // Header row
      [
        'Category Name',
        'Budget Amount',
        'Actual Spent',
        'Difference',
        'Percentage Used',
        'Status',
      ],
    ];

    // Add category budget rows
    for (final category in categories) {
      final categoryId = category.id;
      if (categoryId == null) continue;

      final budgetAmount = PrefsService.getCategoryBudgetThreshold(categoryId);
      final categorySum = categorySums.firstWhere(
        (sum) => sum.categoryId == categoryId,
        orElse: () => models.CategorySum(
          categoryId: categoryId,
          categoryName: category.name,
          categoryColor: category.color.toString(),
          total: 0.0,
          transactionCount: 0,
        ),
      );

      final difference = budgetAmount - categorySum.total;
      final percentageUsed = budgetAmount > 0 
          ? ((categorySum.total / budgetAmount) * 100).toStringAsFixed(1)
          : '0.0';
      
      String status;
      if (budgetAmount <= 0) {
        status = 'No Budget Set';
      } else if (categorySum.total > budgetAmount) {
        status = 'Over Budget';
      } else if (categorySum.total >= budgetAmount * 0.9) {
        status = 'Near Limit';
      } else {
        status = 'Within Budget';
      }

      csvData.add([
        category.name,
        budgetAmount.toStringAsFixed(2),
        categorySum.total.toStringAsFixed(2),
        difference.toStringAsFixed(2),
        '$percentageUsed%',
        status,
      ]);
    }

    // Convert to CSV string and save
    final csvString = const ListToCsvConverter().convert(csvData);
    final fileName = filename ?? 'budget_report_${year}_${month.toString().padLeft(2, '0')}.csv';
    
    return await _saveToFile(content: csvString, fileName: fileName);
  }

  /// Export savings goals to CSV file
  Future<File> exportSavingsGoalsCSV({String? filename}) async {
    // Get all savings goals
    final goals = await _goalsRepo.getAll();

    // Prepare CSV data
    final List<List<String>> csvData = [
      // Header row
      [
        'Name',
        'Target Amount',
        'Current Amount',
        'Progress %',
        'Due Date',
        'Days Left',
        'Description',
        'Created At',
      ],
    ];

    // Add goals data
    final dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    
    for (final goal in goals) {
      csvData.add([
        goal.name,
        goal.targetAmount.toStringAsFixed(2),
        goal.currentAmount.toStringAsFixed(2),
        goal.progressPercentage.toStringAsFixed(1),
        goal.dueDate?.toIso8601String().split('T')[0] ?? '',
        goal.daysUntilDue?.toString() ?? '',
        '', // description not available in this model
        dateTimeFormat.format(goal.createdAt),
      ]);
    }

    // Convert to CSV string and save
    final csvString = const ListToCsvConverter().convert(csvData);
    final fileName = filename ?? _generateSavingsGoalsCsvFileName();
    
    return await _saveToFile(content: csvString, fileName: fileName);
  }

  /// Saves content to a file and returns the file
  Future<File> _saveToFile({
    required String content,
    required String fileName,
  }) async {
    try {
      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${directory.path}/$_csvDirectory');
      
      // Create export directory if it doesn't exist
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      // Create the file
      final file = File('${exportDir.path}/$fileName');
      await file.writeAsString(content);

      return file;
    } catch (e) {
      throw Exception('Failed to save file: $e');
    }
  }

  /// Generates filename for transactions CSV export
  static String _generateTransactionsCsvFileName(DateTime? startDate, DateTime? endDate) {
    final now = DateTime.now();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(now);
    
    String dateRange = '';
    if (startDate != null && endDate != null) {
      final start = DateFormat('yyyyMMdd').format(startDate);
      final end = DateFormat('yyyyMMdd').format(endDate);
      dateRange = '_${start}_to_$end';
    } else if (startDate != null) {
      dateRange = '_from_${DateFormat('yyyyMMdd').format(startDate)}';
    } else if (endDate != null) {
      dateRange = '_until_${DateFormat('yyyyMMdd').format(endDate)}';
    }
    
    return 'transactions${dateRange}_$timestamp.csv';
  }

  /// Generates filename for savings goals CSV export
  static String _generateSavingsGoalsCsvFileName() {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'savings_goals_$timestamp.csv';
  }

  /// Generates filename for categories CSV export
  static String _generateCategoriesCsvFileName() {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'categories_$timestamp.csv';
  }

  /// Generates filename for monthly report CSV export
  static String _generateMonthlyReportCsvFileName(DateTime month) {
    final monthYear = DateFormat('yyyy_MM').format(month);
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'monthly_report_${monthYear}_$timestamp.csv';
  }

  /// Gets list of previously exported files
  static Future<List<File>> getExportedFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${directory.path}/$_csvDirectory');
      
      if (!await exportDir.exists()) {
        return [];
      }

      final files = await exportDir.list().toList();
      return files
          .whereType<File>()
          .where((file) => file.path.endsWith('.csv'))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Deletes an exported file
  static Future<bool> deleteExportedFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Gets the size of an exported file in bytes
  static Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// Formats file size in human-readable format
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}