import 'package:flutter/material.dart';

import 'tokens.dart';

enum AppButtonKind { primary, secondary, text, destructive }

enum AppTone { neutral, primary, success, warning, danger }

class AppAction {
  const AppAction(this.label, this.icon, {this.destructive = false});
  final String label;
  final IconData icon;
  final bool destructive;
}

/// Elke UI-kit implementeert dezelfde onderdelen. Pagina's gebruiken alleen de `App…`-wrappers (components.dart) en dus nooit een kit rechtstreeks:
/// wisselen van kit is een andere adapter plus tokens, zonder wijziging in pagina's.
abstract class AppKit {
  const AppKit();
  String get id;

  /// Het Material-thema van de app (altijd nodig voor Scaffold, tekst en navigatie); kits kleuren dit met de tokens.
  ThemeData theme(AppTokens t);

  /// Plaats voor het eigen thema van een kit (bijvoorbeeld `ShadTheme`, `FTheme`); standaard niets.
  Widget wrap(BuildContext c, AppTokens t, Widget child) => child;

  Widget button(BuildContext c, {required String label, required VoidCallback? onPressed, required AppButtonKind kind, IconData? icon, bool full = false});
  Widget card(BuildContext c, {required Widget child, VoidCallback? onTap, EdgeInsetsGeometry? padding});
  Widget listTile(BuildContext c, {required String title, String? subtitle, Widget? leading, Widget? trailing, VoidCallback? onTap});
  Widget textField(BuildContext c, {required String label, String? hint, String? errorText, bool obscure = false, TextEditingController? controller});
  Widget switchTile(BuildContext c, {required String title, String? subtitle, required bool value, required ValueChanged<bool> onChanged});
  Widget chip(BuildContext c, {required String label, bool selected = false, IconData? icon, VoidCallback? onTap});
  Widget badge(BuildContext c, {required String label, AppTone tone = AppTone.neutral});
  Widget navBar(BuildContext c, {required List<(String, IconData)> items, required int index, required ValueChanged<int> onChanged});
  Future<bool?> dialog(BuildContext c, {required String title, required String message, required String confirm, required String cancel, bool destructive = false});
  Future<int?> sheet(BuildContext c, {required String title, required List<AppAction> actions});
}

class AppKitScope extends InheritedWidget {
  const AppKitScope({super.key, required this.kit, required super.child});
  final AppKit kit;
  static AppKit of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppKitScope>()!.kit;
  @override
  bool updateShouldNotify(AppKitScope old) => kit.id != old.kit.id;
}
