import 'package:flutter/material.dart';
import '../services/services.dart';

// TODO[Ashir]: Enhance budget alert styling, add animations, action buttons
class BudgetAlertBanner extends StatelessWidget {

  const BudgetAlertBanner({
    super.key,
    required this.alertLevel,
  });
  final BudgetAlertLevel alertLevel;

  @override
  Widget build(BuildContext context) {
    if (alertLevel == BudgetAlertLevel.none) {
      return const SizedBox.shrink();
    }

    return Card(
      color: _getBackgroundColor(),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(
              _getIcon(),
              color: _getIconColor(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Budget Alert - ${alertLevel.displayName}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _getTextColor(),
                    ),
                  ),
                  Text(
                    alertLevel.description,
                    style: TextStyle(
                      color: _getTextColor(),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                // TODO[Ashir]: Implement alert dismissal or settings navigation
              },
              icon: Icon(
                Icons.settings,
                color: _getIconColor(),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (alertLevel) {
      case BudgetAlertLevel.info:
        return Colors.blue[50]!;
      case BudgetAlertLevel.warning:
        return Colors.orange[50]!;
      case BudgetAlertLevel.critical:
        return Colors.red[50]!;
      case BudgetAlertLevel.exceeded:
        return Colors.red[100]!;
      case BudgetAlertLevel.none:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    switch (alertLevel) {
      case BudgetAlertLevel.info:
        return Colors.blue[800]!;
      case BudgetAlertLevel.warning:
        return Colors.orange[800]!;
      case BudgetAlertLevel.critical:
      case BudgetAlertLevel.exceeded:
        return Colors.red[800]!;
      case BudgetAlertLevel.none:
        return Colors.black;
    }
  }

  Color _getIconColor() {
    switch (alertLevel) {
      case BudgetAlertLevel.info:
        return Colors.blue[600]!;
      case BudgetAlertLevel.warning:
        return Colors.orange[600]!;
      case BudgetAlertLevel.critical:
      case BudgetAlertLevel.exceeded:
        return Colors.red[600]!;
      case BudgetAlertLevel.none:
        return Colors.grey;
    }
  }

  IconData _getIcon() {
    switch (alertLevel) {
      case BudgetAlertLevel.info:
        return Icons.info;
      case BudgetAlertLevel.warning:
        return Icons.warning;
      case BudgetAlertLevel.critical:
      case BudgetAlertLevel.exceeded:
        return Icons.error;
      case BudgetAlertLevel.none:
        return Icons.check_circle;
    }
  }
}