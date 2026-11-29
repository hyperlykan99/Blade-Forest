# M1-A — Timber Haven integration results

**Author:** Claude · **Date:** 2026-11-29 (PST) · **Machine:** owner's MSI laptop · **Branch:** `art/claude-premium-makeover`
**Place:** private dev `103379930563763` / universe `10777797608` only. Production `73142469975141` was not opened or changed. Nothing was published.

| Save | Meaning |
|---|---|
| **v115** | Starting point and rollback checkpoint for M1-A. No script changes since v113. |
| v116–v120 | Team Create saves during the Studio play-tests. Not labelled. |
| **v121** | M1-A integration saved (cloud `updateTime` 2026-11-29T22:15:18Z). |

## 1. Status

**M1-A is integrated and play-tested on one client.**
- **Trees:** all 1,200 Timber Haven gameplay trees show Style A (KayKit) crowns, covering Sapling Woods, Pinewood Hollow, Elderpine Ridge and the Starter Grove plots.
- **Buildings:** all 14 station and camp buildings are KayKit.
- **Props and resources:** placed around the stations and trailheads.
- **Kenney decoration:** 17 pieces swapped for Style A equivalents.

Everything is behind one switch, `Workspace.BladeStyleA = "m1a"`. **Performance on devices is not proven.** The new crowns cost about 3× the triangles of the v98 crowns (§6).

## 2. What changed

| Object / script | Change | Source in repo |
|---|---|---|
| `ServerStorage.StyleAAssets` (new, Verified) | Runtime bank: 14 tree templates (rarity tint via SurfaceAppearance, base scale 1), 11 buildings, 25 props (4 fences, 4 stumps, 17 props), 10 resources, 44 nature pieces. All anchored, no scripts | built in Edit from the three uploads |
| `ServerStorage.M1AQuarantine` (new) | Raw imports of the three uploads (import record, not used at runtime) | — |
| `ServerStorage.M1AComparisonScene` (new) | Style A review scene (trees, buildings, rocks, bushes, stumps, lumber, avatar-scale marker); stored, not in Workspace | — |
| `ServerStorage.HavenStyleA` (new ModuleScript) | `Trees()` swaps the Grove_* / Pine_* crown templates; `Dress()` places buildings, props, swaps and vignettes | `src/serverstorage/HavenStyleA.luau` |
| `ServerScriptService.M4WorldRuntime` | Two `pcall` hooks gated by `BladeStyleA == "m1a"`: before the Timber crown templates are used, and after HavenMakeover | `src/server/M4WorldRuntime.luau` |
| `ServerStorage.StyleARollback` | `M4WorldRuntime_PreM1A` with its `OriginalPath` | — |
| `Workspace` attribute `BladeStyleA` | `"m1a"` | — |

Repo and Studio checksums (length:adler32): `M4WorldRuntime` 8507:3379401354, `HavenStyleA` 8295:4217153219.

## 3. Trees (gameplay untouched)

The swap reuses the existing pipeline. `ProfessionalForest.Apply` hides the trunk and swaps the crown, and the same function is used for regrowth via `M4Construction.SetTreeStyle`. The templates are parented to `ReplicatedStorage.TreeModels`, which the client's falling-tree effect clones. Hitbox, trunk collider, tree IDs, rarity, health, strength, rewards, respawn times and mutation rolls are unchanged.

| Tree type | Name | KayKit source | Tint | Height (studs) |
|---|---|---|---|---:|
| Grove_Common | Sapling | Tree_1_A | soft grade | 14 |
| Grove_Uncommon | Blossom Tree | Tree_1_B | blossom pink | 15 |
| Grove_Rare | Autumn Maple | Tree_2_C | autumn orange | 19 |
| Grove_Epic | Ruby Maple | Tree_2_D | ruby | 21 |
| Grove_Legendary | Golden Oak | Tree_1_C | gold | 15 |
| Grove_Mythic | Sakura Spirit | Tree_3_C (umbrella) | sakura pink | 16 |
| Grove_Secret | Rainbow Tree | Tree_2_E | lavender | 20 |
| Pine_Common | Spruce | Tree_4_A (conifer) | soft grade | 13 |
| Pine_Uncommon | Tall Pine | Tree_4_B | soft green | 17 |
| Pine_Rare | Frost Spruce | Tree_4_C | frost blue | 19 |
| Pine_Epic | Ember Pine | Tree_4_C | ember orange | 21 |
| Pine_Legendary | Golden Pine | Tree_2_B | gold | 19 |
| Pine_Mythic | Giant Mushroom | Tree_3_B (umbrella) | red cap | 17 |
| Pine_Secret | Moonlit Bonsai | Tree_3_A (bonsai) | moonlight blue | 15 |

The six Legendary, Mythic and Secret types each use a unique silhouette, not just a recolour. Frost Spruce and Ember Pine share a silhouette and differ by tint and height.

## 4. Stations, props and resources

The building stands **behind the open counter** (the counter's back edge + 0.6 studs), so the counter, its prompt and the Haven Guild card stay in the open (fixes defect D4). Camps and the Haven Lodge have no counter, so their building is centred on the foundation. The Kenney shell on each foundation is hidden. The building has collision; foundations, counters, prompts and the original invisible walls are unchanged.

| Station | KayKit building | Props |
|---|---|---|
| Log Market | market | crates, barrel, sack |
| Upgrade Hall | lumbermill | log stack, plank stack, wheelbarrow |
| Forge Workshop | blacksmith | weapon rack, barrel, long crate |
| Village Records | tavern | barrel, crate |
| Trail Guide | tower A | ladder, flag |
| Haven Lodge | home B | bucket, plank stack |
| Weapon Gallery | tower B | weapon rack, long crate |
| Pet Sanctuary | home A | buckets |
| Trait Shrine | watermill | flag, open crate |
| Timber Altar | windmill | gold nuggets, crate |
| Rogue Camps 1–4 | home A / B alternating | tents, crates, pallets, stumps |

Also placed:
- **Decoration swaps (17):** Kenney GoldenOak/Blossom/GiantMushroom → Style A trees; Boulder → KayKit rock; Fern/Foxglove → bushes; Cart → wheelbarrow; Fence → wood fence; NurseLog → log; MarketStall → long crates. All at the v98 positions.
- **Logging vignettes (3):** at the forest trailheads.
- **Crafters' Well:** in the plaza centre.

Final counts in Play: 14 buildings, 32 station props, 17 swaps, 3 vignettes, 80 dressing MeshParts.

## 5. Tests (Studio Play, one client, isolated QA profile)

`Workspace.BladeForestQAProfile` was on during the tests, so all data went to the Studio-only `BF_QA1_` namespace. The owner's dev profile was not loaded or saved. The attribute was cleared before saving v121.

| Test | Result |
|---|---|
| Startup with `BladeStyleA = "m1a"` | 1,200 / 1,200 Timber trees on Style A templates; 14 Style A templates in `TreeModels`; no errors from HavenStyleA |
| Startup with the switch off | Style A folder and templates absent; Timber Haven shows the v115 look (used as the "before" captures) |
| Station interaction | All 6 Haven Guild card prompts (Log Market, Upgrade Hall, Weapon Gallery, Pet Sanctuary, Trait Shrine, Timber Altar): approach ray clear, 0 building parts inside any counter. Upgrade Hall: card shown, **E opened the Upgrades panel** |
| Chopping (Sapling Woods, 29 s walk with blades on) | **Logs +1,675**; 15 falling-tree clones seen on the client, all `StyleA_*` templates |
| Regrowth | 34 trees regrew during the window; **34/34 Style A with a crown** (Common, Uncommon, Rare, Epic) |
| Mutations | Live Golden and Frozen Timber trees show the mutation look on Style A crowns (texture cleared, material and colour applied). Shadow and Rainbow checked on temporary display clones (Play only, removed). Rainbow shows one hue because a crown is a single mesh, the same as the v98 crowns |
| Travel Timber → Crystal | Real portal prompt at Portal Cliffs, held E: arrived at (2790, 5.8, 0), CurrentIsland = CrystalWilds. Gate card showed the real requirements (no bypass) |
| Travel Crystal → Timber | Real return-pad prompt, held E: arrived at (−20, 6, −3000), CurrentIsland = TimberHaven |
| Console | No errors from the new code. Pre-existing `leaderstats` infinite-yield warnings while the profile loads, and one unrelated asset still being processed (`108690503658601`, not an M1-A asset) |

**Not tested:**
- physical phones and gamepad;
- two clients;
- Elderpine Ridge and Kingsfall captures;
- leaderboards and quest reward notifications (not touched by this change);
- Frostbound travel.

## 6. Performance (honest limits)

- Studio FPS could not be compared fairly. With the Studio window in the background, Roblox capped rendering at exactly 15 FPS (p50 66.6 ms) even when the camera looked at empty sky.
- One baseline sample with the switch off happened to run unthrottled at 50 FPS (p50 16.8 ms, p95 65.9 ms). None of the Style A samples did, so those numbers are **not** a before/after measurement.
- Client memory in the same session: about 2,911 MB (off) vs 2,956 MB (on).
- **Geometry budget**, from the source triangle counts and the live tree mix:

| | Timber crowns (1,200 trees) | Average per tree |
|---|---:|---:|
| v98 Kenney crowns | ≈ 238,000 triangles | ≈ 199 |
| M1-A KayKit crowns | ≈ 704,000 triangles | ≈ 586 |

Roblox applies distance LOD and streaming (target radius 1,024) before these reach the GPU, so the on-screen cost is lower. The 3× source budget is still the main risk for phones.

**Mitigation if a device test shows a problem:** switch the two most common types (Pine_Common 464 trees, Grove_Common 163) to lower-triangle KayKit variants, or set crown `RenderFidelity` to Performance in the bank. Neither changes gameplay.

## 7. Before / after (Studio Play, gameplay camera)

| View | Before | After |
|---|---|---|
| Arrival, Haven Village | [before](M1A_BEFORE_ARRIVAL.jpg) | [after](M1A_AFTER_ARRIVAL.jpg) |
| Sapling Woods | [before](M1A_BEFORE_SAPLING_WOODS.jpg) | [after](M1A_AFTER_SAPLING_WOODS.jpg) |
| Crafters' Plaza | — | [after](M1A_AFTER_CRAFTERS_PLAZA.jpg) (captured during the scale bug, so trees are hidden; buildings and props are final) |
| Upgrade Hall card | — | [after](M1A_AFTER_UPGRADE_HALL_CARD.jpg) |
| Mutations on Style A | — | [after](M1A_AFTER_MUTATIONS.jpg) |
| Portal Cliffs gate card | — | [after](M1A_AFTER_PORTAL_CLIFFS.jpg) |
| Pinewood Hollow | — | [after](M1A_AFTER_PINEWOOD_HOLLOW.jpg) |
| Style A comparison scene (Edit) | — | [trees](M1A_STYLEA_COMPARISON_TREES.jpg), [buildings](M1A_STYLEA_COMPARISON_BUILDINGS.jpg) |

## 8. Known issues and next work

1. **Device performance** (§6): run on a real phone before scaling Style A to other islands.
2. **Building orientation:** the station buildings show their backs to the arrival square, because the station counters open to the south. Facing them toward the arrival would need the counters moved; that's an owner decision.
3. **Still Kenney or primitive in Timber Haven:**
   - the large red-roof RecordsHall behind the leaderboards;
   - the salmon gate arches at the trailheads;
   - the green hill and rock horizon (Codex v105);
   - bridge, river and waterfall meshes.
4. **Pre-existing UI defects**, unchanged:
   - floating "VIP" / "SAPLING" billboards over the village;
   - Upgrades panel overlap (D7);
   - hard-coded lime buttons;
   - cluttered strength tags in the forests.
5. **Tints:** rarity tints are subtle under the golden-hour grade; Legendary and above read mainly by silhouette. They can be strengthened in the bank only.
6. **Remaining Phase 8 items:**
   - cliff-rock edges and Portal Cliffs framing;
   - wayfinding signs;
   - station keepers;
   - the UI fixes.

## 9. Rollback

- **Fast:** clear `Workspace.BladeStyleA` in Edit and restart. The world returns to the v115 look, and HavenStyleA becomes a no-op.
- **Script level:** restore `ServerStorage.StyleARollback.M4WorldRuntime_PreM1A` to `ServerScriptService.M4WorldRuntime`, then delete `ServerStorage.HavenStyleA`.
- **Full:** revert the private place to **v115** in version history.

## Git

Branch `art/claude-premium-makeover`:
- `2d91d36` editor claim
- `8537224` M1-A preparation
- `72af49f` re-claim
- integration commit (SHA in `docs/LIVE_HANDOFF.md`)
