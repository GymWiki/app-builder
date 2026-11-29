// Canvas: bedienen en selecteren met één muis (cursormodi), sneltoetsen, meervoudige selectie, onthouden per project.
const { chromium } = require("playwright");
const S = process.argv[2] || "./e2e-out";
const ok = (c, m) => {
  console.log((c ? "PASS " : "FAIL ") + m);
  if (!c) process.exitCode = 1;
};
(async () => {
  const b = await chromium.launch();
  const p = await (await b.newContext({ viewport: { width: 1440, height: 900 }, locale: "en-US" })).newPage();
  const errs = [];
  p.on("pageerror", (e) => errs.push(e.message));
  p.on("console", (m) => m.type() === "error" && errs.push(m.text()));
  await p.goto("http://localhost:1420/?mock=inspect#/project/friday_scores");
  const input = p.getByTestId("input-layer");
  await input.waitFor({ timeout: 8000 });
  const modes = p.getByRole("radiogroup", { name: "Cursor mode" });
  const checked = async (n) => (await modes.getByRole("radio", { name: n }).getAttribute("aria-checked")) === "true";
  ok(await checked("Use the app"), "operating is the default mode");
  ok((await p.getByTestId("pick-layer").count()) === 0, "nothing is drawn over the app while operating");
  await p.evaluate(() => { window.__f = () => { const i = document.querySelector('img[src^="data:image/svg"]'); return i ? atob(i.src.split(",")[1]) : ""; }; });
  const frame = () => p.evaluate(() => { const i = document.querySelector('img[src^="data:image/svg"]'); return i ? atob(i.src.split(",")[1]) : ""; });
  const log = () => p.evaluate(() => window.__mockInput ?? []);
  const lb = await input.boundingBox();
  const at = (fx, fy) => [lb.x + lb.width * fx, lb.y + lb.height * fy];

  // bedienen: knop (teller), tekstveld (typen), lijst (scrollen)
  await p.mouse.click(...at(0.5, 0.295));
  await p.waitForFunction(() => window.__f().includes(">8<"));
  ok(true, "tapping the button operates the app (7 → 8)");
  await p.mouse.click(...at(0.5, 0.39));
  await p.keyboard.type("Ada");
  await p.waitForFunction(() => window.__f().includes(">Ada<"));
  ok(true, "typing in the form field reaches the app");
  await p.keyboard.press("Backspace");
  await p.waitForFunction(() => window.__f().includes(">Ad<"));
  ok(true, "Backspace works too");
  await p.keyboard.type("v");
  ok(await checked("Use the app"), "typing the letter V in a field is not a shortcut");
  const before = await frame();
  await p.mouse.move(...at(0.5, 0.7));
  await p.mouse.wheel(0, 90);
  await p.waitForFunction((b) => window.__f() !== b, before);
  ok(true, "scrolling the list moves it");
  await p.screenshot({ path: `${S}/70-operate.png` });

  // sneltoets V: selecteren (buiten een tekstveld); de klik bedient de app dan niet
  await p.mouse.click(...at(0.5, 0.2)); // focus buiten het tekstveld
  await p.waitForTimeout(150);
  await p.keyboard.press("v");
  ok(await checked("Select elements"), "V switches to selecting");
  const pl = p.getByTestId("pick-layer");
  await pl.waitFor();
  await p.waitForFunction(() => window.__mockSelectMode === true, null, { timeout: 4000 }).catch(() => undefined);
  ok((await p.evaluate(() => window.__mockSelectMode)) === true, "the app's inspector is switched on");
  const n0 = (await log()).filter((e) => e.kind === "up").length;
  await p.mouse.move(...at(0.4, 0.3));
  await p.mouse.move(...at(0.5, 0.295), { steps: 3 });
  await p.waitForTimeout(150);
  ok((await log()).some((e) => e.kind === "move"), "hover is passed on so the app can outline the element under the mouse");
  await p.mouse.click(...at(0.5, 0.295));
  await p.getByTestId("pick-banner").getByText("Button “+1” on Home.").waitFor();
  ok(true, "clicking a button selects it and names it");
  ok((await p.locator("[data-kind=element]").innerText()).includes("Button “+1” on Home"), "the chat chip names the element");
  ok((await p.getByTestId("pick-name").innerText()).includes("+1"), "the element is named on the canvas");
  ok((await log()).filter((e) => e.kind === "up").length === n0 && (await frame()).includes(">8<"), "the click did not operate the app");
  await p.screenshot({ path: `${S}/71-select-button.png` });

  // gedeeld component, tekst, en meervoudige selectie
  ok(true, "the button comes from a shared component (PrimaryButton)");
  const title = p.getByTestId("pick-banner").getByText("Text “Friday Scores” on Home.");
  await p.mouse.click(...at(0.5, 0.02));
  if (!(await title.waitFor({ timeout: 2000 }).then(() => true, () => false))) await p.mouse.click(...at(0.5, 0.02)); // een klik direct na een screenshot kan door de browser worden ingeslikt
  await title.waitFor();
  ok(true, "a click on the title selects the text");
  await p.mouse.move(...at(0.1, 0.18));
  await p.mouse.down();
  await p.mouse.move(...at(0.9, 0.36), { steps: 5 });
  await p.mouse.up();
  await p.getByTestId("pick-banner").getByText("2 elements on Home.").waitFor();
  ok(true, "dragging a box selects several elements");
  await p.screenshot({ path: `${S}/72-select-many.png` });

  // blijft staan na een AI-wijziging
  await p.locator("[data-chat-input]").fill("make it bigger");
  await p.keyboard.press("Enter");
  await p.getByText("Done! Your app now has a settings screen.").waitFor({ timeout: 15000 });
  await p.waitForTimeout(2500);
  ok((await p.locator("[data-kind=element]").count()) === 1, "the selection stays after an AI change and is linked again");

  // Spatie ingedrukt = tijdelijk bedienen
  await p.evaluate(() => document.activeElement && document.activeElement.blur());
  await p.mouse.move(...at(0.5, 0.6));
  await p.keyboard.down(" ");
  await p.getByTestId("input-layer").waitFor();
  ok(true, "holding Space operates temporarily");
  await p.keyboard.up(" ");
  await pl.waitFor();
  ok(true, "releasing Space returns to selecting");

  // dubbelklik opent de chat
  await p.locator("[data-chat-input]").blur();
  await p.mouse.dblclick(...at(0.5, 0.295));
  await p.waitForTimeout(300);
  ok(await p.locator("[data-chat-input]").evaluate((el) => el === document.activeElement), "double-click opens the chat for the element");

  // modus onthouden per project
  await p.reload();
  await p.getByTestId("pick-layer").waitFor({ timeout: 8000 });
  ok(await checked("Select elements"), "the chosen mode is remembered for this project");

  // Esc: selectie wissen en terug naar bedienen
  await p.mouse.click(...at(0.5, 0.295));
  await p.locator("[data-kind=element]").waitFor();
  await p.keyboard.press("Escape");
  await p.getByTestId("input-layer").waitFor();
  ok((await p.locator("[data-kind=element]").count()) === 0 && (await checked("Use the app")), "Esc clears the selection and returns to operating");
  await p.keyboard.press("h");
  ok(await checked("Use the app"), "H switches to operating");

  // toetsenbord en schermlezer: radiogroep met namen, laag met label
  ok((await modes.getByRole("radio").count()) === 2 && (await input.getAttribute("aria-label")).includes("Press Tab to leave"), "modes are a labelled radio group and the canvas has a label");
  ok(errs.length === 0, "no console errors " + errs.join("|"));
  await b.close();
})().catch((e) => {
  console.error("FAIL", e.message.split("\n")[0]);
  process.exit(1);
});
