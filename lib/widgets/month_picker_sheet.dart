import 'package:flutter/material.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';

/// Month picker bottom sheet
class MonthPickerSheet extends StatefulWidget {

  const MonthPickerSheet({
    Key? key,
    required this.selectedMonth,
    required this.onMonthSelected,
    this.minDate,
    this.maxDate,
  }) : super(key: key);
  final DateTime selectedMonth;
  final DateTime? minDate;
  final DateTime? maxDate;
  final ValueChanged<DateTime> onMonthSelected;

  /// Show the month picker sheet
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime selectedMonth,
    DateTime? minDate,
    DateTime? maxDate,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => MonthPickerSheet(
        selectedMonth: selectedMonth,
        minDate: minDate,
        maxDate: maxDate,
        onMonthSelected: (month) {
          Navigator.of(context).pop(month);
        },
      ),
    );
  }

  @override
  State<MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<MonthPickerSheet> {
  late DateTime _selectedMonth;
  late DateTime _displayYear;

  @override
  void initState() {
    super.initState();
    _selectedMonth = widget.selectedMonth;
    _displayYear = DateTime(_selectedMonth.year, 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: DesignTokens.space2),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.4),
              borderRadius: BorderRadius.circular(DesignTokens.radiusFull),
            ),
          ),
          
          // Header
          Padding(
            padding: DesignTokens.paddingAll6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _canNavigatePrevYear() ? _previousYear : null,
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Previous year',
                ),
                AccessibilityHelper.semanticsWrapper(
                  label: 'Selected year: ${_displayYear.year}',
                  button: true,
                  child: Text(
                    _displayYear.year.toString(),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: DesignTokens.weightSemiBold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _canNavigateNextYear() ? _nextYear : null,
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Next year',
                ),
              ],
            ),
          ),
          
          // Month grid
          Expanded(
            child: GridView.builder(
              padding: DesignTokens.paddingHorizontal6,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.2,
                crossAxisSpacing: DesignTokens.space2,
                mainAxisSpacing: DesignTokens.space2,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final month = DateTime(_displayYear.year, index + 1);
                final isSelected = _selectedMonth.year == month.year &&
                    _selectedMonth.month == month.month;
                final isEnabled = _isMonthEnabled(month);

                return AccessibilityHelper.semanticsWrapper(
                  label: Formatters.monthYear(month),
                  button: true,
                  child: Material(
                    color: isSelected 
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surface,
                    borderRadius: DesignTokens.borderRadiusMd,
                    child: InkWell(
                      onTap: isEnabled ? () => _selectMonth(month) : null,
                      borderRadius: DesignTokens.borderRadiusMd,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: DesignTokens.borderRadiusMd,
                          border: isSelected
                              ? Border.all(
                                  color: theme.colorScheme.primary,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: Text(
                          Formatters.monthShort(month),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: isEnabled
                                ? (isSelected
                                    ? theme.colorScheme.onPrimaryContainer
                                    : theme.colorScheme.onSurface)
                                : theme.colorScheme.onSurface.withOpacity(0.38),
                            fontWeight: isSelected 
                                ? DesignTokens.weightSemiBold 
                                : DesignTokens.weightMedium,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Actions
          Padding(
            padding: DesignTokens.paddingAll6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: DesignTokens.space2),
                FilledButton(
                  onPressed: () {
                    Haptics.selection();
                    widget.onMonthSelected(_selectedMonth);
                  },
                  child: const Text('Select'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isMonthEnabled(DateTime month) {
    if (widget.minDate != null && month.isBefore(widget.minDate!)) {
      return false;
    }
    if (widget.maxDate != null && month.isAfter(widget.maxDate!)) {
      return false;
    }
    return true;
  }

  bool _canNavigatePrevYear() {
    if (widget.minDate == null) return true;
    return DateTime(_displayYear.year - 1, 12).isAfter(widget.minDate!) ||
        DateTime(_displayYear.year - 1, 12).isAtSameMomentAs(widget.minDate!);
  }

  bool _canNavigateNextYear() {
    if (widget.maxDate == null) return true;
    return DateTime(_displayYear.year + 1, 1).isBefore(widget.maxDate!) ||
        DateTime(_displayYear.year + 1, 1).isAtSameMomentAs(widget.maxDate!);
  }

  void _previousYear() {
    setState(() {
      _displayYear = DateTime(_displayYear.year - 1, 1);
    });
    Haptics.selection();
  }

  void _nextYear() {
    setState(() {
      _displayYear = DateTime(_displayYear.year + 1, 1);
    });
    Haptics.selection();
  }

  void _selectMonth(DateTime month) {
    setState(() {
      _selectedMonth = month;
    });
    Haptics.light();
  }
}