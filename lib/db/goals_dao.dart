import 'package:sqflite/sqflite.dart';
import '../models/models.dart' as models;

/// Data access object for savings goals
class GoalsDao {
  
  GoalsDao(this._db);
  final Database _db;
  
  /// Get all goals ordered by due date
  Future<List<models.Goal>> listAll() async {
    final results = await _db.query(
      'goals',
      orderBy: 'dueDate ASC, createdAt DESC',
    );
    
    return results.map((map) => models.Goal.fromMap(map)).toList();
  }
  
  /// Insert a new goal
  Future<int> insert(models.Goal goal) async {
    final map = goal.toInsertMap();
    map['createdAt'] = DateTime.now().millisecondsSinceEpoch;
    map['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    return await _db.insert('goals', map);
  }
  
  /// Update an existing goal
  Future<int> update(models.Goal goal) async {
    final map = goal.toMap();
    map['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
    
    return await _db.update(
      'goals',
      map,
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }
  
  /// Delete a goal
  Future<int> delete(int id) async {
    return await _db.delete(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  /// Contribute to a goal (add amount to currentAmount)
  Future<int> contribute(int goalId, double amount) async {
    if (amount <= 0) return 0;
    
    return await _db.rawUpdate('''
      UPDATE goals 
      SET currentAmount = currentAmount + ?,
          updatedAt = ?
      WHERE id = ?
    ''', [
      amount,
      DateTime.now().millisecondsSinceEpoch,
      goalId,
    ]);
  }
  
  /// Get goal by ID
  Future<models.Goal?> getById(int id) async {
    final results = await _db.query(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (results.isEmpty) return null;
    return models.Goal.fromMap(results.first);
  }
  
  /// Get active goals (not completed)
  Future<List<models.Goal>> getActiveGoals() async {
    final results = await _db.rawQuery('''
      SELECT * FROM goals
      WHERE currentAmount < targetAmount
      ORDER BY dueDate ASC, createdAt DESC
    ''');
    
    return results.map((map) => models.Goal.fromMap(map)).toList();
  }
  
  /// Get completed goals
  Future<List<models.Goal>> getCompletedGoals() async {
    final results = await _db.rawQuery('''
      SELECT * FROM goals
      WHERE currentAmount >= targetAmount
      ORDER BY updatedAt DESC
    ''');
    
    return results.map((map) => models.Goal.fromMap(map)).toList();
  }
  
  /// Get overdue goals
  Future<List<models.Goal>> getOverdueGoals() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    
    final results = await _db.rawQuery('''
      SELECT * FROM goals
      WHERE dueDate IS NOT NULL 
        AND dueDate < ?
        AND currentAmount < targetAmount
      ORDER BY dueDate ASC
    ''', [now]);
    
    return results.map((map) => models.Goal.fromMap(map)).toList();
  }
  
  /// Get goals due soon (within next N days)
  Future<List<models.Goal>> getGoalsDueSoon(int days) async {
    final now = DateTime.now();
    final futureDate = now.add(Duration(days: days));
    
    final results = await _db.rawQuery('''
      SELECT * FROM goals
      WHERE dueDate IS NOT NULL 
        AND dueDate >= ?
        AND dueDate <= ?
        AND currentAmount < targetAmount
      ORDER BY dueDate ASC
    ''', [
      now.millisecondsSinceEpoch,
      futureDate.millisecondsSinceEpoch,
    ]);
    
    return results.map((map) => models.Goal.fromMap(map)).toList();
  }
  
  /// Get total saved across all goals
  Future<double> getTotalSaved() async {
    final result = await _db.rawQuery('''
      SELECT COALESCE(SUM(currentAmount), 0) as total
      FROM goals
    ''');
    
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
  
  /// Get total target across all goals
  Future<double> getTotalTarget() async {
    final result = await _db.rawQuery('''
      SELECT COALESCE(SUM(targetAmount), 0) as total
      FROM goals
    ''');
    
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
  
  /// Get goal statistics
  Future<Map<String, dynamic>> getGoalStats() async {
    final totalSaved = await getTotalSaved();
    final totalTarget = await getTotalTarget();
    final activeGoals = await getActiveGoals();
    final completedGoals = await getCompletedGoals();
    final overdueGoals = await getOverdueGoals();
    
    return {
      'totalSaved': totalSaved,
      'totalTarget': totalTarget,
      'progress': totalTarget > 0 ? (totalSaved / totalTarget) : 0.0,
      'activeCount': activeGoals.length,
      'completedCount': completedGoals.length,
      'overdueCount': overdueGoals.length,
    };
  }
  
  /// Check if goal name exists (for validation)
  Future<bool> nameExists(String name, {int? excludeId}) async {
    String whereClause = 'LOWER(name) = LOWER(?)';
    List<dynamic> whereArgs = [name];
    
    if (excludeId != null) {
      whereClause += ' AND id != ?';
      whereArgs.add(excludeId);
    }
    
    final results = await _db.query(
      'goals',
      where: whereClause,
      whereArgs: whereArgs,
      limit: 1,
    );
    
    return results.isNotEmpty;
  }
  
  /// Withdraw from a goal (subtract amount from currentAmount)
  Future<int> withdraw(int goalId, double amount) async {
    if (amount <= 0) return 0;
    
    return await _db.rawUpdate('''
      UPDATE goals 
      SET currentAmount = MAX(0, currentAmount - ?),
          updatedAt = ?
      WHERE id = ?
    ''', [
      amount,
      DateTime.now().millisecondsSinceEpoch,
      goalId,
    ]);
  }
}