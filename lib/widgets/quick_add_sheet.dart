import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';
import '../models/models.dart';
import 'money_text_field.dart';

/// Quick add transaction bottom sheet
class QuickAddSheet extends StatefulWidget {

  const QuickAddSheet({
    Key? key,
    this.initialType,
    required this.categories,
    required this.currencySymbol,
    required this.onSave,
  }) : super(key: key);
  final TransactionType? initialType;
  final List<Category> categories;
  final String currencySymbol;
  final Function(TransactionType type, double amount, int categoryId, String? note) onSave;

  /// Show the quick add sheet
  static Future<void> show(
    BuildContext context, {
    TransactionType? initialType,
    required List<Category> categories,
    required String currencySymbol,
    required Function(TransactionType type, double amount, int categoryId, String? note) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: true,
      builder: (context) => QuickAddSheet(
        initialType: initialType,
        categories: categories,
        currencySymbol: currencySymbol,
        onSave: onSave,
      ),
    );
  }

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  late TransactionType _selectedType;
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  Category? _selectedCategory;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? TransactionType.expense;
    _amountController.addListener(_validateForm);
    _noteController.addListener(_validateForm);
    
    // Auto-focus amount field after sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_amountFocusNode);
    });
  }

  final _amountFocusNode = FocusNode();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  void _validateForm() {
    final amount = Formatters.parseCurrency(_amountController.text);
    final hasAmount = amount != null && amount > 0;
    final hasCategory = _selectedCategory != null;
    
    setState(() {
      _isValid = hasAmount && hasCategory;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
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
                  Text(
                    'Quick Add',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: DesignTokens.weightSemiBold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),
            
            // Form content
            Expanded(
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: DesignTokens.paddingHorizontal6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Type selector
                      _buildTypeSelector(theme),
                      
                      const SizedBox(height: DesignTokens.space6),
                      
                      // Amount field
                      _buildAmountField(theme),
                      
                      const SizedBox(height: DesignTokens.space4),
                      
                      // Category selector
                      _buildCategorySelector(theme),
                      
                      const SizedBox(height: DesignTokens.space4),
                      
                      // Note field
                      _buildNoteField(theme),
                      
                      const Spacer(),
                      
                      // Save button
                      _buildSaveButton(theme),
                      
                      const SizedBox(height: DesignTokens.space4),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector(ThemeData theme) {
    return AccessibilityHelper.semanticsWrapper(
      label: 'Transaction type: ${_selectedType.displayName}',
      child: SegmentedButton<TransactionType>(
        segments: const [
          ButtonSegment(
            value: TransactionType.income,
            label: Text('Income'),
            icon: Icon(Icons.arrow_upward, color: Colors.green),
          ),
          ButtonSegment(
            value: TransactionType.expense,
            label: Text('Expense'),
            icon: Icon(Icons.arrow_downward, color: Colors.red),
          ),
        ],
        selected: {_selectedType},
        onSelectionChanged: (Set<TransactionType> selection) {
          setState(() {
            _selectedType = selection.first;
          });
          Haptics.selection();
        },
      ),
    );
  }

  Widget _buildAmountField(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: DesignTokens.space2),
        MoneyTextField(
          controller: _amountController,
          label: 'Amount',
          prefix: widget.currencySymbol,
          hintText: '0.00',
          focusNode: _amountFocusNode,
          textInputAction: TextInputAction.next,
          validator: (value) {
            final amount = double.tryParse(value ?? '');
            if (amount == null || amount <= 0) {
              return 'Please enter a valid amount';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategorySelector(ThemeData theme) {
    final filteredCategories = widget.categories
        .where((cat) => cat.isIncome == (_selectedType == TransactionType.income))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: DesignTokens.space2),
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filteredCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: DesignTokens.space2),
            itemBuilder: (context, index) {
              final category = filteredCategories[index];
              final isSelected = _selectedCategory?.id == category.id;

              return AccessibilityHelper.semanticsWrapper(
                label: '${category.name} category',
                button: true,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                    });
                    Haptics.light();
                    _validateForm();
                  },
                  child: Container(
                    width: 60,
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: DesignTokens.borderRadiusMd,
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary,
                              width: 2,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          category.icon,
                          color: isSelected
                              ? theme.colorScheme.onPrimaryContainer
                              : category.color,
                          size: 24,
                        ),
                        const SizedBox(height: DesignTokens.space1),
                        Text(
                          category.name,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isSelected
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: isSelected 
                                ? DesignTokens.weightMedium 
                                : DesignTokens.weightRegular,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoteField(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Note (Optional)',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: DesignTokens.space2),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(
            hintText: 'Add a note...',
          ),
          maxLines: 2,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _saveTransaction(),
        ),
      ],
    );
  }

  Widget _buildSaveButton(ThemeData theme) {
    return FilledButton.icon(
      onPressed: _isValid ? _saveTransaction : null,
      icon: const Icon(Icons.add),
      label: Text('Add ${_selectedType.displayName}'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: DesignTokens.space4),
      ),
    );
  }

  void _saveTransaction() {
    if (!_isValid || _selectedCategory == null) return;

    final amount = Formatters.parseCurrency(_amountController.text);
    if (amount == null || amount <= 0) return;

    Haptics.success();
    
    widget.onSave(
      _selectedType,
      amount,
      _selectedCategory!.id!,
      _noteController.text.isEmpty ? null : _noteController.text,
    );
    
    Navigator.of(context).pop();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_selectedType.displayName} added successfully'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}