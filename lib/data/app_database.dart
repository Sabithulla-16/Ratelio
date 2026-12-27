import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../models/watchlist_pair.dart';

/// Local SQLite database powered by Drift.
/// Stores:
/// - Currency metadata
/// - Latest pair exchange rates (with separate publication date & retrieval timestamp)
/// - Historical rate observations
/// - Watchlist pairs
/// - Recent currencies and recent conversion pairs
/// - User preferences (theme, default currencies, decimal places)
class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'ratelio_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await customStatement('''
            CREATE TABLE IF NOT EXISTS currencies (
              code TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              symbol TEXT NOT NULL,
              type TEXT NOT NULL DEFAULT 'currency'
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS pair_rates (
              base TEXT NOT NULL,
              quote TEXT NOT NULL,
              rate REAL NOT NULL,
              publication_date TEXT NOT NULL,
              fetched_at INTEGER NOT NULL,
              PRIMARY KEY (base, quote)
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS historical_rates (
              base TEXT NOT NULL,
              quote TEXT NOT NULL,
              obs_date TEXT NOT NULL,
              rate REAL NOT NULL,
              PRIMARY KEY (base, quote, obs_date)
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS watchlist (
              base TEXT NOT NULL,
              quote TEXT NOT NULL,
              sort_order INTEGER NOT NULL,
              PRIMARY KEY (base, quote)
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS recent_currencies (
              code TEXT PRIMARY KEY,
              used_at INTEGER NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS recent_pairs (
              base TEXT NOT NULL,
              quote TEXT NOT NULL,
              used_at INTEGER NOT NULL,
              PRIMARY KEY (base, quote)
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS preferences (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            );
          ''');
          await customStatement('''
            CREATE TABLE IF NOT EXISTS favorite_currencies (
              code TEXT PRIMARY KEY,
              added_at INTEGER NOT NULL
            );
          ''');
        },
      );

  // ---- Currencies ----

  Future<void> saveCurrencies(List<Currency> currencies) async {
    await transaction(() async {
      for (final c in currencies) {
        await customStatement(
          '''
          INSERT OR REPLACE INTO currencies (code, name, symbol, type)
          VALUES (?, ?, ?, ?)
          ''',
          [c.code, c.name, c.symbol, c.type],
        );
      }
    });
  }

  Future<List<Currency>> getCurrencies() async {
    final rows = await customSelect(
      'SELECT code, name, symbol, type FROM currencies ORDER BY name ASC',
    ).get();
    return rows
        .map(
          (r) => Currency(
            code: r.read<String>('code'),
            name: r.read<String>('name'),
            symbol: r.read<String>('symbol'),
            type: r.read<String>('type'),
          ),
        )
        .toList();
  }

  // ---- Pair Rates ----

  Future<void> savePairRate(
    RateObservation obs, {
    DateTime? fetchedAt,
  }) async {
    final ts = (fetchedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await customStatement(
      '''
      INSERT OR REPLACE INTO pair_rates (base, quote, rate, publication_date, fetched_at)
      VALUES (?, ?, ?, ?, ?)
      ''',
      [obs.base, obs.quote, obs.rate, obs.dateIso, ts],
    );
  }

  Future<void> savePairRates(
    List<RateObservation> observations, {
    DateTime? fetchedAt,
  }) async {
    final ts = (fetchedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await transaction(() async {
      for (final obs in observations) {
        await customStatement(
          '''
          INSERT OR REPLACE INTO pair_rates (base, quote, rate, publication_date, fetched_at)
          VALUES (?, ?, ?, ?, ?)
          ''',
          [obs.base, obs.quote, obs.rate, obs.dateIso, ts],
        );
      }
    });
  }

  Future<PairRateSnapshot?> getPairRate(String base, String quote) async {
    final rows = await customSelect(
      '''
      SELECT base, quote, rate, publication_date, fetched_at
      FROM pair_rates
      WHERE base = ? AND quote = ?
      LIMIT 1
      ''',
      variables: [
        Variable.withString(base.toUpperCase()),
        Variable.withString(quote.toUpperCase()),
      ],
    ).get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    final pub = DateTime.tryParse(r.read<String>('publication_date')) ?? DateTime.now();
    final fetched = DateTime.fromMillisecondsSinceEpoch(r.read<int>('fetched_at'));
    return PairRateSnapshot(
      base: r.read<String>('base'),
      quote: r.read<String>('quote'),
      rate: r.read<double>('rate'),
      publicationDate: DateTime(pub.year, pub.month, pub.day),
      fetchedAt: fetched,
      status: CacheStatus.cached,
    );
  }

  // ---- Historical Rates ----

  Future<void> saveHistoricalRates(List<RateObservation> observations) async {
    await transaction(() async {
      for (final obs in observations) {
        await customStatement(
          '''
          INSERT OR REPLACE INTO historical_rates (base, quote, obs_date, rate)
          VALUES (?, ?, ?, ?)
          ''',
          [obs.base, obs.quote, obs.dateIso, obs.rate],
        );
      }
    });
  }

  Future<List<RateObservation>> getHistoricalRates({
    required String base,
    required String quote,
    required DateTime from,
    required DateTime to,
  }) async {
    String iso(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    final rows = await customSelect(
      '''
      SELECT base, quote, obs_date, rate
      FROM historical_rates
      WHERE base = ? AND quote = ? AND obs_date >= ? AND obs_date <= ?
      ORDER BY obs_date ASC
      ''',
      variables: [
        Variable.withString(base.toUpperCase()),
        Variable.withString(quote.toUpperCase()),
        Variable.withString(iso(from)),
        Variable.withString(iso(to)),
      ],
    ).get();

    return rows.map((r) {
      final d = DateTime.tryParse(r.read<String>('obs_date')) ?? DateTime.now();
      return RateObservation(
        date: DateTime(d.year, d.month, d.day),
        base: r.read<String>('base'),
        quote: r.read<String>('quote'),
        rate: r.read<double>('rate'),
      );
    }).toList();
  }

  // ---- Watchlist ----

  Future<List<WatchlistItem>> getWatchlist() async {
    final rows = await customSelect(
      'SELECT base, quote, sort_order FROM watchlist ORDER BY sort_order ASC',
    ).get();
    return rows
        .map(
          (r) => WatchlistItem(
            base: r.read<String>('base'),
            quote: r.read<String>('quote'),
            sortOrder: r.read<int>('sort_order'),
          ),
        )
        .toList();
  }

  Future<void> addWatchlistPair(String base, String quote) async {
    final existing = await getWatchlist();
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    if (existing.any((e) => e.base == b && e.quote == q)) return;
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    await customStatement(
      '''
      INSERT OR REPLACE INTO watchlist (base, quote, sort_order)
      VALUES (?, ?, ?)
      ''',
      [b, q, nextOrder],
    );
  }

  Future<void> removeWatchlistPair(String base, String quote) async {
    await customStatement(
      'DELETE FROM watchlist WHERE base = ? AND quote = ?',
      [base.toUpperCase(), quote.toUpperCase()],
    );
  }

  Future<void> saveWatchlistOrder(List<WatchlistItem> items) async {
    await transaction(() async {
      for (var i = 0; i < items.length; i++) {
        await customStatement(
          '''
          UPDATE watchlist SET sort_order = ? WHERE base = ? AND quote = ?
          ''',
          [i, items[i].base, items[i].quote],
        );
      }
    });
  }

  // ---- Recent Currencies & Pairs ----

  Future<void> recordRecentCurrency(String code) async {
    await customStatement(
      '''
      INSERT OR REPLACE INTO recent_currencies (code, used_at)
      VALUES (?, ?)
      ''',
      [code.toUpperCase(), DateTime.now().millisecondsSinceEpoch],
    );
  }

  Future<List<String>> getRecentCurrencies({int limit = 6}) async {
    final rows = await customSelect(
      'SELECT code FROM recent_currencies ORDER BY used_at DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
    ).get();
    return rows.map((r) => r.read<String>('code')).toList();
  }

  Future<void> recordRecentPair(String base, String quote) async {
    await customStatement(
      '''
      INSERT OR REPLACE INTO recent_pairs (base, quote, used_at)
      VALUES (?, ?, ?)
      ''',
      [base.toUpperCase(), quote.toUpperCase(), DateTime.now().millisecondsSinceEpoch],
    );
  }

  Future<List<CurrencyPairKey>> getRecentPairs({int limit = 6}) async {
    final rows = await customSelect(
      'SELECT base, quote FROM recent_pairs ORDER BY used_at DESC LIMIT ?',
      variables: [Variable.withInt(limit)],
    ).get();
    return rows
        .map((r) => CurrencyPairKey(r.read<String>('base'), r.read<String>('quote')))
        .toList();
  }

  // ---- Favorite Currencies ----

  Future<void> _ensureFavoritesTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS favorite_currencies (
        code TEXT PRIMARY KEY,
        added_at INTEGER NOT NULL
      );
    ''');
  }

  Future<List<String>> getFavoriteCurrencies() async {
    await _ensureFavoritesTable();
    final rows = await customSelect(
      'SELECT code FROM favorite_currencies ORDER BY added_at ASC',
    ).get();
    return rows.map((r) => r.read<String>('code')).toList();
  }

  Future<void> addFavoriteCurrency(String code) async {
    await _ensureFavoritesTable();
    await customStatement(
      '''
      INSERT OR REPLACE INTO favorite_currencies (code, added_at)
      VALUES (?, ?)
      ''',
      [code.toUpperCase(), DateTime.now().millisecondsSinceEpoch],
    );
  }

  Future<void> removeFavoriteCurrency(String code) async {
    await _ensureFavoritesTable();
    await customStatement(
      'DELETE FROM favorite_currencies WHERE code = ?',
      [code.toUpperCase()],
    );
  }

  // ---- Preferences ----

  Future<void> setPreference(String key, String value) async {
    await customStatement(
      'INSERT OR REPLACE INTO preferences (key, value) VALUES (?, ?)',
      [key, value],
    );
  }

  Future<String?> getPreference(String key) async {
    final rows = await customSelect(
      'SELECT value FROM preferences WHERE key = ? LIMIT 1',
      variables: [Variable.withString(key)],
    ).get();
    if (rows.isEmpty) return null;
    return rows.first.read<String>('value');
  }

  // ---- Clear All ----

  Future<void> clearAllData() async {
    await transaction(() async {
      await customStatement('DELETE FROM currencies');
      await customStatement('DELETE FROM pair_rates');
      await customStatement('DELETE FROM historical_rates');
      await customStatement('DELETE FROM watchlist');
      await customStatement('DELETE FROM recent_currencies');
      await customStatement('DELETE FROM recent_pairs');
      await customStatement('DELETE FROM preferences');
      await _ensureFavoritesTable();
      await customStatement('DELETE FROM favorite_currencies');
    });
  }
}
