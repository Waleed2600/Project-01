import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'shell/root_shell.dart';
import 'screens/add_edit_transaction_screen.dart';
import 'bootstrap/di.dart';
import 'storage/storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootstrapApp());
}

class BootstrapApp extends StatelessWidget {
  const BootstrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DI>(
      future: DI.bootstrap(),
      builder: (context, snap) {
        if (snap.hasError) {
          if (kDebugMode) {
            print('Bootstrap error: ${snap.error}');
          }
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('Failed to initialize app'),
                    const SizedBox(height: 8),
                    Text('${snap.error}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Force rebuild to retry
                        (context as Element).markNeedsBuild();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!snap.hasData) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Initializing Finance Manager...')
                  ],
                ),
              ),
            ),
          );
        }

        final di = snap.data!;
        return MultiProvider(
          providers: [
            Provider<AppStorage>.value(value: di.storage),
            Provider.value(value: di.transactions),
            Provider.value(value: di.categories),
            Provider.value(value: di.goals),
            ChangeNotifierProvider(create: (context) => AppState()),
          ],
          child: const PersonalFinanceApp(),
        );
      },
    );
  }
}

class PersonalFinanceApp extends StatelessWidget {
  const PersonalFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          title: 'UG26 Finance',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _getThemeMode(appState.themeMode), 
          home: const RootShell(),
          routes: {
            '/add-transaction': (context) => const AddEditTransactionScreen(),
          },
        );
      },
    );
  }

  ThemeMode _getThemeMode(String mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}