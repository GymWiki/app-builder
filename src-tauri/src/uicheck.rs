//! Automatische UI-controles (fase 15): deterministisch, zonder AI. Pagina's horen alleen de ontwerplaag (`lib/core/design/`) te gebruiken:
//! geen losse kleuren of tekststijlen, geen kale widgets waarvoor een wrapper bestaat, geen vaste pixelbreedtes. Eenvoudige afwijkingen worden
//! meteen hersteld (`fix`), de rest wordt gemeld. Daarnaast levert dit bestand de Flutter-test die contrast, overflow (3 formaten, tekstschaal 1,5)
//! en renderfouten echt controleert (`flutter_test_dart`).

use regex_lite::Regex;
use serde::Serialize;
use std::path::Path;

#[derive(Debug, Clone, Serialize, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct Finding {
    pub file: String,
    pub line: u32,
    pub rule: String,
    /// `error` = hoort niet in een pagina; `warn` = waarschijnlijk niet goed.
    pub severity: String,
    pub message: String,
}

#[derive(Debug, Clone, Serialize, Default, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct Report {
    pub findings: Vec<Finding>,
    /// (bestand, regel) die automatisch zijn hersteld.
    pub fixed: Vec<Finding>,
    pub pages_total: u32,
    /// Pagina's zonder één bevinding bij de eerste scan (dus zonder herstel).
    pub pages_clean_before: u32,
    pub pages_clean_after: u32,
}

const BARE: [(&str, &str); 19] = [
    ("ElevatedButton", "AppButton"),
    ("FilledButton", "AppButton"),
    ("OutlinedButton", "AppButton"),
    ("TextButton", "AppButton"),
    ("Card", "AppCard"),
    ("ListTile", "AppListTile"),
    ("TextField", "AppTextField"),
    ("TextFormField", "AppTextField"),
    ("Switch", "AppSwitchTile"),
    ("SwitchListTile", "AppSwitchTile"),
    ("Chip", "AppChip"),
    ("ChoiceChip", "AppChip"),
    ("FilterChip", "AppChip"),
    ("AlertDialog", "showAppDialog"),
    ("BottomNavigationBar", "AppNavShell"),
    ("NavigationBar", "AppNavShell"),
    ("SnackBar", "showAppToast"),
    ("Scaffold", "AppPage"),
    ("AppBar", "AppPage"),
];

/// Pagina's en hun hulpbestanden: alles onder `lib/` behalve de ontwerplaag, het thema en gegenereerde/gedeelde bestanden.
fn is_page_code(rel: &str) -> bool {
    rel.starts_with("lib/features/") && rel.ends_with(".dart")
}

fn walk(dir: &Path, base: &Path, out: &mut Vec<String>) {
    let Ok(rd) = std::fs::read_dir(dir) else { return };
    for e in rd.flatten() {
        let p = e.path();
        if p.is_dir() {
            walk(&p, base, out);
        } else if let Ok(r) = p.strip_prefix(base) {
            out.push(r.to_string_lossy().replace('\\', "/"));
        }
    }
}

pub fn page_files(dir: &Path) -> Vec<String> {
    let mut v = vec![];
    walk(&dir.join("lib/features"), dir, &mut v);
    v.retain(|f| is_page_code(f));
    v.sort();
    v
}

/// De tekst tussen de haakjes die bij `open` (index van `(`) horen.
fn call_args(text: &str, open: usize) -> Option<&str> {
    let mut depth = 0i32;
    let mut quote: Option<char> = None;
    let mut esc = false;
    for (i, c) in text[open..].char_indices() {
        if let Some(q) = quote {
            if esc {
                esc = false;
            } else if c == '\\' {
                esc = true;
            } else if c == q {
                quote = None;
            }
            continue;
        }
        match c {
            '\'' | '"' => quote = Some(c),
            '(' => depth += 1,
            ')' => {
                depth -= 1;
                if depth == 0 {
                    return Some(&text[open + 1..open + i]);
                }
            }
            _ => {}
        }
    }
    None
}

fn line_of(text: &str, idx: usize) -> u32 {
    text[..idx].bytes().filter(|b| *b == b'\n').count() as u32 + 1
}

/// Opmerkingen en tekstregels van niets-doen: `//`-commentaar wordt blank gemaakt zodat het geen bevindingen geeft (lengte blijft gelijk).
fn mask_comments(text: &str) -> String {
    text.lines()
        .map(|l| match l.find("//") {
            Some(i) if !l[..i].contains(['\'', '"']) => format!("{}{}", &l[..i], " ".repeat(l.len() - i)),
            _ => l.to_string(),
        })
        .collect::<Vec<_>>()
        .join("\n")
}

pub fn scan_text(rel: &str, text: &str) -> Vec<Finding> {
    let t = mask_comments(text);
    let mut out = vec![];
    let mut add = |idx: usize, rule: &str, sev: &str, msg: String| {
        out.push(Finding { file: rel.into(), line: line_of(&t, idx), rule: rule.into(), severity: sev.into(), message: msg });
    };
    let color = Regex::new(r"\bColor\(\s*0x|\bColor\.from(?:ARGB|RGBO)\(|\bColors\.(?:[a-z]\w*)\b").unwrap();
    for m in color.find_iter(&t) {
        if m.as_str() == "Colors.transparent" {
            continue;
        }
        add(m.start(), "hardcoded_color", "error", format!("loose color {}: use context.tokens", m.as_str().trim_end_matches('(')));
    }
    for m in Regex::new(r"\bTextStyle\(").unwrap().find_iter(&t) {
        add(m.start(), "text_style", "error", "loose TextStyle: use context.tokens.textTheme".into());
    }
    let bare = Regex::new(&format!(r"\b({})\(", BARE.iter().map(|(b, _)| *b).collect::<Vec<_>>().join("|"))).unwrap();
    for c in bare.captures_iter(&t) {
        let m = c.get(1).unwrap();
        let wrapper = BARE.iter().find(|(b, _)| *b == m.as_str()).map(|(_, w)| *w).unwrap_or("");
        add(m.start(), "bare_widget", "error", format!("bare {} in a page: use {wrapper}", m.as_str()));
    }
    for (name, wrapper) in [("showDialog", "showAppDialog"), ("showModalBottomSheet", "showAppSheet")] {
        for m in Regex::new(&format!(r"\b{name}\b")).unwrap().find_iter(&t) {
            add(m.start(), "bare_widget", "error", format!("bare {name} in a page: use {wrapper}"));
        }
    }
    let width = Regex::new(r"\b(?:width|minWidth|maxWidth)\s*:\s*(\d+(?:\.\d+)?)\b").unwrap();
    for c in width.captures_iter(&t) {
        if c[1].parse::<f64>().is_ok_and(|n| n >= 60.0) {
            add(c.get(0).unwrap().start(), "fixed_width", "error", format!("fixed width {}: use layout (Expanded, AppGrid, constraints)", &c[1]));
        }
    }
    // toegankelijkheid: knoppen met alleen een icoon hebben een label nodig
    for m in Regex::new(r"\bIconButton\(").unwrap().find_iter(&t) {
        let open = m.end() - 1;
        if call_args(&t, open).is_some_and(|a| !a.contains("tooltip:")) {
            add(m.start(), "a11y_label", "error", "IconButton without tooltip (screen readers need a label)".into());
        }
    }
    for m in Regex::new(r"\bImage\.(?:asset|network|file|memory)\(").unwrap().find_iter(&t) {
        let open = m.end() - 1;
        if call_args(&t, open).is_some_and(|a| !a.contains("semanticLabel") && !a.contains("excludeFromSemantics")) {
            add(m.start(), "a11y_label", "warn", "Image without semanticLabel".into());
        }
    }
    // tikdoelen van minstens 48 dp
    for m in Regex::new(r"MaterialTapTargetSize\.shrinkWrap|VisualDensity\.compact|VisualDensity\(\s*(?:horizontal|vertical)\s*:\s*-").unwrap().find_iter(&t) {
        add(m.start(), "tap_target", "error", "tap targets must stay at least 48 dp".into());
    }
    for c in Regex::new(r"minimumSize\s*:\s*(?:const\s+)?Size\(\s*(\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)\s*\)").unwrap().captures_iter(&t) {
        if c[1].parse::<f64>().unwrap_or(48.0) < 48.0 || c[2].parse::<f64>().unwrap_or(48.0) < 48.0 {
            add(c.get(0).unwrap().start(), "tap_target", "error", "minimumSize under 48 dp".into());
        }
    }
    // ontbrekende staten (alleen voor schermen)
    if rel.ends_with("_screen.dart") {
        let async_src = ["FutureBuilder", "StreamBuilder", ".when(", "AsyncValue", "ref.watch(", "ref.read("].iter().any(|k| t.contains(k)) && ["FutureBuilder", "StreamBuilder", ".when(", "AsyncValue"].iter().any(|k| t.contains(k));
        if async_src && !(t.contains("AppLoading") && t.contains("AppErrorState")) && !t.contains("loading:") {
            add(0, "missing_states", "warn", "loads data but has no AppLoading / AppErrorState".into());
        } else if async_src && (!t.contains("AppLoading") || !t.contains("AppErrorState")) {
            add(0, "missing_states", "warn", "needs both AppLoading and AppErrorState".into());
        }
        let lists = t.contains("ListView") || t.contains("GridView") || t.contains("AppGrid(");
        if lists && !t.contains("AppEmptyState") && !t.contains("isEmpty") && !t.contains("isNotEmpty") {
            add(0, "missing_states", "warn", "shows a list but has no empty state (AppEmptyState)".into());
        }
    }
    out
}

pub fn scan(dir: &Path) -> Report {
    let files = page_files(dir);
    let mut rep = Report::default();
    let mut dirty = std::collections::BTreeSet::new();
    for f in &files {
        let Ok(text) = std::fs::read_to_string(dir.join(f)) else { continue };
        let found = scan_text(f, &text);
        if !found.is_empty() {
            dirty.insert(f.clone());
        }
        rep.findings.extend(found);
    }
    let pages: Vec<&String> = files.iter().filter(|f| f.ends_with("_screen.dart")).collect();
    rep.pages_total = pages.len() as u32;
    rep.pages_clean_before = pages.iter().filter(|f| !dirty.contains(**f)).count() as u32;
    rep.pages_clean_after = rep.pages_clean_before;
    rep
}

fn button_kind(name: &str) -> &'static str {
    match name {
        "OutlinedButton" => "AppButtonKind.secondary",
        "TextButton" => "AppButtonKind.text",
        _ => "AppButtonKind.primary",
    }
}

/// Deterministische herstellen in één bestand: een `Card` met alleen `child`/`padding` wordt `AppCard`, en knoppen met een vaste tekst worden `AppButton`.
/// Geeft de nieuwe tekst en de hersteld regels (alleen als er iets veranderde).
pub fn fix_text(rel: &str, text: &str) -> Option<(String, Vec<Finding>)> {
    let mut s = text.to_string();
    let mut fixed = vec![];
    let btn = Regex::new(r"\b(ElevatedButton|FilledButton|OutlinedButton|TextButton)\(").unwrap();
    let card = Regex::new(r"\bCard\(").unwrap();
    let simple_btn = Regex::new(r#"(?s)^\s*onPressed:\s*(.+?),\s*child:\s*(?:const\s+)?Text\(\s*('[^'\\$]*'|"[^"\\$]*")\s*\),?\s*$"#).unwrap();
    let simple_btn2 = Regex::new(r#"(?s)^\s*child:\s*(?:const\s+)?Text\(\s*('[^'\\$]*'|"[^"\\$]*")\s*\),\s*onPressed:\s*(.+?),?\s*$"#).unwrap();
    loop {
        let masked = mask_comments(&s);
        let mut edit: Option<(usize, usize, String, &'static str, String)> = None;
        for c in btn.captures_iter(&masked) {
            let m = c.get(0).unwrap();
            let open = m.end() - 1;
            let Some(args) = call_args(&masked, open) else { continue };
            let parsed = simple_btn.captures(args).map(|x| (x[1].to_string(), x[2].to_string())).or_else(|| simple_btn2.captures(args).map(|x| (x[2].to_string(), x[1].to_string())));
            if let Some((on, label)) = parsed {
                let kind = button_kind(&c[1]);
                let kind_arg = if kind == "AppButtonKind.primary" { String::new() } else { format!(", kind: {kind}") };
                let new = format!("AppButton({label}, onPressed: {on}{kind_arg})");
                edit = Some((m.start(), open + 1 + args.len() + 1, new, "bare_widget", c[1].to_string()));
                break;
            }
        }
        if edit.is_none() {
            for m in card.find_iter(&masked) {
                if masked[..m.start()].ends_with(|ch: char| ch.is_alphanumeric() || ch == '_') {
                    continue;
                }
                let open = m.end() - 1;
                let Some(args) = call_args(&masked, open) else { continue };
                let blocked = ["elevation", "color:", "shape", "margin", "clipBehavior", "surfaceTintColor", "shadowColor", "borderOnForeground", "semanticContainer"];
                if args.trim_start().starts_with("child:") && !blocked.iter().any(|b| args.contains(b)) {
                    edit = Some((m.start(), m.end(), "AppCard(".into(), "bare_widget", "Card".into()));
                    break;
                }
            }
        }
        let Some((a, z, new, rule, what)) = edit else { break };
        let line = line_of(&s, a);
        s.replace_range(a..z, &new);
        fixed.push(Finding { file: rel.into(), line, rule: rule.into(), severity: "error".into(), message: format!("{what} → wrapper") });
    }
    if fixed.is_empty() {
        return None;
    }
    // import van de ontwerplaag
    if !s.contains("core/design/design.dart") {
        let depth = rel.strip_prefix("lib/").unwrap_or(rel).matches('/').count();
        let imp = format!("import '{}core/design/design.dart';\n", "../".repeat(depth));
        let at = s.rfind("\nimport ").map(|i| s[i + 1..].find('\n').map(|e| i + 1 + e + 1).unwrap_or(s.len())).unwrap_or(0);
        s.insert_str(at, &imp);
    }
    Some((s, fixed))
}

/// Scant, herstelt wat deterministisch kan (schrijft de bestanden) en scant opnieuw.
pub fn fix(dir: &Path) -> Report {
    let before = scan(dir);
    let mut fixed = vec![];
    for f in page_files(dir) {
        let Ok(text) = std::fs::read_to_string(dir.join(&f)) else { continue };
        if let Some((new, list)) = fix_text(&f, &text) {
            if std::fs::write(dir.join(&f), new).is_ok() {
                fixed.extend(list);
            }
        }
    }
    let mut after = scan(dir);
    after.pages_clean_before = before.pages_clean_before;
    after.fixed = fixed;
    after
}

fn dart_str(s: &str) -> String {
    format!("'{}'", s.replace('\\', "\\\\").replace('\'', "\\'").replace('$', "\\$"))
}

/// Pagina's die een test zonder argumenten kan opbouwen: `const XScreen({super.key})`.
pub fn testable_screens(dir: &Path) -> Vec<(String, String)> {
    let class_re = Regex::new(r"class\s+(\w+Screen)\s+extends\s+\w+\s*\{").unwrap();
    page_files(dir)
        .into_iter()
        .filter(|f| f.ends_with("_screen.dart"))
        .filter_map(|f| {
            let t = std::fs::read_to_string(dir.join(&f)).ok()?;
            let c = class_re.captures(&t)?;
            let name = c[1].to_string();
            let ctor = Regex::new(&format!(r"(?:const\s+)?{name}\(\s*\{{?\s*(?:super\.key)?\s*,?\s*\}}?\s*\)\s*;")).unwrap();
            ctor.is_match(&t).then_some((f, name))
        })
        .collect()
}

/// De Flutter-test (`test/studio_ui_check_test.dart`): contrast van de tokens (licht en donker), en elke pagina op drie formaten
/// (kleine telefoon, grote telefoon, tablet) met tekstschaal 1 en 1,5: er mag geen overflow of renderfout optreden.
pub fn flutter_test_dart(slug: &str, screens: &[(String, String)]) -> String {
    let imports: String = screens.iter().map(|(f, _)| format!("import 'package:{slug}/{}';\n", f.trim_start_matches("lib/"))).collect();
    let map: String = screens.iter().map(|(_, c)| format!("  {}: () => const {c}(),\n", dart_str(c))).collect();
    format!(
        "// Generated by Studio (UI checks). Run: flutter test test/studio_ui_check_test.dart\n\
         import 'package:flutter/material.dart';\nimport 'package:flutter_riverpod/flutter_riverpod.dart';\nimport 'package:flutter_test/flutter_test.dart';\n\
         import 'package:{slug}/core/design/design.dart';\nimport 'package:{slug}/core/theme/app_theme.dart';\n{imports}\n\
         final _screens = <String, Widget Function()>{{\n{map}}};\n\n\
         const _sizes = <String, Size>{{'small phone': Size(360, 640), 'large phone': Size(430, 932), 'tablet': Size(834, 1112)}};\n\n\
         void main() {{\n  \
         for (final b in [Brightness.light, Brightness.dark]) {{\n    \
         test('token contrast (WCAG AA) $b', () {{\n      final t = designTokens(b);\n      \
         final pairs = <String, (Color, Color, double)>{{\n        'text on background': (t.text, t.background, 4.5),\n        'text on surface': (t.text, t.surface, 4.5),\n        \
         'muted text on background': (t.textMuted, t.background, 4.5),\n        'onPrimary on primary': (t.onPrimary, t.primary, 4.5),\n        'onPrimarySoft on primarySoft': (t.onPrimarySoft, Color.alphaBlend(t.primarySoft, t.surface), 4.5),\n      }};\n      \
         pairs.forEach((name, p) => expect(contrastRatio(p.$1, p.$2), greaterThanOrEqualTo(p.$3), reason: name));\n    }});\n  }}\n\n  \
         for (final e in _screens.entries) {{\n    for (final s in _sizes.entries) {{\n      for (final scale in [1.0, 1.5]) {{\n        \
         testWidgets('${{e.key}} on ${{s.key}} x$scale', (tester) async {{\n          \
         tester.view.devicePixelRatio = 1;\n          tester.view.physicalSize = s.value;\n          addTearDown(tester.view.reset);\n          \
         await tester.pumpWidget(ProviderScope(\n            child: MaterialApp(\n              debugShowCheckedModeBanner: false,\n              theme: AppTheme.light,\n              \
         builder: (c, child) => AppKitScope(\n                kit: activeKit,\n                child: activeKit.wrap(c, designTokens(Theme.of(c).brightness),\n                    MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!)),\n              ),\n              \
         home: e.value(),\n            ),\n          ));\n          await tester.pump(const Duration(milliseconds: 400));\n          \
         expect(tester.takeException(), isNull, reason: 'layout or render error');\n        }});\n      }}\n    }}\n  }}\n}}\n"
    )
}

/// Leest de uitvoer van `flutter test` en maakt er bevindingen van (overflow en renderfouten per pagina).
pub fn parse_test_output(out: &str) -> Vec<Finding> {
    let mut v = vec![];
    for l in out.lines() {
        let l = l.trim();
        if !(l.contains("[E]") || l.contains("FAILED") || l.contains("Some tests failed")) || !l.contains(" on ") && !l.contains("contrast") {
            continue;
        }
        let name = l.split("[E]").next().unwrap_or(l);
        let name = name.rsplit(": ").next().unwrap_or(name).trim().trim_start_matches(|c: char| c.is_ascii_digit() || c == ':' || c == '+' || c == '-' || c == ' ' || c == '~').to_string();
        let rule = if l.contains("contrast") { "contrast" } else if out.contains("overflowed") { "overflow" } else { "render_error" };
        if !name.is_empty() && !v.iter().any(|f: &Finding| f.message == name) {
            v.push(Finding { file: "test/studio_ui_check_test.dart".into(), line: 0, rule: rule.into(), severity: "error".into(), message: name });
        }
    }
    v
}

#[derive(Debug, Clone, Serialize, Default, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct TestRun {
    pub ran: bool,
    pub ok: bool,
    pub findings: Vec<Finding>,
    pub seconds: u64,
}

#[derive(Debug, Clone, Serialize, Default, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct FullReport {
    pub report: Report,
    pub tests: TestRun,
}

fn app_slug(dir: &Path) -> String {
    std::fs::read_to_string(dir.join("pubspec.yaml"))
        .ok()
        .and_then(|t| t.lines().find_map(|l| l.strip_prefix("name:").map(|n| n.trim().to_string())))
        .unwrap_or_else(|| "app".into())
}

pub const TEST_FILE: &str = "test/studio_ui_check_test.dart";
pub const REPORT_FILE: &str = "studio/ui-report.json";

/// Alles in één keer: scannen + deterministisch herstellen, daarna (met Flutter) de test op contrast, overflow en renderfouten.
/// Zonder Flutter of internet slaat alleen het testdeel over; de gebruiker wordt hier nooit door geblokkeerd.
pub fn run_full(dir: &Path, flutter: Option<&Path>, with_tests: bool) -> FullReport {
    let report = fix(dir);
    let mut tests = TestRun { ok: true, ..Default::default() };
    if with_tests && crate::design::is_design_project(dir) {
        if let Some(flutter) = flutter {
            let screens = testable_screens(dir);
            let _ = std::fs::create_dir_all(dir.join("test"));
            let code = flutter_test_dart(&app_slug(dir), &screens);
            let code = crate::templates::adapt_material(dir, &code);
            if std::fs::write(dir.join(TEST_FILE), code).is_ok() {
                let started = std::time::Instant::now();
                if let Ok(o) = crate::proc::run(flutter, &["test", TEST_FILE, "--no-pub"], Some(dir), std::time::Duration::from_secs(600)) {
                    tests.ran = o.status.is_some();
                    tests.ok = o.ok();
                    if !tests.ok {
                        tests.findings = parse_test_output(&o.combined());
                        if tests.findings.is_empty() {
                            tests.findings.push(Finding { file: TEST_FILE.into(), line: 0, rule: "render_error".into(), severity: "error".into(), message: o.combined().lines().rev().take(6).collect::<Vec<_>>().join(" | ") });
                        }
                    }
                }
                tests.seconds = started.elapsed().as_secs();
            }
        }
    }
    let full = FullReport { report, tests };
    if let Ok(j) = serde_json::to_string_pretty(&full) {
        let _ = std::fs::create_dir_all(dir.join("studio"));
        let _ = std::fs::write(dir.join(REPORT_FILE), j + "\n");
    }
    full
}

#[cfg(test)]
mod tests {
    use super::*;

    const BAD: &str = "import 'package:flutter/material.dart';\nclass HomeScreen extends StatelessWidget {\n  const HomeScreen({super.key});\n  @override\n  Widget build(BuildContext context) {\n    return Scaffold(\n      appBar: AppBar(title: Text('x')),\n      body: Column(children: [\n        Text('hi', style: TextStyle(color: Colors.red, fontSize: 18)),\n        SizedBox(width: 320, child: Card(child: Text('a'))),\n        ElevatedButton(onPressed: () => go(), child: const Text('Save')),\n        IconButton(icon: Icon(Icons.add), onPressed: () {}),\n        Container(color: Color(0xFF112233)),\n        ListView(children: []),\n      ]),\n    );\n  }\n}\n";

    #[test]
    fn scanner_finds_loose_colors_styles_bare_widgets_fixed_widths_and_a11y() {
        let f = scan_text("lib/features/home/home_screen.dart", BAD);
        let rules: Vec<&str> = f.iter().map(|x| x.rule.as_str()).collect();
        for r in ["hardcoded_color", "text_style", "bare_widget", "fixed_width", "a11y_label", "missing_states"] {
            assert!(rules.contains(&r), "{r} in {rules:?}");
        }
        assert_eq!(f.iter().filter(|x| x.rule == "hardcoded_color").count(), 2, "Colors.red and Color(0x…)");
        assert!(f.iter().any(|x| x.message.contains("Scaffold")) && f.iter().any(|x| x.message.contains("AppBar")));
    }

    #[test]
    fn clean_page_has_no_findings_and_comments_and_transparent_are_ignored() {
        let ok = "import '../../core/design/design.dart';\n// Colors.red in a comment, Card(\nclass A extends StatelessWidget {\n  const A({super.key});\n  Widget build(BuildContext context) => AppPage(title: 't', body: Container(color: Colors.transparent, child: AppButton('Go', onPressed: () {})));\n}\n";
        assert!(scan_text("lib/features/a/a_screen.dart", ok).is_empty(), "{:?}", scan_text("lib/features/a/a_screen.dart", ok));
        assert!(scan_text("lib/features/a/a.dart", "IconButton(tooltip: 'Add', icon: Icon(Icons.add), onPressed: () {})").is_empty());
        assert!(scan_text("lib/features/a/a.dart", "SizedBox(width: 16, height: 300)").is_empty(), "small widths are spacing, heights are allowed");
    }

    #[test]
    fn simple_deviations_are_fixed_deterministically() {
        let src = "import 'package:flutter/material.dart';\nclass A extends StatelessWidget {\n  Widget build(BuildContext c) => Column(children: [\n    ElevatedButton(onPressed: () => save(1, 2), child: const Text('Save')),\n    OutlinedButton(child: Text(\"Cancel\"), onPressed: cancel),\n    Card(child: Text('x')),\n    Card(elevation: 4, child: Text('keep')),\n  ]);\n}\n";
        let (new, fixed) = fix_text("lib/features/a/a_screen.dart", src).unwrap();
        assert!(new.contains("AppButton('Save', onPressed: () => save(1, 2))"), "{new}");
        assert!(new.contains("AppButton(\"Cancel\", onPressed: cancel, kind: AppButtonKind.secondary)"), "{new}");
        assert!(new.contains("AppCard(child: Text('x'))") && new.contains("Card(elevation: 4"), "a card with extra arguments is left alone");
        assert!(new.contains("import '../../core/design/design.dart';"), "import added: {new}");
        assert_eq!(fixed.len(), 3);
        assert!(fix_text("lib/features/a/a_screen.dart", "class B {}").is_none());
    }

    #[test]
    fn fix_on_a_project_reports_pages_clean_before_and_after() {
        let d = std::env::temp_dir().join(format!("studio-uicheck-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&d);
        std::fs::create_dir_all(d.join("lib/features/a")).unwrap();
        std::fs::create_dir_all(d.join("lib/features/b")).unwrap();
        std::fs::write(d.join("lib/features/a/a_screen.dart"), "class AScreen extends StatelessWidget {\n  const AScreen({super.key});\n  Widget build(BuildContext c) => AppPage(title: 'a', body: AppEmptyState(icon: Icons.add, title: 't', message: 'm'));\n}\n").unwrap();
        std::fs::write(d.join("lib/features/b/b_screen.dart"), "class BScreen extends StatelessWidget {\n  const BScreen({super.key});\n  Widget build(BuildContext c) => AppPage(title: 'b', body: Card(child: Text('x')));\n}\n").unwrap();
        let r = fix(&d);
        assert_eq!((r.pages_total, r.pages_clean_before, r.pages_clean_after), (2, 1, 2));
        assert_eq!(r.fixed.len(), 1);
        assert!(r.findings.is_empty());
        let t = testable_screens(&d);
        assert_eq!(t.len(), 2);
        let dart = flutter_test_dart("demo", &t);
        assert!(dart.contains("'AScreen': () => const AScreen()") && dart.contains("Size(834, 1112)") && dart.contains("TextScaler.linear(scale)") && dart.contains("package:demo/features/a/a_screen.dart"));
    }

    #[test]
    fn test_output_becomes_findings() {
        let out = "00:03 +4 -1: HomeScreen on small phone x1.5 [E]\n  A RenderFlex overflowed by 22 pixels on the right.\n00:03 +4 -1: Some tests failed.\n";
        let f = parse_test_output(out);
        assert_eq!(f.len(), 1, "{f:?}");
        assert_eq!(f[0].rule, "overflow");
        assert!(f[0].message.contains("HomeScreen on small phone"));
    }

    /// Echt: een nieuw project uit de sjablonen + blueprint moet de UI-controles direct halen (`STUDIO_TEST_PROJECT` = `flutter create`-map met
    /// flutter_riverpod, go_router, google_fonts en material_ui). Print de meting.
    #[test]
    #[ignore]
    fn real_new_project_passes_ui_checks() {
        let d = std::path::PathBuf::from(std::env::var("STUDIO_TEST_PROJECT").unwrap());
        let flutter = crate::proc::find("flutter").unwrap();
        let _ = std::fs::remove_dir_all(d.join("lib"));
        let _ = std::fs::remove_dir_all(d.join("test"));
        crate::templates::write_all(&d, "blank", "Demo").unwrap();
        let _ = std::fs::remove_dir_all(d.join("lib/features/home"));
        let b = crate::blueprint::sample();
        crate::scaffold::scaffold(&d, &b).unwrap();
        let started = std::time::Instant::now();
        let a = crate::proc::run(&flutter, &["analyze", "--no-pub"], Some(&d), std::time::Duration::from_secs(300)).unwrap();
        println!("analyze: {}", a.combined().lines().rev().take(3).collect::<Vec<_>>().join(" | "));
        assert!(!a.combined().contains(" error "), "{}", a.combined());
        let full = run_full(&d, Some(&flutter), true);
        println!("pages {} clean-before {} clean-after {}; findings {:?}; tests ran {} ok {} in {}s {:?}", full.report.pages_total, full.report.pages_clean_before, full.report.pages_clean_after, full.report.findings, full.tests.ran, full.tests.ok, full.tests.seconds, full.tests.findings);
        println!("total {}s", started.elapsed().as_secs());
        assert!(full.report.findings.is_empty());
        assert!(full.tests.ran && full.tests.ok, "{:?}", full.tests.findings);
    }

    /// Echt: elk startsjabloon (blank, scoreboard, checklist, tracker) haalt de UI-controles zonder herstel.
    #[test]
    #[ignore]
    fn real_every_starter_template_passes_ui_checks() {
        let d = std::path::PathBuf::from(std::env::var("STUDIO_TEST_PROJECT").unwrap());
        let flutter = crate::proc::find("flutter").unwrap();
        for t in crate::templates::TEMPLATES {
            let _ = std::fs::remove_dir_all(d.join("lib"));
            let _ = std::fs::remove_dir_all(d.join("test"));
            crate::templates::write_all(&d, t, "Demo").unwrap();
            let a = crate::proc::run(&flutter, &["analyze", "--no-pub"], Some(&d), std::time::Duration::from_secs(300)).unwrap();
            let all = a.combined();
            let errors: Vec<&str> = all.lines().filter(|l| l.trim_start().starts_with("error")).collect();
            let full = run_full(&d, Some(&flutter), true);
            println!("{t:<11} analyze errors {} | pages {} clean-before {} | findings {} | tests ran {} ok {} ({}s)", errors.len(), full.report.pages_total, full.report.pages_clean_before, full.report.findings.len(), full.tests.ran, full.tests.ok, full.tests.seconds);
            assert!(errors.is_empty(), "{t}: {errors:?}");
            assert!(full.report.fixed.is_empty() && full.report.findings.is_empty(), "{t}: {:?}", full.report.findings);
            assert!(full.tests.ran && full.tests.ok, "{t}: {:?}", full.tests.findings);
        }
    }
}
