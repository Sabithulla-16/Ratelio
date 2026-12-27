import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/currency.dart';
import '../state/app_state.dart';
import '../theme/ratelio_theme.dart';
import '../widgets/currency_flag.dart';

/// Shared Currency Selector screen (SPEC Screen 02).
/// Returns the selected currency code via Navigator.pop(context, code).
class CurrencySelectorScreen extends StatefulWidget {
  const CurrencySelectorScreen({
    super.key,
    required this.selectedCode,
    this.title = 'Select Currency',
    this.subtitle = 'Choose a currency to convert',
  });

  final String selectedCode;
  final String title;
  final String subtitle;

  static Future<String?> show(
    BuildContext context, {
    required String selectedCode,
    String title = 'Select Currency',
    String subtitle = 'Choose a currency to convert',
  }) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => CurrencySelectorScreen(
          selectedCode: selectedCode,
          title: title,
          subtitle: subtitle,
        ),
      ),
    );
  }

  @override
  State<CurrencySelectorScreen> createState() => _CurrencySelectorScreenState();
}

class _CurrencySelectorScreenState extends State<CurrencySelectorScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Currency> _allCurrencies(AppState state) {
    if (state.currencies.isNotEmpty) return state.currencies;
    // Offline fallback starter codes until first Frankfurter fetch completes.
    const fallback = [
      'AED',
      'AUD',
      'BRL',
      'CAD',
      'CHF',
      'CNY',
      'DKK',
      'EUR',
      'GBP',
      'INR',
      'JPY',
      'SGD',
      'USD',
    ];
    final list = fallback.map(state.currencyByCode).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  bool _matches(Currency c, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    return c.code.toLowerCase().contains(lower) ||
        c.name.toLowerCase().contains(lower) ||
        c.searchKeywords.toLowerCase().contains(lower);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final state = context.watch<AppState>();
    final all = _allCurrencies(state);
    final q = _query.trim();
    final filtered = all.where((cur) => _matches(cur, q)).toList();

    final favorites = state.favoriteCurrencies
        .map(state.currencyByCode)
        .toList();

    final recents = state.recentCurrencies
        .take(5)
        .map(state.currencyByCode)
        .toList();

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: c.surface,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              widget.subtitle,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: c.border),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search currency or code',
                hintStyle: TextStyle(color: c.textSecondary, fontSize: 15),
                prefixIcon: Icon(Icons.search_rounded, color: c.textSecondary),
                suffixIcon: q.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        icon: Icon(Icons.close_rounded, color: c.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: c.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: c.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: c.primary, width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? _EmptySearchState(onClear: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  })
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    children: [
                      if (q.isEmpty) ...[
                        if (favorites.isNotEmpty) ...[
                          _SectionHeader('FAVORITES'),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 40,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: favorites.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final cur = favorites[i];
                                final selected = cur.code == widget.selectedCode;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(999),
                                  onTap: () => Navigator.of(context).pop(cur.code),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? c.primaryContainer
                                          : c.surface,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: selected ? c.primary : c.border,
                                        width: selected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CurrencyFlag(
                                          currency: cur,
                                          size: 22,
                                          showBorder: false,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          cur.code,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: selected
                                                    ? c.onPrimaryContainer
                                                    : c.textPrimary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        if (recents.isNotEmpty) ...[
                          _SectionHeader('RECENTLY USED'),
                          const SizedBox(height: 8),
                          _CurrencyCardList(
                            currencies: recents,
                            selectedCode: widget.selectedCode,
                            favoriteCodes: state.favoriteCurrencies,
                            onToggleFavorite: state.toggleFavoriteCurrency,
                            onSelect: (code) => Navigator.of(context).pop(code),
                          ),
                          const SizedBox(height: 20),
                        ],
                        _SectionHeader('ALL CURRENCIES'),
                        const SizedBox(height: 8),
                      ],
                      _CurrencyCardList(
                        currencies: filtered,
                        selectedCode: widget.selectedCode,
                        favoriteCodes: state.favoriteCurrencies,
                        onToggleFavorite: state.toggleFavoriteCurrency,
                        onSelect: (code) => Navigator.of(context).pop(code),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _CurrencyCardList extends StatelessWidget {
  const _CurrencyCardList({
    required this.currencies,
    required this.selectedCode,
    required this.favoriteCodes,
    required this.onToggleFavorite,
    required this.onSelect,
  });

  final List<Currency> currencies;
  final String selectedCode;
  final List<String> favoriteCodes;
  final ValueChanged<String> onToggleFavorite;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return Container(
      decoration: RatelioTheme.cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < currencies.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.border),
            _CurrencyRow(
              currency: currencies[i],
              selected: currencies[i].code == selectedCode,
              isFavorite: favoriteCodes.contains(currencies[i].code),
              onToggleFavorite: () => onToggleFavorite(currencies[i].code),
              onTap: () => onSelect(currencies[i].code),
            ),
          ],
        ],
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.selected,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  final Currency currency;
  final bool selected;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final activeText = context.isDark ? c.primary : c.primaryDeep;

    return Material(
      color: selected
          ? c.primaryContainer.withValues(alpha: context.isDark ? 0.65 : 0.45)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: [
              CurrencyFlag(currency: currency, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: selected ? activeText : c.textPrimary,
                          ),
                    ),
                    Text(
                      currency.code,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: c.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: activeText,
                    size: 20,
                  ),
                ),
              IconButton(
                tooltip: isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                icon: Icon(
                  isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: isFavorite ? c.primary : c.textSecondary,
                  size: 22,
                ),
                onPressed: onToggleFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.surfaceSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: c.border),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 30,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No currencies found.',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Try another currency name or code.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onClear,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: c.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Clear search'),
            ),
          ],
        ),
      ),
    );
  }
}
