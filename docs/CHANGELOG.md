# Changelog

Newest first. Place versions refer to Roblox saved versions.

## 2026-11-29 — M1-B Timber Haven professional polish (DEV PLACE ONLY, v132)
- Checkpoint **v121**; result **v132**. Switch: `Workspace.BladeHavenPolish = "m1b"`. Rollback: `ServerStorage.PolishRollback`. Details: `docs/makeover/M1_B_POLISH_RESULTS.md`.
- **Fixed (M1-A regression):** 13 of 14 Style A tree templates had layout offsets, so crowns were drawn up to ~140 studs from their hitboxes. Template pivots now sit on the trunk base; all 1,200 crowns are within 1.7 studs.
- **Fixed (pre-existing):** the Log Market counter (`OpenPanel = "Market"`) opened nothing; `ExtrasController` now accepts it.
- Seven stations face their approach; two signs moved off counters; 16 signs two-sided; Records Lodge row; 56 dark rim blocks replaced by 84 KayKit rocks; 35 legacy/primitive recolours; Portal Cliffs gateway walls; Woodland Valley horizon graded.
- Eight station keepers (Ranger Wren pattern). INTERACT labels retired. Own VIP/SAPLING overhead hidden. Emerald buttons. Strength labels decluttered.
- Panels fit between HUD and RollBar; long list pages scroll; on phones an overlapping dock folds away.
- Rainbow trees show five hue lobes (client-only). Epic+ trees carry rarity motes. `Pine_Rare` rebuilt from KayKit `Tree_2_A`: forest crowns 703,554 → 624,096 tris.
- No gameplay, reward, inventory or save-format changes. No uploads. Production untouched.

## 2026-11-29 — M1-A KayKit Style A in Timber Haven (DEV PLACE ONLY, v121)
- Checkpoint **v115**; result **v121**. Switch: `Workspace.BladeStyleA = "m1a"`. Rollback: `ServerStorage.StyleARollback`.
- Uploaded BF_StyleA_Forest `73726476288726`, BF_StyleA_Village `119167768377579`, BF_StyleA_Resources `113951786971731` (CC0 KayKit, owner-approved, moderation Approved).
- New `HavenStyleA` module and `StyleAAssets` bank: Style A crowns for all 14 Timber tree types (1,200 trees); KayKit buildings for 14 stations and camps, behind the open counters; props, resources, 17 decoration swaps, trailhead vignettes, plaza well.
- Play-tested on one client with the isolated QA profile: stations (E opened Upgrades), chopping (+1,675 Logs), falling trees, regrowth (34/34 Style A), mutations, Timber↔Crystal portals. Device performance not measured; crowns are ~3× the v98 triangle budget.

## 2026-11-29 — M1-A preparation (no Studio changes)
- Downloaded the three free KayKit packs from kaylousberg.itch.io on the MSI laptop. Archives and all 2,580 files match the vault SHA-256 records. CC0 licence verified.
- Built and validated `BF_StyleA_Forest` (44), `BF_StyleA_Village` (36), `BF_StyleA_Resources` (10) GLBs with `tools/makeover/build_m1a.py`.
- Upload blocked: the upload folder is not approved in Studio MCP Permissions. 0 of 3 uploaded, no asset IDs, no integration. Dev place unchanged at v115.

## 2026-11-23 — Claude: issue #1 M0 baseline + M1 Timber Haven slice (private dev v113)
- New `ServerStorage.HavenMakeover`: terrain lawn and meadow patches, earth/rut paths, cobbled plazas and pads, Ranger Wren (Trail Guide) NPC, custom station prompts.
- New `StarterPlayerScripts.HavenStationCards`: premium station interaction card with a fallback to the default prompt.
- `ForestPresentation`: Timber Haven golden-hour grade. `UITheme`: Haven Guild palette. `M4WorldRuntime`: guarded hook. All gated by `Workspace.BladeHavenMakeover`.
- No gameplay, economy, save or production changes. Details: `docs/makeover/M0_M1_RESULTS.md`.

## 2026-11-20 — M2 Complete Weapon Collection (DEV PLACE ONLY, v45)
- Checkpoint **v35** "M2 PRE-WEAPONS"; result **v45**. Branch `m2/complete-weapon-collection` (not merged). Backups in `ServerStorage.M2Backups`. Details: `docs/m2/M2_COMPLETE_WEAPON_COLLECTION_RESULTS.md`.
- 120 weapons: 43 originals unchanged plus 77 new (Timber Haven 15, Crystal Wilds 28, Frostbound Reach 34; Common through Divine). Altar pools 39/77/115. Power by the legacy formula.
- 77 Creator Store models imported via quarantine with all scripts stripped; sources and creators in `docs/weapon_manifest.json`. LihFolk vault not accessed. 5 heavy legacy models optimized (Sunsteel 144→12 parts, etc.).
- VFX tiers 0–7 with performance budgets; Legendary/Mythic/Secret/Divine reveals; server/global announcements.
- Weapon Gallery (filters, 3D detail, odds, acquisition, Favorite/Equip/Auto Equip); Favorites protect from selling; edition-2 index at ×0.5 bonus.
- Altar Essence (1/roll, 25k/day cap) and Divine Attunement (100k → one island Divine, once). Future-system interfaces (forge/runes/awakening/trade/vault/season/guild) as data only.
- Tests: M2 46/46, M1 41/41, M0.1 64/64, M0 107/107; single-client playtest 0 errors. Not run: multiplayer, iPhone, live Attunement success.

## 2026-11-20 — M1 Unified Economy & Progression (DEV PLACE ONLY, v35)
- Checkpoint **v29** "M1 PRE-ECONOMY"; result **v35**. Branch `m1/unified-economy-progression` (not merged). Backups in `ServerStorage.M1Backups`. Details: `docs/m1/M1_UNIFIED_ECONOMY_RESULTS.md`.
- New `Economy` engine + generated `EconomyConfig` (single source `tools/econsim/economy_params.json`): soft-capped additive pools (perm Logs +600 %, pets +300 %, tapering rebirth), Luck ×5 permanent soft cap and ×50 hard cap, strongest temporary boost only, rarity luck exponents. Game-pass effects unchanged.
- Progression-tier pricing (8 tiers by best Power + island access) for crates, eggs, Sawmill, Log Packs, rewards, codes, rebirth and bosses; new tree Logs ladder; Lucky Charm +0.04/level, base cost 1,500.
- New upgrades: Walk Speed (25 levels, 16 → 24, server-authoritative) and Forest Renewal (20 levels, −40 % regrow for Common–Epic, personal, 10/s server budget). New permanent Souls sinks: Soul Blessing, Soul Fortune.
- Island altars (Timber Haven 24 / Crystal Wilds 34 / Frostbound 38 weapons) with exact odds in the Index, altar choice and guaranteed progression weapons. Staged island gates (Crystal Wilds: Power 250 + Blade King + 600 trees; Frostbound: Power 2,000 + 6,000 Crystal trees, Colossus planned). Edition-based index records.
- `EconomyTelemetry` (AFK/active Logs/h, rolls, trees, congestion, heartbeat). Simulator `tools/econsim/` (7 scenarios × 200 h).
- Tests: M1 41/41, M0.1 64/64, M0 107/107, real-DataStore locks 11/11, single-client smoke test. Not run: multiplayer, cross-server, real teleport, receipts, iPhone.
- Dev save: Walk Speed L1, Soul Blessing L1, one altar roll, Auto Chop test (Logs 8,836,279 → 9,246,033; Souls 314 → 114).

## 2026-11-20 — M0.1 Foundations Corrections (DEV PLACE ONLY, v29)
- Checkpoint **v23** "M0.1 PRE-CORRECTIONS"; result **v29**. Branch `m0.1/foundations-corrections` (not merged). Script backups in `ServerStorage.M01Backups`.
- H2: per-player serialized writes (`ProfileWriter`) plus a persistent monotonic `_WriteSeq` fence in `SessionStore.Write`; older snapshots can no longer overwrite newer data or confirmed purchases.
- H3: leaving during first-time migration/backup releases the lock without writing (`left_during_build`).
- H1: `MovementGuard` pauses chopping credit on impossible movement (server WalkSpeed × 1.35); island travel, push-back and respawn exempt. Join-lag false positives found in testing and fixed (teleport path tracking).
- M1: AFK hop = confirmed save-and-release, teleport, resume on failure; 5-min minimum interval; client session stats sanitised, display only.
- H6: playtime-gift visit stored in the profile; rejoin within 30 min resumes; max 3 paying visits per UTC day.
- M5: Treant/Blade King HP count only nearby players; Treant rewards need ≥2% damage or ≥12 hits. Reward amounts unchanged.
- Tests: M0.1 64/64, M0 regression 107/107, real-DataStore locks 11/11, plus live single-client checks. Not run: cross-server, real teleport, real receipts, two-player, iPhone.
- Dev save: one 5-min gift claimed in testing (+8,000,000 Logs by the unchanged formula); `LastIsland` ended as TimberHaven (pre-existing join-lag bug, documented).
- Not published; production untouched. Results: `docs/m0/M01_FOUNDATIONS_CORRECTIONS_RESULTS.md`.

## 2026-11-20 — M0 Foundations (DEV PLACE ONLY, v23)
- Checkpoint **v18** "M0 PRE-FOUNDATIONS"; result **v23**. Branch `m0/foundations` (not merged).
- Persistence: session-locked saves (`SessionStore`, UpdateAsync lease 300 s), fail-closed loading, bounded retries and a bounded shutdown save.
- Save v4: numbered idempotent migrations (`SaveMigrations`) plus a read-back-verified one-time v3 backup (`bk3_p_<UserId>`). Fields added: WeaponItems, RetiredWeapons, CrateOrigins, Analytics, Collections, `_Meta`.
- Receipts (`ReceiptProcessor`): granted only after a confirmed atomic save; purchase ids kept permanently.
- Paid random items (`PaidRandomPolicy`): PolicyService checks with crate-origin tracking. The Lucky Crates effect is off for restricted players.
- Analytics baseline (`Analytics`, `AnalyticsBoot`).
- Security: 37 malicious imported root scripts (95 instances) destroyed and 53 unused imported scripts disabled. Manifest in `docs/m0/M0_SECURITY_MANIFEST.tsv`.
- Tests: 107/107 unit tests plus live Studio checks. Not run: 50 cross-server cycles, live receipts, iPhone/two-player.
- Dev save: migrated to v4; the smoke test's auto-chop raised Logs 6,255 → 836,279 (documented, not reverted).
- Not published; production untouched. Results: `docs/m0/M0_FOUNDATIONS_RESULTS.md`.

## 2026-11-19 — P1b.2r camera visibility fix, Option C on top of Option A (DEV PLACE ONLY, v18)
- Checkpoint **v16**; result **v18** (v17 unexplained, not saved by Claude). Branch `p1b2r/camera-visibility-fix` (not merged).
- Only the client `ChopEffects` was changed (18500:3640422855 → 27331:1017905967).
  - It now has its own canopy registry, so fading works with tags OFF.
  - A canopy-aware obstruction test runs at about 11 Hz with `LocalTransparencyModifier` 0.90 (blocking) / 0.72 (near) and hysteresis.
  - Labels are tiered (T1 90 studs uncapped; T2 48; T3 24, or 48 when locked or struck), capped at 16 compact / 24, and hidden over the character.
- One Studio client: C1–C9 pass (the 24-label cap and travel UI were not exercised). Z2 Studio FPS is 14.2–14.6, against 8.4 at v15; not representative of iPhone.
- A 4-s chop for the regrowth test changed the dev save (Logs 9→6,255, TreesChopped 3,329→3,331). 620/620 trees are still at their dense spots.
- Not published. Production unchanged (re-checked 21:53 PST). Results: `docs/p1b2r_camera/CAMERA_FIX_RESULTS.md`.

## 2026-11-19 — P1b.2r Crystal Wilds dense-forest redistribution, Option A (DEV PLACE ONLY, v15)
- Checkpoint **v14** "P1b.2r PRE-DENSE-REDISTRIBUTION"; result **v15**. Branch `p1b2r/dense-forest` @ `a893300` (not merged).
- The existing 620 tree instances were moved with `PivotTo` (no rebuild; no attribute, scale or effect changes) into Z1–Z4 (155/155/150/140) plus 4 trail pockets of 5. Nearest-neighbour distance is about 5.2 studs per zone.
- Exact pre-move snapshot and move map stored in `ServerStorage.P1bBackups` and in git. The move is idempotent; the rollback tool's dry run was verified.
- Initial budgets unchanged: 4,953 tree parts, 37 enabled lights, 135 emitters, 10 other parts.
- Studio tests: entry sweep 17–20 trees per revolution (sparse 1); 30-s route 183 trees (sparse 29); respawn stays on the redistributed spot.
- Camera visibility is a partial pass (Z2/Z3 obscured). Studio FPS is about 30% lower inside zones.
- Not published. Production unchanged.

## 2026-11-19 — P1b.2 Crystal Wilds construction (DEV PLACE ONLY, version 12)
- Checkpoint **v9**, result **v12**. Branch `p1b2/crystal-wilds` @ `0fc997d`.
- Terrain: the Crystal Canyon core was copied with CopyRegion and extended to 560×480 (X 2720–3280). The original canyon is untouched.
- Persistent arrival plaza at (2790,·,0), a return pad, and rim walls. The P1a test model was removed (a backup is kept).
- 620 seeded trees (tree-spot manifest committed).
- Light budget met with a localized, reversible disable of 14 Frozen lights.
- `BladeConfig`: Crystal Wilds Arrival → (2790,5,0). `WorldServer`: a 2nd Golden Slime zone (shares the Max 4 cap).
- Single-client tests pass. Two-player and iPhone are unverified. Not published. Production unchanged.

## 2026-11-19 — P1b.1 migration blueprint (docs only)
- Read-only inventory of Crystal Canyon and Frost Peaks.
- Island plans, build methodology, mobile budgets, asset manifest, conflicts, staged plan and rollback.
- No Studio changes.

## 2026-11-19 — Dev v9 published to the PRIVATE dev experience (iPhone testing)
- Studio File → Publish on place 103379930563763.
- The experience stays private. Production unchanged.
- Publish to be confirmed in-game.

## 2026-11-19 — M-1 arrival-slot race fix (DEV PLACE ONLY, version 9)
- TravelService only: slot chosen right before `PivotTo` with no yield in between.
- 2 s per-slot reservation, released on leave or death.
- Preload around the fixed arrival anchor.
- Checkpoint v8 = v7. Production unchanged.

## 2026-11-18 — P1a verification (DEV PLACE ONLY, version 7)
- Fixed: travel now requires the current legacy Power gate.
- Fixed: `CurrentIsland` follows the character's real position.
- Fixed: arrival models are Persistent, and travel aborts if the stream request fails.
- Prompts, death mid-travel and regressions verified.
- Rejoin and 2-player tests are pending owner toggles.

## 2026-11-18 — P1a island prototype (DEV PLACE ONLY, version 5)
- Island registry and island-aware `GetAreaAt`.
- New TravelService (same-place travel: cooldown, combat lock, streaming, respawn).
- Island save fields with grandfathering.
- 18-part test pads at (3000, 0, 0) and (6000, 0, 0).
- Production unchanged. Details in `P1A_RESULTS.md`; code on branch `p1a/island-prototype`.

## 2026-11-18 — P0 verified complete
- Dev experience "Blade Forest - Island Dev" (universe 10777797608, place 103379930563763) is private and isolated, with contents identical to production.
- Backup re-verified.
- Production unchanged.

## 2026-11-18 — P0 isolation and backup (partial)
- Offline backup of the production place saved to the owner's Mac and verified.
- Scripts exported to branch `p0/script-export`.
- Dev experience pending an owner step.
- Production unchanged.

## 2026-11-18 — M2 technical validation (docs only)
- Added `docs/M2_TECHNICAL_VALIDATION.md`, `docs/m2_island_sim.py` and `docs/m2_sim_results.txt`.
- Read-only Studio survey; no Studio, script, terrain, monetization or data changes.

## 2026-11-18 — Economy and monetization audit (docs only)
- Added `docs/ECONOMY_MONETIZATION_AUDIT.md` and the model `docs/economy_sim.py`.
- Read-only; no gameplay, price or script changes.

## 2026-11-18 — Repository setup
- Created the GitHub repo structure: README, docs, Rojo project and `.gitignore`.
- Kept the original `# Blade-Forest` README title.
- No gameplay changes.

## v48 — HUD handoff
- Added an upper-left notification feed (`GameUI.HudNotice`).
- Added StatusRail for timers and potions (`UITheme.AttachToHud`).
- Compact RollBar with 5 buttons.
- Tutorial fixes; removed stale `rollMsg` references.
- Verified on phone layouts.

## v47 — Mobile
- Made mobile dock buttons tiny but tappable (compact scale).

## v46 — Big feature batch
- Pets: 7 pets, eggs, up to 3 equipped, followers.
- Shiny crafting: 5 copies make a Shiny (×1.5 power).
- Sawmill / Log Market: logs to Souls, rate between 0.6 and 1.6, 200 per day cap.
- Ancient Treant world boss: every 20 min, damage-share rewards.
- 18 achievements.
- Reduced Motion setting.
- Tree mutations: Golden, Frozen, Shadow, Rainbow.
- Blade stop toggle; max blade level lowered to 5.
- Climb blocking: slope limit 32°, plus ClimbBlockers.
- NPC camps with Creator Store rigs and default animations.
- Boss HP bar shows only inside the arena; potion status moved to StatusRail.
- Group ID and all game pass IDs set; Starter Pack sold as a pass.
- Mobile hide buttons for each side of the screen.

## Earlier
- Screen shake reduced and made toggleable.
- Spin speed capped at 5.5.
- Index rewards for every weapon.
- Tree index.
- 8 new Mythic/Secret tree types.
- Playtest pass on tutorial steps 9–21.
