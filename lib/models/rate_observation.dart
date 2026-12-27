enum CacheStatus {
  fresh,
  cached,
  offline,
  none;

  String get label {
    switch (this) {
      case CacheStatus.fresh:
        return 'Updated';
      case CacheStatus.cached:
        return 'Cached';
      case CacheStatus.offline:
        return 'Offline';
      case CacheStatus.none:
        return 'No data';
    }
  }
}

enum TimeRange {
  oneWeek('1W', 7),
  oneMonth('1M', 30),
  threeMonths('3M', 90),
  oneYear('1Y', 365),
  fiveYears('5Y', 365 * 5),
  max('MAX', 365 * 20);

  const TimeRange(this.label, this.days);
  final String label;
  final int days;

  DateTime startDateFrom(DateTime end) {
    if (this == TimeRange.max) {
      return DateTime(1999, 1, 4);
    }
    return end.subtract(Duration(days: days));
  }
}

class RateObservation {
  const RateObservation({
    required this.date,
    required this.base,
    required this.quote,
    required this.rate,
  });

  final DateTime date;
  final String base;
  final String quote;
  final double rate;

  String get dateIso =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  factory RateObservation.fromFrankfurterV2(Map<String, dynamic> json) {
    final dateStr = json['date'] as String? ?? '';
    final parsed = DateTime.tryParse(dateStr) ?? DateTime.now();
    return RateObservation(
      date: DateTime(parsed.year, parsed.month, parsed.day),
      base: (json['base'] as String? ?? '').toUpperCase(),
      quote: (json['quote'] as String? ?? '').toUpperCase(),
      rate: (json['rate'] as num).toDouble(),
    );
  }
}

class PairRateSnapshot {
  const PairRateSnapshot({
    required this.base,
    required this.quote,
    required this.rate,
    required this.publicationDate,
    required this.fetchedAt,
    required this.status,
  });

  final String base;
  final String quote;
  final double rate;
  final DateTime publicationDate;
  final DateTime fetchedAt;
  final CacheStatus status;
}

class CurrencyPairKey {
  const CurrencyPairKey(this.base, this.quote);

  final String base;
  final String quote;

  String get id => '$base/$quote';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CurrencyPairKey && other.base == base && other.quote == quote);

  @override
  int get hashCode => Object.hash(base, quote);
}
