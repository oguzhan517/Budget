import 'dart:async';

import 'package:budget/models/budget_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BudgetNotifier extends StateNotifier<List<BudgetModel>> {
  BudgetNotifier() : super([]);
  final _key = "budgets_key";

  Future<void> loadAllBudgets() async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);
    if (data!.isEmpty) {
      state = [];
    } else {
      state = BudgetModel.decodeList(data);
    }
  }

  Future<void> addBudget(BudgetModel budget) async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);
    if (data == null) {
      List<BudgetModel> decodedData = [budget];
      final encodedNewData = BudgetModel.encodeList(decodedData);
      await pref.setString(_key, encodedNewData);
      state = decodedData;
    } else {
      List<BudgetModel> decodedData = BudgetModel.decodeList(data);
      decodedData.add(budget);
      final encodedNewData = BudgetModel.encodeList(decodedData);
      await pref.setString(_key, encodedNewData);
      state = decodedData;
    }
  }

  Future<void> removeBudget(String id) async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);
    List<BudgetModel> decodedData = BudgetModel.decodeList(data!);
    decodedData.removeWhere((element) => element.id == id);
    final encodedNewData = BudgetModel.encodeList(decodedData);
    pref.setString(_key, encodedNewData);
    state = decodedData;
  }

  Future<void> toggleIncome(String id, int tabId) async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);
    List<BudgetModel> decodedData = BudgetModel.decodeList(data!);

    BudgetModel budget = decodedData.firstWhere((element) => element.id == id);
    budget.isIncome = !budget.isIncome;
    final index = decodedData.indexWhere((element) => element.id == id);
    decodedData.removeWhere((element) => element.id == id);
    decodedData.insert(index, budget);
    final encodedNewData = BudgetModel.encodeList(decodedData);
    pref.setString(_key, encodedNewData);
    state = decodedData;
  }

  Future<void> lastWeeksBudget() async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);

    if (data == null || data.isEmpty) {
      state = [];
      return;
    }

    final allBudgets = BudgetModel.decodeList(data);
    final now = DateTime.now();

    // 🔹 Son 7 gün içindekileri filtrele
    final filtered = allBudgets.where((element) {
      final diff = now.difference(element.date).inDays;
      return diff >= 0 && diff < 7; // geçmiş 7 güne ait olanlar
    }).toList();

    state = filtered;
  }

  Future<void> todaysBudget() async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString(_key);

    if (data == null || data.isEmpty) {
      state = [];
      return;
    }
    final allBudgets = BudgetModel.decodeList(data);
    final now = DateTime.now();

    // 🔹 Son 7 gün içindekileri filtrele
    final filtered =
        allBudgets.where((element) => element.date.day == now.day).toList();

    state = filtered;
  }
}

final budgetNotifierProvider =
    StateNotifierProvider<BudgetNotifier, List<BudgetModel>>(
        (ref) => BudgetNotifier());
final budgetFutureProvider = FutureProvider((ref) async {
  final api = ref.watch(budgetNotifierProvider.notifier);
  return api.loadAllBudgets(); //

//   final budgetRepositoryProvider = Provider((ref) => BudgetRepository());
// final budgetNotifierProvider =
//     StateNotifierProvider<BudgetNotifier, List<BudgetModel>>((ref) {
//   final repo = ref.watch(budgetRepositoryProvider);
//   return BudgetNotifier(repo);
// });
});
