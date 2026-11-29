import 'package:flutter/material.dart';

import '../kit.dart';
import '../tokens.dart';

/// "Studio Fresh": Material 3 als stabiele basis met royale witruimte, afgeronde vlakken, zachte oppervlakken met subtiele randen en één accent.
class FreshKit extends AppKit {
  const FreshKit();
  @override
  String get id => 'fresh';

  @override
  ThemeData theme(AppTokens t) {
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

  RoundedRectangleBorder _shape(AppTokens t, {bool border = false}) => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.radiusMd),
        side: border ? BorderSide(color: t.border) : BorderSide.none,
      );

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final t = c.tokens;
    final child = Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: AppSpace.sm)],
      Text(label),
    ]);
    final size = const Size(48, 48);
    final pad = const EdgeInsets.symmetric(horizontal: AppSpace.lg);
    final style = switch (kind) {
      AppButtonKind.primary => FilledButton.styleFrom(backgroundColor: t.primary, foregroundColor: t.onPrimary, minimumSize: size, padding: pad, shape: _shape(t), textStyle: t.textTheme.labelLarge),
      AppButtonKind.destructive => FilledButton.styleFrom(backgroundColor: t.danger, foregroundColor: Colors.white, minimumSize: size, padding: pad, shape: _shape(t), textStyle: t.textTheme.labelLarge),
      AppButtonKind.secondary => OutlinedButton.styleFrom(foregroundColor: t.text, minimumSize: size, padding: pad, shape: _shape(t), side: BorderSide(color: t.border), textStyle: t.textTheme.labelLarge),
      AppButtonKind.text => TextButton.styleFrom(foregroundColor: t.primary, minimumSize: size, padding: pad, shape: _shape(t), textStyle: t.textTheme.labelLarge),
    };
    final b = switch (kind) {
      AppButtonKind.primary || AppButtonKind.destructive => FilledButton(onPressed: onPressed, style: style, child: child),
      AppButtonKind.secondary => OutlinedButton(onPressed: onPressed, style: style, child: child),
      AppButtonKind.text => TextButton(onPressed: onPressed, style: style, child: child),
    };
    return full ? SizedBox(width: double.infinity, child: b) : b;
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final t = c.tokens;
    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(t.radiusLg), border: Border.all(color: t.border), boxShadow: t.shadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(t.radiusLg),
          onTap: onTap,
          child: Padding(padding: padding ?? const EdgeInsets.all(AppSpace.md), child: child),
        ),
      ),
    );
  }

  @override
  Widget listTile(BuildContext c, {required String title, String? subtitle, Widget? leading, Widget? trailing, VoidCallback? onTap}) {
    final t = c.tokens;
    return InkWell(
      borderRadius: BorderRadius.circular(t.radiusMd),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.sm, horizontal: AppSpace.xs),
          child: Row(children: [
            if (leading != null) ...[leading, const SizedBox(width: AppSpace.md)],
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(title, style: t.textTheme.titleMedium),
                if (subtitle != null) Text(subtitle, style: t.textTheme.bodySmall),
              ]),
            ),
            if (trailing != null) trailing,
          ]),
        ),
      ),
    );
  }

  @override
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller}) {
    final t = c.tokens;
    OutlineInputBorder b(Color col, [double w = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(t.radiusMd), borderSide: BorderSide(color: col, width: w));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: t.textTheme.labelLarge),
      const SizedBox(height: AppSpace.sm),
      TextField(
        controller: controller,
        obscureText: obscure,
        style: t.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: hint, errorText: errorText, filled: true, fillColor: t.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14),
          border: b(t.border), enabledBorder: b(t.border), focusedBorder: b(t.primary, 2), errorBorder: b(t.danger),
          hintStyle: t.textTheme.bodyLarge?.copyWith(color: t.textMuted),
        ),
      ),
    ]);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    final t = c.tokens;
    return listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: Switch(value: value, onChanged: onChanged, activeTrackColor: t.primary, activeThumbColor: t.onPrimary));
  }

  @override
  Widget chip(BuildContext c, {required String label, bool selected = false, IconData? icon, VoidCallback? onTap}) {
    final t = c.tokens;
    return Material(
      color: selected ? t.primarySoft : t.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? t.primary : t.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 16, color: selected ? t.onPrimarySoft : t.textMuted), const SizedBox(width: AppSpace.xs)],
              Text(label, style: t.textTheme.labelMedium?.copyWith(color: selected ? t.onPrimarySoft : t.text)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final t = c.tokens;
    final fg = switch (tone) { AppTone.primary => t.onPrimarySoft, AppTone.success => t.success, AppTone.warning => t.warning, AppTone.danger => t.danger, AppTone.neutral => t.textMuted };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 3),
      decoration: BoxDecoration(color: fg.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: t.textTheme.labelMedium?.copyWith(color: fg)),
    );
  }

  @override
  Widget navBar(BuildContext c, {required List<(String, IconData)> items, required int index, required ValueChanged<int> onChanged}) {
    final t = c.tokens;
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: t.surface, indicatorColor: t.primarySoft, height: 68, surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(t.textTheme.labelMedium),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: t.border))),
        child: NavigationBar(
          selectedIndex: index, onDestinationSelected: onChanged,
          destinations: [for (final i in items) NavigationDestination(icon: Icon(i.$2), label: i.$1)],
        ),
      ),
    );
  }

  @override
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) {
    final t = c.tokens;
    return showDialog<bool>(
      context: c,
      builder: (ctx) => Dialog(
        backgroundColor: t.surface, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radiusLg)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.titleLarge),
            const SizedBox(height: AppSpace.sm),
            Text(message, style: t.textTheme.bodyMedium?.copyWith(color: t.textMuted)),
            const SizedBox(height: AppSpace.lg),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              button(ctx, label: cancel, onPressed: () => Navigator.pop(ctx, false), kind: AppButtonKind.text),
              const SizedBox(width: AppSpace.sm),
              button(ctx, label: confirm, onPressed: () => Navigator.pop(ctx, true), kind: destructive ? AppButtonKind.destructive : AppButtonKind.primary),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Future<int?> sheet(BuildContext c, {required String title, required List<AppAction> actions}) {
    final t = c.tokens;
    return showModalBottomSheet<int>(
      context: c, backgroundColor: t.surface, showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(t.radiusLg))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.md),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: t.textTheme.titleLarge),
            const SizedBox(height: AppSpace.sm),
            for (var i = 0; i < actions.length; i++)
              listTile(ctx, title: actions[i].label, leading: Icon(actions[i].icon, color: actions[i].destructive ? t.danger : t.textMuted), onTap: () => Navigator.pop(ctx, i)),
          ]),
        ),
      ),
    );
  }
}
