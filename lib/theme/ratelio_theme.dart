import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Graphite & Cyan semantic colors attached as a [ThemeExtension].
@immutable
class RatelioColors extends ThemeExtension<RatelioColors> {
  const RatelioColors({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.primary,
    required this.primaryDeep,
    required this.primaryContainer,
    required this.onPrimary,
    required this.onPrimaryContainer,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.positive,
    required this.negative,
    required this.warning,
  });

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color primary;
  final Color primaryDeep;
  final Color primaryContainer;
  final Color onPrimary;
  final Color onPrimaryContainer;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color positive;
  final Color negative;
  final Color warning;

  static const RatelioColors light = RatelioColors(
    background: Color(0xFFF4F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF1F5F9),
    primary: Color(0xFF0891B2),
    primaryDeep: Color(0xFF006780),
    primaryContainer: Color(0xFFCFFAFE),
    onPrimary: Color(0xFFFFFFFF),
    onPrimaryContainer: Color(0xFF004E61),
    textPrimary: Color(0xFF202B36),
    textSecondary: Color(0xFF718096),
    border: Color(0xFFE2E8F0),
    positive: Color(0xFF16A34A),
    negative: Color(0xFFDC2626),
    warning: Color(0xFFB45309),
  );

  static const RatelioColors dark = RatelioColors(
    background: Color(0xFF101820),
    surface: Color(0xFF1B2732),
    surfaceSubtle: Color(0xFF15202A),
    primary: Color(0xFF22B8D1),
    primaryDeep: Color(0xFF22B8D1),
    primaryContainer: Color(0xFF164653),
    onPrimary: Color(0xFF001F28),
    onPrimaryContainer: Color(0xFFB7EAFF),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF9BAAB8),
    border: Color(0xFF344452),
    positive: Color(0xFF34D399),
    negative: Color(0xFFFB7185),
    warning: Color(0xFFFBBF24),
  );

  @override
  RatelioColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? primary,
    Color? primaryDeep,
    Color? primaryContainer,
    Color? onPrimary,
    Color? onPrimaryContainer,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? positive,
    Color? negative,
    Color? warning,
  }) {
    return RatelioColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimary: onPrimary ?? this.onPrimary,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      warning: warning ?? this.warning,
    );
  }

  @override
  RatelioColors lerp(ThemeExtension<RatelioColors>? other, double t) {
    if (other is! RatelioColors) return this;
    return RatelioColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t)!,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onPrimaryContainer: Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension RatelioColorsX on BuildContext {
  RatelioColors get ratelio => Theme.of(this).extension<RatelioColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class RatelioTheme {
  RatelioTheme._();

  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;

  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData light() => _buildTheme(Brightness.light, RatelioColors.light);
  static ThemeData dark() => _buildTheme(Brightness.dark, RatelioColors.dark);

  static ThemeData _buildTheme(Brightness brightness, RatelioColors c) {
    final baseText = brightness == Brightness.light
        ? ThemeData.light().textTheme
        : ThemeData.dark().textTheme;
    final inter = GoogleFonts.interTextTheme(baseText).apply(
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.primaryDeep,
      onSecondary: c.onPrimary,
      secondaryContainer: c.primaryContainer,
      onSecondaryContainer: c.onPrimaryContainer,
      error: c.negative,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.textPrimary,
      outline: c.border,
      outlineVariant: c.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      extensions: [c],
      textTheme: inter.copyWith(
        displayLarge: inter.displayLarge?.copyWith(
          fontSize: 38,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.8,
          height: 1.15,
          fontFeatures: tabularFeatures,
        ),
        headlineLarge: inter.headlineLarge?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          height: 1.2,
          fontFeatures: tabularFeatures,
        ),
        headlineMedium: inter.headlineMedium?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.25,
        ),
        titleLarge: inter.titleLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        titleMedium: inter.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        bodyLarge: inter.bodyLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.45,
        ),
        bodyMedium: inter.bodyMedium?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: c.textSecondary,
          height: 1.4,
        ),
        labelLarge: inter.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.3,
        ),
        labelMedium: inter.labelMedium?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: c.textSecondary,
        ),
        labelSmall: inter.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: c.textSecondary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: c.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFF202B36)
            : const Color(0xFF2A3947),
        contentTextStyle: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  /// Standard card decoration matching Stitch Graphite & Cyan cards.
  static BoxDecoration cardDecoration(
    BuildContext context, {
    Color? color,
    Color? borderColor,
    double radius = cardRadius,
  }) {
    final c = context.ratelio;
    return BoxDecoration(
      color: color ?? c.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? c.border),
      boxShadow: context.isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFF202B36).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }
}
