import { useQuery, useQueryClient } from "@tanstack/react-query";
import { ArrowLeft, FolderSearch, ListTree, PanelLeft, PanelRight, RotateCw, Settings, Sparkles } from "lucide-react";
import { useCallback, useEffect, useRef, useState } from "react";
import { useTranslation } from "react-i18next";
import { Link, useParams } from "react-router";
import { ChatPanel, type ChatContext } from "@/features/chat/chat-panel";
import { ScreensTree, type PickedScreen } from "./screens-tree";
import { ThemePanel } from "@/features/sections/theme-panel";
import { DataView } from "@/features/sections/data-view";
import { AssetsView } from "@/features/sections/assets-view";
import { SettingsView } from "@/features/sections/settings-view";
import { VersionsView } from "@/features/sections/versions-view";
import { IntegrationsView } from "@/features/integrations/integrations-view";
import { SecretsView } from "@/features/integrations/secrets-view";
import type { JumpTarget } from "@/features/integrations/use-integrations";
import { PurchasesPage } from "@/features/purchases/purchases-page";
import { PublishView, type PublishTab } from "@/features/sections/publish/publish-view";
import { useChecklist } from "@/features/sections/publish/use-checklist";
import { AutoRetest } from "@/features/sections/publish/auto-retest";
import { PreviewPanel, type PickBox } from "@/features/preview/preview-panel";
import { loadCursor, saveCursor, useCursorShortcuts, type CursorMode } from "@/features/preview/cursor";
import { Group, Panel, Separator, useDefaultLayout, usePanelRef } from "react-resizable-panels";
import { EmptyState } from "@/components/ds/empty-state";
import { Panel as Pane } from "@/components/ds/card";
import { Spinner } from "@/components/ds/spinner";
import { StatusBadge } from "@/components/ds/status-badge";
import { Logo } from "@/components/layout/top-bar";
import { Button } from "@/components/ui/button";
import { Progress } from "@/components/ui/progress";
import { Tooltip, TooltipContent, TooltipTrigger } from "@/components/ui/tooltip";
import { qk } from "@/hooks";
import { api, onEvent } from "@/lib/ipc";
import { friendlyError } from "@/lib/errors";
import { rangesOf, summarize } from "@/lib/selection-label";
import type { Selection } from "@/lib/types";
import { pageForRoute } from "@/lib/routes";
import { runTest } from "@/features/sections/publish/jobs-store";
import { toastError } from "@/lib/toast";
import { TaskTray } from "@/features/tasks/task-tray";
import { BuildBanner } from "@/features/onboarding/build-banner";
import { PagesGrid } from "./pages-grid";
import { scopePages, type Scope } from "./scope";
import { useTasks } from "@/features/tasks/task-store";
import { usePreview } from "@/features/preview/preview-store";
import { useChat } from "@/features/chat/chat-store";
import { toast } from "sonner";
import { cn } from "@/lib/utils";
import type { DeviceId } from "./phone-frame";
import { SECTIONS, type SectionId } from "./sections";
import { Moon, Sun } from "lucide-react";

const STATUS_TONE = { draft: "neutral", testing: "info", ready: "success", published: "accent" } as const;

function safeStorage(): Pick<Storage, "getItem" | "setItem"> {
  try {
    localStorage.getItem("x");
    return localStorage;
  } catch {
    const m = new Map<string, string>();
    return { getItem: (k) => m.get(k) ?? null, setItem: (k, v) => void m.set(k, v) };
  }
}

export default function ProjectPage() {
  const { t, i18n } = useTranslation();
  const { id = "" } = useParams();
  const qc = useQueryClient();
  const project = useQuery({ queryKey: qk.project(id), queryFn: () => api.projectGet(id) });
  const [section, setSection] = useState<SectionId>("screens");
  const [device, setDevice] = useState<DeviceId>("medium");
  const deviceKind = device.startsWith("tablet") ? "tablet" : "phone";
  const landscape = device === "landscape" || device === "tabletLandscape";
  const deviceOf = (kind: "phone" | "tablet", land: boolean): DeviceId =>
    kind === "tablet" ? (land ? "tabletLandscape" : "tablet") : land ? "landscape" : "medium";
  const [previewDark, setPreviewDark] = useState(false);
  const [screen, setScreen] = useState<PickedScreen | null>(null);
  /** Bereik van de chatopdracht: `null` = de huidige pagina (standaard); anders Hele app, een map of meerdere pagina's. */
  const [scope, setScope] = useState<Scope | null>(null);
  const [contextOff, setContextOff] = useState(false);
  const [pick, setPick] = useState<PickBox | null>(null);
  const [info, setInfo] = useState<{ selection: Selection; prompt: string } | null>(null);
  const [selecting, setSelecting] = useState(false);
  const [cursorState, setCursorState] = useState<{ id: string; mode: CursorMode } | null>(null);
  const cursor: CursorMode = cursorState?.id === id ? cursorState.mode : loadCursor(id);
  const pickSingle = useRef(false);
  const setCursor = useCallback(
    (m: CursorMode) => {
      setCursorState({ id, mode: m });
      saveCursor(id, m);
    },
    [id],
  );
  const selectSeq = useRef(0);
  const inspect = usePreview((s) => s.state.mode === "inspect");
  const graph = useQuery({ queryKey: ["screens", id], queryFn: () => api.screensGraph(id) });
  const nodes = graph.data?.nodes;
  const lastScope = useTasks((st) => st.tasks.find((x) => x.projectId === id && x.scope));
  const followRef = useRef<{ nodes: typeof nodes; cls: string | null }>({ nodes, cls: null });
  useEffect(() => {
    followRef.current = { nodes, cls: screen?.class ?? null };
  });

  // Navigeert de gebruiker zelf in de preview, dan volgt de pagina-lijst. Routes vlak na onze eigen sprong (of tijdens het
  // op de achtergrond vastleggen van schermafbeeldingen) zijn geen keuze van de gebruiker.
  useEffect(
    () =>
      usePreview.subscribe((st, prev) => {
        if (st.routeSeq === prev.routeSeq) return;
        const { nodes: ns, cls } = followRef.current;
        if (!ns || !st.route || st.crawling || Date.now() - st.navAt < 2500) return;
        const page = pageForRoute(ns, st.route);
        if (page && page.class !== cls)
          setScreen({ class: page.class, file: page.file, line: page.line, route: page.previewRoute ?? page.route });
      }),
    [],
  );

  /** Vak gewijzigd: laat de widget inspector zoeken welke widgets erin staan (alleen in inspect-modus; anders blijft het bij vak + screenshot). */
  const changePick = (box: PickBox | null, projectId: string, single = false) => {
    const seq = ++selectSeq.current;
    pickSingle.current = single;
    setPick(box);
    setInfo(null);
    void api.chatSetSelection(projectId, []).catch(() => undefined);
    if (!box || !inspect) {
      setSelecting(false);
      return;
    }
    setSelecting(true);
    api
      .previewSelect(projectId, [box.x, box.y, box.w, box.h], single)
      .then((r) => {
        if (seq !== selectSeq.current) return;
        setInfo(r);
        void api.chatSetSelection(projectId, rangesOf(r.selection)).catch(() => undefined);
      })
      // Mislukt het, dan gebruiken we stilletjes de eerdere methode (vak + screenshot), zonder foutmelding.
      .catch(() => undefined)
      .finally(() => seq === selectSeq.current && setSelecting(false));
  };
  const openChat = () => {
    if (chatHidden) chatRef.current?.expand();
    setTimeout(() => document.querySelector<HTMLTextAreaElement>("[data-chat-input]")?.focus(), 80);
  };
  const { spaceHeld } = useCursorShortcuts({
    enabled: true,
    appEditing: () => usePreview.getState().appEditing,
    setMode: setCursor,
    onEscape: () => changePick(null, id),
  });

  // Na een wijziging van de AI: de selectie opnieuw koppelen (regels verschuiven); is het element weg, dan netjes wissen.
  const chatRunning = useChat((s) => s.byProject[id]?.running ?? false);
  const wasRunning = useRef(false);
  const relinkSeq = useRef(0);
  useEffect(() => {
    const was = wasRunning.current;
    wasRunning.current = chatRunning;
    if (!was || chatRunning || !pick || !info || !inspect) return;
    const mine = ++relinkSeq.current;
    const sel = info.selection;
    const attempt = async (n: number): Promise<void> => {
      if (mine !== relinkSeq.current) return;
      try {
        const r = await api.previewSelect(id, [pick.x, pick.y, pick.w, pick.h], pickSingle.current);
        if (mine !== relinkSeq.current) return;
        const same = r.selection.targets.filter((t) => sel.targets.some((o) => o.widget === t.widget && (o.text ?? "") === (t.text ?? "")));
        if (same.length === 0 && r.selection.targets.length > 0 && sel.targets.length > 0) {
          toast(t("preview.pick.gone"));
          changePick(null, id);
          return;
        }
        setInfo(r);
        void api.chatSetSelection(id, rangesOf(r.selection)).catch(() => undefined);
      } catch {
        if (n < 2) {
          await new Promise((res) => setTimeout(res, 1500));
          return attempt(n + 1);
        }
        toast(t("preview.pick.gone"));
        changePick(null, id);
      }
    };
    setTimeout(() => void attempt(0), 1500);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [chatRunning]);
  const [publishTab, setPublishTab] = useState<PublishTab>("checklist");
  const [jump, setJump] = useState<JumpTarget | null>(null);
  const checklist = useChecklist(id);
  const evalDone = checklist.data?.done ?? 0;
  const evalTotal = checklist.data?.total ?? 9;
  const canPublish = checklist.data?.canPublish ?? false;

  const treeRef = usePanelRef();
  const chatRef = usePanelRef();
  const [menuHidden, setMenuHidden] = useState(false);
  const [treeHidden, setTreeHidden] = useState(false);
  const [chatHidden, setChatHidden] = useState(false);
  const layout = useDefaultLayout({ id: "studio-screens-layout", storage: safeStorage() });

  // De preview draait zolang je in dit project bent (ook als je even een andere pagina opent) en stopt als je het verlaat.
  useEffect(
    () => () => {
      void api.previewStop().catch(() => undefined);
    },
    [id],
  );

  // Bijhouden wanneer het project voor het laatst is geopend.
  useEffect(() => {
    if (id) void api.projectOpen(id).catch(() => undefined);
  }, [id]);

  // Springen naar een kaart (Integraties) of een kopje/veld (Geheimen): vanuit de checklist, een knop of een verzoek van Claude.
  const jumpTo = (kind: "integrations" | "secrets", integration: string, field?: string) => {
    setJump({ integration, field, nonce: Date.now() });
    setSection(kind);
  };
  useEffect(() => {
    // Claude kan de gebruiker vragen een geheim in te vullen (MCP-tool); Claude ziet de waarde nooit.
    const un = onEvent<{ projectId: string; integration: string; field: string; integrationOn: boolean }>(
      "open-secret",
      (e) => {
        if (e.projectId === id) {
          setJump({ integration: e.integration, field: e.integrationOn ? e.field : undefined, nonce: Date.now() });
          setSection(e.integrationOn ? "secrets" : "integrations");
        }
      },
    );
    return () => void un.then((f) => f());
  }, [id]);
  // Vraagt de gebruiker in de chat om een aankoop of abonnement (of Claude opent de pagina met een voorstel), dan gaan we naar Aankopen.
  useEffect(() => {
    const un = onEvent<{ projectId: string }>("open-purchases", (e) => {
      if (e.projectId === id) {
        void qc.invalidateQueries({ queryKey: ["purchases", id] });
        setSection("purchases");
      }
    });
    return () => void un.then((f) => f());
  }, [id, qc]);
  /** Bestemmingen uit de checklist: `secrets:<id>`, `integrations:<id>`, `leaks` of een gewone sectie. */
  const goto = (dest: string) => {
    if (dest.startsWith("secrets:")) return jumpTo("secrets", dest.slice(8));
    if (dest.startsWith("integrations:")) return jumpTo("integrations", dest.slice(13));
    if (dest === "leaks") return jumpTo("secrets", "leaks");
    setSection(dest === "preview" ? "screens" : (dest as SectionId));
  };

  if (project.isPending) {
    return (
      <div className="grid h-full place-items-center">
        <Spinner className="size-6" label={t("common.loading")} />
      </div>
    );
  }
  if (project.isError) {
    const f = friendlyError(project.error, t);
    return (
      <div className="grid h-full place-items-center">
        <EmptyState
          icon={FolderSearch}
          title={t("workspace.notFound.title")}
          body={`${t("workspace.notFound.body")} ${f.fix}`}
          action={
            <Button asChild>
              <Link to="/">{t("common.back")}</Link>
            </Button>
          }
        />
      </div>
    );
  }

  const p = project.data;
  const onScreens = section === "screens";
  // Wat de gebruiker nu bekijkt gaat automatisch mee naar Claude (een gekozen scherm gaat voor het menu).
  const elementLabel = (sel: Selection) => {
    const m = summarize(sel);
    if (m.kind === "many") return t("preview.pick.many", { count: m.count, screen: m.screen ?? "" });
    return t(m.text ? "preview.pick.oneText" : "preview.pick.one", {
      kind: t(`preview.pick.kinds.${m.element}`, { widget: m.widget }),
      text: m.text,
      screen: m.screen ?? "",
    });
  };
  const allPages = (nodes ?? []).map((n) => n.class);
  const scoped = scope && !pick ? scopePages(scope, allPages) : [];
  const scopeLabel = !scope
    ? ""
    : scope.kind === "app"
      ? t("scope.chipApp")
      : scope.kind === "folder"
        ? t("scope.chipFolder", { name: scope.name, count: scoped.length })
        : t("scope.chipPages", { count: scoped.length });
  const context: ChatContext | null =
    scope && !pick && !contextOff
      ? {
          kind: "scope",
          label: scopeLabel,
          prompt:
            scope.kind === "app"
              ? `The user selected the WHOLE APP (${scoped.length} screens). Use the screen index, the code index, the project memory and the shared layer (lib/core/) as your map; do not read every file, open only what you need.`
              : `The user selected ${scoped.length} screens: ${scoped.join(", ")}. Only change those screens (and the shared layer if that is the better place).`,
        }
      : contextOff || !screen
      ? null
      : pick
        ? {
            kind: "element",
            label:
              info && info.selection.targets.length > 0
                ? elementLabel(info.selection)
                : t("chat.context.element", { name: screen.class }),
            prompt:
              info && info.selection.targets.length > 0
                ? info.prompt
                : `The user drew a box on the live preview of the screen "${screen.class}" (${screen.file}): left ${pick.x}%, top ${pick.y}%, width ${pick.w}%, height ${pick.h}% of the phone screen. Only change what lies inside that box. First call preview_screenshot with region {"x":${pick.x},"y":${pick.y},"width":${pick.w},"height":${pick.h}} to see the whole screen and the boxed part, and work out which widgets are in the box. Leave everything outside the box exactly as it is, including layout and spacing around it. If the request cannot be done without touching things outside the box, do not do it: say what would have to change and ask the user to draw a bigger box or select the whole page.`,
          }
        : {
            kind: "page",
            label: t("chat.context.screen", { name: screen.class }),
            prompt: `The user selected the screen "${screen.class}" (${screen.file}). "This screen" means that one, as a whole.`,
          };
  const toggle = (ref: typeof treeRef, hidden: boolean) => (hidden ? ref.current?.expand() : ref.current?.collapse());

  return (
    <div className="flex h-full flex-col">
      <BuildBanner projectId={p.id} />
      {/* ── bovenbalk ── */}
      <header className="bg-background flex h-14 shrink-0 items-center gap-2 border-b px-3">
        <Button asChild variant="ghost" size="icon" aria-label={t("common.back")} title={t("common.back")}>
          <Link to="/">
            <ArrowLeft />
          </Link>
        </Button>
        <Logo className="hidden sm:block" />
        <h1 className="t-heading max-w-[28ch] truncate">{p.name}</h1>
        <StatusBadge tone={STATUS_TONE[p.status]} className="hidden md:inline-flex">
          {t(`status.${p.status}`)}
        </StatusBadge>

        <div className="flex-1" />

        <div className="hidden items-center gap-1 lg:flex">
          <div role="radiogroup" aria-label={t("workspace.device.label")} className="bg-muted inline-flex rounded-lg p-0.5">
            {(["phone", "tablet"] as const).map((k) => (
              <button
                key={k}
                type="button"
                role="radio"
                aria-checked={deviceKind === k}
                onClick={() => setDevice(deviceOf(k, landscape))}
                className={cn(
                  "t-small h-7 rounded-md px-2.5 font-medium transition-colors duration-[var(--dur)]",
                  deviceKind === k ? "bg-card text-foreground shadow-soft" : "text-muted-foreground hover:text-foreground",
                )}
              >
                {t(`workspace.device.${k}`)}
              </button>
            ))}
          </div>
          <Button
            variant="ghost"
            size="icon"
            aria-pressed={landscape}
            aria-label={t("workspace.device.landscapeToggle")}
            title={t("workspace.device.landscapeToggle")}
            onClick={() => setDevice(deviceOf(deviceKind, !landscape))}
          >
            <RotateCw className={cn(landscape && "text-primary")} />
          </Button>
        </div>
        <Button
          variant="ghost"
          size="icon"
          aria-pressed={previewDark}
          aria-label={t("workspace.previewTheme")}
          title={t("workspace.previewTheme")}
          onClick={() => setPreviewDark((d) => !d)}
        >
          {previewDark ? <Moon /> : <Sun />}
        </Button>

        <span className="text-muted-foreground t-small hidden px-1 tabular-nums sm:inline">v{p.version}</span>

        <Tooltip>
          <TooltipTrigger asChild>
            <span tabIndex={canPublish ? -1 : 0} className="inline-flex rounded-lg" aria-describedby="publish-hint">
              <Button
                disabled={!canPublish}
                className="gap-3 rounded-lg"
                onClick={() => {
                  setSection("publish");
                  setPublishTab("release");
                }}
              >
                <Sparkles /> {t("workspace.publish")}
                <span className="flex items-center gap-1.5" aria-hidden>
                  <Progress
                    value={(evalDone / Math.max(1, evalTotal)) * 100}
                    className="bg-primary-foreground/30 h-1.5 w-10"
                  />
                  <span className="t-small tabular-nums">
                    {t("workspace.publishProgress", { done: evalDone, total: evalTotal })}
                  </span>
                </span>
              </Button>
            </span>
          </TooltipTrigger>
          <TooltipContent id="publish-hint">
            {canPublish ? t("sec.publish.allGreen") : t("workspace.publishHint", { done: evalDone, total: evalTotal })}
          </TooltipContent>
        </Tooltip>

        <div className="bg-border mx-1 h-5 w-px" aria-hidden />
        <Button
          variant="ghost"
          size="icon"
          aria-pressed={!menuHidden}
          aria-label={t(menuHidden ? "workspace.panels.showMenu" : "workspace.panels.hideMenu")}
          title={t(menuHidden ? "workspace.panels.showMenu" : "workspace.panels.hideMenu")}
          onClick={() => setMenuHidden((h) => !h)}
        >
          <PanelLeft />
        </Button>
        {onScreens && (
          <>
            <Button
              variant="ghost"
              size="icon"
              aria-pressed={!treeHidden}
              aria-label={t(treeHidden ? "sec.screens.tree.show" : "sec.screens.tree.hide")}
              title={t(treeHidden ? "sec.screens.tree.show" : "sec.screens.tree.hide")}
              onClick={() => toggle(treeRef, treeHidden)}
            >
              <ListTree />
            </Button>
            <Button
              variant="ghost"
              size="icon"
              aria-pressed={!chatHidden}
              aria-label={t(chatHidden ? "workspace.panels.showRight" : "workspace.panels.hideRight")}
              title={t(chatHidden ? "workspace.panels.showRight" : "workspace.panels.hideRight")}
              onClick={() => toggle(chatRef, chatHidden)}
            >
              <PanelRight />
            </Button>
          </>
        )}
        <Button asChild variant="ghost" size="icon" aria-label={t("settings.title")} title={t("settings.title")}>
          <Link to="/settings">
            <Settings />
          </Link>
        </Button>
      </header>

      {/* ── werkruimte: menu | (alleen bij Schermen: pagina-boom | preview | chat) of een volledige pagina ── */}
      <div className="flex min-h-0 flex-1">
        <Pane
          className={cn("bg-sidebar w-56 shrink-0 border-r", menuHidden && "hidden")}
          inert={menuHidden}
          aria-hidden={menuHidden}
        >
          <nav aria-label={t("workspace.menuLabel")} className="flex flex-col gap-0.5 p-2">
            {SECTIONS.map(({ id: sid, icon: Icon }) => (
              <button
                key={sid}
                type="button"
                aria-current={section === sid ? "page" : undefined}
                onClick={() => {
                  setSection(sid);
                  setContextOff(false);
                }}
                className={cn(
                  "t-body flex items-center gap-2.5 rounded-lg px-3 py-2 text-left font-medium transition-colors duration-[var(--dur)]",
                  section === sid
                    ? "bg-accent text-accent-foreground"
                    : "text-muted-foreground hover:bg-muted hover:text-foreground",
                )}
              >
                <Icon className="size-4 shrink-0" />
                <span className="truncate">{t(`workspace.sections.${sid}.name`)}</span>
              </button>
            ))}
          </nav>
        </Pane>

        {onScreens ? (
          <Group
            orientation="horizontal"
            className="min-h-0 min-w-0 flex-1"
            defaultLayout={layout.defaultLayout}
            onLayoutChanged={layout.onLayoutChanged}
          >
            <Panel
              id="tree"
              panelRef={treeRef}
              defaultSize="22%"
              minSize="15%"
              maxSize="35%"
              collapsible
              collapsedSize={0}
              onResize={(s) => setTreeHidden(s.asPercentage === 0)}
            >
              <Pane className="h-full border-r" aria-label={t("sec.screens.tree.title")} inert={treeHidden}>
                <ScreensTree
                  key={p.id}
                  projectId={p.id}
                  selected={screen?.class ?? null}
                  onSelect={(sc) => {
                    setScreen(sc);
                    changePick(null, p.id);
                    setContextOff(false);
                  }}
                  scope={scope}
                  onScope={(sc) => {
                    setScope(sc);
                    if (sc) {
                      changePick(null, p.id);
                      setContextOff(false);
                    }
                  }}
                />
              </Pane>
            </Panel>
            <ResizeHandle />

            <Panel id="preview" minSize="25%">
              <section aria-label={t("workspace.previewLabel")} className="relative h-full">
                {scope && !pick && (
                  <div className="bg-background absolute inset-0 z-20">
                    <PagesGrid
                      projectId={p.id}
                      pages={scoped}
                      changed={lastScope?.scope?.changed ?? []}
                      working={lastScope?.status === "running" ? (lastScope.scope?.current ?? null) : null}
                      refreshKey={lastScope?.scope?.finished ? 1 : 0}
                      onOpen={(c) => {
                        const n = (nodes ?? []).find((x) => x.class === c);
                        if (!n) return;
                        setScope(null);
                        setScreen({ class: n.class, file: n.file, line: n.line, route: n.previewRoute ?? n.route });
                        changePick(null, p.id);
                      }}
                    />
                  </div>
                )}
                <PreviewPanel
                  projectId={p.id}
                  device={device}
                  dark={previewDark}
                  screen={screen}
                  nodes={nodes}
                  onTestrun={() => {
                    setSection("publish");
                    setPublishTab("test");
                    void runTest(p.id, checklist.refetch).catch((e) => toastError(e, t));
                  }}
                  pick={screen ? pick : null}
                  selection={info?.selection ?? null}
                  selecting={selecting}
                  onPick={(pt, opts) => {
                    changePick(pt, p.id, !!opts?.single);
                    if (pt) setContextOff(false);
                  }}
                  mode={spaceHeld ? "operate" : cursor}
                  cursor={cursor}
                  onCursor={setCursor}
                  onOpenChat={openChat}
                />
              </section>
            </Panel>
            <ResizeHandle />

            <Panel
              id="chat"
              panelRef={chatRef}
              defaultSize="30%"
              minSize="22%"
              maxSize="50%"
              collapsible
              collapsedSize={0}
              onResize={(s) => setChatHidden(s.asPercentage === 0)}
            >
              <Pane className="h-full border-l" aria-label={t("workspace.chatLabel")} inert={chatHidden}>
                <ChatPanel
                  projectId={p.id}
                  context={context}
                  suggestions={scope ? (t("scope.suggestions", { returnObjects: true }) as string[]) : undefined}
                  onDismissContext={() => (scope ? setScope(null) : pick ? changePick(null, p.id) : setContextOff(true))}
                  onScopeSend={(text) => {
                    if (!scope || pick || contextOff) return false;
                    const refs = scoped.flatMap((c) => {
                      const n = (nodes ?? []).find((x) => x.class === c);
                      return n ? [{ class: n.class, file: n.file }] : [];
                    });
                    if (refs.length < 3) return false; // een of twee pagina's: gewoon één run met dat bereik als context
                    void useTasks
                      .getState()
                      .startScope({ projectId: p.id, title: t("scope.taskTitle", { scope: scopeLabel }), text, language: i18n.language.slice(0, 2), pages: refs, scopeLabel })
                      .catch((e) => toastError(e, t));
                    return true;
                  }}
                />
              </Pane>
            </Panel>
          </Group>
        ) : (
          <section
            aria-label={t(`workspace.sections.${section}.name`)}
            className="bg-background min-w-0 flex-1 overflow-y-auto"
          >
            {section === "theme" && (
              <div className="mx-auto max-w-2xl p-6">
                <h2 className="t-heading mb-1">{t("workspace.sections.theme.name")}</h2>
                <p className="t-body text-muted-foreground mb-5">{t("workspace.sections.theme.desc")}</p>
                <ThemePanel projectId={p.id} />
              </div>
            )}
            {section === "data" && <DataView projectId={p.id} />}
            {section === "assets" && <AssetsView projectId={p.id} />}
            {section === "settings" && <SettingsView project={p} />}
            {section === "versions" && <VersionsView project={p} />}
            {section === "integrations" && (
              <IntegrationsView
                projectId={p.id}
                target={jump}
                onAddSecrets={(t2) => jumpTo("secrets", t2.integration, t2.field)}
              />
            )}
            {section === "secrets" && (
              <SecretsView projectId={p.id} target={jump} onGoIntegrations={() => setSection("integrations")} />
            )}
            {section === "purchases" && <PurchasesPage project={p} goto={goto} />}
            {section === "publish" && <PublishView project={p} tab={publishTab} onTab={setPublishTab} goto={goto} />}
          </section>
        )}
      </div>
      <AutoRetest projectId={p.id} />
      <TaskTray projectId={p.id} />
    </div>
  );
}

function ResizeHandle() {
  return (
    <Separator className="bg-border data-[separator=hover]:bg-primary/60 data-[separator=active]:bg-primary focus-visible:bg-primary relative w-px transition-colors duration-[var(--dur)] outline-none after:absolute after:-inset-x-1 after:inset-y-0 focus-visible:w-0.5" />
  );
}
