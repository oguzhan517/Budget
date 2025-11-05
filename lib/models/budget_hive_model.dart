import 'package:hive/hive.dart';

part "budget_hive_model.g.dart";

enum Categories {
  seyahat,
  giyim,
  gida,
  elektronik,
  kitap,
  kozmetik,
  sosyal,
  ekstra
}

@HiveType(typeId: 0)
class BudgetHiveModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  bool isIncome;

  @HiveField(5)
  String categories;

  BudgetHiveModel(
      {required this.name,
      required this.categories,
      required this.date,
      required this.amount,
      required this.id,
      required this.isIncome});
}
