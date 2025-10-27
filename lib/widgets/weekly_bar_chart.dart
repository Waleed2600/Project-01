import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';
import '../utils/formatters.dart';

/// Simple weekly bar chart for dashboard
class WeeklyBarChart extends StatefulWidget {

  const WeeklyBarChart({
    Key? key,
    required this.weeklyData,
    required this.weekLabels,
    required this.currencySymbol,
    required this.maxValue,
    this.barColor,
  }) : super(key: key);
  final List<double> weeklyData;
  final List<String> weekLabels;
  final String currencySymbol;
  final double maxValue;
  final Color? barColor;

  @override
  State<WeeklyBarChart> createState() => _WeeklyBarChartState();
}

class _WeeklyBarChartState extends State<WeeklyBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: DesignTokens.durationSlow,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    // Start animation only if not reduced motion
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!AccessibilityHelper.isReducedMotionEnabled(context)) {
        _animationController.forward();
      } else {
        _animationController.value = 1.0;
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final barColor = widget.barColor ?? theme.colorScheme.primary;

    return AccessibilityHelper.semanticsWrapper(
      label: AccessibilityHelper.chartSemanticLabel(
        'Weekly spending',
        widget.weeklyData.asMap().entries.map((entry) {
          final label = widget.weekLabels[entry.key];
          final value = Formatters.currency(entry.value, symbol: widget.currencySymbol);
          return '$label: $value';
        }).toList(),
      ),
      child: Container(
        height: 180,
        padding: DesignTokens.paddingAll4,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(widget.weeklyData.length, (index) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DesignTokens.space1),
                    child: _buildBar(
                      context,
                      theme,
                      barColor,
                      index,
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBar(BuildContext context, ThemeData theme, Color barColor, int index) {
    final data = widget.weeklyData[index];
    final label = widget.weekLabels[index];
    final percentage = widget.maxValue > 0 ? (data / widget.maxValue) : 0.0;
    final animatedHeight = percentage * _animation.value;
    const maxHeight = 120.0;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Tooltip on hover/long press
        GestureDetector(
          onLongPress: () => _showTooltip(context, index),
          child: Container(
            width: double.infinity,
            height: maxHeight * animatedHeight.clamp(0.0, 1.0),
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(DesignTokens.radiusXs),
                topRight: Radius.circular(DesignTokens.radiusXs),
              ),
            ),
            child: animatedHeight > 0.1
                ? Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: DesignTokens.space1),
                      child: Text(
                        Formatters.compactCurrency(data, symbol: widget.currencySymbol),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: DesignTokens.weightMedium,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : null,
          ),
        ),
        const SizedBox(height: DesignTokens.space2),
        // Label
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }



  void _showTooltip(BuildContext context, int index) {
    final data = widget.weeklyData[index];
    final label = widget.weekLabels[index];
    final value = Formatters.currency(data, symbol: widget.currencySymbol);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label: $value'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Simple mini chart widget for dashboard preview
class MiniSpendingChart extends StatelessWidget {

  const MiniSpendingChart({
    Key? key,
    required this.income,
    required this.expense,
    required this.currencySymbol,
  }) : super(key: key);
  final double income;
  final double expense;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = income + expense;
    final incomeRatio = total > 0 ? income / total : 0.5;
    final expenseRatio = total > 0 ? expense / total : 0.5;

    return AccessibilityHelper.semanticsWrapper(
      label: 'Income vs Expense: ${Formatters.currency(income, symbol: currencySymbol)} income, ${Formatters.currency(expense, symbol: currencySymbol)} expense',
      child: Column(
        children: [
          // Bar chart
          Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.radiusXs),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                if (incomeRatio > 0)
                  Expanded(
                    flex: (incomeRatio * 100).round(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(DesignTokens.radiusXs),
                          bottomLeft: const Radius.circular(DesignTokens.radiusXs),
                          topRight: expenseRatio == 0 ? const Radius.circular(DesignTokens.radiusXs) : Radius.zero,
                          bottomRight: expenseRatio == 0 ? const Radius.circular(DesignTokens.radiusXs) : Radius.zero,
                        ),
                      ),
                    ),
                  ),
                if (expenseRatio > 0)
                  Expanded(
                    flex: (expenseRatio * 100).round(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.only(
                          topRight: const Radius.circular(DesignTokens.radiusXs),
                          bottomRight: const Radius.circular(DesignTokens.radiusXs),
                          topLeft: incomeRatio == 0 ? const Radius.circular(DesignTokens.radiusXs) : Radius.zero,
                          bottomLeft: incomeRatio == 0 ? const Radius.circular(DesignTokens.radiusXs) : Radius.zero,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space3),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem(
                theme,
                Colors.green,
                'Income',
                Formatters.currency(income, symbol: currencySymbol),
              ),
              _buildLegendItem(
                theme,
                Colors.red,
                'Expense',
                Formatters.currency(expense, symbol: currencySymbol),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(ThemeData theme, Color color, String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: DesignTokens.space2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: DesignTokens.weightMedium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}