import 'package:flutter/material.dart';

// TODO[Ashir]: Add animations, improve styling, add balance trend indicators
class BalanceCard extends StatelessWidget {

  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.monthlyTotals,
    required this.currency,
  });
  final double totalBalance;
  final Map<String, double> monthlyTotals;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final income = monthlyTotals['income'] ?? 0;
    final expense = monthlyTotals['expense'] ?? 0;
    final netIncome = income - expense;

    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Balance',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$currency${totalBalance.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildMonthlyAmount(
                      'Income',
                      income,
                      Icons.trending_up,
                      Colors.green[300]!,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildMonthlyAmount(
                      'Expenses',
                      expense,
                      Icons.trending_down,
                      Colors.red[300]!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      netIncome >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      color: netIncome >= 0 ? Colors.green[300] : Colors.red[300],
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Net: $currency${netIncome.abs().toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyAmount(
    String label,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$currency${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}