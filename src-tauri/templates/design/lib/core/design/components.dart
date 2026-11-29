import 'package:flutter/material.dart';

import 'kit.dart';
import 'tokens.dart';

export 'kit.dart' show AppButtonKind, AppTone, AppAction, AppKit, AppKitScope;
export 'tokens.dart';

/// Breakpoints: compact (telefoon), medium (tablet staand), expanded (tablet liggend / breed).
enum AppSize { compact, medium, expanded }

AppSize appSizeOf(BuildContext c) {
  final w = MediaQuery.sizeOf(c).width;
  return w < 600 ? AppSize.compact : (w < 1000 ? AppSize.medium : AppSize.expanded);
}

extension AppSizeContext on BuildContext {
  AppSize get appSize => appSizeOf(this);
  AppKit get kit => AppKitScope.of(this);
}

class AppDestination {
  const AppDestination(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Pagina-kader: onderbalk op een telefoon, navigatierail op een tablet, zijmenu op breed; content in het midden met een maximale breedte.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.title, required this.body, this.destinations = const [], this.index = 0, this.onDestination, this.actions = const [], this.floating});

  final String title;
  final Widget body;
  final List<AppDestination> destinations;
  final int index;
  final ValueChanged<int>? onDestination;
  final List<Widget> actions;
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final size = context.appSize;
    final pad = size == AppSize.compact ? AppSpace.md : AppSpace.lg;
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Padding(padding: EdgeInsets.symmetric(horizontal: pad), child: body),
      ),
    );
    final bar = AppAppBar(title: title, actions: actions);
    final hasNav = destinations.isNotEmpty;
    if (!hasNav || size == AppSize.compact) {
      return Scaffold(
        appBar: bar,
        body: SafeArea(child: content),
        floatingActionButton: floating,
        bottomNavigationBar: hasNav
            ? context.kit.navBar(context, items: [for (final d in destinations) (d.label, d.icon)], index: index, onChanged: onDestination ?? (_) {})
            : null,
      );
    }
    final wide = size == AppSize.expanded;
    return Scaffold(
      appBar: bar,
      floatingActionButton: floating,
      body: SafeArea(
        child: Row(children: [
          Container(
            width: wide ? 232 : 84,
            decoration: BoxDecoration(color: t.surface, border: Border(right: BorderSide(color: t.border))),
            padding: const EdgeInsets.all(AppSpace.sm),
            child: Column(children: [
              for (var i = 0; i < destinations.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.xs),
                  child: _NavItem(destination: destinations[i], selected: i == index, wide: wide, onTap: () => onDestination?.call(i)),
                ),
            ]),
          ),
          Expanded(child: content),
        ]),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.destination, required this.selected, required this.wide, required this.onTap});
  final AppDestination destination;
  final bool selected, wide;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = selected ? t.onPrimarySoft : t.textMuted;
    final icon = Icon(destination.icon, color: fg, size: 22);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(t.radiusMd),
        onTap: onTap,
        child: Container(
          height: 48,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
          decoration: BoxDecoration(color: selected ? t.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(t.radiusMd)),
          child: wide
              ? Row(children: [icon, const SizedBox(width: AppSpace.md), Text(destination.label, style: t.textTheme.labelLarge?.copyWith(color: fg))])
              : Center(child: icon),
        ),
      ),
    );
  }
}

/// Eén pagina: titelbalk plus inhoud in het midden met een maximale breedte en veilige randen. Gebruik dit voor elke pagina.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.body, this.actions = const [], this.floating});
  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floating;
  @override
  Widget build(BuildContext context) {
    final pad = context.appSize == AppSize.compact ? AppSpace.md : AppSpace.lg;
    return Scaffold(
      appBar: AppAppBar(title: title, actions: actions),
      floatingActionButton: floating,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Padding(padding: EdgeInsets.symmetric(horizontal: pad), child: body),
          ),
        ),
      ),
    );
  }
}

/// Navigatie om meerdere hoofdpagina's (voor `ShellRoute`): onderbalk op een telefoon, rail op een tablet, zijmenu op breed.
class AppNavShell extends StatelessWidget {
  const AppNavShell({super.key, required this.destinations, required this.index, required this.onDestination, required this.child});
  final List<AppDestination> destinations;
  final int index;
  final ValueChanged<int> onDestination;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final size = context.appSize;
    if (size == AppSize.compact) {
      return Scaffold(
        body: child,
        bottomNavigationBar: context.kit.navBar(context, items: [for (final d in destinations) (d.label, d.icon)], index: index, onChanged: onDestination),
      );
    }
    final wide = size == AppSize.expanded;
    return Scaffold(
      body: SafeArea(
        child: Row(children: [
          Container(
            width: wide ? 232 : 84,
            decoration: BoxDecoration(color: t.surface, border: Border(right: BorderSide(color: t.border))),
            padding: const EdgeInsets.all(AppSpace.sm),
            child: Column(children: [
              for (var i = 0; i < destinations.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.xs),
                  child: _NavItem(destination: destinations[i], selected: i == index, wide: wide, onTap: () => onDestination(i)),
                ),
            ]),
          ),
          Expanded(child: child),
        ]),
      ),
    );
  }
}

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({super.key, required this.title, this.actions = const []});
  final String title;
  final List<Widget> actions;
  @override
  Size get preferredSize => const Size.fromHeight(56);
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppBar(
      title: Text(title, style: t.textTheme.titleLarge),
      centerTitle: false,
      backgroundColor: t.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      actions: actions,
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton(this.label, {super.key, this.onPressed, this.kind = AppButtonKind.primary, this.icon, this.full = false});
  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final bool full;
  @override
  Widget build(BuildContext context) => context.kit.button(context, label: label, onPressed: onPressed, kind: kind, icon: icon, full: full);
}

/// Icoonknop (tooltip is verplicht: schermlezers hebben een naam nodig; minimaal 48 dp).
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed, this.filled = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon),
      onPressed: onPressed,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      style: filled ? IconButton.styleFrom(backgroundColor: t.primary, foregroundColor: t.onPrimary) : null,
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) => context.kit.card(context, child: child, onTap: onTap, padding: padding);
}

class AppListTile extends StatelessWidget {
  const AppListTile({super.key, required this.title, this.subtitle, this.leading, this.trailing, this.onTap});
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => context.kit.listTile(context, title: title, subtitle: subtitle, leading: leading, trailing: trailing, onTap: onTap);
}

class AppTextField extends StatelessWidget {
  const AppTextField({super.key, required this.label, this.hint, this.errorText, this.obscure = false, this.controller});
  final String label;
  final String? hint, errorText;
  final bool obscure;
  final TextEditingController? controller;
  @override
  Widget build(BuildContext context) => context.kit.textField(context, label: label, hint: hint, errorText: errorText, obscure: obscure, controller: controller);
}

class AppSwitchTile extends StatelessWidget {
  const AppSwitchTile({super.key, required this.title, this.subtitle, required this.value, required this.onChanged});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => context.kit.switchTile(context, title: title, subtitle: subtitle, value: value, onChanged: onChanged);
}

class AppChip extends StatelessWidget {
  const AppChip(this.label, {super.key, this.selected = false, this.icon, this.onTap});
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => context.kit.chip(context, label: label, selected: selected, icon: icon, onTap: onTap);
}

class AppBadge extends StatelessWidget {
  const AppBadge(this.label, {super.key, this.tone = AppTone.neutral});
  final String label;
  final AppTone tone;
  @override
  Widget build(BuildContext context) => context.kit.badge(context, label: label, tone: tone);
}

Future<bool?> showAppDialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false}) =>
    c.kit.dialog(c, title: title, message: message, confirm: confirm, cancel: cancel, destructive: destructive);

Future<int?> showAppSheet(BuildContext c, {required String title, required List<AppAction> actions}) => c.kit.sheet(c, title: title, actions: actions);

/// Titel met inhoud eronder (kleine kop, consistente marges).
class AppSection extends StatelessWidget {
  const AppSection({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.sm), child: Text(title, style: t.textTheme.titleSmall?.copyWith(color: t.textMuted))),
      ...children,
    ]);
  }
}

/// Raster dat zelf het aantal kolommen kiest (1 op een telefoon, meer op een tablet).
class AppGrid extends StatelessWidget {
  const AppGrid({super.key, required this.children, this.minTileWidth = 240});
  final List<Widget> children;
  final double minTileWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = (c.maxWidth / minTileWidth).floor().clamp(1, 4);
        final w = (c.maxWidth - (cols - 1) * AppSpace.md) / cols;
        return Wrap(spacing: AppSpace.md, runSpacing: AppSpace.md, children: [for (final ch in children) SizedBox(width: w, child: ch)]);
      });
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({super.key, required this.icon, required this.title, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String title, message;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => _Centered(icon: icon, title: title, message: message, tone: context.tokens.primary, actionLabel: actionLabel, onAction: onAction);
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({super.key, required this.title, required this.message, required this.retryLabel, this.onRetry});
  final String title, message, retryLabel;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) =>
      _Centered(icon: Icons.error_outline_rounded, title: title, message: message, tone: context.tokens.danger, actionLabel: retryLabel, onAction: onRetry ?? () {});
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.title, required this.message, required this.tone, this.actionLabel, this.onAction});
  final IconData icon;
  final String title, message;
  final Color tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: tone.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: tone),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(title, style: t.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.sm),
            Text(message, style: t.textTheme.bodyMedium?.copyWith(color: t.textMuted), textAlign: TextAlign.center),
            if (actionLabel != null) ...[const SizedBox(height: AppSpace.lg), AppButton(actionLabel!, onPressed: onAction)],
          ]),
        ),
      ),
    );
  }
}

/// Skeleton voor een lijst terwijl er geladen wordt (rustig, geen draaiende spinner midden in het scherm).
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.rows = 5});
  final int rows;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(color: t.surfaceAlt, borderRadius: BorderRadius.circular(t.radiusSm)));
    return Semantics(
      label: 'Loading',
      child: Column(children: [
        for (var i = 0; i < rows; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: t.surfaceAlt, shape: BoxShape.circle)),
              const SizedBox(width: AppSpace.md),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(160 + (i % 3) * 30, 14), const SizedBox(height: AppSpace.sm), bar(100, 12)])),
            ]),
          ),
      ]),
    );
  }
}

/// Korte melding onderin (vervangt losse SnackBars).
void showAppToast(BuildContext c, String message) {
  final t = c.tokens;
  ScaffoldMessenger.of(c).showSnackBar(SnackBar(
    content: Text(message, style: t.textTheme.bodyMedium?.copyWith(color: t.brightness == Brightness.dark ? t.text : Colors.white)),
    behavior: SnackBarBehavior.floating,
    backgroundColor: t.brightness == Brightness.dark ? t.surfaceAlt : const Color(0xFF101828),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radiusMd)),
  ));
}
