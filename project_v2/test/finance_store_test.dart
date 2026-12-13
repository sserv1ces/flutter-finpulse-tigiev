import 'package:flutter_test/flutter_test.dart';
import 'package:finpulse_v2/models/finance_models.dart';
import 'package:finpulse_v2/state/finance_store.dart';

void main() {
  test('CRUD, balance and savings rate work accurately', () {
    final store = FinanceStore(persistLocally: false, seedDemo: false);

    store.addTransaction(
      title: 'Зарплата',
      amount: 50000,
      type: TransactionType.income,
      categoryId: 'salary',
    );
    store.addTransaction(
      title: 'Продукты',
      amount: 10000,
      type: TransactionType.expense,
      categoryId: 'food',
    );

    expect(store.totalIncome, 50000);
    expect(store.totalExpense, 10000);
    expect(store.balance, 40000);
    expect(store.savingsRate, closeTo(0.8, 1e-9));

    final tx = store.allTransactions.first;
    store.updateTransaction(tx.copyWith(amount: 15000));
    expect(store.totalExpense, 15000);
    expect(store.balance, 35000);
  });

  test('Budgets detect warning and exceeded statuses', () {
    final store = FinanceStore(persistLocally: false, seedDemo: false);

    store.setBudgetLimit('food', 5000);
    store.addTransaction(
      title: 'Обед',
      amount: 4000,
      type: TransactionType.expense,
      categoryId: 'food',
    );

    expect(store.budgetProgressList.first.status, BudgetStatus.warning);
    expect(store.exceededBudgetsCount, 0);

    store.addTransaction(
      title: 'Ужин',
      amount: 1500,
      type: TransactionType.expense,
      categoryId: 'food',
    );

    expect(store.budgetProgressList.first.status, BudgetStatus.exceeded);
    expect(store.exceededBudgetsCount, 1);
  });

  test('Search and JSON export/import roundtrip preserve state', () {
    final store = FinanceStore(persistLocally: false, seedDemo: true);
    store.toggleDarkMode(true);
    store.setSearchQuery('Flutter');

    expect(store.filteredTransactions.length, 1);
    expect(store.filteredTransactions.first.categoryId, 'study');

    final snapshot = store.exportJson();

    final restored = FinanceStore(persistLocally: false, seedDemo: false);
    expect(restored.importJson(snapshot, persist: false), isTrue);
    expect(restored.darkMode, isTrue);
    expect(restored.allTransactions.length, store.allTransactions.length);
    expect(restored.budgets['food'], store.budgets['food']);
  });
}
