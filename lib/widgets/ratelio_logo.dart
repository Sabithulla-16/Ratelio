import 'package:flutter/material.dart';
import '../theme/ratelio_theme.dart';

/// Transparent Ratelio brand icon extracted from Stitch.
/// Automatically uses the light-ink graphite variant in Dark Theme.
class RatelioLogo extends StatelessWidget {
  const RatelioLogo({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = context.isDark
        ? 'assets/images/ratelio_logo_dark.png'
        : 'assets/images/ratelio_logo.png';
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Ratelio logo',
    );
  }
}
