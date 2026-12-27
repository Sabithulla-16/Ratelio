import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:ratelio/data/app_database.dart';
import 'package:ratelio/main.dart';
import 'package:ratelio/models/currency.dart';
import 'package:ratelio/models/rate_observation.dart';
import 'package:ratelio/services/chart_pdf_exporter.dart';
import 'package:ratelio/services/frankfurter_api.dart';
import 'package:ratelio/state/app_state.dart';
import 'package:ratelio/utils/formatters.dart';

void main() {
  group('FrankfurterApi v2 parsing', () {
    test('parses currencies and filters fiat only', () async {
      final client = MockClient((req) async {
        expect(req.url.path, endsWith('/currencies'));
        return http.Response(
          '['
          '{"iso_code":"BTC","name":"Bitcoin","symbol":"₿","type":"crypto"},'
          '{"iso_code":"USD","name":"US Dollar","symbol":"\$","type":"currency"},'
          '{"iso_code":"INR","name":"Indian Rupee","symbol":"₹","type":"currency"}'
          ']',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final api = FrankfurterApi(client: client);
      final currencies = await api.fetchCurrencies();
      expect(currencies.length, 2);
      expect(currencies.first.code, 'INR');
      expect(currencies.last.code, 'USD');
    });

    test('parses single pair rate', () async {
      final client = MockClient((req) async {
        expect(req.url.path, endsWith('/rate/USD/INR'));
        return http.Response(
          '{"date":"2026-12-27","base":"USD","quote":"INR","rate":92.8}',
          200,
        );
      });
      final api = FrankfurterApi(client: client);
      final obs = await api.fetchPairRate('USD', 'INR');
      expect(obs.base, 'USD');
      expect(obs.quote, 'INR');
      expect(obs.rate, 92.8);
      expect(obs.dateIso, '2026-12-27');
    });

    test('parses historical range rates chronologically', () async {
      final client = MockClient((req) async {
        return http.Response(
          '['
          '{"date":"2026-12-22","base":"USD","quote":"INR","rate":92.45},'
          '{"date":"2026-12-20","base":"USD","quote":"INR","rate":92.24}'
          ']',
          200,
        );
      });
      final api = FrankfurterApi(client: client);
      final list = await api.fetchHistoricalRates(
        base: 'USD',
        quote: 'INR',
        from: DateTime(2026, 12, 18),
        to: DateTime(2026, 12, 23),
      );
      expect(list.length, 2);
      expect(list.first.dateIso, '2026-12-20');
      expect(list.last.dateIso, '2026-12-22');
    });
  });

  group('Formatters', () {
    test('parses amounts with commas and rejects invalid input', () {
      expect(Formatters.parseAmount('1,000.50'), 1000.5);
      expect(Formatters.parseAmount('  '), isNull);
      expect(Formatters.parseAmount('-5'), isNull);
      expect(Formatters.parseAmount('abc'), isNull);
    });

    test('formats amounts with decimals and percent signs', () {
      expect(Formatters.amount(92800, 2, symbol: '₹'), '₹92,800.00');
      expect(Formatters.percent(1.25), '+1.25%');
      expect(Formatters.percent(-0.45), '-0.45%');
      expect(Formatters.percent(0), '0.00%');
    });
  });

  group('AppDatabase (Drift SQLite)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('stores and clears currencies, rates, watchlist, and preferences', () async {
      await db.saveCurrencies(const [
        Currency(code: 'USD', name: 'US Dollar', symbol: '\$'),
        Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
      ]);
      final cur = await db.getCurrencies();
      expect(cur.length, 2);

      final obs = RateObservation(
        date: DateTime(2026, 12, 27),
        base: 'USD',
        quote: 'INR',
        rate: 92.8,
      );
      await db.savePairRate(obs);
      final snap = await db.getPairRate('USD', 'INR');
      expect(snap, isNotNull);
      expect(snap!.rate, 92.8);
      expect(snap.status, CacheStatus.cached);

      await db.addWatchlistPair('USD', 'INR');
      await db.addWatchlistPair('USD', 'INR'); // duplicate prevented
      final wl = await db.getWatchlist();
      expect(wl.length, 1);

      await db.setPreference('decimal_places', '4');
      expect(await db.getPreference('decimal_places'), '4');

      await db.clearAllData();
      expect(await db.getCurrencies(), isEmpty);
      expect(await db.getPairRate('USD', 'INR'), isNull);
      expect(await db.getWatchlist(), isEmpty);
      expect(await db.getPreference('decimal_places'), isNull);
    });
  });

  group('ChartPdfExporter', () {
    test('generates valid non-empty PDF bytes', () async {
      final bytes = await ChartPdfExporter.buildPdf(
        base: const Currency(code: 'USD', name: 'US Dollar', symbol: '\$'),
        quote: const Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
        range: TimeRange.oneMonth,
        observations: [
          RateObservation(
            date: DateTime(2026, 12, 1),
            base: 'USD',
            quote: 'INR',
            rate: 91.5,
          ),
          RateObservation(
            date: DateTime(2026, 12, 27),
            base: 'USD',
            quote: 'INR',
            rate: 92.8,
          ),
        ],
        decimalPlaces: 2,
      );
      expect(bytes.length, greaterThan(100));
      // PDF magic header "%PDF"
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });

  group('RatelioApp widget smoke test', () {
    testWidgets('shows Ratelio brand and 4 bottom nav tabs including Settings',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final client = MockClient((req) async {
        final path = req.url.path;
        if (path.endsWith('/currencies')) {
          return http.Response(
            '['
            '{"iso_code":"USD","name":"US Dollar","symbol":"\$","type":"currency"},'
            '{"iso_code":"INR","name":"Indian Rupee","symbol":"₹","type":"currency"},'
            '{"iso_code":"EUR","name":"Euro","symbol":"€","type":"currency"},'
            '{"iso_code":"GBP","name":"British Pound","symbol":"£","type":"currency"}'
            ']',
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        if (path.contains('/rate/')) {
          return http.Response(
            '{"date":"2026-12-27","base":"USD","quote":"INR","rate":92.8}',
            200,
          );
        }
        return http.Response(
          '['
          '{"date":"2026-12-20","base":"USD","quote":"INR","rate":92.24},'
          '{"date":"2026-12-27","base":"USD","quote":"INR","rate":92.8}'
          ']',
          200,
        );
      });

      final state = AppState(api: FrankfurterApi(client: client), db: db);
      await state.initialize();

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ChangeNotifierProvider<AppState>.value(
          value: state,
          child: const RatelioApp(showSplash: false),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Ratelio branding & no Convertly
      expect(find.text('Ratelio'), findsOneWidget);
      expect(find.text('Convertly'), findsNothing);

      // Verify real API conversion result (1,000 * 92.8 = 92,800.00)
      expect(find.text('₹92,800.00'), findsOneWidget);

      // Verify 4 bottom navigation destinations (Settings moved to nav bar)
      expect(find.text('Convert'), findsOneWidget);
      expect(find.text('Chart'), findsOneWidget);
      expect(find.text('Watchlist'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsNothing);

      // Navigate to Chart tab
      await tester.tap(find.text('Chart'));
      await tester.pumpAndSettle();
      expect(find.text('Exchange Rates'), findsOneWidget);
      expect(find.text('Convert this pair'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Export 1M history as PDF'), findsOneWidget);

      // Navigate to Watchlist tab (starts empty — user adds pairs)
      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();
      expect(find.text('Your watchlist is empty.'), findsOneWidget);
      expect(find.text('Add your first pair'), findsOneWidget);

      // Navigate to Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Clear saved data'), findsOneWidget);

      // Cleanup
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SizedBox.shrink());
      await db.close();
    });
  });
}
