import 'package:flutter_test/flutter_test.dart';
import 'package:finpulse_v1/models/transaction.dart';
import 'package:finpulse_v1/state/finance_controller.dart';

void main() {
  test('Balance, income and expense calculation works correctly', () {
    final controller = FinanceController(seedDemoData: false);

    controller.addTransaction(
      title: 'Стипендия',
      amount: 10000,
      type: TransactionType.income,
      categoryId: 'scholarship',
    );
    controller.addTransaction(
      title: 'Обед',
      amount: 600,
      type: TransactionType.expense,
      categoryId: 'food',
    );

    expect(controller.totalIncome, 10000);
    expect(controller.totalExpense, 600);
    expect(controller.balance, 9400);
  });

  test('Filtering and undo deletion work correctly', () {
    final controller = FinanceController(seedDemoData: true);
    final initialCount = controller.allItems.length;

    controller.setFilter(TransactionFilter.expense);
    expect(
      controller.visibleItems.every((t) => t.type == TransactionType.expense),
      isTrue,
    );

    final firstId = controller.allItems.first.id;
    final removed = controller.removeById(firstId);
    expect(removed, isNotNull);
    expect(controller.allItems.length, initialCount - 1);

    controller.restore(removed!);
    expect(controller.allItems.length, initialCount);
  });
}
