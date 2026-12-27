import 'package:flutter/material.dart';
import '../models/rate_observation.dart';
import '../theme/ratelio_theme.dart';

/// Compact status pill distinguishing fresh reference rates, cached, and offline.
/// Never describes reference or cached rates as "Live".
class RateStatusBadge extends StatelessWidget {
  const RateStatusBadge({
    super.key,
    required this.status,
  });

  final CacheStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;

    final Color fg;
    final Color bg;
    switch (status) {
      case CacheStatus.fresh:
        fg = context.isDark ? c.primary : c.onPrimaryContainer;
        bg = c.primaryContainer;
        break;
      case CacheStatus.cached:
        fg = c.textSecondary;
        bg = c.surfaceSubtle;
        break;
      case CacheStatus.offline:
        fg = c.warning;
        bg = c.warning.withValues(alpha: 0.14);
        break;
      case CacheStatus.none:
        fg = c.textSecondary;
        bg = c.surfaceSubtle;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
