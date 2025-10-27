import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../screens/home_dashboard_screen.dart';
import '../screens/transactions_list_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/savings_goals_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/add_edit_transaction_screen.dart';


/// Root shell that manages navigation between main app sections
/// Provides single AppBar and BottomNavigationBar to avoid duplicates
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _currentIndex = 0;

  // Tab titles for the app bar
  static const List<String> _titles = [
    'Dashboard',
    'Transactions', 
    'Reports',
    'Goals',
    'Settings',
  ];

  // Body widgets for each tab (scaffold-free versions)
  late final List<Widget> _bodies = [
    const HomeDashboardBody(),
    const TransactionsBody(),
    const ReportsBody(),
    const GoalsBody(),
    const SettingsBody(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: _bodies[_currentIndex],
      ),
      floatingActionButton: _fabFor(_currentIndex),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          HapticFeedback.selectionClick();
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  /// Returns FloatingActionButton for specific tabs, null otherwise
  Widget? _fabFor(int index) {
    if (index == 1) { // Transactions tab
      return FloatingActionButton(
        onPressed: _onAddTransactionPressed,
        tooltip: 'Add Transaction',
        child: const Icon(Icons.add),
      );
    }
    return null;
  }

  /// Handles add transaction button press
  void _onAddTransactionPressed() {
    // Navigate directly to add transaction screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddEditTransactionScreen(),
      ),
    );
  }
}