import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_manager/services/services.dart';

// TODO[Waleed]: Implement comprehensive unit tests for PrefsService
void main() {
  group('Budget Alert Level Calculation Tests', () {
    test('should return none for zero threshold', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 100.0,
        budgetThreshold: 0.0,
      );

      expect(level, BudgetAlertLevel.none);
    });

    test('should return info for 50% spending', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 500.0,
        budgetThreshold: 1000.0,
      );

      expect(level, BudgetAlertLevel.info);
    });

    test('should return warning for 75% spending', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 750.0,
        budgetThreshold: 1000.0,
      );

      expect(level, BudgetAlertLevel.warning);
    });

    test('should return critical for 90% spending', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 900.0,
        budgetThreshold: 1000.0,
      );

      expect(level, BudgetAlertLevel.critical);
    });

    test('should return exceeded for 100%+ spending', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 1200.0,
        budgetThreshold: 1000.0,
      );

      expect(level, BudgetAlertLevel.exceeded);
    });

    test('should return none for low spending', () {
      final level = PrefsService.calculateBudgetAlertLevel(
        currentSpending: 100.0,
        budgetThreshold: 1000.0,
      );

      expect(level, BudgetAlertLevel.none);
    });
  });

  group('BudgetAlertLevel Extension Tests', () {
    test('should return correct display names', () {
      expect(BudgetAlertLevel.none.displayName, 'None');
      expect(BudgetAlertLevel.info.displayName, 'Info');
      expect(BudgetAlertLevel.warning.displayName, 'Warning');
      expect(BudgetAlertLevel.critical.displayName, 'Critical');
      expect(BudgetAlertLevel.exceeded.displayName, 'Exceeded');
    });

    test('should return correct descriptions', () {
      expect(BudgetAlertLevel.none.description, 'Spending is well within budget');
      expect(BudgetAlertLevel.info.description, 'You\'ve spent 50% of your budget');
      expect(BudgetAlertLevel.warning.description, 'You\'ve spent 75% of your budget');
      expect(BudgetAlertLevel.critical.description, 'You\'ve spent 90% of your budget');
      expect(BudgetAlertLevel.exceeded.description, 'You have exceeded your budget');
    });
  });
}