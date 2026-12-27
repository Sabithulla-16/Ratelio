import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/app_database.dart';
import 'screens/converter_screen.dart';
import 'screens/rate_chart_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/watchlist_screen.dart';
import 'services/frankfurter_api.dart';
import 'state/app_state.dart';
import 'theme/ratelio_theme.dart';
import 'widgets/app_bottom_nav.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final api = FrankfurterApi();
  final appState = AppState(
    api: api,
    db: db,
    connectivity: Connectivity(),
  );
  appState.initialize();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const RatelioApp(),
    ),
  );
}

class RatelioApp extends StatelessWidget {
  const RatelioApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    return MaterialApp(
      title: 'Ratelio',
      debugShowCheckedModeBanner: false,
      theme: RatelioTheme.light(),
      darkTheme: RatelioTheme.dark(),
      themeMode: themeMode,
      home: showSplash ? const _SplashGate() : const RatelioShell(),
    );
  }
}

class _SplashGate extends StatefulWidget {
  const _SplashGate();

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _done = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _done = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _done
          ? const RatelioShell(key: ValueKey('shell'))
          : const SplashScreen(key: ValueKey('splash')),
    );
  }
}

class RatelioShell extends StatelessWidget {
  const RatelioShell({super.key});

  @override
  Widget build(BuildContext context) {
    final currentTab = context.select<AppState, int>((s) => s.currentTab);
    return PopScope(
      canPop: currentTab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentTab != 0) {
          context.read<AppState>().setTab(0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentTab,
          children: const [
            ConverterScreen(),
            RateChartScreen(),
            WatchlistScreen(),
            SettingsScreen(embedded: true),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: currentTab,
          onTap: (index) => context.read<AppState>().setTab(index),
        ),
      ),
    );
  }
}
