import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/currency.dart';
import '../models/rate_observation.dart';

class FrankfurterApiException implements Exception {
  const FrankfurterApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Client for Frankfurter API v2 (https://api.frankfurter.dev/v2).
///
/// Endpoints used:
/// - GET /currencies
/// - GET /rate/{base}/{quote}
/// - GET /rates?base={base}&quotes={q1,q2}
/// - GET /rates?base={base}&quotes={quote}&from={YYYY-MM-DD}&to={YYYY-MM-DD}
class FrankfurterApi {
  FrankfurterApi({
    http.Client? client,
    this.baseUrl = 'https://api.frankfurter.dev/v2',
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Future<List<Currency>> fetchCurrencies({bool fiatOnly = true}) async {
    final uri = Uri.parse('$baseUrl/currencies');
    final response = await _get(uri);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FrankfurterApiException('Unexpected currencies response format.');
    }

    final list = <Currency>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final c = Currency.fromFrankfurterV2(item);
        if (c.code.isEmpty) continue;
        if (fiatOnly && c.type != 'currency') continue;
        list.add(c);
      }
    }
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  Future<RateObservation> fetchPairRate(String base, String quote) async {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    if (b == q) {
      return RateObservation(
        date: DateTime.now(),
        base: b,
        quote: q,
        rate: 1.0,
      );
    }
    final uri = Uri.parse('$baseUrl/rate/$b/$q');
    final response = await _get(uri);
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FrankfurterApiException('Unexpected pair rate response format.');
    }
    return RateObservation.fromFrankfurterV2(decoded);
  }

  Future<List<RateObservation>> fetchLatestRates(
    String base, {
    List<String>? quotes,
  }) async {
    final b = base.toUpperCase();
    final params = <String, String>{'base': b};
    if (quotes != null && quotes.isNotEmpty) {
      params['quotes'] = quotes.map((e) => e.toUpperCase()).join(',');
    }
    final uri = Uri.parse('$baseUrl/rates').replace(queryParameters: params);
    final response = await _get(uri);
    return _parseObservations(utf8.decode(response.bodyBytes));
  }

  Future<List<RateObservation>> fetchHistoricalRates({
    required String base,
    required String quote,
    required DateTime from,
    required DateTime to,
  }) async {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();
    if (b == q) {
      return [
        RateObservation(date: from, base: b, quote: q, rate: 1.0),
        RateObservation(date: to, base: b, quote: q, rate: 1.0),
      ];
    }

    final uri = Uri.parse('$baseUrl/rates').replace(
      queryParameters: {
        'base': b,
        'quotes': q,
        'from': _isoDate(from),
        'to': _isoDate(to),
      },
    );
    final response = await _get(uri);
    final observations = _parseObservations(utf8.decode(response.bodyBytes));
    observations.sort((a, b) => a.date.compareTo(b.date));
    return observations;
  }

  List<RateObservation> _parseObservations(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FrankfurterApiException('Unexpected rates response format.');
    }
    final result = <RateObservation>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        result.add(RateObservation.fromFrankfurterV2(item));
      }
    }
    return result;
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await _client.get(uri, headers: {
        'Accept': 'application/json',
      }).timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw FrankfurterApiException(
          'Server returned HTTP ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
      return response;
    } on FrankfurterApiException {
      rethrow;
    } catch (e) {
      throw FrankfurterApiException('Network request failed: $e');
    }
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void dispose() => _client.close();
}
