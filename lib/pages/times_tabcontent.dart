import 'package:budget/pages/budget_view.dart';
import 'package:budget/riverpod/budget_provider.dart/hive_budget_provider.dart';
import 'package:budget/services/hive_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// Main widget for displaying budgets filtered by time (All, Today, Week, Month)
class TimesTabContent extends ConsumerStatefulWidget {
  const TimesTabContent({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _TimesTabContentState();
}

class _TimesTabContentState extends ConsumerState<TimesTabContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _date = DateTime.now();

  // Calculate total income and expense
  List<double> calculateIncome(WidgetRef ref) {
    final state = ref.watch(hiveBudgetProvider);
    List<double> incomeExpense = [0.0, 0.0];
    if (state.isEmpty) return incomeExpense;

    for (var element in state) {
      if (element.isIncome) {
        incomeExpense[0] += element.amount;
      } else {
        incomeExpense[1] += element.amount;
      }
    }
    return incomeExpense;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Load all budgets after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hiveBudgetProvider.notifier).loadBudgets();
    });

    // Listen for tab changes and update budgets accordingly
    _tabController.addListener(() {
      final notifier = ref.read(hiveBudgetProvider.notifier);
      if (_tabController.indexIsChanging) return;

      switch (_tabController.index) {
        case 0:
          notifier.loadBudgets(); // All budgets
          break;
        case 1:
          notifier.updateBudgets(HiveServices.todaysBudgets()); // Today
          break;
        case 2:
          notifier.updateBudgets(HiveServices.lastWeeks()); // This week
          break;
        case 3:
          notifier.updateBudgets(HiveServices.thisMonths()); // This month
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat("MMM").format(_date);
    final incomeExpense = calculateIncome(ref);
    final budgets = ref.watch(hiveBudgetProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 800;

          // Main tab content (shared by both desktop and mobile)
          final tabView = Column(
            children: [
              Material(
                elevation: isWide ? 2 : 0,
                color: Colors.white,
                surfaceTintColor: Colors.transparent,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: !isWide, // Scrollable on mobile
                  labelColor: Colors.black,
                  indicatorColor: Colors.blue,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    const Tab(text: "All"),
                    const Tab(text: "Today"),
                    const Tab(text: "Last Week"),
                    Tab(text: formattedDate), // Current month tab
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    buildBudgetView(incomeExpense, budgets, 0, ref),
                    buildBudgetView(incomeExpense, budgets, 1, ref),
                    buildBudgetView(incomeExpense, budgets, 2, ref),
                    buildBudgetView(incomeExpense, budgets, 3, ref),
                  ],
                ),
              ),
            ],
          );

          // Desktop (web) layout
          if (isWide) {
            return Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 900),
                margin:
                    const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: tabView,
              ),
            );
          }

          // Mobile layout
          return SafeArea(
            child: tabView,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
