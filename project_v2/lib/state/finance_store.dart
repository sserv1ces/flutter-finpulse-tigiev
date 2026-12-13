import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/finance_models.dart';

class FinanceStore extends ChangeNotifier {
  static const String _storageKey = 'finpulse_v2_state_tigiev';

  final bool persistLocally;
  final List<FinanceTransaction> _transactions = [];
  final Map<String, double> _budgets = {};

  TransactionFilter _filter = TransactionFilter.all;
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _darkMode = false;
  bool _isLoaded = false;
  int _idSeed = 1000;

  FinanceStore({this.persistLocally = true, bool seedDemo = true}) {
    if (seedDemo) {
      _applyDemoData(notify: false);
    }
  }

  bool get isLoaded => _isLoaded;
  bool get darkMode => _darkMode;
  TransactionFilter get filter => _filter;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  List<FinanceTransaction> get allTransactions =>
      List.unmodifiable(_transactions);

  Map<String, double> get budgets => Map.unmodifiable(_budgets);

  Future<void> load() async {
    if (!persistLocally) {
      _isLoaded = true;
      notifyListeners();
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        importJson(raw, persist: false);
      }
    } catch (_) {
      // Fallback to in-memory demo data if storage is unavailable.
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    if (!persistLocally) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, exportJson());
    } catch (_) {
      // Ignore persistence errors on restricted platforms.
    }
  }

  List<FinanceTransaction> get filteredTransactions {
    final q = _searchQuery.trim().toLowerCase();
    return _transactions.where((t) {
      if (_filter == TransactionFilter.income &&
          t.type != TransactionType.income) {
        return false;
      }
      if (_filter == TransactionFilter.expense &&
          t.type != TransactionType.expense) {
        return false;
      }
      if (_selectedCategoryId != null && t.categoryId != _selectedCategoryId) {
        return false;
      }
      if (q.isNotEmpty) {
        final inTitle = t.title.toLowerCase().contains(q);
        final inNote = t.note.toLowerCase().contains(q);
        final inCat = t.category.title.toLowerCase().contains(q);
        if (!inTitle && !inNote && !inCat) return false;
      }
      return true;
    }).toList();
  }

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  double get savingsRate {
    if (totalIncome <= 0) return 0.0;
    return ((totalIncome - totalExpense) / totalIncome)
        .clamp(-1.0, 1.0)
        .toDouble();
  }

  List<CategoryStat> get expenseStatsByCategory {
    final Map<String, double> totals = {};
    for (final tx in _transactions) {
      if (tx.type == TransactionType.expense) {
        totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + tx.amount;
      }
    }
    final grand = totals.values.fold(0.0, (s, v) => s + v);
    if (grand <= 0) return const [];

    final stats = totals.entries.map((e) {
      return CategoryStat(
        category: FinanceCategory.byId(e.key),
        amount: e.value,
        share: e.value / grand,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return stats;
  }

  List<DailySpendingPoint> get last7DaysExpenses {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final List<DailySpendingPoint> points = [];

    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final sum = _transactions
          .where((t) =>
              t.type == TransactionType.expense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (acc, t) => acc + t.amount);
      points.add(DailySpendingPoint(day: day, amount: sum));
    }
    return points;
  }

  List<CategoryBudgetProgress> get budgetProgressList {
    final expenseCategories = FinanceCategory.byType(TransactionType.expense);
    final Map<String, double> spentByCat = {};
    for (final tx in _transactions) {
      if (tx.type == TransactionType.expense) {
        spentByCat[tx.categoryId] =
            (spentByCat[tx.categoryId] ?? 0) + tx.amount;
      }
    }

    return expenseCategories
        .where((c) => (_budgets[c.id] ?? 0) > 0)
        .map((c) => CategoryBudgetProgress(
              category: c,
              limit: _budgets[c.id]!,
              spent: spentByCat[c.id] ?? 0,
            ))
        .toList()
      ..sort((a, b) => b.ratio.compareTo(a.ratio));
  }

  int get exceededBudgetsCount => budgetProgressList
      .where((b) => b.status == BudgetStatus.exceeded)
      .length;

  void setFilter(TransactionFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void setSelectedCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = null;
    } else {
      _selectedCategoryId = categoryId;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
    _save();
  }

  void addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    DateTime? date,
    String note = '',
  }) {
    if (amount <= 0) return;
    _idSeed++;
    final tx = FinanceTransaction(
      id: '${DateTime.now().millisecondsSinceEpoch}_$_idSeed',
      title: title.trim().isEmpty
          ? FinanceCategory.byId(categoryId).title
          : title.trim(),
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date ?? DateTime.now(),
      note: note.trim(),
    );
    _transactions.insert(0, tx);
    _sortTransactions();
    notifyListeners();
    _save();
  }

  void updateTransaction(FinanceTransaction updated) {
    final idx = _transactions.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _transactions[idx] = updated;
    _sortTransactions();
    notifyListeners();
    _save();
  }

  FinanceTransaction? removeTransaction(String id) {
    final idx = _transactions.indexWhere((t) => t.id == id);
    if (idx == -1) return null;
    final removed = _transactions.removeAt(idx);
    notifyListeners();
    _save();
    return removed;
  }

  void restoreTransaction(FinanceTransaction tx) {
    _transactions.insert(0, tx);
    _sortTransactions();
    notifyListeners();
    _save();
  }

  void setBudgetLimit(String categoryId, double limit) {
    if (limit <= 0) {
      _budgets.remove(categoryId);
    } else {
      _budgets[categoryId] = limit;
    }
    notifyListeners();
    _save();
  }

  void resetToDemo() {
    _applyDemoData(notify: true);
    _save();
  }

  void clearAll() {
    _transactions.clear();
    _budgets.clear();
    _selectedCategoryId = null;
    _searchQuery = '';
    _filter = TransactionFilter.all;
    notifyListeners();
    _save();
  }

  String exportJson() {
    return jsonEncode({
      'version': 2,
      'darkMode': _darkMode,
      'budgets': _budgets,
      'transactions': _transactions.map((t) => t.toJson()).toList(),
    });
  }

  bool importJson(String raw, {bool persist = true}) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;

      final List<FinanceTransaction> parsedTx = [];
      final rawList = decoded['transactions'];
      if (rawList is List) {
        for (final entry in rawList) {
          if (entry is Map<String, dynamic>) {
            final tx = FinanceTransaction.fromJson(entry);
            if (tx != null) parsedTx.add(tx);
          }
        }
      }

      final Map<String, double> parsedBudgets = {};
      final rawBudgets = decoded['budgets'];
      if (rawBudgets is Map) {
        rawBudgets.forEach((key, value) {
          if (value is num && value.isFinite && value > 0) {
            parsedBudgets[key.toString()] = value.toDouble();
          }
        });
      }

      _transactions
        ..clear()
        ..addAll(parsedTx);
      _sortTransactions();

      _budgets
        ..clear()
        ..addAll(parsedBudgets);

      if (decoded['darkMode'] is bool) {
        _darkMode = decoded['darkMode'] as bool;
      }

      notifyListeners();
      if (persist) _save();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  void _applyDemoData({required bool notify}) {
    final now = DateTime.now();
    _transactions
      ..clear()
      ..addAll([
        FinanceTransaction(
          id: 'demo_1',
          title: 'Повышенная стипендия',
          amount: 14500,
          type: TransactionType.income,
          categoryId: 'scholarship',
          date: now.subtract(const Duration(days: 6)),
          note: 'Выплата за месяц',
        ),
        FinanceTransaction(
          id: 'demo_2',
          title: 'Разработка лендинга',
          amount: 24000,
          type: TransactionType.income,
          categoryId: 'freelance',
          date: now.subtract(const Duration(days: 4)),
          note: 'Заказ с фриланса',
        ),
        FinanceTransaction(
          id: 'demo_3',
          title: 'Продукты на неделю',
          amount: 3450,
          type: TransactionType.expense,
          categoryId: 'food',
          date: now.subtract(const Duration(days: 5)),
          note: 'Супермаркет',
        ),
        FinanceTransaction(
          id: 'demo_4',
          title: 'Проезд и такси',
          amount: 1650,
          type: TransactionType.expense,
          categoryId: 'transport',
          date: now.subtract(const Duration(days: 4)),
        ),
        FinanceTransaction(
          id: 'demo_5',
          title: 'Интернет и мобильная связь',
          amount: 1200,
          type: TransactionType.expense,
          categoryId: 'housing',
          date: now.subtract(const Duration(days: 3)),
        ),
        FinanceTransaction(
          id: 'demo_6',
          title: 'Курс по Flutter & Dart',
          amount: 2900,
          type: TransactionType.expense,
          categoryId: 'study',
          date: now.subtract(const Duration(days: 2)),
          note: 'Материалы к зачёту',
        ),
        FinanceTransaction(
          id: 'demo_7',
          title: 'Кино и ужин с друзьями',
          amount: 2200,
          type: TransactionType.expense,
          categoryId: 'entertainment',
          date: now.subtract(const Duration(days: 1)),
        ),
        FinanceTransaction(
          id: 'demo_8',
          title: 'Кофе и перекус',
          amount: 480,
          type: TransactionType.expense,
          categoryId: 'food',
          date: now.subtract(const Duration(hours: 3)),
        ),
      ]);

    _budgets
      ..clear()
      ..addAll({
        'food': 6000,
        'transport': 2500,
        'housing': 3000,
        'study': 3500,
        'entertainment': 2000,
      });

    _sortTransactions();
    if (notify) notifyListeners();
  }
}
