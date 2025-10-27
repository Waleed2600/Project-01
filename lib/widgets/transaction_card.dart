import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';

class TransactionCard extends StatelessWidget {

  const TransactionCard({
    Key? key,
    required this.transaction,
    required this.currencySymbol,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
  }) : super(key: key);
  final Transaction transaction;
  final String currencySymbol;
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;

  @override
  Widget build(BuildContext context) {
    final amountStyle = TextStyle(
      color: transaction.type.isIncome ? Colors.green : Colors.red,
      fontWeight: FontWeight.bold,
    );

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: categoryColor.withOpacity(0.12),
          child: Icon(categoryIcon, color: categoryColor),
        ),
        title: Text(categoryName),
        subtitle: Text(DateFormat('MMM dd, yyyy').format(transaction.date)),
        trailing: Text(
          '${transaction.type.isIncome ? '+' : '-'}$currencySymbol${transaction.amount.toStringAsFixed(2)}',
          style: amountStyle,
        ),
      ),
    );
  }
}
