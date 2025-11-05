import 'package:budget/models/budget_hive_model.dart';
import 'package:budget/riverpod/budget_provider.dart/hive_budget_provider.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class Budget extends ConsumerStatefulWidget {
  const Budget({super.key, required this.item, required this.tabId});
  final BudgetHiveModel item;
  final int tabId;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _BudgetState();
}

class _BudgetState extends ConsumerState<Budget> {
  final fmt = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final color = widget.item.isIncome ? Colors.green[400] : Colors.red[400];
    final sign = widget.item.isIncome ? "+" : "-";
    final notifier = ref.read(hiveBudgetProvider.notifier);

    /// Mobil: Dismissible (kaydırarak sil)
    /// Web: normal Card (ikonlu buton)
    if (!kIsWeb) {
      return Dismissible(
        key: Key(widget.item.id),
        direction: DismissDirection.startToEnd,
        onDismissed: (direction) {
          notifier.removeBudget(widget.item.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Kayıt silindi")),
          );
        },
        background: Container(
          color: Colors.red,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 16),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: _buildCard(context, color, sign, notifier),
      );
    }

    /// Web: tıklanabilir, hover efektli ve silme butonlu
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: _buildCard(context, color, sign, notifier, isWeb: true),
      ),
    );
  }

  Widget _buildCard(BuildContext context, Color? color, String sign,
      HiveBudgetNotifier notifier,
      {bool isWeb = false}) {
    return ListTile(
      leading: InkWell(
        onTap: () => notifier.toggleIsIncome(widget.item.id, widget.tabId),
        child: CircleAvatar(
          backgroundColor: color,
          child: Icon(
            widget.item.isIncome ? Icons.arrow_upward : Icons.arrow_downward,
            color: Colors.white,
          ),
        ),
      ),
      title: Text(
        widget.item.name,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        "${fmt.format(widget.item.date)} • ${widget.item.isIncome ? "Gelir" : widget.item.categories}",
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isWeb
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "$sign${widget.item.amount.toStringAsFixed(2)} ₺",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: "Sil",
                  onPressed: () {
                    notifier.removeBudget(widget.item.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Kayıt silindi")),
                    );
                  },
                  icon:
                      const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            )
          : Text(
              "$sign${widget.item.amount.toStringAsFixed(2)} ₺",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: color,
              ),
            ),
    );
  }
}
