---
name: studio-ui
description: Build or change the look of screens in this Studio app using its design layer (lib/core/design/): wrapper widgets, tokens and the UI kit. Use for any UI work: new screens, layout, buttons, cards, forms, dialogs, spacing, colors, responsive or tablet layouts, empty/loading/error states.
---
# UI with the design layer
- Screens use only the wrappers and tokens from `import '../../core/design/design.dart';`. Never `Scaffold`, `AppBar`, `Card`, `ElevatedButton`, `TextField`, `ListTile`, `showDialog` etc. in a screen, never `Color(...)`, `Colors.x` or `TextStyle(...)`.
- A screen is `AppPage(title:, body:)`. Colors and text styles: `context.tokens` (`t.primary`, `t.textMuted`, `t.textTheme.titleMedium`). Spacing: `AppSpace.sm/md/lg`.
- Every screen that loads or lists data has all states: `AppLoading`, `AppErrorState`, `AppEmptyState`.
- Layout is adaptive: no fixed pixel widths. Use `Expanded`, `Wrap`, `AppGrid`, and `context.appSize` (compact/medium/expanded). Text must survive scale 1.5.
- Icon-only buttons need a tooltip (`AppIconButton`); tap targets stay at least 48 dp.
- Switching the UI kit (Theme page) only swaps `kit_adapter.dart`; it never needs screen changes. Do not edit files in `lib/core/design/` unless the task is to extend the design layer.
- Use `kStudioPreview` sample data so screens are never empty in the preview.
- Details, the wrapper list and the checks Studio runs after your change: references/design.md.
