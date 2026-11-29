import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// shadcn/ui voor Flutter (`shadcn_ui`): strak, minimalistisch, veel witruimte. Onderdelen die het pakket niet heeft (lijstregel, navigatiebalk, chip) komen van de basiskit.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'shadcn_ui';

  ShadColorScheme _scheme(AppTokens t) => ShadColorScheme(
        background: t.background, foreground: t.text, card: t.surface, cardForeground: t.text, popover: t.surface, popoverForeground: t.text,
        primary: t.primary, primaryForeground: t.onPrimary, secondary: t.surfaceAlt, secondaryForeground: t.text, muted: t.surfaceAlt,
        mutedForeground: t.textMuted, accent: t.primarySoft, accentForeground: t.onPrimarySoft, destructive: t.danger, destructiveForeground: Colors.white,
        border: t.border, input: t.border, ring: t.primary, selection: t.primary.withValues(alpha: 0.25),
      );

  @override
  Widget wrap(BuildContext c, AppTokens t, Widget child) => ShadTheme(
        data: ShadThemeData(brightness: t.brightness, colorScheme: _scheme(t), radius: BorderRadius.circular(t.radiusMd)),
        child: DefaultTextStyle(style: t.textTheme.bodyMedium!, child: child),
      );

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final child = Text(label);
    final leading = icon == null ? null : Icon(icon, size: 18);
    final b = switch (kind) {
      AppButtonKind.primary => ShadButton(onPressed: onPressed, leading: leading, height: 48, child: child),
      AppButtonKind.secondary => ShadButton.outline(onPressed: onPressed, leading: leading, height: 48, child: child),
      AppButtonKind.text => ShadButton.ghost(onPressed: onPressed, leading: leading, height: 48, child: child),
      AppButtonKind.destructive => ShadButton.destructive(onPressed: onPressed, leading: leading, height: 48, child: child),
    };
    return full ? SizedBox(width: double.infinity, child: b) : b;
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final card = ShadCard(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child);
    return onTap == null ? card : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) {
    final t = c.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: t.textTheme.labelLarge),
      const SizedBox(height: AppSpace.sm),
      ShadInput(controller: controller, obscureText: obscure, placeholder: hint == null ? null : Text(hint), decoration: errorText == null ? null : ShadDecoration(border: ShadBorder.all(color: t.danger))),
      if (errorText != null) Padding(padding: const EdgeInsets.only(top: AppSpace.xs), child: Text(errorText, style: t.textTheme.bodySmall?.copyWith(color: t.danger))),
    ]);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: ShadSwitch(value: value, onChanged: onChanged));

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final t = c.tokens;
    final col = switch (tone) { AppTone.primary => t.primary, AppTone.success => t.success, AppTone.warning => t.warning, AppTone.danger => t.danger, AppTone.neutral => t.textMuted };
    return ShadBadge.outline(foregroundColor: col, child: Text(label));
  }

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) {
    return showShadDialog<bool>(
      context: c,
      builder: (ctx) => ShadDialog.alert(
        title: Text(title),
        description: Text(message),
        actions: [
          ShadButton.outline(onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
          destructive ? ShadButton.destructive(onPressed: () => Navigator.pop(ctx, true), child: Text(confirm)) : ShadButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirm)),
        ],
      ),
    );
  }

  @override
  Future<int?> sheet(BuildContext c, {required String title, required List<AppAction> actions}) {
    final t = c.tokens;
    return showShadSheet<int>(
      context: c,
      side: ShadSheetSide.bottom,
      builder: (ctx) => ShadSheet(
        title: Text(title),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < actions.length; i++)
            listTile(ctx, title: actions[i].label, leading: Icon(actions[i].icon, color: actions[i].destructive ? t.danger : t.textMuted), onTap: () => Navigator.pop(ctx, i)),
        ]),
      ),
    );
  }
}
