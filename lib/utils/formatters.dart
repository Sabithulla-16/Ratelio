import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final DateFormat _shortDate = DateFormat('d MMM yyyy');
  static final DateFormat _chartTick = DateFormat('d MMM');
  static final DateFormat _monthYear = DateFormat('MMM yy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String date(DateTime d) => _shortDate.format(d);

  static String chartTick(DateTime d, {bool includeYear = false}) =>
      includeYear ? _monthYear.format(d) : _chartTick.format(d);

  static String time(DateTime d) => _timeFormat.format(d);

  static String amount(double value, int decimals, {String? symbol}) {
    final pattern = decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0';
    final formatted = NumberFormat(pattern).format(value);
    if (symbol != null && symbol.isNotEmpty) {
      return '$symbol$formatted';
    }
    return formatted;
  }

  static String rate(double value, int decimals) {
    var effectiveDecimals = decimals;
    final absVal = value.abs();
    if (absVal > 0 && absVal < 1) {
      // Ensure at least 4 significant digits for small exchange rates
      // while respecting the user's configured precision as a minimum.
      var scaled = absVal;
      var leadingZeros = 0;
      while (scaled < 0.1 && leadingZeros < 8) {
        scaled *= 10;
        leadingZeros++;
      }
      final needed = leadingZeros + 4;
      if (needed > effectiveDecimals) {
        effectiveDecimals = needed;
      }
    }
    final pattern =
        effectiveDecimals > 0 ? '#,##0.${'0' * effectiveDecimals}' : '#,##0';
    return NumberFormat(pattern).format(value);
  }

  static String percent(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  /// Parses user numeric input, ignoring commas and spaces.
  static double? parseAmount(String raw) {
    final cleaned = raw.replaceAll(',', '').replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return null;
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite || parsed < 0) {
      return null;
    }
    return parsed;
  }
}
