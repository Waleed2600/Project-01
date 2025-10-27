import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/transaction_card.dart';
import '../widgets/filter_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/app_scaffold.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../theme/design_tokens.dart';
import '../utils/accessibility.dart';
import '../utils/formatters.dart';
import '../utils/haptics.dart';

// TODO[Ashir]: Implement transactions list with filters, search, pagination
class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  TransactionFilterType _selectedType = TransactionFilterType.all;
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  List<int> _selectedTransactionIds = [];
  bool _isSelectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Add transaction methods
  void _onAddPressed() {
    _navigateToAddTransaction();
  }

  void _navigateToAddTransaction() async {
    final result = await Navigator.of(context).pushNamed('/add-transaction');
    
    if (result != null && result is Transaction) {
      // TODO: Connect to SQLite repository later
      final appState = context.read<AppState>();
      await appState.addTransaction(result);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction added successfully'),
          ),
        );
      }
    }
  }

  void _showQuickAddSheet() {
    // TODO: Alternative quick add implementation
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const Text('Quick Add Sheet - Coming Soon'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _isSelectionMode ? '${_selectedTransactionIds.length} selected' : 'Transactions',
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return _buildLoadingState();
          }

          final filteredTransactions = _filterTransactions(appState.transactions);
          final groupedTransactions = _groupTransactionsByDate(filteredTransactions);
          final categoryNames = appState.categories.map((c) => c.name).toList();

          return Scaffold(
            appBar: _buildAppBar(context),
            body: RefreshIndicator(
              onRefresh: () => appState.refreshData(),
              child: Column(
                children: [
                  // Search Bar (when searching)
                  if (_isSearching) _buildSearchBar(),
                  
                  // Filter Bar
                  Padding(
                    padding: const EdgeInsets.all(DesignTokens.space4),
                    child: FilterBar(
                      selectedType: _selectedType,
                      onTypeChanged: (type) => setState(() => _selectedType = type),
                      categories: categoryNames,
                      onCategorySelected: (cat) => setState(() => _selectedCategory = cat),
                    ),
                  ),
                  
                  // Selection Mode Actions
                  if (_isSelectionMode) _buildSelectionActions(appState),
                  
                  // Transactions List
                  Expanded(
                    child: filteredTransactions.isEmpty
                        ? EmptyState(
                            icon: Icons.receipt_long,
                            title: 'No transactions found',
                            subtitle: _searchQuery.isNotEmpty
                                ? 'No transactions match your search'
                                : 'Add your first transaction to get started!',
                            actionLabel: 'Add Transaction',
                            onAction: _onAddPressed,
                          )
                        : _buildTransactionsList(groupedTransactions, appState),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      // FloatingActionButton removed - handled by RootShell
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    if (_isSelectionMode) {
      return AppBar(
        title: Text('${_selectedTransactionIds.length} selected'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _exitSelectionMode,
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _selectedTransactionIds.isNotEmpty
                ? () => _deleteSelectedTransactions(context)
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.select_all),
            onPressed: _selectAllTransactions,
          ),
        ],
      );
    }

    return AppBar(
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            )
          : const Text('Transactions'),
      actions: [
        if (_isSearching)
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _exitSearch,
          )
        else ...[
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _startSearch,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'select':
                  _enterSelectionMode();
                  break;
                case 'export':
                  // TODO: Implement export functionality
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'select',
                child: Row(
                  children: [
                    Icon(Icons.checklist),
                    SizedBox(width: 8),
                    Text('Select Multiple'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(DesignTokens.space4),
      child: Column(
        children: [
          // Filter bar skeleton
          const SkeletonBox.card(
            height: 48,
            width: double.infinity,
          ),
          const SizedBox(height: DesignTokens.space4),
          // Transaction list skeletons
          Expanded(
            child: ListView.separated(
              itemCount: 8,
              separatorBuilder: (_, __) => const SizedBox(height: DesignTokens.space3),
              itemBuilder: (context, index) {
                return const SkeletonBox.card(
                  height: 80,
                  width: double.infinity,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.space4,
        vertical: DesignTokens.space2,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Search transactions...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
    );
  }

  Widget _buildSelectionActions(AppState appState) {
    return Container(
      padding: const EdgeInsets.all(DesignTokens.space4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${_selectedTransactionIds.length} transaction${_selectedTransactionIds.length == 1 ? '' : 's'} selected',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: DesignTokens.weightMedium,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: _selectAllTransactions,
            icon: const Icon(Icons.select_all),
            label: const Text('Select All'),
          ),
          const SizedBox(width: DesignTokens.space2),
          FilledButton.icon(
            onPressed: _selectedTransactionIds.isNotEmpty
                ? () => _deleteSelectedTransactions(context)
                : null,
            icon: const Icon(Icons.delete),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(List<Transaction> transactions) {
    final grouped = <String, List<Transaction>>{};
    
    for (final transaction in transactions) {
      final dateKey = Formatters.dateShort(transaction.date);
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(transaction);
    }
    
    // Sort groups by date (newest first)
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final dateA = DateTime.parse(grouped[a]!.first.date.toIso8601String().split('T')[0]);
        final dateB = DateTime.parse(grouped[b]!.first.date.toIso8601String().split('T')[0]);
        return dateB.compareTo(dateA);
      });
    
    final sortedGrouped = <String, List<Transaction>>{};
    for (final key in sortedKeys) {
      sortedGrouped[key] = grouped[key]!;
    }
    
    return sortedGrouped;
  }

  Widget _buildTransactionsList(Map<String, List<Transaction>> groupedTransactions, AppState appState) {
    return ListView.builder(
      padding: const EdgeInsets.all(DesignTokens.space4),
      itemCount: groupedTransactions.length,
      itemBuilder: (context, groupIndex) {
        final dateKey = groupedTransactions.keys.elementAt(groupIndex);
        final transactions = groupedTransactions[dateKey]!;
        final totalAmount = transactions.fold<double>(
          0,
          (sum, t) => sum + (t.type.isIncome ? t.amount : -t.amount),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sticky Date Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SectionHeader(
                  title: _formatDateHeader(dateKey),
                  count: transactions.length,
                ),
                Text(
                  Formatters.currency(totalAmount.abs(), symbol: appState.currency),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: totalAmount >= 0 ? Colors.green : Colors.red,
                    fontWeight: DesignTokens.weightMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DesignTokens.space2),
            
            // Transactions for this date
            ...transactions.map((transaction) {
              final category = appState.categories.firstWhere(
                (cat) => cat.id == transaction.categoryId,
                orElse: () => appState.categories.first,
              );
              
              return _buildSwipeableTransactionCard(
                transaction,
                category,
                appState,
              );
            }),
            
            const SizedBox(height: DesignTokens.space6),
          ],
        );
      },
    );
  }

  Widget _buildSwipeableTransactionCard(Transaction transaction, Category category, AppState appState) {
    final isSelected = _selectedTransactionIds.contains(transaction.id);
    
    return Dismissible(
      key: Key('transaction_${transaction.id}'),
      background: _buildSwipeBackground(Icons.edit, Colors.blue, isLeftToRight: true),
      secondaryBackground: _buildSwipeBackground(Icons.delete, Colors.red, isLeftToRight: false),
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          // Delete action
          _deleteTransaction(transaction, appState);
        }
      },
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Edit action
          // TODO: Navigate to edit transaction
          return false; // Don't dismiss
        } else {
          // Delete confirmation
          return await _confirmDelete(context, transaction);
        }
      },
      child: GestureDetector(
        onTap: _isSelectionMode
            ? () => _toggleTransactionSelection(transaction.id!)
            : null,
        onLongPress: () {
          if (!_isSelectionMode) {
            _enterSelectionMode();
            _toggleTransactionSelection(transaction.id!);
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: DesignTokens.space2),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primaryContainer
                : null,
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          ),
          child: TransactionCard(
            transaction: transaction,
            currencySymbol: appState.currency,
            categoryName: category.name,
            categoryIcon: category.icon,
            categoryColor: category.color,
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground(IconData icon, Color color, {required bool isLeftToRight}) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
      ),
      alignment: isLeftToRight ? Alignment.centerLeft : Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.space6),
      child: Icon(
        icon,
        color: Colors.white,
        size: 24,
      ),
    );
  }

  String _formatDateHeader(String dateKey) {
    final date = DateTime.parse(dateKey);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'Today';
    } else if (transactionDate == yesterday) {
      return 'Yesterday';
    } else {
      return Formatters.date(date);
    }
  }

  List<Transaction> _filterTransactions(List<Transaction> transactions) {
    var filtered = transactions;

    // Filter by type
    if (_selectedType != TransactionFilterType.all) {
      filtered = filtered.where((t) {
        if (_selectedType == TransactionFilterType.income) return t.type.isIncome;
        if (_selectedType == TransactionFilterType.expense) return t.type.isExpense;
        return true;
      }).toList();
    }

    // Filter by category
    if (_selectedCategory != null) {
      final appState = context.read<AppState>();
      final categoryId = appState.categories.firstWhere((c) => c.name == _selectedCategory).id;
      filtered = filtered.where((t) => t.categoryId == categoryId).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((t) {
        final categoryName = context.read<AppState>()
            .categories
            .firstWhere((c) => c.id == t.categoryId)
            .name
            .toLowerCase();
        final note = (t.note ?? '').toLowerCase();
        final amount = t.amount.toString();
        
        return categoryName.contains(query) ||
               note.contains(query) ||
               amount.contains(query);
      }).toList();
    }

    return filtered;
  }

  // Search methods
  void _startSearch() {
    setState(() {
      _isSearching = true;
    });
    Haptics.light();
  }

  void _exitSearch() {
    setState(() {
      _isSearching = false;
      _searchQuery = '';
    });
    _searchController.clear();
    Haptics.light();
  }

  // Selection methods
  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
    });
    Haptics.medium();
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedTransactionIds.clear();
    });
    Haptics.light();
  }

  void _toggleTransactionSelection(int transactionId) {
    setState(() {
      if (_selectedTransactionIds.contains(transactionId)) {
        _selectedTransactionIds.remove(transactionId);
      } else {
        _selectedTransactionIds.add(transactionId);
      }
    });
    Haptics.selection();
  }

  void _selectAllTransactions() {
    final appState = context.read<AppState>();
    final filteredTransactions = _filterTransactions(appState.transactions);
    
    setState(() {
      _selectedTransactionIds = filteredTransactions
          .where((t) => t.id != null)
          .map((t) => t.id!)
          .toList();
    });
    Haptics.medium();
  }

  // Delete methods
  Future<bool?> _confirmDelete(BuildContext context, Transaction transaction) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text('Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _deleteTransaction(Transaction transaction, AppState appState) async {
    await appState.deleteTransaction(transaction.id!);
    Haptics.heavy();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              appState.addTransaction(transaction);
            },
          ),
        ),
      );
    }
  }

  void _deleteSelectedTransactions(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transactions'),
        content: Text(
          'Are you sure you want to delete ${_selectedTransactionIds.length} transaction${_selectedTransactionIds.length == 1 ? '' : 's'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final appState = context.read<AppState>();
      for (final id in _selectedTransactionIds) {
        await appState.deleteTransaction(id);
      }
      
      _exitSelectionMode();
      Haptics.heavy();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_selectedTransactionIds.length} transactions deleted'),
          ),
        );
      }
    }
  }
}

/// Body-only version for use in RootShell (no Scaffold/AppBar/FAB)
class TransactionsBody extends StatefulWidget {
  const TransactionsBody({super.key});

  @override
  State<TransactionsBody> createState() => _TransactionsBodyState();
}

class _TransactionsBodyState extends State<TransactionsBody> {
  TransactionFilterType _selectedType = TransactionFilterType.all;
  String? _selectedCategory;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        if (appState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final filteredTransactions = _filterTransactions(appState.transactions);
        
        if (filteredTransactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                ),
                const SizedBox(height: DesignTokens.space4),
                Text(
                  'No transactions found',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: DesignTokens.space2),
                Text(
                  'Add your first transaction to get started',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => appState.refreshData(),
          child: Column(
            children: [
              // Filter Bar
              Padding(
                padding: const EdgeInsets.all(DesignTokens.space4),
                child: FilterBar(
                  selectedType: _selectedType,
                  onTypeChanged: (type) => setState(() => _selectedType = type),
                  onCategorySelected: (category) => setState(() => _selectedCategory = category),
                ),
              ),
              
              // Transactions List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(DesignTokens.space4),
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];
                    final category = appState.categories.firstWhere(
                      (cat) => cat.id == transaction.categoryId,
                      orElse: () => Category(
                        id: 0,
                        name: 'Unknown',
                        color: Colors.grey,
                        icon: Icons.help_outline,
                        isIncome: transaction.type == TransactionType.income,
                      ),
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: DesignTokens.space3),
                      child: ListTile(
                        leading: Icon(
                          category.icon,
                          color: category.color,
                        ),
                        title: Text(category.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (transaction.note != null) Text(transaction.note!),
                            Text(
                              DateFormat('MMM dd, yyyy').format(transaction.date),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: Text(
                          '${transaction.type == TransactionType.income ? '+' : '-'}${appState.currency}${transaction.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: transaction.type == TransactionType.income
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () {
                          // TODO: Navigate to transaction details
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Transaction> _filterTransactions(List<Transaction> transactions) {
    var filtered = transactions;

    // Filter by type
    if (_selectedType != TransactionFilterType.all) {
      filtered = filtered.where((t) {
        switch (_selectedType) {
          case TransactionFilterType.income:
            return t.type == TransactionType.income;
          case TransactionFilterType.expense:
            return t.type == TransactionType.expense;
          case TransactionFilterType.all:
            return true;
        }
      }).toList();
    }

    // Filter by category
    if (_selectedCategory != null) {
      filtered = filtered.where((t) {
        final category = context.read<AppState>().categories.firstWhere(
          (cat) => cat.id == t.categoryId,
          orElse: () => Category(
            id: 0,
            name: 'Unknown',
            color: Colors.grey,
            icon: Icons.help_outline,
            isIncome: t.type == TransactionType.income,
          ),
        );
        return category.name == _selectedCategory;
      }).toList();
    }

    return filtered;
  }
}