import 'package:budget/models/budget_hive_model.dart';
import 'package:budget/services/hive_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HiveBudgetNotifier extends StateNotifier<List<BudgetHiveModel>> {
  HiveBudgetNotifier() : super(HiveServices.getAll());

  void addBudget(BudgetHiveModel budget) {
    HiveServices.add(budget);
    state = HiveServices.getAll();
  }

  void removeBudget(String id) {
    HiveServices.delete(id);
    state = HiveServices.getAll();
  }

  Future<void> toggleIsIncome(String id, int tabId) async {
    await HiveServices.toggleIsIncome(id);
    if (tabId == 1) {
      state = HiveServices.todaysBudgets();
    } else if (tabId == 2) {
      state = HiveServices.lastWeeks();
    } else if (tabId == 3) {
      state = HiveServices.thisMonths();
    } else {
      state = HiveServices.getAll();
    }
  }

  void loadBudgets() {
    state = HiveServices.getAll();
  }

  void updateBudgets(List<BudgetHiveModel> budgets) {
    state = budgets;
  }
}

final hiveBudgetProvider =
    StateNotifierProvider<HiveBudgetNotifier, List<BudgetHiveModel>>(
        (ref) => HiveBudgetNotifier());
