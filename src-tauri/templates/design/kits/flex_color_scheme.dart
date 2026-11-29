import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// Material 3 met FlexColorScheme (`flex_color_scheme`): het populairste themapakket voor Material, met uitgebreide, consistente themering van alle Material-onderdelen.
/// Alle onderdelen zijn gewone Material-widgets; het uiterlijk komt uit het thema.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'flex_color_scheme';

  @override
  ThemeData theme(AppTokens t) {
    final colors = FlexSchemeColor.effective(FlexSchemeColor.from(primary: t.primary), 6, brightness: t.brightness);
    final sub = FlexSubThemesData(
      defaultRadius: t.radiusMd,
      blendOnLevel: 8,
      inputDecoratorBorderType: FlexInputBorderType.outline,
      inputDecoratorRadius: t.radiusMd,
      filledButtonRadius: t.radiusMd,
      elevatedButtonRadius: t.radiusMd,
      outlinedButtonRadius: t.radiusMd,
      cardRadius: t.radiusLg,
      dialogRadius: t.radiusLg,
      bottomSheetRadius: t.radiusLg,
      navigationBarIndicatorSchemeColor: SchemeColor.primaryContainer,
    );
    final base = t.brightness == Brightness.dark
        ? FlexThemeData.dark(colors: colors, surfaceMode: FlexSurfaceMode.highScaffoldLowSurface, blendLevel: 10, subThemesData: sub, fontFamily: t.fontFamily, useMaterial3: true)
        : FlexThemeData.light(colors: colors, surfaceMode: FlexSurfaceMode.highScaffoldLowSurface, blendLevel: 4, subThemesData: sub, fontFamily: t.fontFamily, useMaterial3: true);
    return base.copyWith(extensions: [t], textTheme: t.textTheme);
  }

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final t = c.tokens;
    final child = Row(mainAxisSize: MainAxisSize.min, children: [if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpace.sm)], Text(label)]);
    const min = Size(48, 48);
    final w = switch (kind) {
      AppButtonKind.primary => FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(minimumSize: min), child: child),
      AppButtonKind.destructive => FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(minimumSize: min, backgroundColor: t.danger, foregroundColor: Colors.white), child: child),
      AppButtonKind.secondary => OutlinedButton(onPressed: onPressed, style: OutlinedButton.styleFrom(minimumSize: min), child: child),
      AppButtonKind.text => TextButton(onPressed: onPressed, style: TextButton.styleFrom(minimumSize: min), child: child),
    };
    return full ? SizedBox(width: double.infinity, child: w) : w;
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) =>
      Card(margin: EdgeInsets.zero, child: InkWell(borderRadius: BorderRadius.circular(c.tokens.radiusLg), onTap: onTap, child: Padding(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child)));

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) =>
      TextField(controller: controller, obscureText: obscure, decoration: InputDecoration(labelText: label, hintText: hint, errorText: errorText));

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      SwitchListTile(title: Text(title), subtitle: subtitle == null ? null : Text(subtitle), value: value, onChanged: onChanged, contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xs));

  @override
  Widget navBar(BuildContext c, {required List<(String, IconData)> items, required int index, required ValueChanged<int> onChanged}) =>
      NavigationBar(selectedIndex: index, onDestinationSelected: onChanged, destinations: [for (final i in items) NavigationDestination(icon: Icon(i.$2), label: i.$1)]);

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) => showDialog<bool>(
        context: c,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), style: destructive ? FilledButton.styleFrom(backgroundColor: ctx.tokens.danger, foregroundColor: Colors.white) : null, child: Text(confirm)),
          ],
        ),
      );

  @override
  Future<int?> sheet(BuildContext c, {required String title, required List<AppAction> actions}) => showModalBottomSheet<int>(
        context: c,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg), child: Text(title, style: ctx.tokens.textTheme.titleLarge)),
            for (var i = 0; i < actions.length; i++) ListTile(leading: Icon(actions[i].icon, color: actions[i].destructive ? ctx.tokens.danger : null), title: Text(actions[i].label), onTap: () => Navigator.pop(ctx, i)),
          ]),
        ),
      );
}
