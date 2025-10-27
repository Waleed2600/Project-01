import '../repositories/transactions_repository.dart';
import '../repositories/categories_repository.dart';
import '../services/prefs_service.dart';
import '../models/models.dart' as models;

/// Service for budget management and threshold alerts
class BudgetService {
  
  BudgetService(this._transactionsRepo, this._categoriesRepo);
  final TransactionsRepository _transactionsRepo;
  final CategoriesRepository _categoriesRepo;
  
  /// Check if overall spending is over threshold for given month
  Future<bool> isOverThreshold({
    required int year,
    required int month,
  }) async {
    final overallBudget = PrefsService.getOverallBudgetThreshold();
    if (overallBudget <= 0) return false;
    
    final totals = await _transactionsRepo.getMonthlyTotals(year, month);
    final currentSpending = totals['expense'] ?? 0.0;
    final projectedSpending = _calculateProjectedSpending(currentSpending, year, month);
    
    return projectedSpending > overallBudget;
  }
  
  /// Get categories that are over their budget thresholds
  Future<List<int>> overCategories({
    required int year,
    required int month,
  }) async {
    final categories = await _categoriesRepo.getAll();
    final overCategories = <int>[];
    
    for (final category in categories) {
      final categoryId = category.id;
      if (categoryId == null) continue;
      
      final budget = PrefsService.getCategoryBudgetThreshold(categoryId);
      if (budget <= 0) continue;
      
      final categorySums = await _transactionsRepo.getCategorySpending(year, month);
      final categorySum = categorySums.firstWhere(
        (sum) => sum.categoryId == categoryId,
        orElse: () => models.CategorySum(
          categoryId: categoryId,
          categoryName: '',
          categoryColor: '',
          total: 0.0,
          transactionCount: 0,
        ),
      );
      
      final projectedSpending = _calculateProjectedSpending(categorySum.total, year, month);
      
      if (projectedSpending > budget) {
        overCategories.add(categoryId);
      }
    }
    
    return overCategories;
  }
  
  /// Get budget alert level for overall spending
  Future<BudgetAlertLevel> getOverallAlertLevel({
    required int year,
    required int month,
  }) async {
    final overallBudget = PrefsService.getOverallBudgetThreshold();
    if (overallBudget <= 0) return BudgetAlertLevel.none;
    
    final currentSpending = await _db.transactionsDao.sumByType(year, month, 'expense');
    final projectedSpending = _calculateProjectedSpending(currentSpending, year, month);
    
    return PrefsService.calculateBudgetAlertLevel(
      currentSpending: projectedSpending,
      budgetThreshold: overallBudget,
    );
  }
  
  /// Get budget alert level for specific category
  Future<BudgetAlertLevel> getCategoryAlertLevel({
    required int categoryId,
    required int year,
    required int month,
  }) async {
    final categoryBudget = PrefsService.getCategoryBudgetThreshold(categoryId);
    if (categoryBudget <= 0) return BudgetAlertLevel.none;
    
    final categorySums = await _db.transactionsDao.sumByCategory(year, month);
    final categorySum = categorySums.firstWhere(
      (sum) => sum.categoryId == categoryId,
      orElse: () => models.CategorySum(
        categoryId: categoryId,
        categoryName: '',
        categoryColor: '',
        total: 0.0,
        transactionCount: 0,
      ),
    );
    
    final projectedSpending = _calculateProjectedSpending(categorySum.total, year, month);
    
    return PrefsService.calculateBudgetAlertLevel(
      currentSpending: projectedSpending,
      budgetThreshold: categoryBudget,
    );
  }
  
  /// Get budget status for all categories
  Future<Map<int, BudgetAlertLevel>> getAllCategoryAlertLevels({
    required int year,
    required int month,
  }) async {
    final categories = await _db.categoriesDao.listAll();
    final alertLevels = <int, BudgetAlertLevel>{};
    
    final categorySums = await _db.transactionsDao.sumByCategory(year, month);
    final categoryMap = {for (var sum in categorySums) sum.categoryId: sum};
    
    for (final category in categories) {
      final categoryId = category.id;
      if (categoryId == null) continue;
      
      final budget = PrefsService.getCategoryBudgetThreshold(categoryId);
      
      if (budget <= 0) {
        alertLevels[categoryId] = BudgetAlertLevel.none;
        continue;
      }
      
      final categorySum = categoryMap[categoryId];
      final currentSpending = categorySum?.total ?? 0.0;
      final projectedSpending = _calculateProjectedSpending(currentSpending, year, month);
      
      alertLevels[categoryId] = PrefsService.calculateBudgetAlertLevel(
        currentSpending: projectedSpending,
        budgetThreshold: budget,
      );
    }
    
    return alertLevels;
  }
  
  /// Calculate projected spending based on current spending and days elapsed
  double _calculateProjectedSpending(double currentSpending, int year, int month) {
    if (currentSpending <= 0) return 0.0;
    
    final now = DateTime.now();
    final monthStart = DateTime(year, month, PrefsService.getStartOfMonthDay());
    final monthEnd = DateTime(year, month + 1, PrefsService.getStartOfMonthDay()).subtract(const Duration(days: 1));
    
    // If we're not in the target month, return current spending as-is
    if (now.isBefore(monthStart) || now.isAfter(monthEnd)) {
      return currentSpending;
    }
    
    final totalDaysInMonth = monthEnd.difference(monthStart).inDays + 1;
    final elapsedDays = now.difference(monthStart).inDays + 1;
    
    // Avoid division by zero and ensure we have at least 1 day elapsed
    if (elapsedDays <= 0) return currentSpending;
    
    // Calculate daily average and project for full month
    final dailyAverage = currentSpending / elapsedDays;
    final projectedSpending = dailyAverage * totalDaysInMonth;
    
    // Return the higher of current spending or projected spending
    // This ensures we don't underestimate if someone frontloads their spending
    return projectedSpending.clamp(currentSpending, double.infinity);
  }
  
  /// Get budget summary for dashboard
  Future<Map<String, dynamic>> getBudgetSummary({
    required int year,
    required int month,
  }) async {
    final overallBudget = PrefsService.getOverallBudgetThreshold();
    final currentSpending = await _db.transactionsDao.sumByType(year, month, 'expense');
    final projectedSpending = _calculateProjectedSpending(currentSpending, year, month);
    
    final overallAlertLevel = await getOverallAlertLevel(year: year, month: month);
    final overCategories = await this.overCategories(year: year, month: month);
    final categoryAlertLevels = await getAllCategoryAlertLevels(year: year, month: month);
    
    return {
      'overallBudget': overallBudget,
      'currentSpending': currentSpending,
      'projectedSpending': projectedSpending,
      'remainingBudget': (overallBudget - currentSpending).clamp(0.0, double.infinity),
      'overallAlertLevel': overallAlertLevel,
      'isOverThreshold': await isOverThreshold(year: year, month: month),
      'overCategoriesCount': overCategories.length,
      'categoryAlertLevels': categoryAlertLevels,
      'spendingPercentage': overallBudget > 0 ? (currentSpending / overallBudget) : 0.0,
      'projectedPercentage': overallBudget > 0 ? (projectedSpending / overallBudget) : 0.0,
    };
  }
  
  /// Get recommendations based on spending patterns
  Future<List<String>> getBudgetRecommendations({
    required int year,
    required int month,
  }) async {
    final recommendations = <String>[];
    final summary = await getBudgetSummary(year: year, month: month);
    
    final overallAlertLevel = summary['overallAlertLevel'] as BudgetAlertLevel;
    final projectedPercentage = summary['projectedPercentage'] as double;
    final overCategoriesCount = summary['overCategoriesCount'] as int;
    
    // Overall budget recommendations
    if (overallAlertLevel == BudgetAlertLevel.exceeded) {
      recommendations.add('You have exceeded your monthly budget. Consider reviewing your spending habits.');
    } else if (overallAlertLevel == BudgetAlertLevel.critical) {
      recommendations.add('You\'re close to exceeding your budget. Try to limit spending for the rest of the month.');
    } else if (projectedPercentage > 1.0) {
      recommendations.add('Based on current spending, you may exceed your budget this month.');
    }
    
    // Category-specific recommendations
    if (overCategoriesCount > 0) {
      recommendations.add('$overCategoriesCount categor${overCategoriesCount == 1 ? 'y is' : 'ies are'} over budget. Review category spending limits.');
    }
    
    // Positive reinforcement
    if (overallAlertLevel == BudgetAlertLevel.none && projectedPercentage < 0.8) {
      recommendations.add('Great job! You\'re staying within your budget this month.');
    }
    
    return recommendations;
  }
}

