/// Data transfer object for category spending summaries
class CategorySum {

  CategorySum({
    required this.categoryId,
    required this.categoryName,
    required this.categoryColor,
    required this.total,
    required this.transactionCount,
  });

  /// Create from database query result
  factory CategorySum.fromMap(Map<String, dynamic> map) {
    return CategorySum(
      categoryId: map['categoryId']?.toInt() ?? 0,
      categoryName: map['categoryName']?.toString() ?? '',
      categoryColor: map['categoryColor']?.toString() ?? '#607D8B',
      total: map['total']?.toDouble() ?? 0.0,
      transactionCount: map['transactionCount']?.toInt() ?? 0,
    );
  }
  final int categoryId;
  final String categoryName;
  final String categoryColor;
  final double total;
  final int transactionCount;

  /// Convert to map
  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'categoryColor': categoryColor,
      'total': total,
      'transactionCount': transactionCount,
    };
  }

  /// Get percentage of total
  double getPercentage(double totalAmount) {
    if (totalAmount == 0) return 0.0;
    return (total / totalAmount) * 100;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategorySum &&
        other.categoryId == categoryId &&
        other.categoryName == categoryName &&
        other.categoryColor == categoryColor &&
        other.total == total &&
        other.transactionCount == transactionCount;
  }

  @override
  int get hashCode {
    return categoryId.hashCode ^
        categoryName.hashCode ^
        categoryColor.hashCode ^
        total.hashCode ^
        transactionCount.hashCode;
  }

  @override
  String toString() {
    return 'CategorySum(categoryId: $categoryId, categoryName: $categoryName, total: $total, count: $transactionCount)';
  }
}