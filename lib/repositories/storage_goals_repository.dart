import 'dart:async';
import '../storage/storage.dart';
import '../models/models.dart';

/// Repository adapter for savings goals data operations using AppStorage interface
/// Provides clean business logic API over the storage abstraction
class StorageGoalsRepository {

  StorageGoalsRepository(this._storage);
  final AppStorage _storage;
  
  // Stream controller for reactive updates
  final StreamController<List<Goal>> _goalsController = StreamController<List<Goal>>.broadcast();
  
  // Cache for goals
  List<Goal> _cachedGoals = [];
  DateTime? _lastCacheUpdate;
  static const Duration _cacheValidDuration = Duration(minutes: 5);
  
  /// Stream of all goals
  Stream<List<Goal>> get goals => _goalsController.stream;
  
  /// Get cached goals if available and fresh
  List<Goal> get cachedGoals => List.unmodifiable(_cachedGoals);

  // Core CRUD operations
  Future<int> insert(Goal goal) async {
    final goalMap = _goalToMap(goal);
    final id = await _storage.insertGoal(goalMap);
    await _refreshCache();
    return id;
  }

  Future<int> update(Goal goal) async {
    if (goal.id == null) throw ArgumentError('Goal ID is required for update');
    final goalMap = _goalToMap(goal);
    final rowsAffected = await _storage.updateGoal(goal.id!, goalMap);
    if (rowsAffected > 0) {
      await _refreshCache();
    }
    return rowsAffected;
  }

  Future<int> delete(int id) async {
    final rowsAffected = await _storage.deleteGoal(id);
    if (rowsAffected > 0) {
      await _refreshCache();
    }
    return rowsAffected;
  }

  Future<Goal?> getById(int id) async {
    final goals = await getAll();
    try {
      return goals.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }

  // Query operations
  Future<List<Goal>> getAll({bool forceRefresh = false}) async {
    // Check if cache is valid and not forced refresh
    if (!forceRefresh && _isCacheValid()) {
      return _cachedGoals;
    }
    
    await _refreshCache();
    return _cachedGoals;
  }

  Future<List<Goal>> getActiveGoals() async {
    final allGoals = await getAll();
    return allGoals.where((goal) => !goal.isCompleted).toList();
  }

  Future<List<Goal>> getCompletedGoals() async {
    final allGoals = await getAll();
    return allGoals.where((goal) => goal.isCompleted).toList();
  }

  Future<List<Goal>> getOverdueGoals() async {
    final allGoals = await getAll();
    final now = DateTime.now();
    return allGoals.where((goal) => 
      !goal.isCompleted && 
      goal.dueDate != null && 
      goal.dueDate!.isBefore(now)
    ).toList();
  }

  // Goal management operations
  Future<bool> contribute(int goalId, double amount) async {
    final goal = await getById(goalId);
    if (goal == null) return false;
    
    final updatedGoal = goal.copyWith(
      currentAmount: goal.currentAmount + amount,
      updatedAt: DateTime.now(),
    );
    
    final rowsAffected = await update(updatedGoal);
    return rowsAffected > 0;
  }

  Future<bool> withdraw(int goalId, double amount) async {
    final goal = await getById(goalId);
    if (goal == null) return false;
    
    final newAmount = (goal.currentAmount - amount).clamp(0.0, goal.targetAmount);
    final updatedGoal = goal.copyWith(
      currentAmount: newAmount,
      updatedAt: DateTime.now(),
    );
    
    final rowsAffected = await update(updatedGoal);
    return rowsAffected > 0;
  }

  // Analytics and statistics
  Future<Map<String, dynamic>> getGoalsStats() async {
    final goals = await getAll();
    
    final activeGoals = goals.where((g) => !g.isCompleted).toList();
    final completedGoals = goals.where((g) => g.isCompleted).toList();
    final overdueGoals = await getOverdueGoals();
    
    final totalTarget = goals.fold<double>(0, (sum, goal) => sum + goal.targetAmount);
    final totalSaved = goals.fold<double>(0, (sum, goal) => sum + goal.currentAmount);
    final totalRemaining = totalTarget - totalSaved;
    
    final overallProgress = totalTarget > 0 ? (totalSaved / totalTarget * 100) : 0.0;
    
    return {
      'total': goals.length,
      'active': activeGoals.length,
      'completed': completedGoals.length,
      'overdue': overdueGoals.length,
      'totalTarget': totalTarget,
      'totalSaved': totalSaved,
      'totalRemaining': totalRemaining,
      'overallProgress': overallProgress,
      'lastUpdate': _lastCacheUpdate,
    };
  }

  Future<List<Goal>> getGoalsNearDeadline({int daysThreshold = 7}) async {
    final activeGoals = await getActiveGoals();
    final thresholdDate = DateTime.now().add(Duration(days: daysThreshold));
    
    return activeGoals.where((goal) =>
      goal.dueDate != null &&
      goal.dueDate!.isBefore(thresholdDate) &&
      goal.dueDate!.isAfter(DateTime.now())
    ).toList();
  }

  Future<List<Goal>> getGoalsByProgress({
    double minProgress = 0.0,
    double maxProgress = 100.0,
  }) async {
    final goals = await getAll();
    
    return goals.where((goal) {
      final progress = goal.progressPercentage;
      return progress >= minProgress && progress <= maxProgress;
    }).toList();
  }

  // Utility methods
  Future<List<Goal>> searchGoals(String query) async {
    final allGoals = await getAll();
    return allGoals.where((goal) =>
      goal.name.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  Future<Goal?> findByName(String name) async {
    final goals = await getAll();
    try {
      return goals.firstWhere(
        (g) => g.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  Future<List<Goal>> getGoalsSortedBy(String sortBy, {bool ascending = true}) async {
    final goals = await getAll();
    
    switch (sortBy) {
      case 'name':
        goals.sort((a, b) => ascending 
          ? a.name.compareTo(b.name)
          : b.name.compareTo(a.name));
        break;
      case 'target':
        goals.sort((a, b) => ascending 
          ? a.targetAmount.compareTo(b.targetAmount)
          : b.targetAmount.compareTo(a.targetAmount));
        break;
      case 'current':
        goals.sort((a, b) => ascending 
          ? a.currentAmount.compareTo(b.currentAmount)
          : b.currentAmount.compareTo(a.currentAmount));
        break;
      case 'progress':
        goals.sort((a, b) => ascending 
          ? a.progressPercentage.compareTo(b.progressPercentage)
          : b.progressPercentage.compareTo(a.progressPercentage));
        break;
      case 'dueDate':
        goals.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return ascending ? 1 : -1;
          if (b.dueDate == null) return ascending ? -1 : 1;
          return ascending 
            ? a.dueDate!.compareTo(b.dueDate!)
            : b.dueDate!.compareTo(a.dueDate!);
        });
        break;
      case 'created':
        goals.sort((a, b) => ascending 
          ? a.createdAt.compareTo(b.createdAt)
          : b.createdAt.compareTo(a.createdAt));
        break;
      default:
        // Default to creation date descending
        goals.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    
    return goals;
  }

  Future<Map<String, dynamic>> getGoalSummary(int goalId) async {
    final goal = await getById(goalId);
    if (goal == null) return {};
    
    final daysLeft = goal.dueDate?.difference(DateTime.now()).inDays;
    
    final isOverdue = daysLeft != null && daysLeft < 0;
    final remainingAmount = goal.remainingAmount;
    final dailyTargetAmount = daysLeft != null && daysLeft > 0 
      ? remainingAmount / daysLeft 
      : null;
    
    return {
      'goal': goal,
      'progressPercentage': goal.progressPercentage,
      'remainingAmount': remainingAmount,
      'daysLeft': daysLeft,
      'isOverdue': isOverdue,
      'isCompleted': goal.isCompleted,
      'dailyTargetAmount': dailyTargetAmount,
    };
  }

  /// Check if cached data is still valid
  bool _isCacheValid() {
    if (_lastCacheUpdate == null || _cachedGoals.isEmpty) {
      return false;
    }
    
    final now = DateTime.now();
    return now.difference(_lastCacheUpdate!) < _cacheValidDuration;
  }

  /// Refresh goals cache and notify listeners
  Future<void> _refreshCache() async {
    final goalMaps = await _storage.listGoals();
    _cachedGoals = goalMaps.map(_mapToGoal).toList();
    _lastCacheUpdate = DateTime.now();
    _goalsController.add(_cachedGoals);
  }

  /// Convert Goal to Map for storage
  Map<String, Object?> _goalToMap(Goal goal) {
    return {
      if (goal.id != null) 'id': goal.id,
      'name': goal.name,
      'targetAmount': goal.targetAmount,
      'currentAmount': goal.currentAmount,
      'dueDate': goal.dueDate?.millisecondsSinceEpoch,
      'createdAt': goal.createdAt.millisecondsSinceEpoch,
      'updatedAt': goal.updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Convert Map from storage to Goal
  Goal _mapToGoal(Map<String, Object?> map) {
    return Goal(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      targetAmount: (map['targetAmount'] as num?)?.toDouble() ?? 0.0,
      currentAmount: (map['currentAmount'] as num?)?.toDouble() ?? 0.0,
      dueDate: map['dueDate'] != null 
        ? DateTime.fromMillisecondsSinceEpoch((map['dueDate'] as num).toInt())
        : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch((map['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch((map['updatedAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  /// Force refresh cache from database
  Future<void> refreshCache() async {
    await _refreshCache();
  }

  /// Clear cache (useful for testing)
  void clearCache() {
    _cachedGoals.clear();
    _lastCacheUpdate = null;
  }

  /// Dispose resources
  void dispose() {
    _goalsController.close();
  }
}