<!-- studio:start -->
# __NAME__
Flutter app made with Studio for a non-programmer. Explain in plain language and keep changes small.

## Before you start
- Read STUDIO.md (what the app does, decisions so far).
- Read .studio/screens.md (or call the studio tool `scherm_index`) for the screens and what they share; `list_screens` gives a plain list.
- Studio sets the scope of each task. Stay inside it.
- Change only what the task needs. Never read build/, .dart_tool/ or generated files.

## Stack
- Flutter + Material 3. State: Riverpod (Notifier, no code generation). Navigation: go_router.
- If a skill suggests ChangeNotifier, provider or get_it, use a Riverpod Notifier instead and keep the skill's layering.

## Structure
- lib/core/: design layer (lib/core/design/: tokens, wrapper widgets, UI-kit adapter; the generated theme files change only with the studio tool `set_theme` or the Theme page), models, navigation/app_router.dart, shared widgets.
- lib/features/<screen>/: <screen>_screen.dart, <screen>_controller.dart, widgets/, CLAUDE.md (local rules).
- A new screen = a new feature folder + a GoRoute in app_router.dart (every page needs a route: Studio shows the page the user picks by opening its route). Never put screens or logic in the lib/ root.
- Studio runs the preview with `kStudioPreview` (lib/core/preview_mode.dart) true: login/redirect guards return early and repositories return sample data then, so every page shows something. For a page with route parameters (`/item/:id`) add an example to `.studio/preview.json`: `{"routes": {"DetailScreen": "/item/1"}}`.
__SCOPE_RULE__
## Rules
- Screens use only the design layer (skill studio-ui): AppPage, AppButton, AppCard…, `context.tokens`, `AppSpace`. No loose colors, TextStyles, bare Material widgets or fixed pixel widths in screens.
- Reuse lib/core/widgets before writing a widget; shared code goes in lib/core, never copied.
- Run `flutter analyze` before you finish and fix what you broke. Keep `flutter test` passing.
- Never put secrets (API keys, passwords) in files.
- After a task add at most 3 lines to STUDIO.md under Decisions.
<!-- studio:end -->
