import 'package:flutter/material.dart';

enum TransactionType { income, expense }

enum TransactionFilter { all, income, expense }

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
      id: 'shopping',
      title: 'Покупки',
      icon: Icons.shopping_bag,
      color: Color(0xFF8E24AA),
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
      id: 'entertainment',
      title: 'Досуг',
      icon: Icons.movie,
      color: Color(0xFFE53935),
      type: TransactionType.expense,
    ),
    FinanceCategory(
      id: 'salary',
      title: 'Зарплата',
      icon: Icons.payments,
      color: Color(0xFF2E7D32),
      type: TransactionType.income,
    ),
    FinanceCategory(
      id: 'scholarship',
      title: 'Стипендия',
      icon: Icons.account_balance,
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

  const FinanceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
  });

  FinanceCategory get category => FinanceCategory.byId(categoryId);
}
