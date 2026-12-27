import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../models/watchlist_pair.dart';
import '../state/app_state.dart';
import '../theme/ratelio_theme.dart';
import '../utils/formatters.dart';
import '../widgets/currency_flag.dart';
import '../widgets/rate_status_badge.dart';
import '../widgets/skeleton_box.dart';
import '../widgets/sparkline.dart';
import 'currency_selector_screen.dart';

/// Screen 04 — Watchlist.
/// Clean, non-portfolio watchlist of tracked currency pairs with real sparklines,
/// Edit mode (reorder & delete), Empty, Loading skeleton, Offline, and Error states.
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  bool _editMode = false;

  Future<void> _addPairFlow(AppState state) async {
    final base = await CurrencySelectorScreen.show(
      context,
      selectedCode: state.fromCurrency,
      title: 'Base Currency',
      subtitle: 'Step 1 of 2 — Choose starting currency',
    );
    if (base == null || !mounted) return;

    final quote = await CurrencySelectorScreen.show(
      context,
      selectedCode: state.toCurrency,
      title: 'Quote Currency',
      subtitle: 'Step 2 of 2 — Compare against $base',
    );
    if (quote == null || !mounted) return;

    if (base == quote) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose two different currencies.')),
      );
      return;
    }

    final added = await state.addWatchlistPair(base, quote);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Added $base/$quote to watchlist'
              : '$base/$quote is already in your watchlist',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final state = context.watch<AppState>();
    final items = state.watchlist;
    final status = state.watchlistStatus;

    final newestPub = items
        .map((e) => e.publicationDate)
        .whereType<DateTime>()
        .fold<DateTime?>(
          null,
          (prev, d) => prev == null || d.isAfter(prev) ? d : prev,
        );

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
                          'Watchlist',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontSize: 21,
                              ),
                        ),
                        Text(
                          'Your tracked currency pairs',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    _editMode
                        ? TextButton(
                            onPressed: () => setState(() => _editMode = false),
                            style: TextButton.styleFrom(
                              foregroundColor: c.primary,
                            ),
                            child: const Text(
                              'Done',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          )
                        : IconButton(
                            tooltip: 'Edit watchlist',
                            icon: Icon(
                              Icons.edit_outlined,
                              color: c.textPrimary,
                              size: 21,
                            ),
                            onPressed: () => setState(() => _editMode = true),
                          ),
                  IconButton(
                    tooltip: 'Refresh watchlist',
                    icon: state.isWatchlistLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.primary,
                            ),
                          )
                        : Icon(
                            Icons.refresh_rounded,
                            color: c.primary,
                            size: 22,
                          ),
                    onPressed:
                        state.isWatchlistLoading ? null : state.refreshWatchlist,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: c.primary,
        onRefresh: state.refreshWatchlist,
        child: items.isEmpty && !state.isWatchlistLoading
            ? _EmptyWatchlistState(onAdd: () => _addPairFlow(state))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  if (state.watchlistError != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.warning.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: c.warning.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 18,
                            color: c.warning,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.watchlistError!,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(color: c.textPrimary),
                            ),
                          ),
                          TextButton(
                            onPressed: state.refreshWatchlist,
                            style: TextButton.styleFrom(
                              foregroundColor: c.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Summary Card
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
                                'Your tracked pairs',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${items.length} ${items.length == 1 ? 'currency pair' : 'currency pairs'}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            RateStatusBadge(
                              status: state.isOffline
                                  ? CacheStatus.offline
                                  : status,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              newestPub != null
                                  ? 'Rate date: ${Formatters.date(newestPub)}'
                                  : 'Not yet refreshed',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Prominent "+ Add currency pair" button
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _addPairFlow(state),
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Add currency pair'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            context.isDark ? c.primary : c.primaryDeep,
                        foregroundColor: c.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Loading Skeletons
                  if (state.isWatchlistLoading &&
                      items.every((e) => e.latestRate == null))
                    for (var i = 0; i < 3; i++) ...[
                      _WatchlistSkeletonCard(),
                      const SizedBox(height: 10),
                    ]
                  else if (_editMode)
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      onReorder: state.reorderWatchlist,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Padding(
                          key: ValueKey(item.id),
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _WatchlistRowCard(
                            item: item,
                            state: state,
                            editMode: true,
                            onTap: () {},
                            onRemove: () async {
                              final wasLast = items.length <= 1;
                              await state.removeWatchlistPair(
                                item.base,
                                item.quote,
                              );
                              if (wasLast && mounted) {
                                setState(() => _editMode = false);
                              }
                            },
                          ),
                        );
                      },
                    )
                  else
                    for (final item in items) ...[
                      _WatchlistRowCard(
                        item: item,
                        state: state,
                        editMode: false,
                        onTap: () => state.openChartForPair(item.base, item.quote),
                        onRemove: () =>
                            state.removeWatchlistPair(item.base, item.quote),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
      ),
    );
  }
}

class _WatchlistRowCard extends StatelessWidget {
  const _WatchlistRowCard({
    required this.item,
    required this.state,
    required this.editMode,
    required this.onTap,
    required this.onRemove,
  });

  final WatchlistItem item;
  final AppState state;
  final bool editMode;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final base = state.currencyByCode(item.base);
    final quote = state.currencyByCode(item.quote);
    final quoteSym = Currency.displaySymbol(quote.code, quote.symbol);
    final pct = item.percentChange;
    final sparkColor = pct == null
        ? c.primary
        : (pct >= 0 ? c.positive : c.negative);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: editMode ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: RatelioTheme.cardDecoration(context),
          child: Row(
            children: [
              if (editMode) ...[
                IconButton(
                  tooltip: 'Remove pair',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: Icon(
                    Icons.remove_circle_outline_rounded,
                    color: c.negative,
                    size: 22,
                  ),
                  onPressed: onRemove,
                ),
                const SizedBox(width: 6),
              ],
              DualCurrencyFlag(base: base, quote: quote, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${base.code} → ${quote.code}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${base.name} to ${quote.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (!editMode) ...[
                Sparkline(points: item.sparkline, color: sparkColor, width: 48),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.latestRate != null
                          ? '$quoteSym${Formatters.rate(item.latestRate!, state.decimalPlaces)}'
                          : '—',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: RatelioTheme.tabularFeatures,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pct != null ? Formatters.percent(pct) : '—',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: pct == null
                                ? c.textSecondary
                                : (pct >= 0 ? c.positive : c.negative),
                            fontWeight: FontWeight.w600,
                            fontFeatures: RatelioTheme.tabularFeatures,
                          ),
                    ),
                  ],
                ),
              ] else
                Icon(Icons.drag_handle_rounded, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _WatchlistSkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: RatelioTheme.cardDecoration(context),
      child: Row(
        children: const [
          SkeletonBox(width: 46, height: 32, radius: 16),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 90, height: 16),
                SizedBox(height: 6),
                SkeletonBox(width: 130, height: 12),
              ],
            ),
          ),
          SizedBox(width: 12),
          SkeletonBox(width: 48, height: 20),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SkeletonBox(width: 60, height: 16),
              SizedBox(height: 6),
              SkeletonBox(width: 44, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyWatchlistState extends StatelessWidget {
  const _EmptyWatchlistState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 80),
        Container(
          padding: const EdgeInsets.all(28),
          decoration: RatelioTheme.cardDecoration(context),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.star_outline_rounded,
                  size: 32,
                  color: context.isDark ? c.primary : c.primaryDeep,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your watchlist is empty.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Add currency pairs to track their exchange rates.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.isDark ? c.primary : c.primaryDeep,
                    foregroundColor: c.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Add your first pair'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
