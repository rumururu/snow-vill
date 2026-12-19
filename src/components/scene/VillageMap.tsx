"use client";

/**
 * Interactive village map: VillageMapArt + an aligned hit layer (same viewBox) with one button per
 * lot or house, plus pan (drag), zoom (wheel, pinch, buttons) and "fit". A drag never triggers a tap.
 */
import { useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore } from "react";
import { useT } from "@/lib/i18n/I18nProvider";
import { areaOutline, decorSpotOk, districtName, DISTRICTS, draggables, fullView, groundAt, HOUSE_TILES, houseStyleLabel, houseView, itemZ, LOTS, project, spriteHull, tileDiamond, visibleLots, type Point, clampToLand } from "@/lib/map";
import { districtState, houseAt, itemIndex, seatAt, snowmanStage, type DecorSpots, type PathStyle, type Village, type VillageItem } from "@/lib/village";
import { defaultView, SNOWMAN_AT, VillageMapArt } from "./VillageMapArt";
import { MapEvents } from "./MapEvents";
import { Snowfall } from "./Snowfall";

interface Props {
  village: Village;
  myHouseId?: string | null;
  /** Houses blocked in this browser: no name tag. */
  blocked?: string[];
  igniteSlot?: number | null;
  /** Houses that moved in since this visitor last looked (glow for a while). */
  freshIds?: string[];
  onSelectSlot?: (slot: number, trigger: Element) => void;
  /** Tap on a closed district (or the closed half of one): offer to open it. */
  onSelectDistrict?: (district: number, trigger: Element) => void;
  className?: string;
  /** Fill the parent's height (village screen); otherwise keep the village's own aspect ratio. */
  fill?: boolean;
  /**
   * Edit mode (village owner): the draft look is drawn, every movable decoration gets a drag handle, and
   * lots / districts are not tappable. A drop on a spot that breaks the placement rule snaps back.
   */
  edit?: {
    pathStyle: PathStyle;
    decor: DecorSpots;
    /** Placed items (ids `item-<index>`): dragged like decorations; the selected one shows a remove button. */
    items?: VillageItem[];
    selected?: string | null;
    onMove: (id: string, at: [number, number]) => void;
    onSelect?: (id: string) => void;
    onRemove?: (id: string) => void;
  };
  /** Tap on the village snowman (shown when set). */
  onSelectSnowman?: (trigger: Element) => void;
  /** Replays the roll animation when it changes. */
  snowmanRollKey?: number;
  /** Filled with a function that knocks on a house (for the house sheet button). */
  knockRef?: React.RefObject<((slot: number) => void) | null>;
  /** Today's date for the seasonal buttons (tests); the viewer's clock otherwise. */
  today?: Date;
  /** Event buttons (snow, night, seasonal). Off for the read-only maps. */
  events?: boolean;
  /** First-visit guide: a glowing ring around this lot's house (tap it to open the frame); null = none. */
  coachSlot?: number | null;
}

const NIGHT_KEY = "snow-village:night:v1";
const noopSub = () => () => {};
function readNight(): boolean {
  try {
    return localStorage.getItem(NIGHT_KEY) === "1";
  } catch {
    return false;
  }
}

type View = [number, number, number, number];
const pts = (p: Point[]) => p.map((q) => `${q.x.toFixed(1)},${q.y.toFixed(1)}`).join(" ");

const giftLabel = (name: string, n: number) => (n === 0 ? name : `${name} 🎁${n > 1 ? n : ""}`);

export function VillageMap({ village, myHouseId, blocked, igniteSlot = null, freshIds, onSelectSlot, onSelectDistrict, className, fill = false, edit, onSelectSnowman, snowmanRollKey, knockRef, today, events = false, coachSlot = null }: Props) {
  const t = useT();
  // ---- event buttons (MapEvents) ----
  // Deep night: remembered per browser; the static page renders evening and switches once it runs in the browser.
  const storedNight = useSyncExternalStore(noopSub, readNight, () => false);
  const [nightChoice, setNightChoice] = useState<boolean | null>(null);
  const night = nightChoice ?? storedNight;
  const toggleNight = () => {
    try {
      localStorage.setItem(NIGHT_KEY, night ? "0" : "1");
    } catch {
      /* not remembered */
    }
    setNightChoice(!night);
  };
  const ownKnock = useRef<((slot: number) => void) | null>(null);
  const knocker = knockRef ?? ownKnock;
  const base = useMemo(() => defaultView(village.openHalves), [village.openHalves]);
  // Container aspect (h / w), measured; the camera grows the short side so the map fills the box.
  const [aspect, setAspect] = useState<number | null>(null);
  const [boxWidth, setBoxWidth] = useState(390);
  const fit = useMemo<View>(() => {
    if (!fill || !aspect) return base;
    const [x, y, w, h] = base;
    // Fill the box; never show more than ~19 tiles across, so houses stay readable on a phone (pan for the rest).
    const MAX_W = 1900;
    let nw = aspect > h / w ? Math.max(w * 0.92, h / aspect) : h / aspect;
    nw = Math.min(nw, MAX_W);
    const nh = nw * aspect;
    return clampToLand([x + (w - nw) / 2, y + (h - nh) / 2, nw, nh]);
  }, [base, aspect, fill]);
  const [view, setView] = useState<View>(fit);
  // Re-fit when the village grows (new lots appear): reset during render, not in an effect.
  const [fitFor, setFitFor] = useState(fit);
  if (fitFor !== fit) {
    setFitFor(fit);
    setView(fit);
  }
  const wrap = useRef<HTMLDivElement>(null);
  const drag = useRef<{ id: number; x: number; y: number; moved: boolean; view: View } | null>(null);
  const pinch = useRef<Map<number, { x: number; y: number }>>(new Map());
  const pinchStart = useRef<{ dist: number; view: View } | null>(null);
  const suppressClick = useRef(false);
  const hitSvg = useRef<SVGSVGElement>(null);
  // Decoration being dragged (edit mode): where it is now and whether it may stay there.
  const [moving, setMoving] = useState<{ id: string; pointer: number; z: number; at: [number, number]; ok: boolean } | null>(null);

  useEffect(() => {
    const el = wrap.current;
    if (!fill || !el || typeof ResizeObserver === "undefined") return;
    const ro = new ResizeObserver(([e]) => {
      const { width, height } = e.contentRect;
      if (width > 0 && height > 0) {
        setAspect(Math.round((height / width) * 100) / 100);
        setBoxWidth(width);
      }
    });
    ro.observe(el);
    return () => ro.disconnect();
  }, [fill]);

  const clampView = useCallback(
    (v: View): View => {
      // Zoom in to 30% of the fit; zoom out / pan far enough to see every district (to pick one to open).
      const all = fullView();
      const minW = fit[2] * 0.3;
      const maxW = Math.max(fit[2] * 1.2, all[2] * 1.05, (all[3] * 1.05 * fit[2]) / fit[3]);
      const w = Math.min(maxW, Math.max(minW, v[2]));
      const h = (w / fit[2]) * fit[3];
      const bx0 = Math.min(fit[0], all[0]);
      const bx1 = Math.max(fit[0] + fit[2], all[0] + all[2]);
      const by0 = Math.min(fit[1], all[1]);
      const by1 = Math.max(fit[1] + fit[3], all[1] + all[3]);
      const cx = Math.min(bx1, Math.max(bx0, v[0] + v[2] / 2));
      const cy = Math.min(by1, Math.max(by0, v[1] + v[3] / 2));
      return [cx - w / 2, cy - h / 2, w, h];
    },
    [fit],
  );

  const zoomBy = useCallback(
    (factor: number, at?: { fx: number; fy: number }) =>
      setView((v) => {
        const fx = at?.fx ?? 0.5;
        const fy = at?.fy ?? 0.5;
        const w = v[2] / factor;
        const h = v[3] / factor;
        return clampView([v[0] + (v[2] - w) * fx, v[1] + (v[3] - h) * fy, w, h]);
      }),
    [clampView],
  );

  // Wheel zoom needs a non-passive listener.
  useEffect(() => {
    const el = wrap.current;
    if (!el) return;
    const onWheel = (e: WheelEvent) => {
      if (!e.ctrlKey && Math.abs(e.deltaY) < 1) return;
      e.preventDefault();
      const r = el.getBoundingClientRect();
      zoomBy(e.deltaY < 0 ? 1.15 : 1 / 1.15, { fx: (e.clientX - r.left) / r.width, fy: (e.clientY - r.top) / r.height });
    };
    el.addEventListener("wheel", onWheel, { passive: false });
    return () => el.removeEventListener("wheel", onWheel);
  }, [zoomBy]);

  const onPointerDown = (e: React.PointerEvent) => {
    pinch.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    if (pinch.current.size === 2) {
      const [a, b] = [...pinch.current.values()];
      pinchStart.current = { dist: Math.hypot(a.x - b.x, a.y - b.y), view };
      drag.current = null;
      return;
    }
    drag.current = { id: e.pointerId, x: e.clientX, y: e.clientY, moved: false, view };
  };
  const onPointerMove = (e: React.PointerEvent) => {
    if (!pinch.current.has(e.pointerId)) return;
    pinch.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    const el = wrap.current;
    if (!el) return;
    const r = el.getBoundingClientRect();
    if (pinch.current.size === 2 && pinchStart.current) {
      const [a, b] = [...pinch.current.values()];
      const f = Math.hypot(a.x - b.x, a.y - b.y) / Math.max(1, pinchStart.current.dist);
      const v0 = pinchStart.current.view;
      const w = v0[2] / f;
      const h = v0[3] / f;
      setView(clampView([v0[0] + (v0[2] - w) / 2, v0[1] + (v0[3] - h) / 2, w, h]));
      suppressClick.current = true;
      return;
    }
    const d = drag.current;
    if (!d || d.id !== e.pointerId) return;
    const dx = e.clientX - d.x;
    const dy = e.clientY - d.y;
    if (!d.moved && Math.hypot(dx, dy) < 6) return;
    d.moved = true;
    suppressClick.current = true;
    const s = d.view[2] / r.width;
    setView(clampView([d.view[0] - dx * s, d.view[1] - dy * s, d.view[2], d.view[3]]));
  };
  const onPointerUp = (e: React.PointerEvent) => {
    pinch.current.delete(e.pointerId);
    if (pinch.current.size < 2) pinchStart.current = null;
    if (drag.current?.id === e.pointerId) drag.current = null;
    // Clear after the click event that follows this pointerup.
    window.setTimeout(() => (suppressClick.current = false), 0);
  };

  const longPress = useRef<number | null>(null);
  const cancelLongPress = () => {
    if (longPress.current) window.clearTimeout(longPress.current);
    longPress.current = null;
  };
  /** Long-press (500 ms, no drag) on someone else's house: knock knock. The tap that follows is swallowed. */
  const startLongPress = (slot: number) => {
    cancelLongPress();
    longPress.current = window.setTimeout(() => {
      longPress.current = null;
      if (drag.current?.moved || pinch.current.size > 1) return;
      suppressClick.current = true;
      knocker.current?.(slot);
    }, 500);
  };

  const art = village.houses.map((h) => ({
    slot: h.slot,
    style: h.style,
    direction: h.direction,
    // A small 🎁 next to the name when neighbors left gifts (not counting blocked givers).
    name: blocked?.includes(h.id) ? "" : giftLabel(h.nickname, (h.gifts ?? []).filter((g) => !blocked?.includes(g.fromHouse)).length),
    mine: Boolean(myHouseId && h.id === myHouseId),
    fresh: Boolean(freshIds?.includes(h.id)),
  }));
  const lots = visibleLots(village);
  const interactive = Boolean(onSelectSlot) && !edit;
  const movingItem = moving ? itemIndex(moving.id) : -1;
  const look = edit
    ? {
        pathStyle: edit.pathStyle,
        decor: moving && movingItem < 0 ? { ...edit.decor, [moving.id]: moving.at } : edit.decor,
        items: (edit.items ?? []).map((it, n) => (n === movingItem && moving ? { ...it, at: moving.at } : it)),
      }
    : { pathStyle: village.pathStyle, decor: village.decor, items: village.items };
  const handles = edit ? draggables({ openHalves: village.openHalves, decor: look.decor, items: look.items }) : [];
  // Drag handle: a ring ≥ 28 px across on screen, a 44 px touch circle, whatever the zoom.
  const handleR = Math.max(30, (14 * view[2]) / boxWidth);
  const touchR = Math.max(34, (22 * view[2]) / boxWidth);

  /** Client point → ground tile at elevation z, through the hit layer's own transform. */
  const toGround = (clientX: number, clientY: number, z: number): [number, number] | null => {
    const svg = hitSvg.current;
    const m = svg?.getScreenCTM();
    if (!svg || !m) return null;
    const p = new DOMPoint(clientX, clientY).matrixTransform(m.inverse());
    return groundAt(p.x, p.y, z);
  };
  const decorOk = (id: string, at: [number, number]) => decorSpotOk({ openHalves: village.openHalves, decor: look.decor, items: look.items }, id, at);
  const itemName = (id: string) => {
    const it = look.items?.[itemIndex(id)];
    return it ? t(`item.${it.k}`) : id;
  };
  const zoomed = view[2] < fit[2] * 0.97;

  const select = (slot: number, el: Element) => {
    if (suppressClick.current) return;
    onSelectSlot?.(slot, el);
  };

  return (
    <div
      ref={wrap}
      className={`relative w-full touch-none select-none overflow-hidden ${className ?? ""}`}
      style={fill ? undefined : { aspectRatio: `${fit[2]} / ${fit[3]}` }}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerUp}
      onPointerCancel={onPointerUp}
    >
      <VillageMapArt
        openHalves={village.openHalves}
        houses={art}
        view={view}
        chipArea={fit}
        names
        igniteSlot={igniteSlot}
        pathStyle={look.pathStyle}
        decor={look.decor}
        items={look.items}
        seats={village.seats}
        deepNight={night}
        snowman={onSelectSnowman ? { stage: snowmanStage(village.snowman?.rolls ?? 0), rollKey: snowmanRollKey } : undefined}
        className="absolute inset-0 h-full w-full"
        title={t("map.title", { name: village.name, capacity: village.capacity, count: village.houses.length })}
      />
      <Snowfall />
      {edit && (
        <svg ref={hitSvg} viewBox={view.join(" ")} className="absolute inset-0 h-full w-full" role="group" aria-label={t("map.decorGroup")}>
          {handles.map((f) => {
            const c = project(f.at[0], f.at[1], f.z);
            const active = moving?.id === f.id;
            const bad = active && !moving.ok;
            const isItem = itemIndex(f.id) >= 0;
            const selected = isItem && edit.selected === f.id;
            return (
              <g key={f.id} data-decor={f.id} data-state={bad ? "blocked" : active ? "moving" : selected ? "selected" : "idle"}>
                <ellipse cx={c.x} cy={c.y} rx={handleR} ry={handleR / 2} fill={bad ? "#E0604A" : "#FFFFFF"} fillOpacity={bad ? 0.45 : 0.35}
                  stroke={bad ? "#C2412C" : "#5B4FA0"} strokeWidth={handleR * 0.09} strokeDasharray={active ? undefined : `${handleR * 0.18} ${handleR * 0.15}`} />
                <circle
                  cx={c.x}
                  cy={c.y}
                  r={touchR}
                  fill="transparent"
                  role="button"
                  aria-label={isItem ? t("map.moveItem", { name: itemName(f.id) }) : t("map.moveDecor", { id: f.id })}
                  className="cursor-grab touch-none outline-none"
                  onPointerDown={(e) => {
                    e.stopPropagation();
                    e.currentTarget.setPointerCapture?.(e.pointerId);
                    if (isItem) edit.onSelect?.(f.id);
                    setMoving({ id: f.id, pointer: e.pointerId, z: f.z, at: f.at, ok: true });
                  }}
                  onPointerMove={(e) => {
                    e.stopPropagation();
                    if (!moving || moving.pointer !== e.pointerId) return;
                    let at = toGround(e.clientX, e.clientY, moving.z);
                    let z = moving.z;
                    // An item stands on whatever ground it is over (plaza top or a clearing).
                    if (at && itemIndex(moving.id) >= 0 && itemZ(village.openHalves, at) !== z) {
                      z = itemZ(village.openHalves, at);
                      at = toGround(e.clientX, e.clientY, z);
                    }
                    if (at) setMoving({ ...moving, z, at, ok: decorOk(moving.id, at) });
                  }}
                  onPointerUp={(e) => {
                    e.stopPropagation();
                    if (moving && moving.pointer === e.pointerId && moving.ok) edit.onMove(moving.id, moving.at);
                    setMoving(null);
                  }}
                  onPointerCancel={() => setMoving(null)}
                />
                {selected && edit.onRemove && !active && (
                  <g
                    role="button"
                    tabIndex={0}
                    aria-label={t("map.removeItem", { name: itemName(f.id) })}
                    data-testid="item-remove-handle"
                    className="cursor-pointer outline-none"
                    onPointerDown={(e) => e.stopPropagation()}
                    onClick={() => edit.onRemove?.(f.id)}
                    onKeyDown={(e) => {
                      if (e.key === "Enter" || e.key === " ") {
                        e.preventDefault();
                        edit.onRemove?.(f.id);
                      }
                    }}
                  >
                    <circle cx={c.x + handleR * 1.15} cy={c.y - handleR * 0.6} r={handleR * 0.55} fill="#C2412C" stroke="#FFFFFF" strokeWidth={handleR * 0.08} />
                    <path
                      d={`M ${c.x + handleR * 0.93} ${c.y - handleR * 0.82} l ${handleR * 0.44} ${handleR * 0.44} m 0 ${-handleR * 0.44} l ${-handleR * 0.44} ${handleR * 0.44}`}
                      stroke="#FFFFFF"
                      strokeWidth={handleR * 0.1}
                      strokeLinecap="round"
                    />
                  </g>
                )}
              </g>
            );
          })}
        </svg>
      )}
      {interactive && (
        <svg viewBox={view.join(" ")} className="absolute inset-0 h-full w-full" aria-label={t("map.lotsGroup", { count: village.capacity })} role="group">
          {/* Closed districts (behind everything): tap to open one. */}
          {DISTRICTS.filter((d) => districtState(village.openHalves, d.index) === 0).map((d) => {
            const ring = areaOutline(d);
            return (
              <polygon
                key={`d${d.index}`}
                points={pts(ring)}
                role="button"
                tabIndex={0}
                aria-label={t("map.closedDistrict", { district: districtName(d.index, t.locale) })}
                data-district={d.index}
                data-state="closed"
                fill="transparent"
                className="cursor-pointer outline-none focus-visible:fill-white/20"
                onClick={(e) => !suppressClick.current && onSelectDistrict?.(d.index, e.currentTarget)}
                onKeyDown={(e) => {
                  if (e.key === "Enter" || e.key === " ") {
                    e.preventDefault();
                    onSelectDistrict?.(d.index, e.currentTarget);
                  }
                }}
              />
            );
          })}
          {/* Lots/houses back → front so the front one wins where shapes overlap. */}
          {[...lots, ...LOTS.filter((l) => l.half === 1 && districtState(village.openHalves, l.district) === 1)]
            .sort((a, b) => a.at[0] + a.at[1] - (b.at[0] + b.at[1]))
            .map((lot) => {
              const house = houseAt(village, lot.slot);
              const locked = !lots.includes(lot);
              const mine = Boolean(house && myHouseId && house.id === myHouseId);
              const shape = house
                ? (() => {
                    const v = houseView(house.style, house.direction);
                    return spriteHull(v.sprite, lot.at[0], lot.at[1], HOUSE_TILES, v.mirror, lot.z);
                  })()
                : tileDiamond(lot.at[0], lot.at[1], HOUSE_TILES * 0.9, lot.z);
              const label = house
                ? t(mine ? "map.houseMine" : "map.house", { n: lot.slot + 1, name: blocked?.includes(house.id) ? t("frame.blocked") : house.nickname, style: houseStyleLabel(house.style, t.locale) })
                : locked
                  ? t("map.lockedLot", { n: lot.slot + 1, district: districtName(lot.district, t.locale) })
                  : seatAt(village, lot.slot)
                    ? t("map.seatLot", { n: lot.slot + 1, name: seatAt(village, lot.slot)!.name })
                    : t("map.emptyLot", { n: lot.slot + 1 });
              return (
                <polygon
                  key={lot.slot}
                  points={pts(shape)}
                  role="button"
                  tabIndex={0}
                  aria-label={label}
                  data-slot={lot.slot}
                  data-state={house ? "occupied" : locked ? "locked" : "empty"}
                  fill="transparent"
                  className="cursor-pointer outline-none focus-visible:fill-white/25"
                  onPointerDown={house && !mine && !locked ? () => startLongPress(lot.slot) : undefined}
                  onPointerUp={cancelLongPress}
                  onPointerLeave={cancelLongPress}
                  onPointerCancel={cancelLongPress}
                  onContextMenu={house && !mine ? (e) => e.preventDefault() : undefined}
                  onClick={(e) => (locked ? !suppressClick.current && onSelectDistrict?.(lot.district, e.currentTarget) : select(lot.slot, e.currentTarget))}
                  onKeyDown={(e) => {
                    if (e.key === "Enter" || e.key === " ") {
                      e.preventDefault();
                      if (locked) onSelectDistrict?.(lot.district, e.currentTarget);
                      else onSelectSlot?.(lot.slot, e.currentTarget);
                    }
                  }}
                />
              );
            })}
          {coachSlot !== null && (() => {
            const lot = LOTS.find((l) => l.slot === coachSlot);
            const house = lot ? houseAt(village, lot.slot) : undefined;
            if (!lot || !house) return null;
            const v = houseView(house.style, house.direction);
            const hull = spriteHull(v.sprite, lot.at[0], lot.at[1], HOUSE_TILES, v.mirror, lot.z);
            const xs = hull.map((q) => q.x);
            const ys = hull.map((q) => q.y);
            const [x0, x1, y0, y1] = [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
            return (
              <ellipse
                data-testid="coach-house"
                cx={(x0 + x1) / 2}
                cy={(y0 + y1) / 2}
                rx={(x1 - x0) / 2 + 14}
                ry={(y1 - y0) / 2 + 14}
                fill="none"
                stroke="#E7B66B"
                strokeWidth={14}
                pointerEvents="none"
                className="sv-coach-house"
                style={{ filter: "drop-shadow(0 0 10px rgb(231 182 107 / 1))" }}
              />
            );
          })()}
          {onSelectSnowman && (() => {
            const c = project(SNOWMAN_AT[0], SNOWMAN_AT[1], SNOWMAN_AT[2]);
            return (
              <ellipse
                cx={c.x}
                cy={c.y - 58}
                rx={54}
                ry={74}
                role="button"
                tabIndex={0}
                aria-label={t("snowman.mapLabel", { count: village.snowman?.rolls ?? 0 })}
                data-testid="snowman"
                fill="transparent"
                className="cursor-pointer outline-none focus-visible:fill-white/25"
                onClick={(e) => !suppressClick.current && onSelectSnowman(e.currentTarget)}
                onKeyDown={(e) => {
                  if (e.key === "Enter" || e.key === " ") {
                    e.preventDefault();
                    onSelectSnowman(e.currentTarget);
                  }
                }}
              />
            );
          })()}
        </svg>
      )}
      <MapEvents village={village} view={view} buttons={events && !edit} night={night} onToggleNight={toggleNight} knockRef={knocker} today={today} />
      <div className="absolute bottom-2 right-2 flex gap-1" onPointerDown={(e) => e.stopPropagation()}>
        <button type="button" aria-label={t("map.zoomIn")} className="grid h-11 w-11 place-items-center rounded-full bg-ivory/90 text-lg font-bold text-night shadow" onClick={() => zoomBy(1.35)}>
          +
        </button>
        <button type="button" aria-label={t("map.zoomOut")} className="grid h-11 w-11 place-items-center rounded-full bg-ivory/90 text-lg font-bold text-night shadow" onClick={() => zoomBy(1 / 1.35)}>
          −
        </button>
        {zoomed && (
          <button type="button" className="h-11 rounded-full bg-ivory/90 px-3 text-sm font-semibold text-night shadow" onClick={() => setView(fit)}>
            {t("map.fit")}
          </button>
        )}
      </div>
    </div>
  );
}
