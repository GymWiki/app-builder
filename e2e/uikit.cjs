// Thema-pagina (fase 15): tien UI-kits kiezen met één klik, momentopname + ongedaan maken, hoekradius, "Vraag om een andere UI", preview Telefoon/Tablet/Liggend.
const { chromium } = require("playwright");
const S = process.argv[2] || "./e2e-out";
const ok = (c, m) => {
  console.log((c ? "PASS " : "FAIL ") + m);
  if (!c) process.exitCode = 1;
};
(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 1360, height: 1500 }, locale: "en-US" });
  const p = await ctx.newPage();
  const errs = [];
  p.on("pageerror", (e) => errs.push(e.message));
  await p.goto("http://localhost:1420/?mock=ready#/project/friday_scores");
  await p.getByRole("button", { name: "Theme", exact: true }).first().click();
  const group = p.getByRole("radiogroup", { name: "UI kit" });
  await group.waitFor();
  ok((await group.getByRole("radio").count()) === 10, "ten UI kits are offered");
  ok((await group.getByRole("radio", { name: /Studio Fresh/ }).getAttribute("aria-checked")) === "true", "Studio Fresh is the default");
  ok((await group.locator("img").count()) === 10, "every kit shows its reference screen");
  await p.screenshot({ path: `${S}/60-uikit-section.png` });

  // één klik wisselt de kit, met een automatische momentopname en ongedaan maken
  await group.getByRole("radio", { name: /shadcn\/ui/ }).click();
  await p.getByText("UI kit changed").first().waitFor();
  ok((await group.getByRole("radio", { name: /shadcn\/ui/ }).getAttribute("aria-checked")) === "true", "one click switches the kit");
  ok(await p.getByRole("button", { name: "Undo" }).first().isVisible(), "undo is offered right away");

  // hoekradius live
  await p.locator("#theme-radius").fill("24");
  await p.locator("#theme-radius").dispatchEvent("mouseup");
  await p.getByText("Saved").first().waitFor();
  ok((await p.locator("label[for=theme-radius]").innerText()).includes("24"), "corner roundness is applied");

  // vraag om een andere UI: drie voorstellen als kaarten, één kiezen
  await p.getByLabel("Ask for a different UI").fill("warmer and friendlier");
  await p.getByRole("button", { name: "Show 3 proposals" }).click();
  await p.getByTestId("uikit-proposal").first().waitFor();
  ok((await p.getByTestId("uikit-proposal").count()) === 3, "three style proposals as cards");
  await p.getByTestId("uikit-proposal").nth(1).getByRole("button", { name: "Use this style" }).click();
  await p.getByText("UI kit changed").first().waitFor();
  await group.getByRole("radio", { name: /Studio Fresh/ }).and(p.locator('[aria-checked="true"]')).waitFor({ timeout: 4000 }).catch(() => {});
  ok((await group.getByRole("radio", { name: /Studio Fresh/ }).getAttribute("aria-checked")) === "true", "the chosen proposal sets kit and tokens");
  await p.getByLabel("Ask for a different UI").fill("none");
  await p.getByRole("button", { name: "Show 3 proposals" }).click();
  await p.getByText("No proposals this time").waitFor();
  ok(true, "no proposals is explained, nothing breaks");
  await p.screenshot({ path: `${S}/61-uikit-proposals.png` });

  // preview: Telefoon / Tablet / Liggend
  await p.setViewportSize({ width: 1360, height: 860 });
  const dev = p.getByRole("radiogroup", { name: "Preview device" });
  ok((await dev.getByRole("radio").count()) === 2, "the device switch is small: Phone and Tablet");
  await dev.getByRole("radio", { name: "Tablet" }).click();
  await p.getByRole("button", { name: "Landscape" }).click();
  ok((await p.getByRole("button", { name: "Landscape" }).getAttribute("aria-pressed")) === "true", "landscape toggles");
  await p.screenshot({ path: `${S}/62-preview-tablet-landscape.png` });
  ok(errs.length === 0, "no console errors: " + errs.join("; "));
  await b.close();
})();
