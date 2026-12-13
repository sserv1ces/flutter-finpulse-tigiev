import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'state/finance_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FinPulseV2App());
}

class FinPulseV2App extends StatefulWidget {
  const FinPulseV2App({super.key});

  @override
  State<FinPulseV2App> createState() => _FinPulseV2AppState();
}

class _FinPulseV2AppState extends State<FinPulseV2App> {
  final FinanceStore _store = FinanceStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FinPulse v2 — Тигиев Сослан',
          themeMode: _store.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F766E),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF14B8A6),
              brightness: Brightness.dark,
            ),
          ),
          home: SplashScreen(store: _store),
        );
      },
    );
  }
}
