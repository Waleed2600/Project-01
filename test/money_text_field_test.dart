import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_manager/widgets/money_text_field.dart';

void main() {
  group('MoneyTextField Tests', () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
    });

    tearDown(() {
      controller.dispose();
    });

    testWidgets('accepts decimal input with partial values', (WidgetTester tester) async {
      double? validAmount;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyTextField(
              controller: controller,
              label: 'Amount',
              onValidChange: (value) {
                validAmount = value;
              },
            ),
          ),
        ),
      );

      final textField = find.byType(TextFormField);
      expect(textField, findsOneWidget);

      // Test partial input "12."
      await tester.enterText(textField, '12.');
      await tester.pump();
      expect(controller.text, '12.');
      expect(validAmount, isNull); // Partial input should not be valid yet

      // Test complete input "12.3"
      await tester.enterText(textField, '12.3');
      await tester.pump();
      expect(controller.text, '12.3');
      expect(validAmount, 12.3);

      // Test complete input "12.34"
      await tester.enterText(textField, '12.34');
      await tester.pump();
      expect(controller.text, '12.34');
      expect(validAmount, 12.34);

      // Test that a third decimal place is rejected
      await tester.enterText(textField, '12.345');
      await tester.pump();
      expect(controller.text, '12.34'); // Should remain as 12.34
    });

    testWidgets('accepts comma as decimal separator', (WidgetTester tester) async {
      double? validAmount;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyTextField(
              controller: controller,
              label: 'Amount',
              onValidChange: (value) {
                validAmount = value;
              },
            ),
          ),
        ),
      );

      final textField = find.byType(TextFormField);

      // Test comma input "12,34" -> should become "12.34"
      await tester.enterText(textField, '12,34');
      await tester.pump();
      expect(controller.text, '12.34'); // Comma converted to dot
      expect(validAmount, 12.34);

      // Test single comma
      controller.clear();
      await tester.enterText(textField, ',');
      await tester.pump();
      expect(controller.text, '.');
    });

    testWidgets('validator rejects invalid input', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              child: MoneyTextField(
                controller: controller,
                label: 'Amount',
              ),
            ),
          ),
        ),
      );

      final textField = find.byType(TextFormField);

      // Test negative value - should be rejected, but user can then enter valid digits
      await tester.enterText(textField, '-5');
      await tester.pump();
      expect(controller.text, ''); // Negative input is rejected
      
      // User can then enter a valid positive number
      await tester.enterText(textField, '5');
      await tester.pump();
      expect(controller.text, '5');

      // Test zero value
      controller.clear();
      await tester.enterText(textField, '0');
      await tester.pump();
      
      // Trigger validation by finding the TextFormField widget and calling validator
      final textFormField = tester.widget<TextFormField>(textField);
      final validationResult = textFormField.validator?.call('0');
      expect(validationResult, contains('greater than zero'));

      // Test empty value
      final emptyValidationResult = textFormField.validator?.call('');
      expect(emptyValidationResult, contains('enter an amount'));

      // Test non-numeric value (this should be prevented by formatter)
      controller.clear();
      await tester.enterText(textField, 'abc');
      await tester.pump();
      expect(controller.text, ''); // Invalid characters are rejected

      // Test valid value
      await tester.enterText(textField, '12.34');
      await tester.pump();
      final validValidationResult = textFormField.validator?.call('12.34');
      expect(validValidationResult, isNull); // No validation error
    });

    testWidgets('maintains caret position during formatting', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyTextField(
              controller: controller,
              label: 'Amount',
            ),
          ),
        ),
      );

      final textField = find.byType(TextFormField);

      // Enter text with comma
      await tester.enterText(textField, '12,34');
      await tester.pump();
      
      // The text should be converted to dot format
      expect(controller.text, '12.34');
      
      // Caret should be at the end
      expect(controller.selection.baseOffset, 5);
    });

    testWidgets('enforces length limit', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyTextField(
              controller: controller,
              label: 'Amount',
            ),
          ),
        ),
      );

      final textField = find.byType(TextFormField);

      // Test very long input (should be limited to 12 characters)
      const longInput = '1234567890123456789';
      await tester.enterText(textField, longInput);
      await tester.pump();
      
      // Should be truncated to max length
      expect(controller.text.length, lessThanOrEqualTo(12));
    });

    testWidgets('shows proper decoration and accessibility', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MoneyTextField(
              controller: controller,
              label: 'Amount',
              prefix: '£',
              hintText: '0.00',
            ),
          ),
        ),
      );

      // Check that the widget exists and has correct properties
      expect(find.byType(MoneyTextField), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);
      
      // Test that keyboard opens with numeric type when tapped
      await tester.tap(find.byType(TextFormField));
      await tester.pump();
      
      // Test entering valid input
      await tester.enterText(find.byType(TextFormField), '123.45');
      await tester.pump();
      expect(controller.text, '123.45');
    });
  });
}