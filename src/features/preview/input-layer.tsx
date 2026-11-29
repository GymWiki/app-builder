import { useCallback, useEffect, useRef } from "react";
import { useTranslation } from "react-i18next";
import { api, type PreviewInput } from "@/lib/ipc";
import { usePreview } from "./preview-store";

const mods = (e: { altKey: boolean; ctrlKey: boolean; metaKey: boolean; shiftKey: boolean }) =>
  (e.altKey ? 1 : 0) | (e.ctrlKey ? 2 : 0) | (e.metaKey ? 4 : 0) | (e.shiftKey ? 8 : 0);

/**
 * Bedienen: alles wat je op het canvas doet gaat echt naar de app (tikken, slepen, scrollen, typen).
 * Bewegingen en wiel worden samengevoegd (nooit een stroom aanvragen), klikken en toetsen nooit overgeslagen.
 */
export function InputLayer({ viewport }: { viewport: { w: number; h: number } }) {
  const { t } = useTranslation();
  const ref = useRef<HTMLDivElement>(null);
  const chain = useRef<Promise<unknown>>(Promise.resolve());
  const pendingMove = useRef<PreviewInput | null>(null);
  const pendingWheel = useRef<{ x: number; y: number; dx: number; dy: number } | null>(null);
  const pressed = useRef(false);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const send = useCallback((ev: PreviewInput) => {
    chain.current = chain.current
      .then(() => api.previewInput(ev))
      .then((editing) => {
        if (ev.kind === "up") usePreview.setState({ appEditing: !!editing });
      })
      .catch(() => undefined);
  }, []);

  const flush = useCallback(() => {
    timer.current = null;
    if (pendingMove.current) {
      send(pendingMove.current);
      pendingMove.current = null;
    }
    if (pendingWheel.current) {
      send({ kind: "wheel", ...pendingWheel.current });
      pendingWheel.current = null;
    }
  }, [send]);
  const schedule = useCallback(() => {
    if (!timer.current) timer.current = setTimeout(flush, 33);
  }, [flush]);

  useEffect(
    () => () => {
      if (timer.current) clearTimeout(timer.current);
      usePreview.setState({ appEditing: false });
    },
    [],
  );

  const pos = (e: { clientX: number; clientY: number }) => {
    const r = ref.current!.getBoundingClientRect();
    return {
      x: Math.min(100, Math.max(0, ((e.clientX - r.left) / r.width) * 100)),
      y: Math.min(100, Math.max(0, ((e.clientY - r.top) / r.height) * 100)),
    };
  };

  // Wiel moet niet-passief zijn om de paginascroll te kunnen tegenhouden.
  useEffect(() => {
    const el = ref.current;
    if (!el) return;
    const onWheel = (e: WheelEvent) => {
      e.preventDefault();
      const r = el.getBoundingClientRect();
      const p = pos(e);
      const k = viewport.w / r.width; // schermpixels van het canvas → pixels van de app
      const cur = pendingWheel.current ?? { ...p, dx: 0, dy: 0 };
      pendingWheel.current = { x: p.x, y: p.y, dx: cur.dx + e.deltaX * k, dy: cur.dy + e.deltaY * k };
      schedule();
    };
    el.addEventListener("wheel", onWheel, { passive: false });
    return () => el.removeEventListener("wheel", onWheel);
  }, [viewport.w, schedule]);

  return (
    <div
      ref={ref}
      data-testid="input-layer"
      data-canvas
      role="application"
      tabIndex={0}
      aria-label={t("preview.input.layer")}
      className="absolute inset-0 z-10 cursor-default touch-none outline-none select-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
      onPointerDown={(e) => {
        if (e.button !== 0) return;
        e.currentTarget.setPointerCapture(e.pointerId);
        e.currentTarget.focus({ preventScroll: true });
        pressed.current = true;
        usePreview.setState({ appEditing: false }); // wordt na het loslaten bepaald (staat er een tekstveld in focus?)
        flush();
        send({ kind: "down", ...pos(e), clickCount: Math.max(1, e.detail), modifiers: mods(e) });
      }}
      onPointerMove={(e) => {
        pendingMove.current = { kind: "move", ...pos(e), buttons: pressed.current ? 1 : 0, modifiers: mods(e) };
        schedule();
      }}
      onPointerUp={(e) => {
        if (!pressed.current) return;
        pressed.current = false;
        flush();
        send({ kind: "up", ...pos(e), clickCount: Math.max(1, e.detail), modifiers: mods(e) });
      }}
      onPointerCancel={() => {
        pressed.current = false;
      }}
      onContextMenu={(e) => e.preventDefault()}
      onKeyDown={(e) => {
        // Zonder tekstveld in de app blijven V, H en Esc sneltoetsen van Studio (de pagina handelt ze af).
        const editing = usePreview.getState().appEditing;
        if (!editing && !e.metaKey && !e.ctrlKey && !e.altKey && ["v", "V", "h", "H", "Escape"].includes(e.key)) return;
        if (e.key === "Tab" && !editing) return; // toetsenbordgebruikers komen het canvas weer uit
        e.preventDefault();
        e.stopPropagation();
        send({ kind: "key_down", key: e.key, modifiers: mods(e) });
      }}
      onKeyUp={(e) => {
        const editing = usePreview.getState().appEditing;
        if (!editing && ["v", "V", "h", "H", "Escape", "Tab"].includes(e.key)) return;
        e.preventDefault();
        send({ kind: "key_up", key: e.key, modifiers: mods(e) });
      }}
      onPaste={(e) => {
        const text = e.clipboardData.getData("text");
        if (text) {
          e.preventDefault();
          send({ kind: "text", text });
        }
      }}
      onBlur={() => usePreview.setState({ appEditing: false })}
    />
  );
}
