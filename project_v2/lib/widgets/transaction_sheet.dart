import 'package:flutter/material.dart';
import '../models/finance_models.dart';
import '../state/finance_store.dart';

Future<void> showTransactionSheet({
  required BuildContext context,
  required FinanceStore store,
  FinanceTransaction? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => _TransactionFormSheet(
      store: store,
      existing: existing,
    ),
  );
}

class _TransactionFormSheet extends StatefulWidget {
  final FinanceStore store;
  final FinanceTransaction? existing;

  const _TransactionFormSheet({required this.store, this.existing});

  @override
  State<_TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<_TransactionFormSheet> {
  late TransactionType _type;
  late String _categoryId;
  late DateTime _date;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? TransactionType.expense;
    _categoryId = ex?.categoryId ?? FinanceCategory.byType(_type).first.id;
    _date = ex?.date ?? DateTime.now();
    _amountCtrl = TextEditingController(
      text: ex != null ? ex.amount.toStringAsFixed(0) : '',
    );
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _noteCtrl = TextEditingController(text: ex?.note ?? '');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  void _submit() {
    final raw = _amountCtrl.text.trim().replaceAll(',', '.');
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0) {
      setState(() => _amountError = 'Введите сумму больше 0');
      return;
    }

    final ex = widget.existing;
    if (ex == null) {
      widget.store.addTransaction(
        title: _titleCtrl.text,
        amount: parsed,
        type: _type,
        categoryId: _categoryId,
        date: _date,
        note: _noteCtrl.text,
      );
    } else {
      widget.store.updateTransaction(
        ex.copyWith(
          title: _titleCtrl.text.trim().isEmpty
              ? FinanceCategory.byId(_categoryId).title
              : _titleCtrl.text.trim(),
          amount: parsed,
          type: _type,
          categoryId: _categoryId,
          date: _date,
          note: _noteCtrl.text.trim(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cats = FinanceCategory.byType(_type);
    final isEdit = widget.existing != null;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEdit ? 'Редактировать операцию' : 'Новая операция',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(formatDate(_date)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Расход')),
                    selected: _type == TransactionType.expense,
                    onSelected: (_) {
                      setState(() {
                        _type = TransactionType.expense;
                        _categoryId = FinanceCategory.byType(_type).first.id;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Доход')),
                    selected: _type == TransactionType.income,
                    onSelected: (_) {
                      setState(() {
                        _type = TransactionType.income;
                        _categoryId = FinanceCategory.byType(_type).first.id;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Сумма (₽)',
                errorText: _amountError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Название операции',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Заметка (необязательно)',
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
                return ChoiceChip(
                  avatar: Icon(cat.icon, size: 16, color: cat.color),
                  label: Text(cat.title),
                  selected: cat.id == _categoryId,
                  onSelected: (_) => setState(() => _categoryId = cat.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(isEdit ? 'Сохранить изменения' : 'Добавить'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
