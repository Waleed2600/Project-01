import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

// TODO[Ashir]: Implement settings UI, preferences, export options, about
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Currency Setting
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Currency'),
                subtitle: Text('${appState.currency} (${_getCurrencyName(appState.currency)})'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showCurrencySelector(context, appState),
              ),
              const Divider(),

              // Dark Mode Toggle
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Dark Mode'),
                subtitle: const Text('Use dark theme'),
                value: _darkMode,
                onChanged: (value) {
                  setState(() => _darkMode = value);
                  // TODO: Implement theme switching
                },
              ),
              const Divider(),

              // Budget Alerts
              const ListTile(
                leading: Icon(Icons.notifications),
                title: Text('Budget Alerts'),
                subtitle: Text('Manage notification preferences'),
                trailing: Icon(Icons.chevron_right),
              ),
              const Divider(),

              // Export Data
              ListTile(
                leading: const Icon(Icons.file_download),
                title: const Text('Export Data'),
                subtitle: const Text('Export transactions to CSV'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _exportData(context, appState),
              ),
              const Divider(),

              // Privacy Section
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.security, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text('Privacy', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'All your financial data is stored locally on your device. No information is sent to external servers or shared with third parties.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // About Section
              const ListTile(
                leading: Icon(Icons.info),
                title: Text('About'),
                subtitle: Text('Personal Finance Manager v1.0.0'),
                trailing: Icon(Icons.chevron_right),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getCurrencyName(String symbol) {
    switch (symbol) {
      case '\$':
        return 'USD';
      case '€':
        return 'EUR';
      case '£':
        return 'GBP';
      case '¥':
        return 'JPY';
      default:
        return 'Custom';
    }
  }

  void _showCurrencySelector(BuildContext context, AppState appState) {
    final currencies = ['\$', '€', '£', '¥'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: currencies.map((currency) => RadioListTile<String>(
            title: Text('$currency (${_getCurrencyName(currency)})'),
            value: currency,
            groupValue: appState.currency,
            onChanged: (value) {
              if (value != null) {
                // TODO: Update currency in AppState
                Navigator.pop(context);
              }
            },
          )).toList(),
        ),
      ),
    );
  }

  void _exportData(BuildContext context, AppState appState) {
    // TODO: Implement CSV export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export feature coming soon!')),
    );
  }
}

/// Body-only version for use in RootShell (no Scaffold/AppBar)
class SettingsBody extends StatefulWidget {
  const SettingsBody({super.key});

  @override
  State<SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<SettingsBody> {
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Currency Setting
            ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Currency'),
              subtitle: Text('${appState.currency} (${_getCurrencyName(appState.currency)})'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showCurrencySelector(context, appState),
            ),
            const Divider(),

            // Dark Mode Toggle
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              subtitle: const Text('Use dark theme'),
              value: _darkMode,
              onChanged: (value) {
                setState(() => _darkMode = value);
                // TODO: Implement theme switching
              },
            ),
            const Divider(),

            // Export Data
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Export Data'),
              subtitle: const Text('Export transactions to CSV'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _exportData(context, appState),
            ),
            const Divider(),

            // About
            const ListTile(
              leading: Icon(Icons.info),
              title: Text('About'),
              subtitle: Text('Personal Finance Manager v1.0.0'),
            ),
          ],
        );
      },
    );
  }

  String _getCurrencyName(String symbol) {
    switch (symbol) {
      case '£':
        return 'British Pound';
      case '\$':
        return 'US Dollar';
      case '€':
        return 'Euro';
      default:
        return 'Unknown';
    }
  }

  void _showCurrencySelector(BuildContext context, AppState appState) {
    const currencies = ['£', '\$', '€'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: currencies.map((currency) => RadioListTile<String>(
            title: Text('$currency ${_getCurrencyName(currency)}'),
            value: currency,
            groupValue: appState.currency,
            onChanged: (value) {
              if (value != null) {
                // TODO: Update currency in AppState
                Navigator.pop(context);
              }
            },
          )).toList(),
        ),
      ),
    );
  }

  void _exportData(BuildContext context, AppState appState) {
    // TODO: Implement CSV export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export feature coming soon!')),
    );
  }
}