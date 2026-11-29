# M1-B — Timber Haven Professional Polish (results)

**Author:** Claude · **Date:** 2026-11-29 · **Branch:** `art/claude-premium-makeover`
**Dev place:** `103379930563763` / universe `10777797608` (private). **Production `73142469975141` was not opened, edited or published.**
**Baseline:** implementation `c3a3464`, private **v121** (M1-A). **Result:** private **v132** (saved 2026-11-29, notes "M1-B Timber Haven polish (BladeHavenPolish=m1b)").
**Switch:** `Workspace.BladeHavenPolish = "m1b"` (server start). Clear it and restart to get the M1-A look back; `BladeStyleA = "m1a"` and `BladeHavenMakeover = "m1"` are unchanged.
**Implementation commit:** `5692bed` (full: see `git log`; branch `art/claude-premium-makeover`).

No gameplay progression, reward formula, inventory or DataStore format was changed. Trading and paid gifting stay off (`M7Flags` `TradeExecution=false`, `PaidGifting=false`). Every test ran on the isolated QA profile (`BladeForestQAProfile`, namespace `BF_QA1_`), which was cleared before the save.

---

## 1. Defects found and how they were fixed

| # | Defect (how it was found) | Fix | Where |
|---|---|---|---|
| 1 | **Critical, from M1-A:** 13 of 14 Style A tree templates kept the x/z offsets of the Blender layout, so their crowns were drawn up to ~140 studs away from their own hitboxes. Only `Grove_Common` lined up. Players saw crowns floating over trails, villages and off the plateau, while the choppable trees were invisible. Found by measuring crown-to-hitbox distance for all 1,200 trees in Play. | Each template's `WorldPivot` now sits on its trunk base. The base is the average of the mesh's lowest 4 % of vertices, read with `EditableMesh`. Re-measured: all 1,200 crowns are within 1.7 studs of their hitbox (that 1.7 is crown asymmetry). | `ServerStorage.StyleAAssets.Trees` (Studio asset bank) |
| 2 | **Log Market counter did nothing** (pre-existing since M4). The counter prompt is tagged `OpenPanel = "Market"`, but `ExtrasController` only opened the market for `"Sawmill"`. | `ExtrasController` accepts both names. This fix is not gated, because it is a bug fix. | `src/client/ExtrasController.client.luau` |
| 3 | The **Upgrades** list (7 cards) ran out of the panel and over the RollBar. | The list page is reparented into a transparent `ScrollingFrame` with a gold scrollbar. The page instance and its card bindings are untouched (UIController keeps a reference to it). | `HavenPolish` §1 |
| 4 | The panel overlapped the currency pill, Mastery bar and RollBar. On phones the expanded dock also sat over the panel. | The panel is fitted between the top HUD and the RollBar, and between the docks when there is room. On phones (viewport height < 500), a dock that overlaps the open panel folds away; its tab reopens it. | `HavenPolish` §1 |
| 5 | Floating **VIP / SAPLING** text in the middle of the view. This was your own overhead billboard. | Hidden on your own screen only. Other players' plates are limited to 60 studs. | `HavenPolish` §2 |
| 6 | **Lime** buttons. | Emerald `(70,172,96)` in UIController panels, plus emerald ON state for Auto. | `UIController`, `AutoChop` |
| 7 | Cluttered **strength labels**. | Banners only for Rare+ or mutated trees. Common/Uncommon labels only when locked and near (≤36 studs) or just struck. 12 labels maximum (8 on phones). | `ChopEffects` |
| 8 | Old **INTERACT** labels on counters. | 9 `Navigation` billboards disabled. The Haven Guild card is the only prompt. | `HavenStyleA` `counterLabels` |
| 9 | Seven stations had their backs to the trail players actually walk in on. | Trail Guide, Village Records, Log Market, Upgrade Hall, Forge Workshop, Weapon Gallery and Pet Sanctuary turn 180° about their foundation before dressing. The whole model turns (foundation, invisible walls, counter, prompt), so prompts and bindings are the same instances. The Crafters' Plaza sign moved to the plaza side they now face. | `HavenStyleA.Orient` (called from `M4WorldRuntime`) |
| 10 | Two signs stood in front of counters (Collectors' Row, Improve your blade). All 16 Timber signs were one-sided, so a dark slab showed from the approach side. | Both signs moved aside. All 16 signs show their face on both sides. | `HavenStyleA` `signs` |
| 11 | The plateau rim was 56 **"Stratified cliff" plain dark blocks**. They read as black boxes at every horizon. | Each block is retired (Transparency 1; it had no collision or query) and replaced by a KayKit rock of the same height, sometimes with a low companion (84 rocks). Rocks use weathered stone tones and Slate, with no shadows. | `HavenStyleA` `rim` |
| 12 | Old **Records Hall** (Kenney). | Replaced by a KayKit "Records Lodge" row (tavern + two homes + fences), facing the leaderboards. After the first pass it sat hidden behind the boards, so it was moved 14 studs back and enlarged to 25/19/18 studs. | `HavenStyleA` `legacy` |
| 13 | **Salmon gate arches**, Kenney cliff, bridge, river, waterfall, ruined walls. Dark slate primitives (arena standing stones, portal piers). | 11 Kenney meshes take flat Style A palette colours. 24 primitives take the rim's stone tone. Total recoloured: 35. | `HavenStyleA` `legacy`, `stones` |
| 14 | **Portal Cliffs** gateways were bare piers and lintels. | Low KayKit stone walls flank each of the 4 thresholds. Threshold, piers, inlays and Interaction parts are untouched. | `HavenStyleA` `gateways` |
| 15 | The **horizon** did not match Style A. | 41 Woodland Valley meshes are graded to Style A greens, fading to haze with distance. No shadows. | `HavenStyleA` `horizon` |
| 16 | **Rainbow** was one solid colour. One crown mesh holds one colour, and the mutation look strips the texture. | For Rainbow trees the client adds four smaller crown copies as lobes (5 distinct hues drifting through the spectrum) and rainbow motes. These are client-only and do not collide, query or touch. They rebuild after regrowth. | `HavenPolish` §3 |
| 17 | **Rarity** was hard to read. | Epic, Legendary, Mythic and Secret crowns carry slow motes in the rarity colour (110 emitters across the forest, 1.2–2.2 per second each). `Pine_Rare` now has its own silhouette (see §4). | `HavenStyleA.Aura`, asset bank |

## 2. Assets

- **No new uploads.** Everything uses the three approved M1-A packages (`73726476288726`, `119167768377579`, `113951786971731`) and existing place assets (`NPCModels.RogueLumberjack` rig, `ProfessionalArtAssets.Lantern`, stock animations `507766388` idle / `507770239` wave).
- **Asset bank edits (Studio only):** all 14 tree templates got the pivot fix. `StyleA_Pine_Rare` was rebuilt from KayKit `Tree_2_A` (336 tris, same atlas and tint, 17.75 studs tall). It used to be `Tree_4_C` (982 tris), the same mesh as `Pine_Epic`. The original is in `PolishRollback`.
- **Colour variants (not uploaded):** stronger per-rarity colours would need differently coloured meshes. The free KayKit Forest Nature Pack has only `Color1` models on a single `forest_texture.png` atlas (checked against the vault manifest). Other colours are only in the paid pack, and buying is not allowed. So no upload manifest is proposed. The remaining options are silhouette, tint, motes and banners, all used here.

## 3. UI (Haven Guild palette)

- Panels fit the free band between the top HUD and the RollBar, on desktop (1129×779 viewport) and in the iPhone XR emulator (801×413).
- On phones the open dock folds away. Long list pages scroll. Buttons are emerald. Cards are walnut, cream and gold (unchanged from M1).
- Station prompts show the Haven card on keyboard (E), touch (TAP) and gamepad. The custom card code already handles all three.
- Nothing was hidden that carries requirements or feedback. The refusal toast ("You're already on Timber Haven") and travel toasts still show.
- **Known limit:** on a landscape phone the Upgrades list shows about 1.5 cards at a time (it scrolls). A compact card layout would need a UIController change, which was out of scope.

## 4. NPCs

Eight keepers in the Ranger Wren pattern:

| Keeper | Station |
|---|---|
| Ranger Wren (with lantern) | Trail Guide |
| Merchant Bram | Log Market |
| Sawyer Elm | Upgrade Hall |
| Smith Ironbark | Forge |
| Curator Ash | Weapon Gallery |
| Keeper Fern | Pet Sanctuary |
| Mystic Sage | Trait Shrine |
| Oracle Willow | Timber Altar |

- Each is a script-free R15 rig with a role outfit and a nameplate (40 studs).
- They idle, turn toward the nearest player within 18 studs and wave within 14 studs. One shared 4 Hz loop runs all eight.
- They have an anchored root, are massless, and do not collide, query or touch, so they never block a counter or walkway.
- The old single Ranger Wren from `HavenMakeover` is skipped under M1-B, so there are no duplicates.
- Boss rigs were not touched.

## 5. Mutations

Golden, Frozen, Shadow and Rainbow were applied in Play through the game's own `TreeKit.Mutate` on Timber trees (QA session only, not saved).

- All four read clearly: gold foil, ice, deep violet, 5-hue lobes. See `M1B_13_*` and `M1B_14_*`.
- Server attributes come from the unchanged formulas. For example, Grove_Common rewards went 2 → 6 / 8 / 16 / 50 and health 4 → 6 / 8 / 12 / 20.

## 6. Tests (Play, QA profile, one client)

| Test | Result |
|---|---|
| Arrival at Haven spawn | ✅ Stations face the arrival path. `M1B_01_spawn.jpg` |
| Stations (E prompt → panel) | ✅ Upgrade Hall → Upgrades. Forge → Forge & Endgame. Weapon Gallery → Gallery. Pet Sanctuary → Pets. Trait Shrine → Trait Crate. Timber Altar → Index. Log Market → **failed (defect #2)**, then ✅ Log Market after the fix. |
| Chopping, falling, rewards | ✅ The Golden tree was felled; Logs rose by +451 on the server. The falling clone uses the corrected template. |
| Regrowth | ✅ Felled plots regrew in 4–6 s with Style A templates. There are 1,200 Style A trees, all with crowns aligned. |
| 4 mutations | ✅ (§5) |
| Leaderboards | ✅ All three boards populated and readable from the village side. `M1B_10_records_lodge.jpg` |
| Portal Cliffs | ✅ Timber → Frostbound, Frostbound → Timber, Timber → Crystal, Crystal → Timber (hold 0.4 s). Each arrived with a toast. |
| Locked / refused feedback | ⚠️ The QA profile has all three islands unlocked, and the two future gateways have no prompt. I checked the refusal toast through the game's own `Travel` remote ("You're already on Timber Haven"). A true "locked" toast needs a low-progress test profile. |
| Quests / tutorial | ✅ The Quests panel opens with daily and weekly quests (for example "Chop 300 trees 271/300"). Tutorial: the QA profile is past the tutorial. The tutorial's dock lookup (`TutorialController` `HideLeft`/`HideRight`) is unchanged. |
| Mobile UI (Device Simulator, iPhone XR) | ✅ HUD, thumbstick, jump, RollBar. The panel fits, the dock folds, the list scrolls. `M1B_15`, `M1B_16`. |
| Warnings / errors | 0 warnings or errors in Play logs after each restart. |

## 7. Performance (Studio, window in front, not throttled)

Same five fixed camera views, 6 s each, Studio on the MSI with the window focused. `WindowFocusReleased` = 0 during the "before" run. The first "before" attempt was throttled to 15 FPS and was thrown away. Graphics quality: Automatic.

"Before" is the v121 content: the Pre-M1B tree bank was temporarily restored and `BladeHavenPolish` cleared. "After" is M1-B.

| View | FPS before → after | Render CPU ms | GPU ms | Draw calls | Scene tris |
|---|---|---|---|---|---|
| Overview | 60 → 60 | 5.87 → 6.21 | 0.53 → 1.31 | 228 → 267 | 208k → 310k |
| Village | 60 → 60 | 5.77 → 6.05 | 0.54 → 1.20 | 152 → 168 | 127k → 154k |
| Crafters' Plaza | 60 → 60 | 5.57 → 5.89 | 0.75 → 1.23 | 124 → 146 | 93k → 154k |
| Pinewood Hollow | 60 → 60 | 5.58 → 5.77 | 1.73 → 1.40 | 70 → 102 | 201k → 151k |
| Sapling Woods | 60 → 60 | 5.94 → 6.15 | 0.94 → 1.67 | 116 → 176 | 177k → 222k |

- **Whole-forest crown budget:** 703,554 → **624,096 triangles (−11 %)** from the `Pine_Rare` swap (123 trees × 646 tris).
- **Why some views rose:** before the pivot fix, most crowns were drawn somewhere else (many off-plateau), so the "before" views were missing trees that belong there. M1-B also adds 84 rim rocks, the lodge row, 8 keepers and 110 low-rate emitters.
- **Headroom:** all views stay far inside the 16.7 ms frame. FPS is capped at 60 by Studio vsync, so the CPU and GPU frame times are the comparable numbers.
- **Investigated, not changed:**
  - `RenderFidelity` is Automatic on all crowns. It cannot be set from runtime scripts.
  - Streaming is on.
  - The Rainbow lobes exist only on Rainbow trees and only on the client.
  - Shadows: rim rocks and horizon meshes cast none.
- **Phones:** the Device Simulator was used for layout only. **No mobile FPS is claimed.** A physical phone test is still required.

## 8. Before / after

- **Before:** M1-A captures in this folder (`M1A_AFTER_*`, `M1A_BEFORE_*`) and the mid-pass overview `M1B_00_midpass_overview_before_fixes.jpg` (dark rim blocks, misplaced crowns).
- **After, all at player-camera height except the overview:**
  - `M1B_01_spawn.jpg`
  - `M1B_02_village_overview.jpg`
  - `M1B_03_crafters_plaza.jpg`
  - `M1B_04_collectors_row.jpg`
  - `M1B_05_sapling_woods.jpg`
  - `M1B_06_pinewood_hollow.jpg`
  - `M1B_07_elderpine_ridge.jpg`
  - `M1B_08_kingsfall_arena.jpg`
  - `M1B_09_portal_cliffs.jpg`
  - `M1B_10_records_lodge.jpg`
  - `M1B_11_desktop_ui_quests.jpg`
  - `M1B_12_desktop_ui_upgrades.jpg` and `M1B_12b_upgrades_scrolled.jpg`
  - `M1B_13_mutations_golden_frozen_shadow_rainbow.jpg`
  - `M1B_14_rainbow_pine.jpg`
  - `M1B_15_mobile_hud_iphonexr.jpg`
  - `M1B_16_mobile_upgrades_iphonexr.jpg`
- **Note:** the M1-A captures that show forests were taken while defect #1 was present, so they are not a fair "before" for tree placement.

## 9. Unresolved / owner decisions

1. **Physical phone test** (iPhone and Android) for FPS and touch flow. Not done; emulator only.
2. **Locked-portal toast** with a low-progress profile.
3. **Tree hue range** is limited to the single free KayKit atlas (§2). Rarity reads through silhouette, motes and banners. The paid KayKit colour variants would need a purchase decision from you.
4. **Phone Upgrades panel** shows ~1.5 cards at a time (scrolls). A compact card layout is a follow-up UIController task.
5. **Trunk colour:** KayKit trunks are a saturated orange-red that cannot be tinted separately from leaves.
6. **Studio camera quirk seen during tests:** `user_keyboard_input` sometimes left the camera `Scriptable`. No game script sets Scriptable (searched). Players are not affected.
7. **Production:** untouched; nothing published.

## 10. Save, rollback

- **Saved:** private **v132** (Team Create save). The QA flag was cleared before saving. Studio was left in Edit mode with the editor released.
- **Rollback, fastest:** clear `Workspace.BladeHavenPolish` and restart (M1-A look, but with the tree pivot fix and the Market fix, which are bug fixes).
- **Rollback, full:** restore private **v121**, or use `ServerStorage.PolishRollback`:
  - `<Script>_PreM1B` copies of M4WorldRuntime, HavenMakeover, UIController, AutoChop, ChopEffects, HavenStyleA and ExtrasController
  - `HavenPolish_M1B_r1`
  - `StyleATrees_PreM1B` (tree bank before the pivot fix)
  - `StyleA_Pine_Rare_PreM1B`
- **Script fingerprints (bytes:adler32), matching the repo:**

| Script | Fingerprint |
|---|---|
| HavenStyleA | 25071:1938947490 |
| HavenPolish | 12293:2877268259 |
| M4WorldRuntime | 8817:1128857605 |
| HavenMakeover | 12507:3134983666 |
| UIController | 18412:1004154843 |
| AutoChop | 13259:4232480534 |
| ChopEffects | 28317:188890682 |
| ExtrasController | 19196:3385352882 |
