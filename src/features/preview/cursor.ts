import { useEffect, useRef, useState } from "react";

/** Cursormodus van het canvas: bedienen (standaard) of selecteren. Per project onthouden. */
export type CursorMode = "operate" | "select";

const key = (projectId: string) => `studio.cursor.${projectId}`;

export function loadCursor(projectId: string): CursorMode {
  try {
    return localStorage.getItem(key(projectId)) === "select" ? "select" : "operate";
  } catch {
    return "operate";
  }
}

export function saveCursor(projectId: string, mode: CursorMode) {
  try {
    localStorage.setItem(key(projectId), mode);
  } catch {
    /* opslag niet beschikbaar: de modus geldt dan alleen in deze sessie */
  }
}

export const isEditableTarget = (t: EventTarget | null): boolean => {
  const el = t as HTMLElement | null;
  if (!el || !el.tagName) return false;
  return el.tagName === "INPUT" || el.tagName === "TEXTAREA" || el.tagName === "SELECT" || el.isContentEditable;
};

/**
 * Sneltoetsen voor het canvas: V = selecteren, H = bedienen, Esc = selectie wissen en terug naar bedienen,
 * Spatie ingedrukt houden = tijdelijk bedienen. Geeft de modus terug die nu geldt (met de tijdelijke wissel).
 */
export function useCursorShortcuts(opts: {
  enabled: boolean;
  appEditing: () => boolean;
  setMode: (m: CursorMode) => void;
  onEscape: () => void;
}): { spaceHeld: boolean } {
  const [spaceHeld, setSpaceHeld] = useState(false);
  const { enabled } = opts;
  // Aanroepers geven elke render nieuwe functies door; via een ref blijft de luisteraar staan (en een ingedrukte Spatie behouden).
  const latest = useRef(opts);
  useEffect(() => {
    latest.current = opts;
  });
  useEffect(() => {
    if (!enabled) return;
    const { appEditing, setMode, onEscape } = {
      appEditing: () => latest.current.appEditing(),
      setMode: (m: CursorMode) => latest.current.setMode(m),
      onEscape: () => latest.current.onEscape(),
    };
    const down = (e: KeyboardEvent) => {
      if (e.metaKey || e.ctrlKey || e.altKey) return;
      if (isEditableTarget(e.target) || appEditing()) return;
      if (e.key === "v" || e.key === "V") {
        e.preventDefault();
        setMode("select");
      } else if (e.key === "h" || e.key === "H") {
        e.preventDefault();
        setMode("operate");
      } else if (e.key === "Escape") {
        onEscape();
        setMode("operate");
      } else if (e.key === " " && !e.repeat) {
        const el = e.target as HTMLElement | null;
        // Spatie op een knop of link activeert die; alleen vanaf de pagina zelf of het canvas is het "tijdelijk bedienen".
        if (el && el !== document.body && !el.closest("[data-canvas]")) return;
        e.preventDefault();
        setSpaceHeld(true);
      }
    };
    const up = (e: KeyboardEvent) => {
      if (e.key === " ") setSpaceHeld(false);
    };
    const blur = () => setSpaceHeld(false);
    window.addEventListener("keydown", down);
    window.addEventListener("keyup", up);
    window.addEventListener("blur", blur);
    return () => {
      window.removeEventListener("keydown", down);
      window.removeEventListener("keyup", up);
      window.removeEventListener("blur", blur);
    };
  }, [enabled]);
  return { spaceHeld };
}
