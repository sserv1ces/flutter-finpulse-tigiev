import 'package:flutter/material.dart';
import '../state/finance_store.dart';
import '../widgets/transaction_sheet.dart';
import 'analytics_tab.dart';
import 'budgets_tab.dart';
import 'overview_tab.dart';
import 'settings_tab.dart';

class HomeShell extends StatefulWidget {
  final FinanceStore store;

  const HomeShell({required this.store, super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final exceeded = widget.store.exceededBudgetsCount;
        final pages = [
          OverviewTab(store: widget.store),
          AnalyticsTab(store: widget.store),
          BudgetsTab(store: widget.store),
          SettingsTab(store: widget.store),
        ];

        return Scaffold(
          body: SafeArea(child: pages[_tabIndex]),
          floatingActionButton: _tabIndex == 0 || _tabIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: () => showTransactionSheet(
                    context: context,
                    store: widget.store,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Операция'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon: Icon(Icons.account_balance_wallet),
                label: 'Обзор',
              ),
              const NavigationDestination(
                icon: Icon(Icons.pie_chart_outline),
                selectedIcon: Icon(Icons.pie_chart),
                label: 'Аналитика',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: exceeded > 0,
                  label: Text('$exceeded'),
                  child: const Icon(Icons.track_changes_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: exceeded > 0,
                  label: Text('$exceeded'),
                  child: const Icon(Icons.track_changes),
                ),
                label: 'Бюджеты',
              ),
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Настройки',
              ),
            ],
          ),
        );
      },
    );
  }
}
