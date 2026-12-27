class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    this.type = 'currency',
  });

  final String code;
  final String name;
  final String symbol;
  final String type;

  factory Currency.fromFrankfurterV2(Map<String, dynamic> json) {
    final code = (json['iso_code'] as String? ?? '').toUpperCase();
    final name = (json['name'] as String? ?? code).trim();
    final symbol = Currency.displaySymbol(code, json['symbol'] as String?);
    final type = (json['type'] as String? ?? 'currency').toLowerCase();
    return Currency(
      code: code,
      name: name,
      symbol: symbol,
      type: type,
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'symbol': symbol,
        'type': type,
      };

  /// Two-letter region code used for flags and country search matching.
  String get regionCode => _regionForCurrency(code);

  /// Flag emoji derived from ISO region code.
  String get flagEmoji {
    final r = regionCode;
    if (r.length != 2) return code;
    final first = r.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final second = r.codeUnitAt(1) - 0x41 + 0x1F1E6;
    return String.fromCharCodes([first, second]);
  }

  /// Human-readable country/region keyword list for search.
  String get searchKeywords => _countryKeywords[code] ?? regionCode;

  /// Whether this currency has a valid single-country/EU Unicode flag emoji.
  bool get hasCountryFlag => !_nonCountryCodes.contains(code) &&
      (!code.startsWith('X') || _xTerritoryOverrides.containsKey(code));

  static const Set<String> _nonCountryCodes = {
    'ANG',
    'XAF',
    'XCD',
    'XDR',
    'XOF',
  };

  static const Map<String, String> _xTerritoryOverrides = {
    'XPF': 'PF', // French Polynesia (CFP Franc)
    'XCG': 'CW', // Curaçao (Caribbean Guilder)
  };

  static String _regionForCurrency(String code) {
    if (_xTerritoryOverrides.containsKey(code)) {
      return _xTerritoryOverrides[code]!;
    }
    const overrides = {
      'EUR': 'EU',
      'USD': 'US',
      'GBP': 'GB',
      'INR': 'IN',
      'JPY': 'JP',
      'AUD': 'AU',
      'CAD': 'CA',
      'CHF': 'CH',
      'CNY': 'CN',
      'HKD': 'HK',
      'NZD': 'NZ',
      'SGD': 'SG',
      'AED': 'AE',
      'SAR': 'SA',
      'BRL': 'BR',
      'MXN': 'MX',
      'ZAR': 'ZA',
      'KRW': 'KR',
      'SEK': 'SE',
      'NOK': 'NO',
      'DKK': 'DK',
      'PLN': 'PL',
      'CZK': 'CZ',
      'HUF': 'HU',
      'RON': 'RO',
      'BGN': 'BG',
      'TRY': 'TR',
      'RUB': 'RU',
      'IDR': 'ID',
      'MYR': 'MY',
      'PHP': 'PH',
      'THB': 'TH',
      'VND': 'VN',
      'TWD': 'TW',
      'ILS': 'IL',
      'EGP': 'EG',
      'NGN': 'NG',
      'KES': 'KE',
      'PKR': 'PK',
      'BDT': 'BD',
      'LKR': 'LK',
      'NPR': 'NP',
      'ISK': 'IS',
      'CLP': 'CL',
      'COP': 'CO',
      'ARS': 'AR',
      'PEN': 'PE',
      'KWD': 'KW',
      'QAR': 'QA',
      'OMR': 'OM',
      'BHD': 'BH',
      'JOD': 'JO',
      'UAH': 'UA',
    };
    return overrides[code] ?? (code.length >= 2 ? code.substring(0, 2) : code);
  }

  static const Map<String, String> _countryKeywords = {
    'USD': 'United States America USA',
    'EUR': 'Europe European Union Eurozone Germany France Italy Spain',
    'GBP': 'United Kingdom Britain UK England Scotland',
    'INR': 'India Bharat Rupee',
    'JPY': 'Japan Japanese Yen',
    'AED': 'United Arab Emirates Dubai Abu Dhabi Dirham',
    'AUD': 'Australia Australian',
    'BRL': 'Brazil Brazilian Real',
    'CAD': 'Canada Canadian',
    'CHF': 'Switzerland Swiss Franc',
    'CNY': 'China Chinese Yuan Renminbi',
    'DKK': 'Denmark Danish Krone',
    'HKD': 'Hong Kong',
    'IDR': 'Indonesia Indonesian Rupiah',
    'ILS': 'Israel Israeli Shekel',
    'ISK': 'Iceland Icelandic Krona',
    'KRW': 'South Korea Korean Won',
    'MXN': 'Mexico Mexican Peso',
    'MYR': 'Malaysia Malaysian Ringgit',
    'NOK': 'Norway Norwegian Krone',
    'NZD': 'New Zealand Kiwi',
    'PHP': 'Philippines Philippine Peso',
    'PLN': 'Poland Polish Zloty',
    'RON': 'Romania Romanian Leu',
    'SAR': 'Saudi Arabia Riyal',
    'SEK': 'Sweden Swedish Krona',
    'SGD': 'Singapore',
    'THB': 'Thailand Thai Baht',
    'TRY': 'Turkey Turkish Lira',
    'TWD': 'Taiwan New Taiwan Dollar',
    'ZAR': 'South Africa Rand',
    'CZK': 'Czech Republic Czechia Koruna',
    'HUF': 'Hungary Hungarian Forint',
  };

  /// Sensible fallback currency symbols if missing from API payload.
  static String displaySymbol(String code, [String? apiSymbol]) {
    if (apiSymbol != null && apiSymbol.trim().isNotEmpty) {
      return apiSymbol.trim();
    }
    const map = {
      'USD': '\$',
      'EUR': '€',
      'GBP': '£',
      'INR': '₹',
      'JPY': '¥',
      'CNY': '¥',
      'KRW': '₩',
      'CHF': 'CHF ',
      'CAD': 'CA\$',
      'AUD': 'A\$',
      'SGD': 'S\$',
      'AED': 'AED ',
      'BRL': 'R\$',
    };
    return map[code] ?? '$code ';
  }

  /// Minimal starter list used ONLY if app launches offline before first fetch.
  static const List<String> favoriteCodes = ['USD', 'EUR', 'GBP', 'INR', 'JPY'];

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Currency && other.code == code);

  @override
  int get hashCode => code.hashCode;
}
