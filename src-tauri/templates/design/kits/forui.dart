import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// Forui (`forui`): minimalistische, goed uitgewerkte widgets in shadcn-stijl. Wat het pakket niet heeft (lijstregel) komt van de basiskit.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'forui';

  FThemeData _theme(AppTokens t) {
    final base = t.brightness == Brightness.dark ? FTheme.neutral.dark.touch : FTheme.neutral.light.touch;
    return FThemeData(
      touch: true,
      debugLabel: 'Studio',
      colors: base.colors.copyWith(
        background: t.background, foreground: t.text, primary: t.primary, primaryForeground: t.onPrimary, secondary: t.surfaceAlt,
        secondaryForeground: t.text, muted: t.surfaceAlt, mutedForeground: t.textMuted, destructive: t.danger, destructiveForeground: Colors.white,
        error: t.danger, card: t.surface, border: t.border,
      ),
    );
  }

  @override
  Widget wrap(BuildContext c, AppTokens t, Widget child) => FTheme(data: _theme(t), child: child);

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final variant = switch (kind) {
      AppButtonKind.primary => FButtonVariant.primary,
      AppButtonKind.secondary => FButtonVariant.outline,
      AppButtonKind.text => FButtonVariant.ghost,
      AppButtonKind.destructive => FButtonVariant.destructive,
    };
    final b = FButton(
      variant: variant,
      onPress: onPressed,
      mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
      prefix: icon == null ? null : Icon(icon, size: 18),
      child: Text(label),
    );
    return ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: b);
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final card = FCard(child: Padding(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child));
    return onTap == null ? card : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) {
    return FTextField(control: FTextFieldControl.managed(controller: controller), label: Text(label), hint: hint, obscureText: obscure, error: errorText == null ? null : Text(errorText));
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: FSwitch(value: value, onChange: onChanged));

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final v = switch (tone) { AppTone.danger => FBadgeVariant.destructive, AppTone.primary => FBadgeVariant.primary, AppTone.neutral => FBadgeVariant.secondary, _ => FBadgeVariant.outline };
    return FBadge(variant: v, child: Text(label));
  }

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) {
    return showFDialog<bool>(
      context: c,
      builder: (ctx, style, animation) => FDialog(
        animation: animation,
        builder: (ctx, _) {
          final t = ctx.tokens;
          return Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: t.textTheme.titleLarge),
              const SizedBox(height: AppSpace.sm),
              Text(message, style: t.textTheme.bodyMedium?.copyWith(color: t.textMuted)),
              const SizedBox(height: AppSpace.lg),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                button(ctx, label: cancel, onPressed: () => Navigator.pop(ctx, false), kind: AppButtonKind.secondary),
                const SizedBox(width: AppSpace.sm),
                button(ctx, label: confirm, onPressed: () => Navigator.pop(ctx, true), kind: destructive ? AppButtonKind.destructive : AppButtonKind.primary),
              ]),
            ]),
          );
        },
      ),
    );
  }
}
