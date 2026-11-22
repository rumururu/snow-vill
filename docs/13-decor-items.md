---
slug: decor-items
status: implemented
---
# 13. Decoration items (꾸미기 아이템)

Owner decision 2026-11-22: "꾸미기" must do something in a free (6-house, unexpanded) village, not only path styles. The owner places decoration items from a palette.

## What the owner can do
- In the existing look editor ("🎨 꾸미기"), below the path-style row, a horizontally scrollable **item palette** shows every item with its sprite thumbnail and name.
- Tapping an item adds one to the village at the nearest free valid spot around the village centre of the owner's open area (district 0 for a free village); it is selected and gets the same drag handle the movable decorations already have.
- A placed item can be dragged (same rules and visuals as moved decorations) and removed (selected item → small "✕ 빼기" button, or a remove control on its handle).
- "장식 처음 자리로" also removes all placed items. Cancel discards, Save stores everything with the path style in one call.
- Limit: **12 items per village** (free or expanded). When the limit is reached the palette is disabled with a short note.
- Items work in every village, including free ones. Residents and visitors see them; only the owner edits (same rule as path/decor).

## Items (existing sprites only; no new art in this step)
| kind | sprite | 한국어 |
|---|---|---|
| lamp | prop_lamp | 가로등 |
| bench | prop_bench | 벤치 |
| sled | decor_sled | 썰매 |
| snowman_lantern | prop_snowman_lantern | 눈사람 등불 |
| bush | prop_bush | 덤불 |
| signpost | prop_signpost | 이정표 |
| fir | prop_fir_small | 작은 전나무 |
| pines | prop_pines | 전나무 덤불 |
| rock | prop_rock | 바위 |

Names are localized in all 10 languages like the other strings (ko, en, ja, zh, es, fr, de, pt, ru, id).

## Data
- New column `snowvill_villages.items jsonb not null default '[]'` — an array of `{ "k": <kind>, "at": [i, j] }` in ground tiles (same coordinates as `decor`), at most 12 entries, kinds from the table above, |i|,|j| ≤ 40.
- Item ids on the client are `item-<index>` (index in the array); they are not stored.
- `snowvill_set_look` gains `p_items jsonb` (new migration; keep the old signature working by giving it a default of `null` = keep current items). Validation function `snowvill_valid_items(jsonb)`.
- Every place that returns `decor` (village fetch functions in the migrations) also returns `items`.
- Placement validity uses the same clearances as moved decorations (`decorSpotOk` in `src/lib/map.ts`: not on lots, paths, other decorations/items, the tree/cathedral, inside the land rim) and the item must be inside an **open** district or the plaza area when shown.
- Local/simulated villages keep items in the store like `decor`.

## App parity
The Flutter app (`mobile/`) shows items on its map and has the same palette in its look editor, with the same rules and limit, reading/writing the same server fields.

## Out of scope here
New item art (the snowman redraw is separate), paid items, per-item colours.
