import 'package:flutter/material.dart';
import '../models/finance_models.dart';
import '../state/finance_store.dart';

class BudgetsTab extends StatelessWidget {
  final FinanceStore store;

  const BudgetsTab({required this.store, super.key});

  void _editBudget(BuildContext context, FinanceCategory category) {
    final current = store.budgets[category.id];
    final ctrl = TextEditingController(
      text: current != null ? current.toStringAsFixed(0) : '',
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Лимит: ${category.title}'),
          content: TextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Месячный лимит (₽)',
              hintText: '0 — удалить лимит',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Отмена'),
            ),
            if (current != null)
              TextButton(
                onPressed: () {
                  store.setBudgetLimit(category.id, 0);
                  Navigator.of(dialogContext).pop();
                },
                child: const Text(
                  'Убрать',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            FilledButton(
              onPressed: () {
                final val =
                    double.tryParse(ctrl.text.trim().replaceAll(',', '.')) ?? 0;
                store.setBudgetLimit(category.id, val);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  Color _statusColor(BudgetStatus status) {
    switch (status) {
      case BudgetStatus.exceeded:
        return const Color(0xFFC62828);
      case BudgetStatus.warning:
        return const Color(0xFFEF6C00);
      case BudgetStatus.ok:
        return const Color(0xFF2E7D32);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressList = store.budgetProgressList;
    final allExpenseCategories =
        FinanceCategory.byType(TransactionType.expense);
    final totalLimit = progressList.fold<double>(0, (s, b) => s + b.limit);
    final totalSpentInBudgets =
        progressList.fold<double>(0, (s, b) => s + b.spent);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'Бюджеты и лимиты',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Сводка по установленным лимитам',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatRub(totalSpentInBudgets)} из ${formatRub(totalLimit)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalLimit <= 0
                        ? 0
                        : (totalSpentInBudgets / totalLimit)
                            .clamp(0.0, 1.0)
                            .toDouble(),
                    minHeight: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Активные лимиты (нажмите для изменения)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (progressList.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Лимиты не заданы. Выберите категорию ниже.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...progressList.map((bp) {
            final color = _statusColor(bp.status);
            final pct = (bp.ratio * 100).round();
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _editBudget(context, bp.category),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: bp.category.color.withAlpha(35),
                            child: Icon(
                              bp.category.icon,
                              size: 18,
                              color: bp.category.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              bp.category.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: bp.clampedRatio,
                          minHeight: 8,
                          color: color,
                          backgroundColor: color.withAlpha(35),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Потрачено: ${formatRub(bp.spent)} / ${formatRub(bp.limit)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            bp.remaining >= 0
                                ? 'Остаток: ${formatRub(bp.remaining)}'
                                : 'Превышение: ${formatRub(bp.remaining.abs())}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        const Text(
          'Настроить лимит по категории',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: allExpenseCategories.map((cat) {
            final hasLimit = (store.budgets[cat.id] ?? 0) > 0;
            return ActionChip(
              avatar: Icon(cat.icon, size: 16, color: cat.color),
              label: Text(
                hasLimit
                    ? '${cat.title} (${formatRub(store.budgets[cat.id]!)})'
                    : '+ ${cat.title}',
              ),
              onPressed: () => _editBudget(context, cat),
            );
          }).toList(),
        ),
      ],
    );
  }
}
