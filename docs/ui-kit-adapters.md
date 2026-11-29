# UI-kits en adapters

Elk project heeft een ontwerplaag in `lib/core/design/`. Pagina's gebruiken alleen de wrappers (`AppPage`, `AppButton`, `AppCard`, …) en de tokens (`context.tokens`, `AppSpace`). Een **UI-kit** is één bestand, `kit_adapter.dart`, dat de wrappers uitvoert met de widgets van een pakket. Van kit wisselen verandert dus nooit een pagina.

## Een extra kit toevoegen (zonder pagina's aan te raken)
1. **Adapter** `src-tauri/templates/design/kits/<id>.dart`: `class ActiveKit extends MaterialKitBase` (of `AppKit`) met `id`, en override alleen wat de kit anders doet: `theme(tokens)`, `wrap(context, tokens, child)` (voor een eigen thema-widget), `button`, `card`, `listTile`, `textField`, `switchTile`, `chip`, `badge`, `navBar`, `dialog`, `sheet`. Importeer relatief (`kit.dart`, `kit_base.dart`, `tokens.dart`); het bestand wordt als `kit_adapter.dart` gekopieerd. Gebruik `package:flutter/material.dart` en `package:flutter/cupertino.dart`: Studio zet die voor `material_ui`/`cupertino_ui`-projecten om.
2. **Manifest** `templates/design/kits.json`: `id`, `name`, `package` (null = geen extra pakket), `version`, `license`, `likes`, `family`, `needs` (elk extern pakket dat de adapter importeert).
3. **Koppelen** in `src/design.rs`, functie `adapter()`: één regel `"<id>" => include_str!(…)`.
4. **Namen** in `src/i18n/en.json` en `nl.json` onder `sec.theme.uikit.kitNames.<id>` en `kits.<id>`; **miniatuur** `src/assets/kits/<id>.png` (screenshot van het referentiescherm; zie `docs/fase15/prototype/`).
5. **Testen:** `cargo test design` (manifest ↔ adapters ↔ `needs`) en, met een testproject, `STUDIO_TEST_PROJECT=… cargo test real_every_kit_switches_without_touching_pages -- --ignored --nocapture` (pakket erbij, adapter erin, `flutter analyze`, UI-test op 3 formaten, pagina's ongewijzigd).

Regels: een adapter importeert nooit uit `lib/features/`; een kitpakket wordt nooit in een pagina geïmporteerd; pakketten die nog op `package:flutter/material.dart` staan (Flutter 3.50 heeft `material_ui`) werken niet.

## De tien kits
| id | pakket | licentie | likes (pub.dev) |
|---|---|---|---|
| fresh, soft, mono | eigen (Material) | eigen | – |
| ios | cupertino_ui | BSD-3 | 161 |
| shadcn_ui | shadcn_ui | MIT | 981 |
| forui | forui | OFL-1.1 + MIT | 449 |
| fluent_ui | fluent_ui | BSD-3 | 3232 |
| getwidget | getwidget | MIT | 2586 |
| shadcn_flutter | shadcn_flutter | BSD-3 | 478 |
| flex_color_scheme | flex_color_scheme | BSD-3 | 3245 |

Screenshots per kit (telefoon licht/donker, tablet, tekstschaal 1,5): `docs/fase15/screenshots/kits/`; overzicht: `overview_light.png`, `overview_dark.png`.
