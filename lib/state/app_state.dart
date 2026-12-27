import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../data/app_database.dart';
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../models/watchlist_pair.dart';
import '../services/frankfurter_api.dart';

class AppState extends ChangeNotifier {
  AppState({
    required this.api,
    required this.db,
    Connectivity? connectivity,
  }) : _connectivity = connectivity;

  final FrankfurterApi api;
  final AppDatabase db;
  final Connectivity? _connectivity;

  // Navigation tab (0: Convert, 1: Chart, 2: Watchlist)
  int _currentTab = 0;
  int get currentTab => _currentTab;

  // Preferences
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  int _decimalPlaces = 2;
  int get decimalPlaces => _decimalPlaces;

  String _defaultFrom = 'USD';
  String get defaultFrom => _defaultFrom;

  String _defaultTo = 'INR';
  String get defaultTo => _defaultTo;

  // Converter state
  String _fromCurrency = 'USD';
  String get fromCurrency => _fromCurrency;

  String _toCurrency = 'INR';
  String get toCurrency => _toCurrency;

  double? _amount = 1000.0;
  double? get amount => _amount;

  PairRateSnapshot? _converterRate;
  PairRateSnapshot? get converterRate {
    final snap = _converterRate;
    if (snap == null) return null;
    if (snap.base != _fromCurrency || snap.quote != _toCurrency) return null;
    return snap;
  }

  bool _isConverterLoading = false;
  bool get isConverterLoading => _isConverterLoading;
  int _converterRequestId = 0;

  String? _converterError;
  String? get converterError => _converterError;

  // Network & catalog
  bool _isOffline = false;
  bool get isOffline => _isOffline;

  List<Currency> _currencies = const [];
  List<Currency> get currencies => _currencies;

  List<String> _recentCurrencies = const [];
  List<String> get recentCurrencies => _recentCurrencies;

  List<String> _favoriteCurrencies = const [];
  List<String> get favoriteCurrencies => _favoriteCurrencies;

  List<CurrencyPairKey> _recentPairs = const [];
  List<CurrencyPairKey> get recentPairs => _recentPairs;

  // Chart state
  String _chartBase = 'USD';
  String get chartBase => _chartBase;

  String _chartQuote = 'INR';
  String get chartQuote => _chartQuote;

  TimeRange _chartRange = TimeRange.oneMonth;
  TimeRange get chartRange => _chartRange;

  List<RateObservation> _chartSeries = const [];
  List<RateObservation> get chartSeries => _chartSeries;

  bool _isChartLoading = false;
  bool get isChartLoading => _isChartLoading;
  int _chartRequestId = 0;

  String? _chartError;
  String? get chartError => _chartError;

  CacheStatus _chartStatus = CacheStatus.none;
  CacheStatus get chartStatus => _chartStatus;

  // Watchlist state
  List<WatchlistItem> _watchlist = const [];
  List<WatchlistItem> get watchlist => _watchlist;

  bool _isWatchlistLoading = false;
  bool get isWatchlistLoading => _isWatchlistLoading;
  int _watchlistRequestId = 0;

  String? _watchlistError;
  String? get watchlistError => _watchlistError;

  DateTime? _watchlistLastUpdated;
  DateTime? get watchlistLastUpdated => _watchlistLastUpdated;

  CacheStatus _watchlistStatus = CacheStatus.none;
  CacheStatus get watchlistStatus => _watchlistStatus;

  StreamSubscription<List<ConnectivityResult>>? _connSub;

  bool _initialized = false;
  bool get initialized => _initialized;

  double? get convertedAmount {
    final snap = converterRate;
    if (_amount == null || snap == null) return null;
    return _amount! * snap.rate;
  }

  /// Resolves a currency code to its [Currency] metadata, with a clean fallback.
  Currency currencyByCode(String code) {
    final upper = code.toUpperCase();
    for (final c in _currencies) {
      if (c.code == upper) return c;
    }
    const fallbackNames = {
      'USD': 'US Dollar',
      'INR': 'Indian Rupee',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'AUD': 'Australian Dollar',
      'CAD': 'Canadian Dollar',
      'CHF': 'Swiss Franc',
      'CNY': 'Chinese Yuan',
      'SGD': 'Singapore Dollar',
      'AED': 'UAE Dirham',
      'BRL': 'Brazilian Real',
    };
    return Currency(
      code: upper,
      name: fallbackNames[upper] ?? upper,
      symbol: Currency.displaySymbol(upper),
    );
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // 1. Load preferences & cached metadata immediately (offline-first).
    await _loadPreferences();
    _currencies = await db.getCurrencies();
    _favoriteCurrencies = await db.getFavoriteCurrencies();
    _recentCurrencies = await db.getRecentCurrencies();
    _recentPairs = await db.getRecentPairs();
    _converterRate = await db.getPairRate(_fromCurrency, _toCurrency);

    final savedWatchlist = await db.getWatchlist();
    _watchlist = await _hydrateWatchlistFromCache(savedWatchlist);
    if (_watchlist.any((w) => w.latestRate != null)) {
      _watchlistStatus = CacheStatus.cached;
    }

    // Listen for connectivity changes.
    _listenConnectivity();
    await _checkConnectivity();
    notifyListeners();

    // 2. Fetch fresh data from Frankfurter v2 in parallel without blocking UI.
    await Future.wait([
      refreshCurrencies(),
      refreshConverterRate(),
      refreshWatchlist(),
      refreshChart(),
    ]);
  }

  void _listenConnectivity() {
    final conn = _connectivity;
    if (conn == null) return;
    _connSub = conn.onConnectivityChanged.listen((results) async {
      final nowOffline = results.every((r) => r == ConnectivityResult.none);
      if (nowOffline != _isOffline) {
        _isOffline = nowOffline;
        if (_isOffline && _converterRate != null) {
          _converterRate = PairRateSnapshot(
            base: _converterRate!.base,
            quote: _converterRate!.quote,
            rate: _converterRate!.rate,
            publicationDate: _converterRate!.publicationDate,
            fetchedAt: _converterRate!.fetchedAt,
            status: CacheStatus.offline,
          );
          _watchlistStatus = _watchlist.any((w) => w.latestRate != null)
              ? CacheStatus.offline
              : CacheStatus.none;
        }
        notifyListeners();
        if (!_isOffline) {
          await refreshAll();
        }
      }
    });
  }

  Future<void> _checkConnectivity() async {
    final conn = _connectivity;
    if (conn == null) return;
    try {
      final results = await conn.checkConnectivity();
      _isOffline = results.every((r) => r == ConnectivityResult.none);
    } catch (_) {
      _isOffline = false;
    }
  }

  Future<void> _loadPreferences() async {
    final themeStr = await db.getPreference('theme_mode');
    switch (themeStr) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }

    final decStr = await db.getPreference('decimal_places');
    final dec = int.tryParse(decStr ?? '');
    if (dec != null && const [2, 3, 4, 6].contains(dec)) {
      _decimalPlaces = dec;
    }

    _defaultFrom = (await db.getPreference('default_from')) ?? 'USD';
    _defaultTo = (await db.getPreference('default_to')) ?? 'INR';
    _fromCurrency = _defaultFrom;
    _toCurrency = _defaultTo;
    _chartBase = _defaultFrom;
    _chartQuote = _defaultTo;
  }

  // ---- Navigation ----

  void setTab(int index) {
    if (index == _currentTab) return;
    _currentTab = index;
    notifyListeners();
  }

  void openChartForPair(String base, String quote) {
    _chartBase = base.toUpperCase();
    _chartQuote = quote.toUpperCase();
    _currentTab = 1;
    notifyListeners();
    refreshChart();
  }

  void openConverterForPair(String base, String quote) {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    _fromCurrency = b;
    _toCurrency = q;
    if (_converterRate != null &&
        (_converterRate!.base != b || _converterRate!.quote != q)) {
      _converterRate = null;
    }
    _converterError = null;
    _currentTab = 0;
    notifyListeners();
    db.recordRecentPair(_fromCurrency, _toCurrency);
    refreshConverterRate();
  }

  // ---- Favorite Currency Actions ----

  bool isFavoriteCurrency(String code) =>
      _favoriteCurrencies.contains(code.toUpperCase());

  Future<void> toggleFavoriteCurrency(String code) async {
    final upper = code.toUpperCase();
    if (_favoriteCurrencies.contains(upper)) {
      await db.removeFavoriteCurrency(upper);
      _favoriteCurrencies =
          _favoriteCurrencies.where((c) => c != upper).toList();
    } else {
      await db.addFavoriteCurrency(upper);
      _favoriteCurrencies = [..._favoriteCurrencies, upper];
    }
    notifyListeners();
  }

  // ---- Converter Actions ----

  void setAmount(double? value) {
    _amount = value;
    notifyListeners();
  }

  Future<void> setConverterPair(String from, String to) async {
    final f = from.toUpperCase();
    final t = to.toUpperCase();
    _fromCurrency = f;
    _toCurrency = t;
    _converterError = null;
    await db.recordRecentCurrency(f);
    await db.recordRecentCurrency(t);
    await db.recordRecentPair(f, t);
    _recentCurrencies = await db.getRecentCurrencies();
    _recentPairs = await db.getRecentPairs();
    _converterRate = await db.getPairRate(f, t);
    if (_isOffline && _converterRate != null) {
      _converterRate = PairRateSnapshot(
        base: _converterRate!.base,
        quote: _converterRate!.quote,
        rate: _converterRate!.rate,
        publicationDate: _converterRate!.publicationDate,
        fetchedAt: _converterRate!.fetchedAt,
        status: CacheStatus.offline,
      );
    }
    notifyListeners();
    await refreshConverterRate();
  }

  Future<void> setFromCurrency(String code) => setConverterPair(code, _toCurrency);
  Future<void> setToCurrency(String code) => setConverterPair(_fromCurrency, code);

  Future<void> swapConverterCurrencies() async {
    await setConverterPair(_toCurrency, _fromCurrency);
  }

  Future<void> refreshAll() async {
    await _checkConnectivity();
    await Future.wait([
      refreshCurrencies(),
      refreshConverterRate(),
      refreshWatchlist(),
      refreshChart(),
    ]);
  }

  Future<void> refreshCurrencies() async {
    if (_isOffline) return;
    try {
      final fetched = await api.fetchCurrencies();
      if (fetched.isNotEmpty) {
        _currencies = fetched;
        await db.saveCurrencies(fetched);
        notifyListeners();
      }
    } catch (_) {
      // Keep cached currency metadata silently.
    }
  }

  Future<void> refreshConverterRate() async {
    final reqId = ++_converterRequestId;
    final from = _fromCurrency;
    final to = _toCurrency;
    _converterError = null;
    if (from == to) {
      final now = DateTime.now();
      _converterRate = PairRateSnapshot(
        base: from,
        quote: to,
        rate: 1.0,
        publicationDate: DateTime(now.year, now.month, now.day),
        fetchedAt: now,
        status: CacheStatus.fresh,
      );
      _isConverterLoading = false;
      notifyListeners();
      return;
    }

    if (_isOffline) {
      final cached = await db.getPairRate(from, to);
      if (reqId != _converterRequestId) return;
      if (cached != null) {
        _converterRate = PairRateSnapshot(
          base: cached.base,
          quote: cached.quote,
          rate: cached.rate,
          publicationDate: cached.publicationDate,
          fetchedAt: cached.fetchedAt,
          status: CacheStatus.offline,
        );
      } else {
        _converterRate = null;
      }
      _isConverterLoading = false;
      notifyListeners();
      return;
    }

    _isConverterLoading = true;
    notifyListeners();

    try {
      final obs = await api.fetchPairRate(from, to);
      if (reqId != _converterRequestId) return;
      final fetchedAt = DateTime.now();
      await db.savePairRate(obs, fetchedAt: fetchedAt);
      if (reqId != _converterRequestId) return;
      _converterRate = PairRateSnapshot(
        base: obs.base,
        quote: obs.quote,
        rate: obs.rate,
        publicationDate: obs.date,
        fetchedAt: fetchedAt,
        status: CacheStatus.fresh,
      );
      _converterError = null;
      _isOffline = false;
    } catch (e) {
      if (reqId != _converterRequestId) return;
      final cached = await db.getPairRate(from, to);
      if (reqId != _converterRequestId) return;
      if (cached != null) {
        _converterRate = PairRateSnapshot(
          base: cached.base,
          quote: cached.quote,
          rate: cached.rate,
          publicationDate: cached.publicationDate,
          fetchedAt: cached.fetchedAt,
          status: CacheStatus.offline,
        );
      } else {
        _converterRate = null;
      }
      _converterError = 'Unable to refresh rates. Showing saved rates.';
    } finally {
      if (reqId == _converterRequestId) {
        _isConverterLoading = false;
        notifyListeners();
      }
    }
  }

  // ---- Chart Actions ----

  Future<void> setChartPair(String base, String quote) async {
    _chartBase = base.toUpperCase();
    _chartQuote = quote.toUpperCase();
    await db.recordRecentCurrency(_chartBase);
    await db.recordRecentCurrency(_chartQuote);
    _recentCurrencies = await db.getRecentCurrencies();
    notifyListeners();
    await refreshChart();
  }

  Future<void> swapChartPair() => setChartPair(_chartQuote, _chartBase);

  Future<void> setChartRange(TimeRange range) async {
    if (_chartRange == range) return;
    _chartRange = range;
    if (!_isOffline) _isChartLoading = true;
    notifyListeners();
    await refreshChart();
  }

  Future<void> refreshChart() async {
    final reqId = ++_chartRequestId;
    _chartError = null;
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = _chartRange.startDateFrom(end);

    if (_isOffline) {
      final cached = await db.getHistoricalRates(
        base: _chartBase,
        quote: _chartQuote,
        from: start,
        to: end,
      );
      if (reqId != _chartRequestId) return;
      _chartSeries = cached;
      _chartStatus = cached.isNotEmpty ? CacheStatus.offline : CacheStatus.none;
      _isChartLoading = false;
      notifyListeners();
      return;
    }

    _isChartLoading = true;
    notifyListeners();

    final cached = await db.getHistoricalRates(
      base: _chartBase,
      quote: _chartQuote,
      from: start,
      to: end,
    );
    if (reqId != _chartRequestId) return;

    try {
      final obs = await api.fetchHistoricalRates(
        base: _chartBase,
        quote: _chartQuote,
        from: start,
        to: end,
      );
      if (reqId != _chartRequestId) return;
      if (obs.isNotEmpty) {
        _chartSeries = obs;
        _chartStatus = CacheStatus.fresh;
        await db.saveHistoricalRates(obs);
        await db.savePairRate(obs.last);
      } else if (cached.isNotEmpty) {
        _chartSeries = cached;
        _chartStatus = CacheStatus.cached;
      } else {
        _chartSeries = const [];
        _chartStatus = CacheStatus.none;
      }
      _chartError = null;
    } catch (e) {
      if (reqId != _chartRequestId) return;
      if (cached.isNotEmpty) {
        _chartSeries = cached;
        _chartStatus = CacheStatus.offline;
      } else {
        _chartSeries = const [];
        _chartStatus = CacheStatus.none;
      }
      _chartError = 'Unable to load historical rates.';
    } finally {
      if (reqId == _chartRequestId) {
        _isChartLoading = false;
        notifyListeners();
      }
    }
  }

  // ---- Watchlist Actions ----

  bool isInWatchlist(String base, String quote) {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    return _watchlist.any((w) => w.base == b && w.quote == q);
  }

  Future<bool> addWatchlistPair(String base, String quote) async {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    if (b == q || isInWatchlist(b, q)) return false;
    _watchlistRequestId++;
    await db.addWatchlistPair(b, q);
    final raw = await db.getWatchlist();
    _watchlist = await _hydrateWatchlistFromCache(raw);
    notifyListeners();
    await refreshWatchlist();
    return true;
  }

  Future<void> removeWatchlistPair(String base, String quote) async {
    _watchlistRequestId++;
    await db.removeWatchlistPair(base, quote);
    _watchlist = _watchlist
        .where((w) => !(w.base == base.toUpperCase() && w.quote == quote.toUpperCase()))
        .toList();
    notifyListeners();
  }

  Future<void> reorderWatchlist(int oldIndex, int newIndex) async {
    _watchlistRequestId++;
    if (oldIndex < newIndex) newIndex -= 1;
    final list = List<WatchlistItem>.from(_watchlist);
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    _watchlist = [
      for (var i = 0; i < list.length; i++) list[i].copyWith(sortOrder: i),
    ];
    notifyListeners();
    await db.saveWatchlistOrder(_watchlist);
  }

  Future<List<WatchlistItem>> _hydrateWatchlistFromCache(
    List<WatchlistItem> items,
  ) async {
    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 14));
    final result = <WatchlistItem>[];
    for (final item in items) {
      final hist = await db.getHistoricalRates(
        base: item.base,
        quote: item.quote,
        from: from,
        to: now,
      );
      final latestSnap = await db.getPairRate(item.base, item.quote);
      final latest = latestSnap?.rate ?? (hist.isNotEmpty ? hist.last.rate : null);
      final prev = hist.length >= 2 ? hist[hist.length - 2].rate : null;
      final pubDate = latestSnap?.publicationDate ??
          (hist.isNotEmpty ? hist.last.date : null);
      result.add(
        item.copyWith(
          latestRate: latest,
          previousRate: prev,
          publicationDate: pubDate,
          sparkline: hist.map((e) => e.rate).toList(),
        ),
      );
    }
    return result;
  }

  Future<void> refreshWatchlist() async {
    final reqId = ++_watchlistRequestId;
    _watchlistError = null;
    final current = await db.getWatchlist();
    if (reqId != _watchlistRequestId) return;
    if (current.isEmpty) {
      _watchlist = const [];
      _isWatchlistLoading = false;
      notifyListeners();
      return;
    }

    if (_isOffline) {
      final hydrated = await _hydrateWatchlistFromCache(current);
      if (reqId != _watchlistRequestId) return;
      _watchlist = hydrated;
      _watchlistStatus = _watchlist.any((w) => w.latestRate != null)
          ? CacheStatus.offline
          : CacheStatus.none;
      _isWatchlistLoading = false;
      notifyListeners();
      return;
    }

    _isWatchlistLoading = true;
    notifyListeners();

    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final from = end.subtract(const Duration(days: 14));

    var anyFailed = false;
    var anySucceeded = false;
    final updated = <WatchlistItem>[];

    for (final item in current) {
      try {
        final hist = await api.fetchHistoricalRates(
          base: item.base,
          quote: item.quote,
          from: from,
          to: end,
        );
        if (reqId != _watchlistRequestId) return;
        if (hist.isNotEmpty) {
          await db.saveHistoricalRates(hist);
          await db.savePairRate(hist.last);
          if (reqId != _watchlistRequestId) return;
          final latest = hist.last;
          final prev = hist.length >= 2 ? hist[hist.length - 2].rate : latest.rate;
          anySucceeded = true;
          updated.add(
            item.copyWith(
              latestRate: latest.rate,
              previousRate: prev,
              publicationDate: latest.date,
              sparkline: hist.map((e) => e.rate).toList(),
            ),
          );
        } else {
          final hydratedOne = await _hydrateWatchlistFromCache([item]);
          if (reqId != _watchlistRequestId) return;
          updated.add(hydratedOne.first);
        }
      } catch (_) {
        if (reqId != _watchlistRequestId) return;
        anyFailed = true;
        final hydratedOne = await _hydrateWatchlistFromCache([item]);
        if (reqId != _watchlistRequestId) return;
        updated.add(hydratedOne.first);
      }
    }

    if (reqId != _watchlistRequestId) return;
    _watchlist = updated;
    if (anySucceeded) {
      _watchlistLastUpdated = DateTime.now();
    }
    if (anyFailed) {
      _watchlistStatus = _watchlist.any((w) => w.latestRate != null)
          ? (anySucceeded ? CacheStatus.cached : CacheStatus.offline)
          : CacheStatus.none;
      _watchlistError = 'Could not refresh some pairs. Showing saved rates.';
    } else {
      _watchlistStatus = CacheStatus.fresh;
      _watchlistError = null;
    }
    _isWatchlistLoading = false;
    notifyListeners();
  }

  // ---- Preferences Actions ----

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final val = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await db.setPreference('theme_mode', val);
    notifyListeners();
  }

  Future<void> setDecimalPlaces(int places) async {
    if (!const [2, 3, 4, 6].contains(places)) return;
    _decimalPlaces = places;
    await db.setPreference('decimal_places', places.toString());
    notifyListeners();
  }

  Future<void> setDefaultFrom(String code) async {
    _defaultFrom = code.toUpperCase();
    await db.setPreference('default_from', _defaultFrom);
    notifyListeners();
  }

  Future<void> setDefaultTo(String code) async {
    _defaultTo = code.toUpperCase();
    await db.setPreference('default_to', _defaultTo);
    notifyListeners();
  }

  Future<void> clearSavedData() async {
    _converterRequestId++;
    _chartRequestId++;
    _watchlistRequestId++;
    await db.clearAllData();
    _themeMode = ThemeMode.system;
    _decimalPlaces = 2;
    _defaultFrom = 'USD';
    _defaultTo = 'INR';
    _fromCurrency = 'USD';
    _toCurrency = 'INR';
    _chartBase = 'USD';
    _chartQuote = 'INR';
    _chartRange = TimeRange.oneMonth;
    _amount = 1000.0;
    _converterRate = null;
    _converterError = null;
    _chartSeries = const [];
    _chartError = null;
    _chartStatus = CacheStatus.none;
    _watchlist = const [];
    _watchlistError = null;
    _watchlistLastUpdated = null;
    _watchlistStatus = CacheStatus.none;
    _recentCurrencies = const [];
    _favoriteCurrencies = const [];
    _recentPairs = const [];
    _currencies = const [];
    notifyListeners();

    await refreshAll();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}
