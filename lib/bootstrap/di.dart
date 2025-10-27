import '../storage/storage_bootstrap.dart';
import '../storage/storage.dart';
import '../repositories/storage_transactions_repository.dart';
import '../repositories/storage_categories_repository.dart';
import '../repositories/storage_goals_repository.dart';

class DI {
  DI({
    required this.storage,
    required this.transactions,
    required this.categories,
    required this.goals,
  });

  final AppStorage storage;
  final StorageTransactionsRepository transactions;
  final StorageCategoriesRepository categories;
  final StorageGoalsRepository goals;

  static Future<DI> bootstrap() async {
    final storage = await StorageBootstrap.bootstrap();
    await storage.ensureSeedCategories();
    return DI(
      storage: storage,
      transactions: StorageTransactionsRepository(storage),
      categories: StorageCategoriesRepository(storage),
      goals: StorageGoalsRepository(storage),
    );
  }
}