import 'package:flutter/material.dart';
import '../models/currency.dart';
import '../theme/ratelio_theme.dart';

/// Circular currency flag badge displaying the real flag emoji.
class CurrencyFlag extends StatelessWidget {
  const CurrencyFlag({
    super.key,
    required this.currency,
    this.size = 38,
    this.showBorder = true,
  });

  final Currency currency;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.surfaceSubtle,
        border: showBorder ? Border.all(color: c.border, width: 1) : null,
      ),
      child: currency.hasCountryFlag
          ? Text(
              currency.flagEmoji,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size * 0.56,
                height: 1.0,
              ),
            )
          : Icon(
              Icons.public_rounded,
              size: size * 0.54,
              color: c.primary,
            ),
    );
  }
}

/// Overlapping dual flag badge used in Watchlist rows.
class DualCurrencyFlag extends StatelessWidget {
  const DualCurrencyFlag({
    super.key,
    required this.base,
    required this.quote,
    this.size = 32,
  });

  final Currency base;
  final Currency quote;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.ratelio;
    return SizedBox(
      width: size * 1.65,
      height: size,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: CurrencyFlag(currency: base, size: size),
          ),
          Positioned(
            left: size * 0.62,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 1.5),
              ),
              child: CurrencyFlag(currency: quote, size: size - 2),
            ),
          ),
        ],
      ),
    );
  }
}
