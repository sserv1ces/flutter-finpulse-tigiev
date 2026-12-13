import 'package:flutter/material.dart';

enum TransactionType { income, expense }

enum TransactionFilter { all, income, expense }

enum BudgetStatus { ok, warning, exceeded }

class FinanceCategory {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final TransactionType type;

  const FinanceCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.type,
  });

  static const List<FinanceCategory> all = [
    FinanceCategory(
      id: 'food',
      title: 'Еда',
      icon: Icons.restaurant,
      color: Color(0xFFEF6C00),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'transport',
      title: 'Транспорт',
      icon: Icons.directions_bus,
      color: Color(0xFF1E88E5),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'housing',
      title: 'Жильё и связь',
      icon: Icons.home_outlined,
      color: Color(0xFF5E35B1),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'study',
      title: 'Учёба',
      icon: Icons.school,
      color: Color(0xFF00897B),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'shopping',
      title: 'Покупки',
      icon: Icons.shopping_bag,
      color: Color(0xFFD81B60),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'health',
      title: 'Здоровье',
      icon: Icons.favorite_outline,
      color: Color(0xFFE53935),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'entertainment',
      title: 'Досуг',
      icon: Icons.movie_outlined,
      color: Color(0xFFF9A825),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'salary',
      title: 'Зарплата',
      icon: Icons.payments_outlined,
      color: Color(0xFF2E7D32),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'scholarship',
      title: 'Стипендия',
      icon: Icons.account_balance_outlined,
      color: Color(0xFF00796B),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'freelance',
      title: 'Подработка',
      icon: Icons.laptop_mac,
      color: Color(0xFF3949AB),
      type: TransactionType.income,
    ),
  ];

  static List<FinanceCategory> byType(TransactionType type) =>
      all.where((c) => c.type == type).toList();

  static FinanceCategory byId(String id) => all.firstWhere(
        (c) => c.id == id,
        orElse: () => all.first,
      );
}

class FinanceTransaction {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final String note;

  const FinanceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    this.note = '',
  });

  FinanceCategory get category => FinanceCategory.byId(categoryId);

  FinanceTransaction copyWith({
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    String? note,
  }) {
    return FinanceTransaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type == TransactionType.income ? 'income' : 'expense',
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'note': note,
      };

  static FinanceTransaction? fromJson(Map<String, dynamic> map) {
    final rawAmount = map['amount'];
    if (rawAmount is! num || !rawAmount.isFinite || rawAmount <= 0) {
      return null;
    }
    final id = (map['id'] ?? '').toString();
    if (id.isEmpty) return null;
    final parsedDate =
        DateTime.tryParse((map['date'] ?? '').toString()) ?? DateTime.now();
    final type = map['type'] == 'income'
        ? TransactionType.income
        : TransactionType.expense;
    final catId = (map['categoryId'] ?? FinanceCategory.byType(type).first.id)
        .toString();
    final title = (map['title'] ?? '').toString();

    return FinanceTransaction(
      id: id,
      title: title.isEmpty ? FinanceCategory.byId(catId).title : title,
      amount: rawAmount.toDouble(),
      type: type,
      categoryId: catId,
      date: parsedDate,
      note: (map['note'] ?? '').toString(),
    );
  }
}

class CategoryStat {
  final FinanceCategory category;
  final double amount;
  final double share;

  const CategoryStat({
    required this.category,
    required this.amount,
    required this.share,
  });
}

class CategoryBudgetProgress {
  final FinanceCategory category;
  final double limit;
  final double spent;

  const CategoryBudgetProgress({
    required this.category,
    required this.limit,
    required this.spent,
  });

  double get ratio => limit <= 0 ? 0.0 : spent / limit;
  double get clampedRatio => ratio.clamp(0.0, 1.0).toDouble();
  double get remaining => limit - spent;

  BudgetStatus get status {
    if (spent > limit) return BudgetStatus.exceeded;
    if (ratio >= 0.75) return BudgetStatus.warning;
    return BudgetStatus.ok;
  }
}

class DailySpendingPoint {
  final DateTime day;
  final double amount;

  const DailySpendingPoint({required this.day, required this.amount});
}

String formatRub(double value) {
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

String formatDate(DateTime dt) {
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  return '$d.$m.${dt.year}';
}

String shortWeekday(int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return 'Пн';
    case DateTime.tuesday:
      return 'Вт';
    case DateTime.wednesday:
      return 'Ср';
    case DateTime.thursday:
      return 'Чт';
    case DateTime.friday:
      return 'Пт';
    case DateTime.saturday:
      return 'Сб';
    default:
      return 'Вс';
  }
}
