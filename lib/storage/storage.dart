/// Abstract storage interface for cross-platform data persistence
/// Supports SQLite (Mobile/Desktop) and IndexedDB via sembast_web (Web)
abstract class AppStorage {
  /// Initialize storage backend (open database, setup stores, etc.)
  Future<void> init();

  // Transaction operations
  Future<int> insertTx(Map<String, Object?> tx);
  Future<List<Map<String, Object?>>> listTxByMonth(
    int year, 
    int month, {
    String? type,
    int? categoryId,
    String? search,
  });
  Future<int> updateTx(int id, Map<String, Object?> tx);
  Future<int> deleteTx(int id);
  Future<Map<String, Object?>?> getTxById(int id);
  Future<List<Map<String, Object?>>> getRecentTx(int limit);
  Future<double> sumTxByType(int year, int month, String type);

  // Category operations
  Future<void> ensureSeedCategories();
  Future<List<Map<String, Object?>>> listCategories({String? type});
  Future<int> upsertCategory(Map<String, Object?> cat);
  Future<int> deleteCategory(int id);
  Future<int> getCategoryCount();

  // Goals operations (optional - for future use)
  Future<int> insertGoal(Map<String, Object?> goal);
  Future<List<Map<String, Object?>>> listGoals();
  Future<int> updateGoal(int id, Map<String, Object?> goal);
  Future<int> deleteGoal(int id);

  /// Close storage connection
  Future<void> close();
}