import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/app_state.dart';
import '../theme/ratelio_theme.dart';
import '../widgets/currency_flag.dart';
import 'currency_selector_screen.dart';

/// Screen 05 — Settings.
/// Displayed as a bottom navigation tab when [embedded] is true.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _confirmClearData(BuildContext context, AppState state) async {
    final c = context.ratelio;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.negative.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: c.negative,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Clear saved data?')),
          ],
        ),
        content: Text(
          'This will permanently remove your saved exchange rates, watchlist, '
          'recent currencies, and preferences from this device.',
          style: Theme.of(ctx).textTheme.bodyMedium,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.textPrimary,
                      side: BorderSide(color: c.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.negative,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Clear data'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await state.clearSavedData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved data cleared.')),
        );
      }
    }
  }

  Future<void> _openFrankfurter() async {
    final uri = Uri.parse('https://frankfurter.dev');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    final state = context.watch<AppState>();
    final defaultFrom = state.currencyByCode(state.defaultFrom);
    final defaultTo = state.currencyByCode(state.defaultTo);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: c.surface,
        automaticallyImplyLeading: false,
        leading: embedded
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
        titleSpacing: embedded ? 16 : 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 21,
                  ),
            ),
            Text(
              'Customize your experience',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: c.border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
        children: [
          // Appearance
          _GroupTitle('Appearance'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: RatelioTheme.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Choose how Ratelio looks.',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      _ThemeOption(
                        label: 'Light',
                        selected: state.themeMode == ThemeMode.light,
                        onTap: () => state.setThemeMode(ThemeMode.light),
                      ),
                      _ThemeOption(
                        label: 'Dark',
                        selected: state.themeMode == ThemeMode.dark,
                        onTap: () => state.setThemeMode(ThemeMode.dark),
                      ),
                      _ThemeOption(
                        label: 'System',
                        selected: state.themeMode == ThemeMode.system,
                        onTap: () => state.setThemeMode(ThemeMode.system),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Default Currencies
          _GroupTitle('Default currencies'),
          const SizedBox(height: 8),
          Container(
            decoration: RatelioTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _DefaultCurrencyRow(
                  title: 'From currency',
                  subtitle: 'Your starting currency',
                  currencyCode: defaultFrom.code,
                  currencyName: defaultFrom.name,
                  flag: CurrencyFlag(currency: defaultFrom, size: 24),
                  onTap: () async {
                    final picked = await CurrencySelectorScreen.show(
                      context,
                      selectedCode: state.defaultFrom,
                      title: 'Default From Currency',
                      subtitle: 'Choose your starting currency',
                    );
                    if (picked != null) await state.setDefaultFrom(picked);
                  },
                ),
                Divider(height: 1, color: c.border),
                _DefaultCurrencyRow(
                  title: 'To currency',
                  subtitle: 'Your destination currency',
                  currencyCode: defaultTo.code,
                  currencyName: defaultTo.name,
                  flag: CurrencyFlag(currency: defaultTo, size: 24),
                  onTap: () async {
                    final picked = await CurrencySelectorScreen.show(
                      context,
                      selectedCode: state.defaultTo,
                      title: 'Default To Currency',
                      subtitle: 'Choose your destination currency',
                    );
                    if (picked != null) await state.setDefaultTo(picked);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Conversion Preferences
          _GroupTitle('Conversion preferences'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: RatelioTheme.cardDecoration(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Decimal places',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Choose how many decimal places appear in conversion results. '
                  'Stored rates always retain full precision.',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey(state.decimalPlaces),
                  initialValue: state.decimalPlaces,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: c.surfaceSubtle,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: c.primary, width: 1.5),
                    ),
                  ),
                  dropdownColor: c.surface,
                  items: const [2, 3, 4, 6]
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text('$d decimal places'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) state.setDecimalPlaces(val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Local Data
          _GroupTitle('Local data'),
          const SizedBox(height: 8),
          Container(
            decoration: RatelioTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    'Your preferences, watchlist, and saved exchange rates are '
                    'stored on this device.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Divider(height: 1, color: c.border),
                InkWell(
                  onTap: () => _confirmClearData(context, state),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          color: c.negative,
                          size: 21,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Clear saved data',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontSize: 15,
                                      color: c.negative,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Remove locally stored rates, watchlist, '
                                'recent currencies, and preferences.',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // About
          _GroupTitle('About'),
          const SizedBox(height: 8),
          Container(
            decoration: RatelioTheme.cardDecoration(context),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                InkWell(
                  onTap: _openFrankfurter,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Exchange rate provider',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Reference exchange rates provided by Frankfurter.',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Frankfurter API',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: c.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 16,
                              color: c.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: c.border),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'App version',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontSize: 15),
                        ),
                      ),
                      Text(
                        'Version 1.0.0',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: context.ratelio.textSecondary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? c.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? (context.isDark ? c.onPrimaryContainer : c.primaryDeep)
                      : c.textSecondary,
                ),
          ),
        ),
      ),
    );
  }
}

class _DefaultCurrencyRow extends StatelessWidget {
  const _DefaultCurrencyRow({
    required this.title,
    required this.subtitle,
    required this.currencyCode,
    required this.currencyName,
    required this.flag,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String currencyCode;
  final String currencyName;
  final Widget flag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            flag,
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '$currencyCode — $currencyName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: c.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}
