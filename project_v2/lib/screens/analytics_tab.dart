import 'package:flutter/material.dart';
import '../models/finance_models.dart';
import '../state/finance_store.dart';
import '../widgets/charts.dart';

class AnalyticsTab extends StatelessWidget {
  final FinanceStore store;

  const AnalyticsTab({required this.store, super.key});

  @override
  Widget build(BuildContext context) {
    final stats = store.expenseStatsByCategory;
    final weekPoints = store.last7DaysExpenses;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
      children: [
        const Text(
          'Аналитика расходов',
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
                  'Структура трат по категориям',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ExpenseDonutChart(
                  stats: stats,
                  totalExpense: store.totalExpense,
                ),
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: stats.map((s) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: s.category.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${s.category.title} ${(s.share * 100).round()}%',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Динамика за последние 7 дней',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                WeeklyBarChart(points: weekPoints),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Детализация категорий',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (stats.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Добавьте расходы, чтобы увидеть детальную аналитику.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ...stats.map((s) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: s.category.color.withAlpha(35),
                          child: Icon(
                            s.category.icon,
                            size: 18,
                            color: s.category.color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.category.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '${formatRub(s.amount)} (${(s.share * 100).toStringAsFixed(1)}%)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: s.share,
                        minHeight: 7,
                        color: s.category.color,
                        backgroundColor: s.category.color.withAlpha(35),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
