import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Spacing op een 8-puntsraster (met een halve stap). Pagina's gebruiken alleen deze waarden.
class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppDurations {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 360);
}

/// Alle ontwerpwaarden van de app, afgeleid uit één hoofdkleur (licht en donker). Pagina's lezen deze via `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.danger,
    required this.success,
    required this.warning,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.fontFamily,
    this.flat = false,
  });

  final Brightness brightness;
  final Color primary, onPrimary, primarySoft, onPrimarySoft;
  final Color background, surface, surfaceAlt, border;
  final Color text, textMuted;
  final Color danger, success, warning;
  final double radiusSm, radiusMd, radiusLg;
  final String fontFamily;

  /// Geen schaduwen (vlak ontwerp).
  final bool flat;

  /// Het palet uit één hoofdkleur. Neutrale grijzen zijn vast (rustig), alleen het accent volgt de hoofdkleur.
  factory AppTokens.fromSeed(Color seed, Brightness b, {double radius = 12, String fontFamily = 'Inter'}) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b);
    final dark = b == Brightness.dark;
    final primary = dark ? scheme.primary : _ensureContrast(scheme.primary, Colors.white, 4.5);
    return AppTokens(
      brightness: b,
      primary: primary,
      onPrimary: _bestOn(primary),
      primarySoft: dark ? scheme.primary.withValues(alpha: 0.18) : scheme.primaryContainer.withValues(alpha: 0.55),
      onPrimarySoft: dark ? scheme.primary : scheme.onPrimaryContainer,
      background: dark ? const Color(0xFF0B0D12) : const Color(0xFFF7F8FA),
      surface: dark ? const Color(0xFF14171F) : const Color(0xFFFFFFFF),
      surfaceAlt: dark ? const Color(0xFF1B1F29) : const Color(0xFFF1F3F6),
      border: dark ? const Color(0xFF282D39) : const Color(0xFFE4E7EC),
      text: dark ? const Color(0xFFF2F4F7) : const Color(0xFF101828),
      textMuted: dark ? const Color(0xFF9AA4B5) : const Color(0xFF5B6475),
      danger: dark ? const Color(0xFFFF6B61) : const Color(0xFFD92D20),
      success: dark ? const Color(0xFF47CD89) : const Color(0xFF067647),
      warning: dark ? const Color(0xFFFEC84B) : const Color(0xFFB54708),
      radiusSm: radius * 0.67,
      radiusMd: radius,
      radiusLg: radius * 1.67,
      fontFamily: fontFamily,
    );
  }

  @override
  AppTokens copyWith({double? radiusMd, String? fontFamily, bool? flat}) => AppTokens(
        brightness: brightness, primary: primary, onPrimary: onPrimary, primarySoft: primarySoft, onPrimarySoft: onPrimarySoft,
        background: background, surface: surface, surfaceAlt: surfaceAlt, border: border, text: text, textMuted: textMuted,
        danger: danger, success: success, warning: warning,
        radiusSm: (radiusMd ?? this.radiusMd) * 0.67, radiusMd: radiusMd ?? this.radiusMd, radiusLg: (radiusMd ?? this.radiusMd) * 1.67,
        fontFamily: fontFamily ?? this.fontFamily,
        flat: flat ?? this.flat,
      );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) => t < 0.5 ? this : (other as AppTokens? ?? this);

  /// Typografische schaal (alle teksten in de app komen hieruit).
  TextTheme get textTheme {
    TextStyle s(double size, FontWeight w, {double h = 1.35, Color? c, double ls = 0}) =>
        TextStyle(fontFamily: fontFamily, fontSize: size, fontWeight: w, height: h, color: c ?? text, letterSpacing: ls);
    return TextTheme(
      displaySmall: s(32, FontWeight.w600, h: 1.2, ls: -0.6),
      headlineMedium: s(26, FontWeight.w600, h: 1.25, ls: -0.4),
      headlineSmall: s(22, FontWeight.w600, h: 1.27, ls: -0.3),
      titleLarge: s(18, FontWeight.w600, h: 1.33),
      titleMedium: s(16, FontWeight.w600),
      titleSmall: s(14, FontWeight.w600),
      bodyLarge: s(16, FontWeight.w400, h: 1.5),
      bodyMedium: s(14, FontWeight.w400, h: 1.45),
      bodySmall: s(12, FontWeight.w400, c: textMuted, h: 1.4),
      labelLarge: s(14, FontWeight.w600, h: 1.2),
      labelMedium: s(12, FontWeight.w500, h: 1.2),
    );
  }

  List<BoxShadow> get shadow => flat || brightness == Brightness.dark
      ? const []
      : [BoxShadow(color: const Color(0xFF101828).withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))];
}

/// Het Material-thema dat bij de tokens hoort; elke kit begint hiermee en past alleen aan wat hij anders doet.
ThemeData materialThemeFrom(AppTokens t) {
  final scheme = ColorScheme.fromSeed(seedColor: t.primary, brightness: t.brightness).copyWith(
    primary: t.primary, onPrimary: t.onPrimary, surface: t.surface, onSurface: t.text, error: t.danger, outline: t.border,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    fontFamily: t.fontFamily,
    textTheme: t.textTheme,
    extensions: [t],
    splashFactory: NoSplash.splashFactory,
    dividerColor: t.border,
  );
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

double _lum(Color c) => c.computeLuminance();

/// WCAG-contrastverhouding tussen twee kleuren.
double contrastRatio(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Color _bestOn(Color bg) => contrastRatio(bg, Colors.white) >= contrastRatio(bg, const Color(0xFF101828)) ? Colors.white : const Color(0xFF101828);

/// Maakt een kleur donkerder tot hij genoeg contrast heeft met `on` (WCAG AA = 4,5 voor tekst).
Color _ensureContrast(Color c, Color on, double min) {
  var x = HSLColor.fromColor(c);
  while (contrastRatio(x.toColor(), on) < min && x.lightness > 0.05) {
    x = x.withLightness(x.lightness - 0.02);
  }
  return x.toColor();
}
