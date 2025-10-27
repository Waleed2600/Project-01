import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../theme/design_tokens.dart';
import '../utils/haptics.dart';
import '../widgets/budget_alert_banner.dart';
import '../widgets/balance_card.dart';
import '../widgets/quick_action_buttons.dart';
import '../widgets/mini_chart_widget.dart';
import '../widgets/transaction_card.dart';
import '../widgets/month_picker_sheet.dart';
import '../widgets/quick_add_sheet.dart';
import '../widgets/weekly_bar_chart.dart';
import '../services/services.dart';
import 'add_edit_transaction_screen.dart';

// TODO[Ashir]: Enhance dashboard UI, add animations, implement month selector, improve chart visuals
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Finance Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AppState>().refreshData(),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => appState.refreshData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Budget Alert Banner
                  if (appState.budgetAlertsEnabled)
                    BudgetAlertBanner(alertLevel: appState.currentBudgetAlertLevel),
                  
                  if (appState.budgetAlertsEnabled && 
                      appState.currentBudgetAlertLevel != BudgetAlertLevel.none)
                    const SizedBox(height: 16),

                  // Month Selector
                  _buildMonthSelector(context, appState),
                  const SizedBox(height: 16),

                  // Balance Overview
                  BalanceCard(
                    totalBalance: appState.totalBalance,
                    monthlyTotals: appState.currentMonthTotals,
                    currency: appState.currency,
                  ),
                  const SizedBox(height: 16),

                  // Quick Actions
                  QuickActionButtons(
                    onAddIncome: () => _navigateToAddTransaction(context, isIncome: true),
                    onAddExpense: () => _navigateToAddTransaction(context, isIncome: false),
                  ),
                  const SizedBox(height: 24),

                  // Enhanced Chart Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.space4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Monthly Overview',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: DesignTokens.weightSemiBold,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  // Navigate to reports screen
                                  // TODO[Ashir]: Implement proper navigation to reports screen
                                },
                                child: const Text('View Details'),
                              ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space4),
                          
                          // Weekly Bar Chart
                          _buildWeeklyChart(appState),
                          const SizedBox(height: DesignTokens.space6),
                          
                          // Original Mini Chart
                          SizedBox(
                            height: 120,
                            child: MiniChartWidget(
                              income: appState.currentMonthTotals['income'] ?? 0,
                              expense: appState.currentMonthTotals['expense'] ?? 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Transactions
                  _buildRecentTransactions(context, appState),
                ],
              ),
            ),
          );
        },
      ),
      // FloatingActionButton removed - handled by RootShell
    );
  }

  Widget _buildMonthSelector(BuildContext context, AppState appState) {
    return Card(
      child: InkWell(
        onTap: () => _showMonthPicker(context, appState),
        borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _changeMonth(appState, -1),
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous month',
              ),
              GestureDetector(
                onTap: () => _showMonthPicker(context, appState),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(appState.currentMonth),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: DesignTokens.weightSemiBold,
                      ),
                    ),
                    const SizedBox(width: DesignTokens.space2),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(appState, 1),
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next month',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _changeMonth(AppState appState, int direction) {
    final newMonth = DateTime(
      appState.currentMonth.year,
      appState.currentMonth.month + direction,
    );
    
    if (direction > 0) {
      // Don't go beyond current month + 1
      if (newMonth.isBefore(DateTime.now().add(const Duration(days: 32)))) {
        appState.setCurrentMonth(newMonth);
        Haptics.light();
      }
    } else {
      appState.setCurrentMonth(newMonth);
      Haptics.light();
    }
  }

  void _showMonthPicker(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      builder: (context) => MonthPickerSheet(
        selectedMonth: appState.currentMonth,
        onMonthSelected: (month) {
          appState.setCurrentMonth(month);
          Haptics.selection();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Widget _buildWeeklyChart(AppState appState) {
    // Generate mock weekly data - in a real app this would come from transactions
    final weeklyData = _generateWeeklyData(appState);
    final weekLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxValue = weeklyData.isNotEmpty ? weeklyData.reduce((a, b) => a > b ? a : b) : 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: DesignTokens.space3),
          child: Text(
            'This Week\'s Spending',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: DesignTokens.weightMedium,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        WeeklyBarChart(
          weeklyData: weeklyData,
          weekLabels: weekLabels,
          currencySymbol: appState.currency,
          maxValue: maxValue,
          barColor: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }

  List<double> _generateWeeklyData(AppState appState) {
    // In a real app, this would analyze transactions for the current week
    // For now, generate sample data based on current month totals
    final totalExpense = appState.currentMonthTotals['expense'] ?? 0;
    final dailyAverage = totalExpense / 30; // rough daily average
    
    return [
      dailyAverage * 0.8,  // Monday
      dailyAverage * 1.2,  // Tuesday  
      dailyAverage * 0.6,  // Wednesday
      dailyAverage * 1.5,  // Thursday
      dailyAverage * 2.0,  // Friday
      dailyAverage * 1.8,  // Saturday
      dailyAverage * 0.9,  // Sunday
    ];
  }

  Widget _buildRecentTransactions(BuildContext context, AppState appState) {
    final recentTransactions = appState.transactions.take(5).toList();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    // TODO: navigate to full transactions screen
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (recentTransactions.isEmpty)
              const SizedBox(height: 80, child: Center(child: Text('No transactions yet.', style: TextStyle(color: Colors.grey))))
            else
              ...recentTransactions.map((transaction) {
                final category = appState.categories.firstWhere((cat) => cat.id == transaction.categoryId, orElse: () => appState.categories.first);
                return TransactionCard(
                  transaction: transaction,
                  currencySymbol: appState.currency,
                  categoryName: category.name,
                  categoryIcon: category.icon,
                  categoryColor: category.color,
                );
              }),
          ],
        ),
      ),
    );
  }

  void _navigateToAddTransaction(BuildContext context, {bool? isIncome}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTransactionScreen(
          initialType: isIncome != null 
              ? (isIncome ? TransactionType.income : TransactionType.expense)
              : null,
        ),
      ),
    );
  }

  void _showQuickAddSheet(BuildContext context) {
    final appState = context.read<AppState>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => QuickAddSheet(
        categories: appState.categories,
        currencySymbol: appState.currency,
        onSave: (type, amount, categoryId, note) async {
          // Create and save the transaction
          final transaction = Transaction(
            amount: amount,
            categoryId: categoryId,
            type: type,
            date: DateTime.now(),
            note: note,
          );
          
          await appState.addTransaction(transaction);
          Haptics.success();
          
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

/// Body-only version for use in RootShell (no Scaffold/AppBar/FAB)
class HomeDashboardBody extends StatefulWidget {
  const HomeDashboardBody({super.key});

  @override
  State<HomeDashboardBody> createState() => _HomeDashboardBodyState();
}

class _HomeDashboardBodyState extends State<HomeDashboardBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().refreshData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        if (appState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => appState.refreshData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Balance Overview
                BalanceCard(
                  totalBalance: appState.totalBalance,
                  monthlyTotals: appState.currentMonthTotals,
                  currency: appState.currency,
                ),
                const SizedBox(height: 16),

                // Quick Actions
                QuickActionButtons(
                  onAddIncome: () => _navigateToAddTransaction(context, isIncome: true),
                  onAddExpense: () => _navigateToAddTransaction(context, isIncome: false),
                ),
                const SizedBox(height: 24),

                // Simple Chart Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly Overview',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: DesignTokens.weightSemiBold,
                          ),
                        ),
                        const SizedBox(height: DesignTokens.space4),
                        
                        // Mini Chart
                        SizedBox(
                          height: 120,
                          child: MiniChartWidget(
                            income: appState.currentMonthTotals['income'] ?? 0,
                            expense: appState.currentMonthTotals['expense'] ?? 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Recent Transactions Section
                _buildSimpleRecentTransactions(context, appState),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper method for simple recent transactions display
  Widget _buildSimpleRecentTransactions(BuildContext context, AppState appState) {
    final recentTransactions = appState.transactions.take(5).toList();
    
    if (recentTransactions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space6),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              ),
              const SizedBox(height: DesignTokens.space4),
              Text(
                'No transactions yet',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: DesignTokens.space2),
              Text(
                'Add your first transaction to get started',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Transactions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: DesignTokens.weightSemiBold,
          ),
        ),
        const SizedBox(height: DesignTokens.space4),
        ...recentTransactions.map((transaction) {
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
            margin: const EdgeInsets.only(bottom: DesignTokens.space2),
            child: ListTile(
              leading: Icon(
                category.icon,
                color: category.color,
              ),
              title: Text(category.name),
              subtitle: Text(transaction.note ?? ''),
              trailing: Text(
                '${transaction.type == TransactionType.income ? '+' : '-'}${appState.currency}${transaction.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: transaction.type == TransactionType.income
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  void _navigateToAddTransaction(BuildContext context, {required bool isIncome}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditTransactionScreen(
          initialType: isIncome ? TransactionType.income : TransactionType.expense,
        ),
      ),
    );
  }
}