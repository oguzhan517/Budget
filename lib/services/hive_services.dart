import 'package:budget/models/budget_hive_model.dart';
import 'package:hive/hive.dart';

class HiveServices {
  static final box = Hive.box<BudgetHiveModel>("hive_budgets");

  static List<BudgetHiveModel> getAll() => box.values.toList();
  static void add(BudgetHiveModel model) => box.add(model);
  static void delete(String id) {
    final key = box.keys.firstWhere(
      (key) => box.get(key)!.id == id,
      orElse: () => null,
    );
    if (key != null) {
      box.delete(key);
    }
  }

  static Future<void> toggleIsIncome(String id) async {
    final list = HiveServices.getAll();
    final index = list.indexWhere((element) => element.id == id);
    if (index == -1) return; // bulunamadıysa çık

    final model = list[index];
    if(model.isIncome) {
      model.categories = "ekstra"; // varsayılan kategori
    } else {
      model.categories = "gelir"; // varsayılan kategori
    }
    model.isIncome = !model.isIncome;
    await box.putAt(index, model);
  }

  static List<BudgetHiveModel> todaysBudgets() {
    final now = DateTime.now();
    final list = box.values
        .toList()
        .where((element) =>
            element.date.year == now.year &&
            element.date.month == now.month &&
            element.date.day == now.day)
        .toList();
    return list;
  }

  static List<BudgetHiveModel> thisMonths() {
    final now = DateTime.now();
    final list = box.values
        .toList()
        .where((element) =>
            element.date.year == now.year && element.date.month == now.month)
        .toList();
    return list;
  }

  static List<BudgetHiveModel> lastWeeks() {
    final now = DateTime.now();
    final list = box.values
        .toList()
        .where((element) =>
            now.difference(element.date).inDays < 7 &&
            now.difference(element.date).inDays > 0)
        .toList();
    return list;
  }
}
