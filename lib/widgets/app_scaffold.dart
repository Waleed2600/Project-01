import 'package:flutter/material.dart';

class AppScaffold extends StatelessWidget {

  const AppScaffold({
    Key? key,
    required this.body,
    this.currentIndex = 0,
    this.onTabSelected,
    this.appBarLeading,
    this.title = 'Personal Finance Manager',
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.floatingActionButtonHeroTag,
  }) : super(key: key);
  final Widget body;
  final int currentIndex;
  final ValueChanged<int>? onTabSelected;
  final Widget? appBarLeading;
  final String title;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final String? floatingActionButtonHeroTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: appBarLeading,
        title: Text(title),
        centerTitle: true,
      ),
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTabSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Transactions'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.flag), label: 'Goals'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
