import 'package:fluent_ui/fluent_ui.dart' as f;
import 'package:flutter/material.dart';

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// Fluent UI (`fluent_ui`): het Windows-ontwerp van Microsoft (vlakke vlakken, accentkleur, ContentDialog). Ontbrekende onderdelen komen van de basiskit.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'fluent_ui';

  f.FluentThemeData _theme(AppTokens t) => f.FluentThemeData(
        brightness: t.brightness,
        accentColor: t.primary.toAccentColor(),
        scaffoldBackgroundColor: t.background,
        cardColor: t.surface,
        fontFamily: t.fontFamily,
        visualDensity: f.VisualDensity.standard,
      );

  @override
  Widget wrap(BuildContext c, AppTokens t, Widget child) => f.FluentTheme(data: _theme(t), child: child);

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final t = c.tokens;
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: AppSpace.sm)],
      Text(label),
    ]);
    final w = switch (kind) {
      AppButtonKind.primary => f.FilledButton(onPressed: onPressed, child: child),
      AppButtonKind.secondary => f.Button(onPressed: onPressed, child: child),
      AppButtonKind.text => f.HyperlinkButton(onPressed: onPressed, child: child),
      AppButtonKind.destructive => f.FilledButton(
          onPressed: onPressed,
          style: f.ButtonStyle(backgroundColor: f.WidgetStatePropertyAll(t.danger), foregroundColor: const f.WidgetStatePropertyAll(Colors.white)),
          child: child,
        ),
    };
    final sized = ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: w);
    return full ? SizedBox(width: double.infinity, child: sized) : sized;
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final card = f.Card(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child);
    return onTap == null ? card : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) {
    final t = c.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: t.textTheme.labelLarge),
      const SizedBox(height: AppSpace.sm),
      f.TextBox(controller: controller, placeholder: hint, obscureText: obscure, padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14), foregroundDecoration: errorText == null ? null : f.WidgetStatePropertyAll(BoxDecoration(border: Border.all(color: t.danger), borderRadius: BorderRadius.circular(4)))),
      if (errorText != null) Padding(padding: const EdgeInsets.only(top: AppSpace.xs), child: Text(errorText, style: t.textTheme.bodySmall?.copyWith(color: t.danger))),
    ]);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: f.ToggleSwitch(checked: value, onChanged: onChanged));

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final t = c.tokens;
    final col = switch (tone) { AppTone.primary => t.primary, AppTone.success => t.success, AppTone.warning => t.warning, AppTone.danger => t.danger, AppTone.neutral => t.textMuted };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 2),
      decoration: BoxDecoration(color: col.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: t.textTheme.labelMedium?.copyWith(color: col)),
    );
  }

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) {
    return f.showDialog<bool>(
      context: c,
      builder: (ctx) => f.ContentDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          f.Button(onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
          f.FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: destructive ? f.ButtonStyle(backgroundColor: f.WidgetStatePropertyAll(ctx.tokens.danger), foregroundColor: const f.WidgetStatePropertyAll(Colors.white)) : null,
            child: Text(confirm),
          ),
        ],
      ),
    );
  }
}
