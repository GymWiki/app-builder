# Design layer reference
## Wrappers (lib/core/design/components.dart)
- Frame: `AppPage(title, body, actions, floating)`; navigation for several main pages: `AppNavShell` (bottom bar / rail / side menu by width; already used by `app_shell.dart`).
- Actions: `AppButton(label, onPressed, kind: AppButtonKind.primary|secondary|text|destructive, icon, full)`, `AppIconButton(icon, tooltip, onPressed, filled)`.
- Content: `AppCard(child, onTap)`, `AppListTile(title, subtitle, leading, trailing, onTap)`, `AppSection(title, children)`, `AppGrid(children, minTileWidth)`, `AppChip`, `AppBadge(label, tone: AppTone.*)`.
- Forms: `AppTextField(label, hint, errorText, controller)`, `AppSwitchTile`.
- Feedback: `showAppDialog`, `showAppSheet`, `showAppToast`, `AppEmptyState`, `AppErrorState`, `AppLoading`.
## Tokens (tokens.dart)
- `context.tokens`: primary/onPrimary, primarySoft/onPrimarySoft, background, surface, surfaceAlt, border, text, textMuted, danger, success, warning, radiusSm/Md/Lg, textTheme.
- Spacing `AppSpace.xs/sm/md/lg/xl` (8-point grid). Need something new? Add a token or wrapper in the design layer, do not inline it in a screen.
## What Studio checks after every change
- Scanner: loose colors and TextStyles, bare Material widgets that have a wrapper, fixed widths (60 or more), IconButton without tooltip, small tap targets, missing empty/loading/error states. Simple cases are fixed for you.
- `flutter test test/studio_ui_check_test.dart`: token contrast (WCAG AA) light and dark; every screen without overflow on a small phone, a large phone and a tablet, at text scale 1 and 1.5.
## UI kits
- Ten kits live as adapters (`kit_adapter.dart`), chosen on the Theme page. Packages are added by Studio. Never import a kit package in a screen.
