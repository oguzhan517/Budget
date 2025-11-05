import 'dart:convert';


class BudgetModel {
  final String id;
  final String name;
  final String description;
  final DateTime date;
  final double amount;
  bool isIncome;

  BudgetModel({
    required this.id,
    required this.name,
    this.description = "no description",
    required this.date,
    required this.isIncome,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'date': date.toIso8601String(),
        'isIncome': isIncome,
        'amount': amount,
      };

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        date: DateTime.parse(json['date']),
        isIncome: json['isIncome'],
        amount: (json['amount'] as num).toDouble(),
      );

  static String encodeList(List<BudgetModel> records) =>
      json.encode(records.map((e) => e.toJson()).toList());

  static List<BudgetModel> decodeList(String str) =>
      (json.decode(str) as List).map((e) => BudgetModel.fromJson(e)).toList();

  BudgetModel copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? date,
    bool? isIncome,
    double? amount,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
      amount: amount ?? this.amount,
    );
  }
}

