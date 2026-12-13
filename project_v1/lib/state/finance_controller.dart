import 'package:flutter/foundation.dart';
import '../models/transaction.dart';

class FinanceController extends ChangeNotifier {
  final List<FinanceTransaction> _items = [];
  TransactionFilter _filter = TransactionFilter.all;
  int _nextId = 100;

  FinanceController({bool seedDemoData = true}) {
    if (seedDemoData) {
      final now = DateTime.now();
      _items.addAll([
        FinanceTransaction(
          id: '1',
          title: 'Стипендия',
          amount: 12000,
          type: TransactionType.income,
          categoryId: 'scholarship',
          date: now.subtract(const Duration(days: 3)),
        ),
        FinanceTransaction(
          id: '2',
          title: 'Фриланс-заказ',
          amount: 18500,
          type: TransactionType.income,
          categoryId: 'freelance',
          date: now.subtract(const Duration(days: 2)),
        ),
        FinanceTransaction(
          id: '3',
          title: 'Обед в столовой',
          amount: 450,
          type: TransactionType.expense,
          categoryId: 'food',
          date: now.subtract(const Duration(days: 1)),
        ),
        FinanceTransaction(
          id: '4',
          title: 'Проездной на месяц',
          amount: 1800,
          type: TransactionType.expense,
          categoryId: 'transport',
          date: now.subtract(const Duration(hours: 18)),
        ),
        FinanceTransaction(
          id: '5',
          title: 'Книга по Flutter',
          amount: 2100,
          type: TransactionType.expense,
          categoryId: 'study',
          date: now.subtract(const Duration(hours: 4)),
        ),
      ]);
    }
  }

  TransactionFilter get filter => _filter;

  List<FinanceTransaction> get allItems => List.unmodifiable(_items);

  List<FinanceTransaction> get visibleItems {
    switch (_filter) {
      case TransactionFilter.income:
        return _items.where((t) => t.type == TransactionType.income).toList();
      case TransactionFilter.expense:
        return _items.where((t) => t.type == TransactionType.expense).toList();
      case TransactionFilter.all:
        return List.unmodifiable(_items);
    }
  }

  double get totalIncome => _items
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalExpense => _items
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get balance => totalIncome - totalExpense;

  void setFilter(TransactionFilter newFilter) {
    if (_filter == newFilter) return;
    _filter = newFilter;
    notifyListeners();
  }

  void addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    DateTime? date,
  }) {
    if (amount <= 0) return;
    _nextId++;
    _items.insert(
      0,
      FinanceTransaction(
        id: _nextId.toString(),
        title: title.trim().isEmpty ? FinanceCategory.byId(categoryId).title : title.trim(),
        amount: amount,
        type: type,
        categoryId: categoryId,
        date: date ?? DateTime.now(),
      ),
    );
    notifyListeners();
  }

  FinanceTransaction? removeById(String id) {
    final index = _items.indexWhere((t) => t.id == id);
    if (index == -1) return null;
    final removed = _items.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(FinanceTransaction tx) {
    _items.insert(0, tx);
    _items.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }
}
