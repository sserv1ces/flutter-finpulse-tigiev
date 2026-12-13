import 'package:flutter/material.dart';
import '../models/finance_models.dart';
import '../state/finance_store.dart';
import '../widgets/transaction_sheet.dart';

class OverviewTab extends StatelessWidget {
  final FinanceStore store;

  const OverviewTab({required this.store, super.key});

  @override
  Widget build(BuildContext context) {
    final items = store.filteredTransactions;
    final savingsPct = (store.savingsRate * 100).round();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FinPulse',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Тигиев Сослан • Обзор счёта',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Chip(
                avatar: Icon(
                  savingsPct >= 0 ? Icons.trending_up : Icons.trending_down,
                  size: 16,
                  color: savingsPct >= 0
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFC62828),
                ),
                label: Text('Накопления: $savingsPct%'),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F766E), Color(0xFF115E59)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Общий баланс',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                formatRub(store.balance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.arrow_downward,
                      iconColor: const Color(0xFF86EFAC),
                      label: 'Доходы',
                      value: formatRub(store.totalIncome),
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.arrow_upward,
                      iconColor: const Color(0xFFFCA5A5),
                      label: 'Расходы',
                      value: formatRub(store.totalExpense),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: store.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Поиск по названию, категории или заметке...',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              ChoiceChip(
                label: const Text('Все'),
                selected: store.filter == TransactionFilter.all &&
                    store.selectedCategoryId == null,
                onSelected: (_) {
                  store.setFilter(TransactionFilter.all);
                  if (store.selectedCategoryId != null) {
                    store.setSelectedCategory(store.selectedCategoryId);
                  }
                },
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Доходы'),
                selected: store.filter == TransactionFilter.income,
                onSelected: (_) => store.setFilter(TransactionFilter.income),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Расходы'),
                selected: store.filter == TransactionFilter.expense,
                onSelected: (_) => store.setFilter(TransactionFilter.expense),
              ),
              const SizedBox(width: 8),
              ...FinanceCategory.byType(TransactionType.expense).map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(cat.icon, size: 15, color: cat.color),
                    label: Text(cat.title),
                    selected: store.selectedCategoryId == cat.id,
                    onSelected: (_) => store.setSelectedCategory(cat.id),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Text(
                    'Операции по фильтру не найдены',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final tx = items[index];
                    final cat = tx.category;
                    final isIncome = tx.type == TransactionType.income;
                    return Dismissible(
                      key: ValueKey(tx.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.only(right: 20),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        final removed = store.removeTransaction(tx.id);
                        if (removed != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Удалено: ${removed.title}'),
                              action: SnackBarAction(
                                label: 'Отменить',
                                onPressed: () =>
                                    store.restoreTransaction(removed),
                              ),
                            ),
                          );
                        }
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        child: ListTile(
                          onTap: () => showTransactionSheet(
                            context: context,
                            store: store,
                            existing: tx,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: cat.color.withAlpha(35),
                            child: Icon(cat.icon, color: cat.color),
                          ),
                          title: Text(
                            tx.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            tx.note.isNotEmpty
                                ? '${cat.title} • ${formatDate(tx.date)} • ${tx.note}'
                                : '${cat.title} • ${formatDate(tx.date)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            '${isIncome ? '+' : '-'}${formatRub(tx.amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: isIncome
                                  ? const Color(0xFF2E7D32)
                                  : const Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _SummaryMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.white.withAlpha(30),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
