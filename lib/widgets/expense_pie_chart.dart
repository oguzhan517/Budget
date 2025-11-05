import 'package:budget/riverpod/budget_provider.dart/hive_budget_provider.dart';
import 'package:fl_chart/fl_chart.dart' as charts;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpensePieChart extends ConsumerStatefulWidget {
  const ExpensePieChart({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends ConsumerState<ExpensePieChart> {
  Map<String, double> expenses = {};

  void calculateExpenses() {
    expenses.clear();
    final budgets = ref.watch(hiveBudgetProvider);
    
    // Her kategori için toplam harcamayı hesapla
    for (var budget in budgets) {
      if (budget.isIncome == false) {
        expenses[budget.categories] = 
            (expenses[budget.categories] ?? 0) + budget.amount;
      }
    }
  }

  List<charts.PieChartSectionData> _createSections(double total) {
    List<Color> colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];

    int index = 0;
    return expenses.entries.map((entry) {
      double percentage = (entry.value / total) * 100;
      Color color = colors[index % colors.length];
      index++;

      return charts.PieChartSectionData(
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        color: color,
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    calculateExpenses();
    
    // Toplam harcama
    double total = expenses.values.fold(0.0, (sum, val) => sum + val);

    if (expenses.isEmpty || total == 0) {
      return const Center(
        child: Text(
          'Henüz harcama yok',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return Column(
      children: [
        // Pasta grafiği
        SizedBox(
          height: 250,
          child: charts.PieChart(
            charts.PieChartData(
              sections: _createSections(total),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
              borderData: charts.FlBorderData(show: false),
            ),
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Legend (Açıklama)
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _buildLegend(),
        ),
      ],
    );
  }

  List<Widget> _buildLegend() {
    List<Color> colors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];

    int index = 0;
    return expenses.entries.map((entry) {
      Color color = colors[index % colors.length];
      index++;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.key}: ${entry.value.toStringAsFixed(2)} ₺',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      );
    }).toList();
  }
}