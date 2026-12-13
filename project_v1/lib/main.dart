import 'package:flutter/material.dart';
import 'models/transaction.dart';
import 'state/finance_controller.dart';

void main() {
  runApp(const FinPulseV1App());
}

class FinPulseV1App extends StatelessWidget {
  const FinPulseV1App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FinPulse v1 — Учёт финансов',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FinanceController _controller = FinanceController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatRub(double value) {
    final absVal = value.abs().round();
    final digits = absVal.toString();
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      buf.write(digits[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write(' ');
      }
    }
    return '${value < 0 ? '-' : ''}$buf ₽';
  }

  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d.$m.${dt.year}';
  }

  void _openAddDialog() {
    TransactionType selectedType = TransactionType.expense;
    String selectedCategoryId = FinanceCategory.byType(selectedType).first.id;
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String? errorText;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final cats = FinanceCategory.byType(selectedType);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Новая операция',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Расход')),
                            selected: selectedType == TransactionType.expense,
                            onSelected: (_) {
                              setModalState(() {
                                selectedType = TransactionType.expense;
                                selectedCategoryId =
                                    FinanceCategory.byType(selectedType)
                                        .first
                                        .id;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Доход')),
                            selected: selectedType == TransactionType.income,
                            onSelected: (_) {
                              setModalState(() {
                                selectedType = TransactionType.income;
                                selectedCategoryId =
                                    FinanceCategory.byType(selectedType)
                                        .first
                                        .id;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Сумма (₽)',
                        errorText: errorText,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Комментарий (необязательно)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Категория',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cats.map((cat) {
                        final isSelected = cat.id == selectedCategoryId;
                        return ChoiceChip(
                          avatar: Icon(cat.icon, size: 16, color: cat.color),
                          label: Text(cat.title),
                          selected: isSelected,
                          onSelected: (_) {
                            setModalState(() => selectedCategoryId = cat.id);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final raw =
                              amountCtrl.text.trim().replaceAll(',', '.');
                          final parsed = double.tryParse(raw);
                          if (parsed == null || parsed <= 0) {
                            setModalState(() {
                              errorText = 'Введите корректную сумму больше 0';
                            });
                            return;
                          }
                          _controller.addTransaction(
                            title: titleCtrl.text,
                            amount: parsed,
                            type: selectedType,
                            categoryId: selectedCategoryId,
                          );
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Text('Сохранить'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final items = _controller.visibleItems;
        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FinPulse v1',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Тигиев Сослан • Личный бюджет',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddDialog,
            icon: const Icon(Icons.add),
            label: const Text('Операция'),
          ),
          body: Column(
            children: [
              _BalanceCard(
                balance: _formatRub(_controller.balance),
                income: _formatRub(_controller.totalIncome),
                expense: _formatRub(_controller.totalExpense),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Все',
                      selected: _controller.filter == TransactionFilter.all,
                      onTap: () => _controller.setFilter(TransactionFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Доходы',
                      selected: _controller.filter == TransactionFilter.income,
                      onTap: () =>
                          _controller.setFilter(TransactionFilter.income),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Расходы',
                      selected: _controller.filter == TransactionFilter.expense,
                      onTap: () =>
                          _controller.setFilter(TransactionFilter.expense),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text(
                          'Операций пока нет.\nНажмите «+ Операция», чтобы добавить.',
                          textAlign: TextAlign.center,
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
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) {
                              final removed = _controller.removeById(tx.id);
                              if (removed != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('Удалено: ${removed.title}'),
                                    action: SnackBarAction(
                                      label: 'Отменить',
                                      onPressed: () =>
                                          _controller.restore(removed),
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: cat.color.withAlpha(35),
                                  child: Icon(cat.icon, color: cat.color),
                                ),
                                title: Text(
                                  tx.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${cat.title} • ${_formatDate(tx.date)}',
                                ),
                                trailing: Text(
                                  '${isIncome ? '+' : '-'}${_formatRub(tx.amount)}',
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
          ),
        );
      },
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String balance;
  final String income;
  final String expense;

  const _BalanceCard({
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Текущий баланс',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            balance,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MetricBlock(
                  icon: Icons.arrow_downward,
                  iconColor: const Color(0xFF86EFAC),
                  label: 'Доходы',
                  value: income,
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  icon: Icons.arrow_upward,
                  iconColor: const Color(0xFFFCA5A5),
                  label: 'Расходы',
                  value: expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MetricBlock({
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
