import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'kit.dart';
import 'tokens.dart';

/// "Studio iOS": dezelfde onderdelen met Cupertino-widgets (iOS-gevoel: gegroepeerde lijsten, schakelaars, actionsheets), met dezelfde tokens.
class ActiveKit extends AppKit {
  const ActiveKit();
  @override
  String get id => 'ios';

  @override
  ThemeData theme(AppTokens t) {
    final t2 = t.copyWith(radiusMd: 10);
    final scheme = ColorScheme.fromSeed(seedColor: t.primary, brightness: t.brightness).copyWith(primary: t.primary, onPrimary: t.onPrimary, surface: t.surface, onSurface: t.text, error: t.danger);
    return ThemeData(
      useMaterial3: true, brightness: t.brightness, colorScheme: scheme, scaffoldBackgroundColor: t.background,
      fontFamily: t.fontFamily, textTheme: t.textTheme, extensions: [t2], splashFactory: NoSplash.splashFactory,
      cupertinoOverrideTheme: CupertinoThemeData(brightness: t.brightness, primaryColor: t.primary, scaffoldBackgroundColor: t.background),
    );
  }

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final t = c.tokens;
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpace.sm)],
      Text(label, style: t.textTheme.labelLarge?.copyWith(color: switch (kind) { AppButtonKind.primary => t.onPrimary, AppButtonKind.destructive => Colors.white, AppButtonKind.secondary => t.primary, AppButtonKind.text => t.primary })),
    ]);
    final w = switch (kind) {
      AppButtonKind.primary => CupertinoButton(color: t.primary, borderRadius: BorderRadius.circular(t.radiusMd), minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg), onPressed: onPressed, child: child),
      AppButtonKind.destructive => CupertinoButton(color: t.danger, borderRadius: BorderRadius.circular(t.radiusMd), minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg), onPressed: onPressed, child: child),
      AppButtonKind.secondary => CupertinoButton(color: t.primarySoft, borderRadius: BorderRadius.circular(t.radiusMd), minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg), onPressed: onPressed, child: child),
      AppButtonKind.text => CupertinoButton(minimumSize: const Size(48, 48), padding: const EdgeInsets.symmetric(horizontal: AppSpace.md), onPressed: onPressed, child: child),
    };
    return full ? SizedBox(width: double.infinity, child: w) : w;
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final t = c.tokens;
    final body = Container(
      padding: padding ?? const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(t.radiusMd + 2)),
      child: child,
    );
    return onTap == null ? body : GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: body);
  }

  @override
  Widget listTile(BuildContext c, {required String title, String? subtitle, Widget? leading, Widget? trailing, VoidCallback? onTap}) {
    final t = c.tokens;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm, horizontal: AppSpace.xs),
          child: Row(children: [
            if (leading != null) ...[leading, const SizedBox(width: AppSpace.md)],
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title, style: t.textTheme.bodyLarge),
                if (subtitle != null) Text(subtitle, style: t.textTheme.bodySmall),
              ]),
            ),
            trailing ?? (onTap != null ? Icon(Icons.chevron_right_rounded, size: 20, color: t.textMuted) : const SizedBox()),
          ]),
        ),
      ),
    );
  }

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) {
    final t = c.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.xs), child: Text(label.toUpperCase(), style: t.textTheme.bodySmall)),
      CupertinoTextField(
        controller: controller, obscureText: obscure, placeholder: hint, style: t.textTheme.bodyLarge,
        placeholderStyle: t.textTheme.bodyLarge?.copyWith(color: t.textMuted),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(t.radiusMd), border: Border.all(color: errorText != null ? t.danger : t.border)),
      ),
      if (errorText != null) Padding(padding: const EdgeInsets.only(left: AppSpace.xs, top: AppSpace.xs), child: Text(errorText, style: t.textTheme.bodySmall?.copyWith(color: t.danger))),
    ]);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    final t = c.tokens;
    return listTile(c, title: title, subtitle: subtitle, trailing: CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: t.primary));
  }

  @override
  Widget chip(BuildContext c, {required String label, bool selected = false, IconData? icon, VoidCallback? onTap}) {
    final t = c.tokens;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
        decoration: BoxDecoration(color: selected ? t.primary : t.surfaceAlt, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 16, color: selected ? t.onPrimary : t.textMuted), const SizedBox(width: AppSpace.xs)],
          Text(label, style: t.textTheme.labelMedium?.copyWith(color: selected ? t.onPrimary : t.text)),
        ]),
      ),
    );
  }

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final t = c.tokens;
    final bg = switch (tone) { AppTone.primary => t.primary, AppTone.success => t.success, AppTone.warning => t.warning, AppTone.danger => t.danger, AppTone.neutral => t.textMuted };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: t.textTheme.labelMedium?.copyWith(color: t.brightness == Brightness.dark ? const Color(0xFF101828) : Colors.white)),
    );
  }

  @override
  Widget navBar(BuildContext c, {required List<(String, IconData)> items, required int index, required ValueChanged<int> onChanged}) {
    final t = c.tokens;
    return CupertinoTabBar(
      currentIndex: index, onTap: onChanged, backgroundColor: t.surface, activeColor: t.primary, inactiveColor: t.textMuted,
      border: Border(top: BorderSide(color: t.border, width: 0.5)),
      items: [for (final i in items) BottomNavigationBarItem(icon: Icon(i.$2), label: i.$1)],
    );
  }

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) {
    return showCupertinoDialog<bool>(
      context: c,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title), content: Text(message),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
          CupertinoDialogAction(isDestructiveAction: destructive, isDefaultAction: !destructive, onPressed: () => Navigator.pop(ctx, true), child: Text(confirm)),
        ],
      ),
    );
  }

  @override
  Future<int?> sheet(BuildContext c, {required String title, required List<AppAction> actions}) {
    return showCupertinoModalPopup<int>(
      context: c,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(title),
        actions: [for (var i = 0; i < actions.length; i++) CupertinoActionSheetAction(isDestructiveAction: actions[i].destructive, onPressed: () => Navigator.pop(ctx, i), child: Text(actions[i].label))],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
      ),
    );
  }
}
