# Fase 15 — Kitkeuze en screenshotvergelijking (ter goedkeuring)

Status: **ontwerplaag als prototype + vergelijking van twee kits. Nog geen pagina's of sjablonen omgezet.** Wacht op "ga door".

## 1. Onderzoek (pub.dev, gelezen op 2026-11-28; datums zijn afgeleid uit "N dagen geleden")

| Pakket | Laatste versie | Gepubliceerd | Likes | Pub points | Licentie | Platforms | Opmerkingen |
|---|---|---|---|---|---|---|---|
| [`material_ui`](https://pub.dev/packages/material_ui) | 1.11.1 | ~17 nov 2026 | 322 | 160 | BSD-3 | Android, iOS, Linux, macOS, web, Windows | Officieel (flutter.dev), uit het framework gehaald; 4,3 M downloads |
| [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) | 1.1.7 | ~17 nov 2026 | 161 | 160 | BSD-3 | idem | Officieel, idem |
| [`shadcn_ui`](https://pub.dev/packages/shadcn_ui) | 0.61.2 | ~21 nov 2026 | 981 | 160 | MIT | idem | Verified publisher; hangt van `material_ui`/`cupertino_ui` af; in de README ontbreken o.a. Skeleton, Drawer, Navigation Menu, Data Table |
| [`forui`](https://pub.dev/packages/forui) | 0.28.0 | ~15 nov 2026 | 449 | 160 | OFL-1.1 + MIT | idem | Verified publisher; "actively maintained since 2024"; vereist Flutter 3.50+; 50+ widgets |

Niet gevonden: Dart/Flutter-constraints van `shadcn_ui`, exacte publicatiedata, de timeline van de ontkoppeling op flutter.dev (die pagina was vanuit deze omgeving niet te lezen). Pre-1.0-pakketten (`shadcn_ui`, `forui`) breken tussen minor-versies; dat pleit ervoor ze **achter onze adapter** te houden (pagina's raken ze nooit direct).

**Relevante bevinding:** Flutter haalt Material en Cupertino uit het framework (`material_ui` en `cupertino_ui` op pub.dev). Beide kandidaat-kits bouwen daar al op. Studio gebruikt `material_ui` al in nieuwe projecten, dus een eigen laag op Material 3 sluit direct aan bij de officiële route.

## 2. Voorstel

- **Standaard: "Studio Fresh"** — eigen ontwerp op Material 3 (`material_ui`): royale witruimte, afgeronde vlakken (kaarten 20 dp, velden/knoppen 12 dp), zachte oppervlakken met subtiele randen en nauwelijks schaduw, Inter, één accentkleur, rustige grijzen, doordachte donkere modus. Reden: geen extra afhankelijkheid, volledige controle over de details, stabiel (officieel onderhouden basis), werkt overal (ook offline in deze omgeving).
- **Tweede kit (geleverd in het prototype): "Studio iOS"** — dezelfde wrappers met Cupertino-widgets (knoppen, schakelaars, tekstvelden, tabbalk, alert- en actionsheets) en dezelfde tokens.
- **Derde kit (voorstel, nog niet gebouwd): `forui`** — betere dekking van basiscomponenten dan `shadcn_ui` (waar Skeleton/Drawer/Navigation ontbreken), stabiele organisatie erachter. `shadcn_ui` blijft een goede kandidaat voor een latere adapter (meeste likes, MIT). **Eerlijk:** deze twee konden hier niet worden gebouwd of gescreenshot omdat pub.dev vanuit deze omgeving niet te bereiken is (pakketten niet te downloaden); de adapter kan pas getest worden op een machine met internet of na het toestaan van pub.dev. De beoordeling hierboven is dus alleen op papier.

## 3. Wat het prototype laat zien (`docs/fase15/prototype/`)

- `lib/core/design/tokens.dart`: `AppTokens` (palet licht/donker uit één hoofdkleur, typografische schaal, radius, schaduw, spacing `AppSpace` op 8-puntsraster, `AppDurations`), met een WCAG-contrastcontrole (primaire kleur wordt zo nodig donkerder tot 4,5:1 op wit).
- `lib/core/design/kit.dart`: de `AppKit`-interface (knop, kaart, lijstregel, tekstveld, schakelaar, chip, badge, navigatiebalk, dialoog, sheet) en `AppKitScope`.
- `lib/core/design/kits/fresh_kit.dart` en `ios_kit.dart`: de twee adapters.
- `lib/core/design/components.dart`: de wrappers die pagina's gebruiken (`AppScaffold` met onderbalk/rail/zijmenu per breakpoint en maximale contentbreedte, `AppAppBar`, `AppButton`, `AppCard`, `AppListTile`, `AppTextField`, `AppSwitchTile`, `AppChip`, `AppBadge`, `showAppDialog`, `showAppSheet`, `AppSection`, `AppGrid`, `AppEmptyState`, `AppErrorState`, `AppLoading`, `showAppToast`).
- `lib/reference/reference_screens.dart`: de negen referentieschermen (lijst, detail, formulier, instellingen, leeg, laden, fout, dialoog, sheet). Ze gebruiken alleen wrappers en tokens: **wisselen van kit verandert geen regel in de schermen**.
- Screenshots (`docs/fase15/screenshots/`): per kit licht en donker, telefoon (390×844, alle negen schermen) en tablet (834×1112, lijst/formulier/instellingen), plus `compare_light.png` en `compare_dark.png` (Fresh boven, iOS onder).

Beperkingen van dit prototype: de wrappers dekken de onderdelen uit de referentieschermen; niet-getoonde onderdelen (bv. radio, segmentbediening, datumkiezer) komen bij de uitwerking. Het lettertype Inter is als asset meegeleverd (OFL). De tekstschaal 1,5 en liggend zijn nog niet automatisch getest (de referentie-app ondersteunt `?scale=1.5` al).

## 4. Wat er na "ga door" gebeurt (nog niets hiervan is gedaan)
1. Ontwerplaag + kits + skill `studio-ui` in sjabloon en blueprint-scaffold; onboarding-stijlkaarten → tokens + kit.
2. Controles (scanner, contrast, tikdoelen, staten, overflow op drie formaten + tekstschaal 1,5) en automatisch herstel.
3. Thema-pagina met kitkaarten (live miniatuur), kit wisselen met momentopname, "Vraag om een andere UI", `docs/ui-kit-adapters.md` + manifest.
4. Preview Telefoon/Tablet/Liggend.
5. "Moderniseer UI" (AST + fan-out, voor/na, terugdraaien) en uitvoeren op je testapp met voor/na-screenshots; metingen.
