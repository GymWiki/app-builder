import { Hand, SquareDashedMousePointer } from "lucide-react";
import { useTranslation } from "react-i18next";
import { cn } from "@/lib/utils";
import type { CursorMode } from "./cursor";

/** Compacte cursorkeuze in de topbar van het canvas: Bedienen (H) of Selecteren (V). */
export function CursorModes({ mode, onChange }: { mode: CursorMode; onChange: (m: CursorMode) => void }) {
  const { t } = useTranslation();
  const items: { id: CursorMode; icon: typeof Hand; key: string }[] = [
    { id: "operate", icon: Hand, key: "operate" },
    { id: "select", icon: SquareDashedMousePointer, key: "select" },
  ];
  return (
    <div role="radiogroup" aria-label={t("preview.cursor.label")} className="bg-muted inline-flex rounded-lg p-0.5">
      {items.map(({ id, icon: Icon, key }) => (
        <button
          key={id}
          type="button"
          role="radio"
          aria-checked={mode === id}
          aria-label={t(`preview.cursor.${key}`)}
          aria-keyshortcuts={id === "select" ? "V" : "H"}
          title={t(`preview.cursor.${key}Hint`)}
          onClick={() => onChange(id)}
          className={cn(
            "grid size-7 place-items-center rounded-md transition-colors duration-[var(--dur)]",
            mode === id ? "bg-card text-foreground shadow-soft" : "text-muted-foreground hover:text-foreground",
          )}
        >
          <Icon className="size-4" aria-hidden />
        </button>
      ))}
    </div>
  );
}
