import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_manager/screens/add_edit_transaction_screen.dart';
import 'package:personal_finance_manager/models/models.dart';

// TODO[Ashir]: Implement comprehensive widget tests for transaction flow
void main() {
  group('Add Transaction Screen Widget Tests', () {
    testWidgets('should display add transaction title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      expect(find.text('Add Transaction'), findsOneWidget);
    });

    testWidgets('should display edit transaction title when editing', (WidgetTester tester) async {
      final transaction = Transaction(
        id: 1,
        amount: 100.0,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AddEditTransactionScreen(transaction: transaction),
        ),
      );

      expect(find.text('Edit Transaction'), findsOneWidget);
    });

    testWidgets('should display amount field', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      expect(find.byType(TextFormField), findsAtLeast(1));
      expect(find.text('Amount'), findsOneWidget);
    });

    testWidgets('should display transaction type toggle', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      expect(find.byType(ToggleButtons), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expense'), findsOneWidget);
    });

    testWidgets('should validate empty amount', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      // Find and tap save button
      await tester.tap(find.text('SAVE'));
      await tester.pump();

      expect(find.text('Please enter an amount'), findsOneWidget);
    });

    testWidgets('should validate invalid amount', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      // Enter invalid amount
      await tester.enterText(find.byType(TextFormField).first, 'abc');

      // Find and tap save button
      await tester.tap(find.text('SAVE'));
      await tester.pump();

      expect(find.text('Please enter a valid number'), findsOneWidget);
    });

    testWidgets('should validate zero amount', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      // Enter zero amount
      await tester.enterText(find.byType(TextFormField).first, '0');

      // Find and tap save button
      await tester.tap(find.text('SAVE'));
      await tester.pump();

      expect(find.text('Amount must be greater than 0'), findsOneWidget);
    });

    testWidgets('should toggle between income and expense', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      final toggleButtons = find.byType(ToggleButtons);
      expect(toggleButtons, findsOneWidget);

      // Initially expense should be selected (index 1)
      ToggleButtons widget = tester.widget(toggleButtons);
      expect(widget.isSelected[1], true);
      expect(widget.isSelected[0], false);

      // Tap income button (index 0)
      await tester.tapAt(tester.getCenter(find.text('Income')));
      await tester.pump();

      // Now income should be selected
      widget = tester.widget(toggleButtons);
      expect(widget.isSelected[0], true);
      expect(widget.isSelected[1], false);
    });

    testWidgets('should display date picker', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AddEditTransactionScreen(),
        ),
      );

      expect(find.text('Date'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      // Tap date field
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();

      // Should show date picker dialog
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });
}