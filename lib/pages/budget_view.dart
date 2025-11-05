import 'package:budget/widgets/budget.dart';
import 'package:budget/widgets/statcard.dart';
import 'package:fl_chart/fl_chart.dart' as charts;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// State provider for toggling between bar and pie chart view
final showPieChartProvider = StateProvider<bool>((ref) => false);

/// 🔹 Combined income-expense overview + list
Widget buildBudgetView(
  List<double> incomeExpense,
  List budgets,
  int tabId,
  WidgetRef ref,
) {
  final showPieChart = ref.watch(showPieChartProvider);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Header section with switch between bar and pie chart view
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              Icons.bar_chart,
              color: !showPieChart ? Colors.blue : Colors.grey,
              size: 20,
            ),
            Switch(
              value: showPieChart,
              onChanged: (value) {
                ref.read(showPieChartProvider.notifier).state = value;
              },
            ),
            Icon(
              Icons.pie_chart,
              color: showPieChart ? Colors.blue : Colors.grey,
              size: 20,
            ),
          ],
        ),
      ),

      // Toggle between cards and pie chart view with animation
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: showPieChart
              ? _buildPieChartView(incomeExpense, budgets)
              : _buildCardsView(incomeExpense),
        ),
      ),

      // Scrollable list of budget items
      Expanded(
        child: ListView.builder(
          itemCount: budgets.length,
          itemBuilder: (_, i) => Budget(item: budgets[i], tabId: tabId),
        ),
      ),
    ],
  );
}

// Card-style income-expense summary view
Widget _buildCardsView(List<double> incomeExpense) {
  return Column(
    key: const ValueKey('cards'),
    children: [
      Center(
        child: Text(
          "Remaining amount: ${(incomeExpense[0] - incomeExpense[1]).toStringAsFixed(2)} ₺",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StatCard(
            title: "Income",
            amount: incomeExpense[0],
            color: Colors.green,
          ),
          StatCard(
            title: "Expense",
            amount: incomeExpense[1],
            color: Colors.red,
          ),
        ],
      ),
    ],
  );
}

// Pie chart summary view
Widget _buildPieChartView(List<double> incomeExpense, List budgets) {
  // Group expenses by category
  Map<String, double> expenses = {};

  for (var budget in budgets) {
    if (budget.isIncome == false) {
      expenses[budget.categories] =
          (expenses[budget.categories] ?? 0) + budget.amount;
    }
  }

  double total = expenses.values.fold(0.0, (sum, val) => sum + val);

  // If there are no expenses, show a placeholder message
  if (expenses.isEmpty || total == 0) {
    return Column(
      key: const ValueKey('empty-pie'),
      children: [
        Icon(
          Icons.pie_chart_outline,
          size: 60,
          color: Colors.grey[300],
        ),
        const SizedBox(height: 12),
        Text(
          'No expenses yet',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  return Column(
    key: const ValueKey('pie'),
    children: [
      // Total expense summary
      Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Expense',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${total.toStringAsFixed(2)} ₺',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 32),

      // Pie chart visualization
      SizedBox(
        height: 200,
        child: charts.PieChart(
          charts.PieChartData(
            sections: _createSections(expenses, total),
            centerSpaceRadius: 40,
            sectionsSpace: 2,
            borderData: charts.FlBorderData(show: false),
          ),
        ),
      ),

      const SizedBox(height: 40),

      // Legend (category-color mapping)
      Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: _buildLegend(expenses),
      ),
    ],
  );
}

// Create sections for the pie chart
List<charts.PieChartSectionData> _createSections(
  Map<String, double> expenses,
  double total,
) {
  List<Color> colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
    Colors.cyan,
    Colors.lime,
  ];

  int index = 0;
  return expenses.entries.map((entry) {
    double percentage = (entry.value / total) * 100;
    Color color = colors[index % colors.length];
    index++;

    return charts.PieChartSectionData(
      value: entry.value,
      title: percentage > 5 ? '${percentage.toStringAsFixed(1)}%' : '',
      color: color,
      radius: 80,
      titleStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }).toList();
}

// Create legend elements for each category
List<Widget> _buildLegend(Map<String, double> expenses) {
  List<Color> colors = [
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
    Colors.pink,
    Colors.amber,
    Colors.cyan,
    Colors.lime,
  ];

  int index = 0;
  return expenses.entries.map((entry) {
    Color color = colors[index % colors.length];
    index++;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${entry.key}: ${entry.value.toStringAsFixed(0)} ₺',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }).toList();
}
