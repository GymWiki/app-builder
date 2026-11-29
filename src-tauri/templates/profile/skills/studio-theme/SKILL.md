---
name: studio-theme
description: Change the look of this Studio app: main color, dark mode, fonts, corner radius, UI kit. Use when the user asks for other colors, a different style, rounder corners, a new font or another UI kit.
---
# Theme
- Main color: call the studio tool `set_theme` with a hex color. It rewrites the generated theme files (`lib/core/theme/app_theme.dart`, `lib/core/design/design_config.dart`; do not edit by hand) and hot reload shows it.
- Colors in screens come from `context.tokens`; spacing from `AppSpace`. For anything beyond color, font, radius and UI kit (all on the Theme page), see the `studio-ui` skill.
- After changing the theme check both light and dark with `preview_screenshot` when the preview runs.
