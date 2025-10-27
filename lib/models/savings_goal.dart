// TODO[Waleed]: Implement savings goal tracking and progress calculation logic
class SavingsGoal {

  SavingsGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0.0,
    required this.dueDate,
    this.completedDate,
    this.description,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Creates savings goal from Map (database)
  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      targetAmount: map['targetAmount']?.toDouble() ?? 0.0,
      currentAmount: map['currentAmount']?.toDouble() ?? 0.0,
      dueDate: DateTime.fromMillisecondsSinceEpoch(map['dueDate'] ?? 0),
      completedDate: map['completedDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedDate'])
          : null,
      description: map['description'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }
  final int? id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime dueDate;
  final DateTime? completedDate;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Creates a copy of this savings goal with the given fields replaced
  SavingsGoal copyWith({
    int? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    DateTime? dueDate,
    DateTime? completedDate,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      dueDate: dueDate ?? this.dueDate,
      completedDate: completedDate ?? this.completedDate,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Converts savings goal to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'dueDate': dueDate.millisecondsSinceEpoch,
      'completedDate': completedDate?.millisecondsSinceEpoch,
      'description': description,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  /// Calculates progress percentage (0.0 to 1.0)
  double get progressPercentage {
    if (targetAmount <= 0) return 0.0;
    final progress = currentAmount / targetAmount;
    return progress.clamp(0.0, 1.0);
  }

  /// Calculates remaining amount to reach goal
  double get remainingAmount {
    final remaining = targetAmount - currentAmount;
    return remaining > 0 ? remaining : 0.0;
  }

  /// Checks if goal is completed
  bool get isCompleted => currentAmount >= targetAmount;

  /// Checks if goal is overdue
  bool get isOverdue => DateTime.now().isAfter(dueDate) && !isCompleted;

  /// Calculates days left until due date
  int get daysLeft {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    return difference.inDays;
  }

  /// Calculates required daily savings to meet the goal
  double get requiredDailySavings {
    if (isCompleted || daysLeft <= 0) return 0.0;
    return remainingAmount / daysLeft;
  }

  /// Gets goal status
  SavingsGoalStatus get status {
    if (isCompleted) return SavingsGoalStatus.completed;
    if (isOverdue) return SavingsGoalStatus.overdue;
    if (daysLeft <= 7) return SavingsGoalStatus.urgent;
    return SavingsGoalStatus.active;
  }

  /// Validates savings goal data
  bool isValid() {
    return name.trim().isNotEmpty &&
        targetAmount > 0 &&
        currentAmount >= 0 &&
        dueDate.isAfter(DateTime.now().subtract(const Duration(days: 1)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavingsGoal &&
        other.id == id &&
        other.name == name &&
        other.targetAmount == targetAmount &&
        other.currentAmount == currentAmount &&
        other.dueDate == dueDate &&
        other.completedDate == completedDate &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        targetAmount.hashCode ^
        currentAmount.hashCode ^
        dueDate.hashCode ^
        completedDate.hashCode ^
        description.hashCode;
  }

  @override
  String toString() {
    return 'SavingsGoal(id: $id, name: $name, target: $targetAmount, current: $currentAmount, dueDate: $dueDate)';
  }
}

enum SavingsGoalStatus {
  active,
  urgent,
  overdue,
  completed,
}

extension SavingsGoalStatusExtension on SavingsGoalStatus {
  String get displayName {
    switch (this) {
      case SavingsGoalStatus.active:
        return 'Active';
      case SavingsGoalStatus.urgent:
        return 'Urgent';
      case SavingsGoalStatus.overdue:
        return 'Overdue';
      case SavingsGoalStatus.completed:
        return 'Completed';
    }
  }
}