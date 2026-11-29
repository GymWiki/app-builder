import { useQuery } from "@tanstack/react-query";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { api, type UiKit, type UiProposal } from "@/lib/ipc";
import { toastError } from "@/lib/toast";
import { cn } from "@/lib/utils";
import { inputCls } from "./shared";

// Vooraf gerenderde referentieschermen (echte Flutter-uitvoer van de kit zelf), zie docs/fase15/.
const previews = import.meta.glob("/src/assets/kits/*.png", {
  eager: true,
  query: "?url",
  import: "default",
}) as Record<string, string>;
const previewOf = (id: string) => previews[`/src/assets/kits/${id}.png`];

type Patch = { seedColor?: string; font?: string; uiKit?: string; radius?: number };

/** UI-kit kiezen op de Thema-pagina: één klik wisselt adapter + tokens (geen paginawijziging, geen AI), met automatische momentopname om terug te draaien. */
export function UiKitSection({
  projectId,
  uiKit,
  radius,
  seed,
  apply,
}: {
  projectId: string;
  uiKit: string;
  radius: number;
  seed: string;
  apply: (patch: Patch, message: string, undo?: boolean) => Promise<void>;
}) {
  const { t } = useTranslation();
  const kits = useQuery({ queryKey: ["ui-kits"], queryFn: () => api.uiKitsList(), staleTime: Infinity });
  const [wish, setWish] = useState("");
  const [busy, setBusy] = useState(false);
  const [proposals, setProposals] = useState<UiProposal[] | null>(null);
  const [r, setR] = useState<number | null>(null);

  const ask = async () => {
    setBusy(true);
    setProposals(null);
    try {
      setProposals(await api.uiPropose(projectId, wish));
    } catch (e) {
      toastError(e, t);
    } finally {
      setBusy(false);
    }
  };

  const meta = (k: UiKit) =>
    k.package ? t("sec.theme.uikit.meta", { license: k.license, likes: k.likes ?? "–" }) : t("sec.theme.uikit.metaOwn");

  return (
    <section className="space-y-3" aria-labelledby="uikit-h">
      <h3 id="uikit-h" className="t-heading">
        {t("sec.theme.uikit.title")}
      </h3>
      <p className="t-small text-muted-foreground">{t("sec.theme.uikit.help")}</p>
      <div
        role="radiogroup"
        aria-label={t("sec.theme.uikit.title")}
        className="grid grid-cols-2 gap-3 sm:grid-cols-3 xl:grid-cols-5"
      >
        {(kits.data ?? []).map((k) => {
          const selected = uiKit === k.id;
          const img = previewOf(k.id);
          return (
            <button
              key={k.id}
              type="button"
              role="radio"
              aria-checked={selected}
              data-testid={`uikit-${k.id}`}
              onClick={() => !selected && void apply({ uiKit: k.id }, t("sec.theme.uikit.switched"), true)}
              className={cn(
                "flex flex-col gap-2 rounded-xl border p-2 text-left transition-colors",
                selected ? "border-primary bg-primary/10" : "hover:bg-accent",
              )}
            >
              {img ? (
                <img
                  src={img}
                  alt={t("sec.theme.uikit.preview")}
                  loading="lazy"
                  className="bg-muted aspect-[9/19] w-full rounded-lg object-cover object-top"
                />
              ) : (
                <div className="bg-muted aspect-[9/19] w-full rounded-lg" aria-hidden />
              )}
              <span className="t-small font-medium">
                {t(`sec.theme.uikit.kitNames.${k.id}`)}
                {selected && <span className="text-primary ml-1">· {t("sec.theme.uikit.current")}</span>}
              </span>
              <span className="text-muted-foreground text-xs">{t(`sec.theme.uikit.kits.${k.id}`)}</span>
              <span className="text-muted-foreground text-xs">{meta(k)}</span>
            </button>
          );
        })}
      </div>

      <div className="space-y-1">
        <label htmlFor="theme-radius" className="t-small font-medium">
          {t("sec.theme.uikit.radius")}: {r ?? radius}
        </label>
        <input
          id="theme-radius"
          type="range"
          min={0}
          max={32}
          step={2}
          value={r ?? radius}
          onChange={(e) => setR(Number(e.target.value))}
          onMouseUp={() => r !== null && void apply({ radius: r }, t("sec.theme.saved")).then(() => setR(null))}
          onKeyUp={() => r !== null && void apply({ radius: r }, t("sec.theme.saved")).then(() => setR(null))}
          className="w-full max-w-xs"
        />
        <p className="text-muted-foreground text-xs">{t("sec.theme.uikit.radiusHelp")}</p>
      </div>

      <div className="space-y-2 rounded-xl border p-3">
        <h4 className="t-small font-medium">{t("sec.theme.uikit.ask")}</h4>
        <p className="t-small text-muted-foreground">{t("sec.theme.uikit.askHelp")}</p>
        <div className="flex flex-wrap gap-2">
          <input
            aria-label={t("sec.theme.uikit.ask")}
            value={wish}
            onChange={(e) => setWish(e.target.value)}
            placeholder={t("sec.theme.uikit.askPlaceholder")}
            className={cn(inputCls, "min-w-56 flex-1")}
          />
          <button
            type="button"
            disabled={busy || !wish.trim()}
            onClick={() => void ask()}
            className="bg-primary text-primary-foreground t-small rounded-lg px-3 py-1.5 disabled:opacity-50"
          >
            {busy ? t("sec.theme.uikit.asking") : t("sec.theme.uikit.askButton")}
          </button>
        </div>
        {proposals && proposals.length === 0 && (
          <p role="status" className="t-small text-muted-foreground">
            {t("sec.theme.uikit.none")}
          </p>
        )}
        {proposals && proposals.length > 0 && (
          <ul className="grid gap-2 sm:grid-cols-3">
            {proposals.map((p) => (
              <li key={p.name} className="space-y-1 rounded-lg border p-2" data-testid="uikit-proposal">
                <div className="flex items-center gap-2">
                  <span className="size-5 rounded-full" style={{ background: p.seed }} aria-hidden />
                  <span className="t-small font-medium">{p.name}</span>
                </div>
                <p className="text-muted-foreground text-xs">{p.note}</p>
                <p className="text-muted-foreground text-xs">
                  {t(`sec.theme.uikit.kitNames.${p.kit}`)} · {p.font} · {p.radius}
                </p>
                <button
                  type="button"
                  onClick={() =>
                    void apply(
                      { seedColor: p.seed, font: p.font, uiKit: p.kit, radius: p.radius },
                      t("sec.theme.uikit.switched"),
                      true,
                    )
                  }
                  className="hover:bg-accent t-small rounded-lg border px-2 py-1"
                >
                  {t("sec.theme.uikit.use")}
                </button>
              </li>
            ))}
          </ul>
        )}
      </div>
      <span hidden>{seed}</span>
    </section>
  );
}
