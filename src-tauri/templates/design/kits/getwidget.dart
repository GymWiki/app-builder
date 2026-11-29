import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';

import 'kit.dart';
import 'kit_base.dart';
import 'tokens.dart';

/// GetWidget (`getwidget`): een grote verzameling kant-en-klare componenten (1000+) bovenop Material. Hier gebruiken we de knop, kaart, schakelaar en badge ervan.
class ActiveKit extends MaterialKitBase {
  const ActiveKit();
  @override
  String get id => 'getwidget';

  @override
  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false}) {
    final t = c.tokens;
    final (bg, fg, outline) = switch (kind) {
      AppButtonKind.primary => (t.primary, t.onPrimary, false),
      AppButtonKind.destructive => (t.danger, Colors.white, false),
      AppButtonKind.secondary => (t.primary, t.primary, true),
      AppButtonKind.text => (t.primary, t.primary, true),
    };
    return GFButton(
      onPressed: onPressed,
      text: label,
      textStyle: t.textTheme.labelLarge?.copyWith(color: fg),
      icon: icon == null ? null : Icon(icon, size: 18, color: fg),
      color: bg,
      type: kind == AppButtonKind.text ? GFButtonType.transparent : (outline ? GFButtonType.outline : GFButtonType.solid),
      shape: GFButtonShape.standard,
      size: GFSize.LARGE,
      fullWidthButton: full,
      borderShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radiusMd)),
    );
  }

  @override
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding}) {
    final t = c.tokens;
    final card = GFCard(
      margin: EdgeInsets.zero,
      padding: padding ?? const EdgeInsets.all(AppSpace.md),
      color: t.surface,
      elevation: t.brightness == Brightness.dark ? 0 : 1,
      borderRadius: BorderRadius.circular(t.radiusLg),
      content: child,
    );
    return onTap == null ? card : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card);
  }

  @override
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged}) {
    final t = c.tokens;
    return listTile(c, title: title, subtitle: subtitle, onTap: () => onChanged(!value), trailing: GFToggle(value: value, onChanged: (v) => onChanged(v ?? false), type: GFToggleType.ios, enabledTrackColor: t.primary));
  }

  @override
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral}) {
    final t = c.tokens;
    final col = switch (tone) { AppTone.primary => t.primary, AppTone.success => t.success, AppTone.warning => t.warning, AppTone.danger => t.danger, AppTone.neutral => t.textMuted };
    // GFBadge heeft een vaste breedte (knipt "24 pts" af); daarom een eigen pil met dezelfde kleuren.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 2),
      decoration: BoxDecoration(color: col.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(999)),
      child: Text(label, maxLines: 1, softWrap: false, style: c.tokens.textTheme.labelMedium?.copyWith(color: col, fontWeight: FontWeight.w600)),
    );
  }
}
