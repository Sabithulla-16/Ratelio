import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../services/chart_pdf_exporter.dart';
import '../state/app_state.dart';
import '../theme/ratelio_theme.dart';
import '../utils/formatters.dart';
import '../widgets/currency_flag.dart';
import '../widgets/skeleton_box.dart';
import 'currency_selector_screen.dart';

/// Screen 03 — Rate Chart (Exchange Rates).
/// Uses real historical observations from Frankfurter v2 API without inventing missing days.
class RateChartScreen extends StatefulWidget {
  const RateChartScreen({super.key});

  @override
  State<RateChartScreen> createState() => _RateChartScreenState();
}

class _RateChartScreenState extends State<RateChartScreen> {
  int? _touchedIndex;
  bool _exportingPdf = false;

  Future<void> _exportPdf(AppState state) async {
    if (state.chartSeries.isEmpty || _exportingPdf) return;
    setState(() => _exportingPdf = true);
    try {
      final savedTo = await ChartPdfExporter.exportAndDownload(
        base: state.currencyByCode(state.chartBase),
        quote: state.currencyByCode(state.chartQuote),
        range: state.chartRange,
        observations: state.chartSeries,
        decimalPlaces: state.decimalPlaces,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved PDF to $savedTo')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export PDF: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _exportingPdf = false);
      }
    }
  }

  Future<void> _pickCurrency(AppState state, {required bool isBase}) async {
    final current = isBase ? state.chartBase : state.chartQuote;
    final picked = await CurrencySelectorScreen.show(
      context,
      selectedCode: current,
      title: 'Select Currency',
      subtitle: 'Choose a currency for the chart',
    );
    if (picked == null || picked == current) return;
    setState(() => _touchedIndex = null);
    if (isBase) {
      await state.setChartPair(picked, state.chartQuote);
    } else {
      await state.setChartPair(state.chartBase, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final state = context.watch<AppState>();
    final base = state.currencyByCode(state.chartBase);
    final quote = state.currencyByCode(state.chartQuote);
    final quoteSym = Currency.displaySymbol(quote.code, quote.symbol);
    final series = state.chartSeries;
    final alreadySaved = state.isInWatchlist(base.code, quote.code);

    double? startRate;
    double? latestRate;
    double? highRate;
    double? lowRate;
    double? prevRate;
    double? pctChange;

    if (series.isNotEmpty) {
      startRate = series.first.rate;
      latestRate = series.last.rate;
      prevRate = series.length >= 2 ? series[series.length - 2].rate : startRate;
      highRate = series.map((e) => e.rate).reduce((a, b) => a > b ? a : b);
      lowRate = series.map((e) => e.rate).reduce((a, b) => a < b ? a : b);
      if (startRate != 0) {
        pctChange = ((latestRate - startRate) / startRate) * 100.0;
      }
    }

    final activeIndex = (_touchedIndex != null &&
            _touchedIndex! >= 0 &&
            _touchedIndex! < series.length)
        ? _touchedIndex!
        : (series.isNotEmpty ? series.length - 1 : -1);
    final activeObs = activeIndex >= 0 ? series[activeIndex] : null;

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
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exchange Rates',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 21,
                              ),
                        ),
                        Text(
                          'Track currency movements',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: state.refreshChart,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // Pair selector card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: RatelioTheme.cardDecoration(context),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _PairPickerSide(
                          currency: base,
                          alignEnd: false,
                          onTap: () => _pickCurrency(state, isBase: true),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Swap currencies',
                        child: Material(
                          color: c.surfaceSubtle,
                          shape: CircleBorder(side: BorderSide(color: c.border)),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              setState(() => _touchedIndex = null);
                              state.swapChartPair();
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                Icons.swap_horiz_rounded,
                                size: 20,
                                color: context.isDark ? c.primary : c.primaryDeep,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _PairPickerSide(
                          currency: quote,
                          alignEnd: true,
                          onTap: () => _pickCurrency(state, isBase: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: c.border),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      latestRate != null
                          ? '1 ${base.code} = $quoteSym${Formatters.rate(latestRate, state.decimalPlaces)} ${quote.code}'
                          : '1 ${base.code} = — ${quote.code}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontFeatures: RatelioTheme.tabularFeatures,
                          ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Current Rate & Performance Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: RatelioTheme.cardDecoration(context),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Rate',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        if (state.isChartLoading && latestRate == null)
                          const SkeletonBox(width: 120, height: 30)
                        else
                          Text(
                            latestRate != null
                                ? '$quoteSym${Formatters.rate(latestRate, state.decimalPlaces)}'
                                : '—',
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          series.isNotEmpty
                              ? 'As of ${Formatters.date(series.last.date)}'
                                  '${prevRate != null && series.length >= 2 ? ' • Prev ${Formatters.rate(prevRate, state.decimalPlaces)}' : ''}'
                              : 'No saved historical observations yet',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  if (pctChange != null)
                    _ChangePill(
                      percent: pctChange,
                      periodLabel: state.chartRange.label,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Chart Card
            Container(
              padding: const EdgeInsets.fromLTRB(12, 14, 20, 14),
              decoration: RatelioTheme.cardDecoration(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected point readout bar
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: c.surfaceSubtle,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: c.border),
                            ),
                            child: activeObs != null
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: c.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Date: ${Formatters.date(activeObs.date)}   '
                                          'Rate: $quoteSym${Formatters.rate(activeObs.rate, state.decimalPlaces)}',
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: c.textPrimary,
                                                fontFeatures:
                                                    RatelioTheme.tabularFeatures,
                                              ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    state.isChartLoading
                                        ? 'Loading historical rates…'
                                        : 'Touch chart to inspect a date',
                                    style: Theme.of(context).textTheme.labelMedium,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(
                    height: 215,
                    child: Stack(
                      children: [
                        if (state.isChartLoading && series.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: SkeletonBox(width: double.infinity, height: 195),
                          )
                        else if (series.length < 2)
                          Center(
                            child: Text(
                              state.chartError ??
                                  'Connect once to load historical rates.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        else
                          Opacity(
                            opacity: state.isChartLoading ? 0.35 : 1.0,
                            child: _buildLineChart(
                              context,
                              series,
                              state.chartRange,
                              state.decimalPlaces,
                            ),
                          ),
                        if (state.isChartLoading)
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: c.surface.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: c.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: c.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Loading ${state.chartRange.label}…',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: c.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Range Filter Pills (1W, 1M, 3M, 1Y, 5Y, MAX)
            Row(
              children: [
                for (final range in TimeRange.values) ...[
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () {
                          setState(() => _touchedIndex = null);
                          state.setChartRange(range);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: state.chartRange == range
                                ? c.primaryContainer
                                : c.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: state.chartRange == range
                                  ? c.primary.withValues(alpha: 0.45)
                                  : c.border,
                            ),
                          ),
                          child: Text(
                            range.label,
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: state.chartRange == range
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: state.chartRange == range
                                      ? (context.isDark
                                          ? c.onPrimaryContainer
                                          : c.primaryDeep)
                                      : c.textSecondary,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 12),

            // Compact Rate Statistics: START | HIGH | LOW
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: RatelioTheme.cardDecoration(context),
              child: Row(
                children: [
                  _StatColumn(
                    label: 'START',
                    value: startRate != null
                        ? '$quoteSym${Formatters.rate(startRate, state.decimalPlaces)}'
                        : '—',
                  ),
                  _VerticalDivider(color: c.border),
                  _StatColumn(
                    label: 'HIGH',
                    value: highRate != null
                        ? '$quoteSym${Formatters.rate(highRate, state.decimalPlaces)}'
                        : '—',
                  ),
                  _VerticalDivider(color: c.border),
                  _StatColumn(
                    label: 'LOW',
                    value: lowRate != null
                        ? '$quoteSym${Formatters.rate(lowRate, state.decimalPlaces)}'
                        : '—',
                  ),
                ],
              ),
            ),

            if (state.chartError != null && series.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.cloud_off_rounded, size: 15, color: c.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Offline cache • ${state.chartError}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: state.refreshChart,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Primary CTA: Convert this pair
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => state.openConverterForPair(base.code, quote.code),
                icon: const Icon(Icons.currency_exchange_rounded, size: 18),
                label: const Text('Convert this pair'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.isDark ? c.primary : c.primaryDeep,
                  foregroundColor: c.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Export PDF for currently selected range (matches Convert button style)
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: (series.isNotEmpty && !_exportingPdf)
                    ? () => _exportPdf(state)
                    : null,
                icon: _exportingPdf
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.onPrimary,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: Text(
                  _exportingPdf
                      ? 'Exporting PDF…'
                      : 'Export ${state.chartRange.label} history as PDF',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.isDark ? c.primary : c.primaryDeep,
                  foregroundColor: c.onPrimary,
                  disabledBackgroundColor: c.border,
                  disabledForegroundColor: c.textSecondary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Secondary CTA: Add to watchlist / Saved state
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: alreadySaved
                    ? null
                    : () async {
                        final added =
                            await state.addWatchlistPair(base.code, quote.code);
                        if (added && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added ${base.code}/${quote.code} to watchlist',
                              ),
                            ),
                          );
                        }
                      },
                icon: Icon(
                  alreadySaved ? Icons.check_rounded : Icons.star_outline_rounded,
                  size: 18,
                ),
                label: Text(
                  alreadySaved ? 'Saved in watchlist' : 'Add to watchlist',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: alreadySaved ? c.textSecondary : c.textPrimary,
                  backgroundColor: c.surface,
                  side: BorderSide(color: c.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(
    BuildContext context,
    List<RateObservation> series,
    TimeRange range,
    int decimals,
  ) {
    final c = context.ratelio;
    final spots = <FlSpot>[
      for (var i = 0; i < series.length; i++) FlSpot(i.toDouble(), series[i].rate),
    ];

    var minY = series.first.rate;
    var maxY = series.first.rate;
    for (final s in series) {
      if (s.rate < minY) minY = s.rate;
      if (s.rate > maxY) maxY = s.rate;
    }
    final span = (maxY - minY).abs();
    final pad = span == 0 ? (maxY == 0 ? 1.0 : maxY * 0.02) : span * 0.14;
    final chartMinY = minY - pad;
    final chartMaxY = maxY + pad;
    final includeYear = range == TimeRange.oneYear ||
        range == TimeRange.fiveYears ||
        range == TimeRange.max;
    final yDecimals = span < 0.05 ? 4 : (span < 1.0 ? 3 : 2);

    return LineChart(
      LineChartData(
        minY: chartMinY,
        maxY: chartMaxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (chartMaxY - chartMinY) / 3,
          getDrawingHorizontalLine: (_) => FlLine(
            color: c.border.withValues(alpha: 0.7),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 52,
              interval: (chartMaxY - chartMinY) / 3,
              getTitlesWidget: (value, meta) {
                if (value == meta.min || value == meta.max) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    value.toStringAsFixed(yDecimals),
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontFeatures: RatelioTheme.tabularFeatures,
                        ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: (series.length - 1) / 3.0 == 0
                  ? 1
                  : (series.length - 1) / 3.0,
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= series.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  fitInside: SideTitleFitInsideData.fromTitleMeta(
                    meta,
                    distanceFromEdge: 0,
                  ),
                  child: Text(
                    Formatters.chartTick(
                      series[idx].date,
                      includeYear: includeYear,
                    ),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: idx == _touchedIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: idx == _touchedIndex
                              ? c.primary
                              : c.textSecondary,
                        ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (_) => [null],
          ),
          touchCallback: (event, response) {
            if (response?.lineBarSpots != null &&
                response!.lineBarSpots!.isNotEmpty) {
              final idx = response.lineBarSpots!.first.spotIndex;
              if (idx != _touchedIndex) {
                setState(() => _touchedIndex = idx);
              }
            }
          },
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.map((_) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: c.primary.withValues(alpha: 0.6),
                  strokeWidth: 1.2,
                  dashArray: [4, 4],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 5.5,
                    color: c.surface,
                    strokeWidth: 3,
                    strokeColor: c.primary,
                  ),
                ),
              );
            }).toList();
          },
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.22,
            color: c.primary,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  c.primary.withValues(alpha: context.isDark ? 0.28 : 0.20),
                  c.primary.withValues(alpha: 0.01),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PairPickerSide extends StatelessWidget {
  const _PairPickerSide({
    required this.currency,
    required this.alignEnd,
    required this.onTap,
  });

  final Currency currency;
  final bool alignEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final flag = CurrencyFlag(currency: currency, size: 34);
    final info = Flexible(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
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
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisAlignment:
              alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: alignEnd
              ? [info, const SizedBox(width: 8), flag]
              : [flag, const SizedBox(width: 8), info],
        ),
      ),
    );
  }
}

class _ChangePill extends StatelessWidget {
  const _ChangePill({required this.percent, required this.periodLabel});

  final double percent;
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final positive = percent >= 0;
    final fg = positive ? c.positive : c.negative;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            size: 16,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            '${Formatters.percent(percent)} ($periodLabel)',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontFeatures: RatelioTheme.tabularFeatures,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: RatelioTheme.tabularFeatures,
                ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 34, color: color);
  }
}
