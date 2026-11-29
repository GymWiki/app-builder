import 'package:flutter/material.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as sf;

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// shadcn_flutter: een tweede, onafhankelijke Flutter-port van shadcn/ui (eigen themasysteem, Geist-typografie). Nog een 0.0.x-pakket: de API kan tussen versies veranderen.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'shadcn_flutter';

  sf.ColorScheme _scheme(AppTokens t) => sf.ColorScheme(
        brightness: t.brightness, background: t.background, foreground: t.text, card: t.surface, cardForeground: t.text, popover: t.surface, popoverForeground: t.text,
        primary: t.primary, primaryForeground: t.onPrimary, secondary: t.surfaceAlt, secondaryForeground: t.text, muted: t.surfaceAlt, mutedForeground: t.textMuted,
        accent: t.primarySoft, accentForeground: t.onPrimarySoft, destructive: t.danger, destructiveForeground: Colors.white, border: t.border, input: t.border, ring: t.primary,
        chart1: t.primary, chart2: t.success, chart3: t.warning, chart4: t.danger, chart5: t.textMuted,
      );

  @override
  Widget wrap(BuildContext c, AppTokens t, Widget child) => sf.Theme(data: sf.ThemeData(colorScheme: _scheme(t), radius: t.radiusMd / 24), child: child);

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final leading = icon == null ? null : Icon(icon, size: 18);
    final child = Text(label);
    final b = switch (kind) {
      AppButtonKind.primary => sf.PrimaryButton(onPressed: onPressed, leading: leading, size: sf.ButtonSize.large, child: child),
      AppButtonKind.secondary => sf.OutlineButton(onPressed: onPressed, leading: leading, size: sf.ButtonSize.large, child: child),
      AppButtonKind.text => sf.GhostButton(onPressed: onPressed, leading: leading, size: sf.ButtonSize.large, child: child),
      AppButtonKind.destructive => sf.DestructiveButton(onPressed: onPressed, leading: leading, size: sf.ButtonSize.large, child: child),
    };
    return full ? SizedBox(width: double.infinity, child: b) : ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: b);
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final card = sf.Card(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child);
    return onTap == null ? card : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: sf.Switch(value: value, onChanged: onChanged));

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final w = Text(label);
    return switch (tone) {
      AppTone.primary => sf.PrimaryBadge(child: w),
      AppTone.neutral => sf.SecondaryBadge(child: w),
      _ => sf.OutlineBadge(child: w),
    };
  }
}
