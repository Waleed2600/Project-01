import 'package:flutter/material.dart';

// TODO[Ashir]: Implement savings goals with progress tracking, contributions
class SavingsGoalsScreen extends StatefulWidget {
  const SavingsGoalsScreen({super.key});

  @override
  State<SavingsGoalsScreen> createState() => _SavingsGoalsScreenState();
}

class _SavingsGoalsScreenState extends State<SavingsGoalsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goals'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.savings, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Savings Goals',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Track your savings progress',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
      // FloatingActionButton removed - handled by RootShell
    );
  }
}

/// Body-only version for use in RootShell (no Scaffold/AppBar/FAB)
class GoalsBody extends StatelessWidget {
  const GoalsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.savings, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Savings Goals',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Track your savings progress',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}