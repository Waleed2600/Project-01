import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/transaction_template.dart';
import '../state/app_state.dart';
import '../widgets/money_text_field.dart';
import '../widgets/category_picker.dart';
import '../repositories/storage_categories_repository.dart';
import '../repositories/storage_transactions_repository.dart';

import '../data/templates.dart';

class AddEditTransactionScreen extends StatefulWidget {

  const AddEditTransactionScreen({
    super.key,
    this.transaction,
    this.initialType,
  });
  final Transaction? transaction;
  final TransactionType? initialType;

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  // Form state
  TransactionType _selectedType = TransactionType.expense;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  double? _amount; // Track valid amount for Save button state
  String? _error; // Track any errors
  
  // Templates
  List<TransactionTemplate> _currentTemplates = [];

  @override
  void initState() {
    super.initState();
    
    // Load templates for the current type
    _updateTemplates();
    
    if (widget.transaction != null) {
      // Editing existing transaction
      final transaction = widget.transaction!;
      _amountController.text = transaction.amount.toString();
      _noteController.text = transaction.note ?? '';
      _selectedType = transaction.type;
      _selectedDate = transaction.date;
      _amount = transaction.amount;
      
      // Load selected category
      _loadSelectedCategory(transaction.categoryId);
    } else if (widget.initialType != null) {
      _selectedType = widget.initialType!;
      _updateTemplates();
    }
  }

  void _updateTemplates() {
    setState(() {
      _currentTemplates = Templates.byType(_selectedType);
    });
  }

  Future<void> _loadSelectedCategory(int categoryId) async {
    try {
      final categoriesRepository = context.read<StorageCategoriesRepository>();
      final category = await categoriesRepository.getById(categoryId);
      if (category != null) {
        setState(() {
          _selectedCategory = category;
        });
      }
    } catch (e) {
      // Category not found, ignore for now
    }
  }

  Future<void> _showCategoryPicker() async {
    final result = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => CategoryPicker(
        initialType: _selectedType,
        selectedCategory: _selectedCategory,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedCategory = result;
      });
    }
  }

  void _applyTemplate(TransactionTemplate template) {
    setState(() {
      if (template.defaultAmount != null) {
        _amountController.text = template.defaultAmount.toString();
        _amount = template.defaultAmount!;
      }
      _noteController.text = template.note ?? '';
      _loadSelectedCategory(template.categoryId);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.transaction != null ? 'Edit Transaction' : 'Add Transaction'),
            centerTitle: true,
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Transaction Type Selector
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transaction Type',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<TransactionType>(
                            segments: const [
                              ButtonSegment(
                                value: TransactionType.expense,
                                label: Text('Expense'),
                                icon: Icon(Icons.remove_circle_outline),
                              ),
                              ButtonSegment(
                                value: TransactionType.income,
                                label: Text('Income'),
                                icon: Icon(Icons.add_circle_outline),
                              ),
                            ],
                            selected: {_selectedType},
                            onSelectionChanged: (selection) {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedType = selection.first;
                                _selectedCategory = null; // Reset category selection
                                _updateTemplates();
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Templates Row
                  if (_currentTemplates.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Templates',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: _currentTemplates.map((template) {
                                return ActionChip(
                                  label: Text(template.title),
                                  onPressed: () => _applyTemplate(template),
                                  avatar: Icon(
                                    template.type == TransactionType.income
                                        ? Icons.add_circle_outline
                                        : Icons.remove_circle_outline,
                                    size: 18,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 16),

                  // Amount Input
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Amount',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          MoneyTextField(
                            controller: _amountController,
                            label: 'Amount',
                            prefix: '£',
                            hintText: 'Enter amount',
                            onValidChange: (value) {
                              setState(() {
                                _amount = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter an amount';
                              }
                              final amount = double.tryParse(value);
                              if (amount == null || amount <= 0) {
                                return 'Please enter a valid amount';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category Selection
                  Card(
                    child: ListTile(
                      leading: _selectedCategory != null
                          ? Icon(
                              _selectedCategory!.icon,
                              color: _selectedCategory!.color,
                            )
                          : const Icon(Icons.category_outlined),
                      title: const Text('Category'),
                      subtitle: Text(
                        _selectedCategory?.name ?? 'Select category',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showCategoryPicker,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date Selection
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Date'),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _selectDate,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Note Input
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Note (Optional)',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _noteController,
                            decoration: const InputDecoration(
                              hintText: 'Add a note...',
                              border: OutlineInputBorder(),
                            ),
                            maxLines: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  FilledButton.icon(
                    onPressed: _canSave() ? _saveTransaction : null,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isLoading 
                        ? 'Saving...' 
                        : (widget.transaction != null ? 'Update Transaction' : 'Add Transaction')),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool _canSave() {
    return !_isLoading && 
           _amount != null && 
           _amount! > 0 && 
           _selectedCategory != null;
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _saveTransaction() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Double-check required fields
    if (_amount == null || _amount! <= 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all required fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Use the validated amount from our state, not parsing again
      final amount = _amount!;
      
      final transaction = Transaction(
        id: widget.transaction?.id,
        amount: amount,
        type: _selectedType,
        categoryId: _selectedCategory!.id!,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        createdAt: widget.transaction?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final txRepo = context.read<StorageTransactionsRepository>();
      
      Transaction? savedTransaction;
      
      if (widget.transaction != null) {
        // Update existing transaction
        await txRepo.update(transaction);
        savedTransaction = transaction;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaction updated successfully')),
          );
        }
      } else {
        // Add new transaction and get the saved version with ID
        savedTransaction = await txRepo.add(transaction);
        
        if (kDebugMode) {
          print('Transaction saved: ID=${savedTransaction.id}, Amount=${savedTransaction.amount}, Date=${savedTransaction.date}');
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Transaction added successfully'),
              action: SnackBarAction(
                label: 'View',
                onPressed: () {
                  // Could navigate to transactions list showing this month
                },
              ),
            ),
          );
        }
      }

      if (mounted) {
        HapticFeedback.lightImpact();
        Navigator.pop(context, savedTransaction);
      }
      
    } catch (e, st) {
      setState(() => _error = e.toString());
      if (kDebugMode) {
        print('Save transaction error: $e');
        print('Stack trace: $st');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving transaction: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}