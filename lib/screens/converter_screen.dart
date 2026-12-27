import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../state/app_state.dart';
import '../theme/ratelio_theme.dart';
import '../utils/formatters.dart';
import '../widgets/currency_flag.dart';
import '../widgets/ratelio_logo.dart';
import '../widgets/rate_status_badge.dart';
import '../widgets/skeleton_box.dart';
import 'currency_selector_screen.dart';

/// Screen 01 — Converter (Home).
/// Matches Stitch "Converter (Home) — Light/Dark Theme" visually,
/// with Ratelio branding, Settings icon in header, and real Frankfurter v2 rates.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _amountController =
      TextEditingController(text: '1,000');
  bool _swapFlipped = false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _onAmountChanged(AppState state, String raw) {
    final parsed = Formatters.parseAmount(raw);
    state.setAmount(parsed);
  }

  void _clearAmount(AppState state) {
    _amountController.clear();
    state.setAmount(null);
  }

  Future<void> _pickCurrency(AppState state, {required bool isFrom}) async {
    final current = isFrom ? state.fromCurrency : state.toCurrency;
    final picked = await CurrencySelectorScreen.show(
      context,
      selectedCode: current,
    );
    if (picked == null || picked == current) return;
    if (isFrom) {
      await state.setFromCurrency(picked);
    } else {
      await state.setToCurrency(picked);
    }
  }

  void _copyResult(BuildContext context, AppState state) {
    final converted = state.convertedAmount;
    final rate = state.converterRate;
    if (converted == null || rate == null) return;
    final to = state.currencyByCode(state.toCurrency);
    final symbol = Currency.displaySymbol(to.code, to.symbol);
    final text = Formatters.amount(converted, state.decimalPlaces, symbol: symbol);
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $text')),
    );
  }

  void _shareResult(AppState state) {
    final converted = state.convertedAmount;
    final amt = state.amount;
    final rate = state.converterRate;
    if (converted == null || amt == null || rate == null) return;
    final to = state.currencyByCode(state.toCurrency);
    final from = state.currencyByCode(state.fromCurrency);
    final formattedFrom = Formatters.amount(
      amt,
      amt % 1 == 0 ? 0 : 2,
      symbol: Currency.displaySymbol(from.code, from.symbol),
    );
    final formattedTo = Formatters.amount(
      converted,
      state.decimalPlaces,
      symbol: Currency.displaySymbol(to.code, to.symbol),
    );
    final unit = Formatters.rate(rate.rate, state.decimalPlaces);
    final pub = Formatters.date(rate.publicationDate);
    final msg =
        'Ratelio Currency Conversion\n'
        'From: ${from.name} (${from.code}) — $formattedFrom\n'
        'To: ${to.name} (${to.code}) — $formattedTo\n'
        'Rate: 1 ${from.code} = $unit ${to.code}\n'
        'Reference date: $pub';
    SharePlus.instance.share(ShareParams(text: msg));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final state = context.watch<AppState>();
    final from = state.currencyByCode(state.fromCurrency);
    final to = state.currencyByCode(state.toCurrency);
    final rate = state.converterRate;
    final converted = state.convertedAmount;
    final status = rate?.status ??
        (state.isOffline ? CacheStatus.offline : CacheStatus.none);

    final recentPairs = state.recentPairs.take(4).toList();

    return Scaffold(
      backgroundColor: c.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const RatelioLogo(size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ratelio',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.1,
                              ),
                        ),
                        Text(
                          'Currency Converter',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  RateStatusBadge(status: status),
                ],
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: state.refreshConverterRate,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // Compact error / offline banner with Retry
            if (state.converterError != null) ...[
              _InlineNoticeBanner(
                message: state.converterError!,
                isWarning: true,
                onRetry: state.refreshConverterRate,
              ),
              const SizedBox(height: 12),
            ],

            // Main Converter Card (matches Stitch layout closely)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: RatelioTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'AMOUNT',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.9,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            onChanged: (v) => _onAmountChanged(state, v),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                            ],
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: RatelioTheme.tabularFeatures,
                                ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '0',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                        if (_amountController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Clear amount',
                            icon: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: c.textSecondary,
                            ),
                            onPressed: () {
                              _clearAmount(state);
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // From / To currency boxes with floating circular swap button
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          _CurrencySelectorTile(
                            currency: from,
                            onTap: () => _pickCurrency(state, isFrom: true),
                          ),
                          const SizedBox(height: 10),
                          _CurrencySelectorTile(
                            currency: to,
                            onTap: () => _pickCurrency(state, isFrom: false),
                          ),
                        ],
                      ),
                      Semantics(
                        button: true,
                        label: 'Swap currencies',
                        child: Material(
                          color: context.isDark ? c.primary : c.primaryDeep,
                          shape: const CircleBorder(),
                          elevation: 3,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              setState(() => _swapFlipped = !_swapFlipped);
                              state.swapConverterCurrencies();
                            },
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: AnimatedRotation(
                                turns: _swapFlipped ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 220),
                                child: Icon(
                                  Icons.swap_vert_rounded,
                                  color: c.onPrimary,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Conversion Result
                  if (state.isConverterLoading && rate == null) ...[
                    const SkeletonBox(width: 210, height: 38),
                    const SizedBox(height: 8),
                    const SkeletonBox(width: 150, height: 18),
                  ] else if (rate == null) ...[
                    Text(
                      'Connect once to load rates.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: c.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Saved exchange rates will stay available offline.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ] else ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        converted == null
                            ? '—'
                            : Formatters.amount(
                                converted,
                                state.decimalPlaces,
                                symbol: Currency.displaySymbol(to.code, to.symbol),
                              ),
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '1 ${from.code} = ${Formatters.rate(rate.rate, state.decimalPlaces)} ${to.code}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontFeatures: RatelioTheme.tabularFeatures,
                          ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Copy & Share Actions
                  Row(
                    children: [
                      Expanded(
                        child: _OutlineActionButton(
                          icon: Icons.copy_rounded,
                          label: 'Copy',
                          onPressed: converted != null && rate != null
                              ? () => _copyResult(context, state)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _OutlineActionButton(
                          icon: Icons.share_outlined,
                          label: 'Share',
                          onPressed: converted != null && rate != null
                              ? () => _shareResult(state)
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Rate publication date vs cache status
                  if (rate != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: c.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _rateMetaCopy(rate),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            if (recentPairs.isNotEmpty) ...[
              const SizedBox(height: 22),

              // Recent conversions
              Text(
                'Recent conversions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < recentPairs.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      _PairChip(
                        pair: recentPairs[i],
                        selected: recentPairs[i].base == state.fromCurrency &&
                            recentPairs[i].quote == state.toCurrency,
                        onTap: () => state.setConverterPair(
                          recentPairs[i].base,
                          recentPairs[i].quote,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // View exchange rate chart button
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => state.openChartForPair(
                  state.fromCurrency,
                  state.toCurrency,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: RatelioTheme.cardDecoration(context),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.show_chart_rounded,
                          color: context.isDark ? c.primary : c.primaryDeep,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'View exchange rate chart',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _rateMetaCopy(PairRateSnapshot rate) {
    final pubDate = Formatters.date(rate.publicationDate);
    final fetchedTime = Formatters.time(rate.fetchedAt);
    switch (rate.status) {
      case CacheStatus.fresh:
        return 'Rate date: $pubDate • Fetched $fetchedTime';
      case CacheStatus.cached:
        return 'Rate date: $pubDate • Using saved rate (fetched $fetchedTime)';
      case CacheStatus.offline:
        return 'Rate date: $pubDate • Offline cache (not live)';
      case CacheStatus.none:
        return 'Connect once to load rates.';
    }
  }
}

class _CurrencySelectorTile extends StatelessWidget {
  const _CurrencySelectorTile({
    required this.currency,
    required this.onTap,
  });

  final Currency currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              CurrencyFlag(currency: currency, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currency.code,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      currency.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: c.textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineActionButton extends StatelessWidget {
  const _OutlineActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final enabled = onPressed != null;
    final accent = context.isDark ? c.primary : c.primaryDeep;

    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 18,
          color: enabled ? accent : c.textSecondary,
        ),
        label: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: enabled ? c.textPrimary : c.textSecondary,
                fontWeight: FontWeight.w500,
              ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _PairChip extends StatelessWidget {
  const _PairChip({
    required this.pair,
    required this.selected,
    required this.onTap,
  });

  final CurrencyPairKey pair;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.primaryContainer : c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? c.primary.withValues(alpha: 0.45) : c.border,
          ),
        ),
        child: Text(
          '${pair.base} → ${pair.quote}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected
                    ? (context.isDark ? c.onPrimaryContainer : c.primaryDeep)
                    : c.textPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}

class _InlineNoticeBanner extends StatelessWidget {
  const _InlineNoticeBanner({
    required this.message,
    required this.isWarning,
    required this.onRetry,
  });

  final String message;
  final bool isWarning;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final tint = isWarning ? c.warning : c.negative;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tint.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: tint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: c.textPrimary,
                  ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: c.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
