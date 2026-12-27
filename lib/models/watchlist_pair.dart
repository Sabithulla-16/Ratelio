class WatchlistItem {
  const WatchlistItem({
    required this.base,
    required this.quote,
    required this.sortOrder,
    this.latestRate,
    this.previousRate,
    this.publicationDate,
    this.sparkline = const [],
  });

  final String base;
  final String quote;
  final int sortOrder;
  final double? latestRate;
  final double? previousRate;
  final DateTime? publicationDate;
  final List<double> sparkline;

  String get id => '$base/$quote';

  double? get percentChange {
    if (latestRate == null || previousRate == null || previousRate == 0) {
      return null;
    }
    return ((latestRate! - previousRate!) / previousRate!) * 100.0;
  }

  WatchlistItem copyWith({
    int? sortOrder,
    double? latestRate,
    double? previousRate,
    DateTime? publicationDate,
    List<double>? sparkline,
  }) {
    return WatchlistItem(
      base: base,
      quote: quote,
      sortOrder: sortOrder ?? this.sortOrder,
      latestRate: latestRate ?? this.latestRate,
      previousRate: previousRate ?? this.previousRate,
      publicationDate: publicationDate ?? this.publicationDate,
      sparkline: sparkline ?? this.sparkline,
    );
  }
}
