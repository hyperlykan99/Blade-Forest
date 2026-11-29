# M1-A — Timber Haven integration results

**Status: NOT STARTED.** Integration depends on the three M1-A uploads, which are blocked (see [M1_A_ASSET_IMPORT.md](M1_A_ASSET_IMPORT.md) §5).

| Item | Result |
|---|---|
| Packages uploaded | **0 of 3**. No Roblox asset IDs |
| Imported to dev place / quarantine | No |
| Style A comparison scene | Not built |
| Trees replaced (Sapling Woods, Pinewood Hollow, Elderpine Ridge) | None. Timber Haven still uses the v98 Kenney crowns |
| Station buildings replaced | None. Still the Kenney cottage/workshop shells |
| Resource and prop dressing | None |
| UI fixes (Upgrades panel overlap, lime buttons) | Not started |
| Gameplay tests (chop, fall, regrow, mutations, stations, travel) | Not run. Nothing changed that could affect them |
| Screenshots / FPS benchmark | Not taken |
| Private dev place | **Unchanged at v115** (cloud `updateTime` 2026-11-29T21:13:10Z, before this session's work). No Studio edits this session, so no save was made |
| Production `73142469975141` | Not opened or touched |

## Integration plan (ready, not executed)

Read-only code review this session confirmed how the swap plugs in without touching gameplay:

1. **Trees.** `M4WorldRuntime` gets the crown templates from `ProfessionalForest.Prepare()` (`professional.Templates`) and parents them into `ReplicatedStorage.TreeModels`. `professional.Apply(tree)` hides the trunk, swaps the crown and sets the tree's `Template` attribute. That same function is registered via `M4Construction.SetTreeStyle` for regrowth.
   - The client falling-tree effect (`ChopEffects`) clones `TreeModels[info.Template]`.
   - So replacing the `Grove_*` and `Pine_*` entries of `professional.Templates` with KayKit-based templates, behind the existing `Workspace.BladeHavenMakeover` switch (new value `"m1a"`), changes the visuals consistently for placement, falling and regrowth.
   - Hitbox, trunk collider, tree IDs, rarity, health, rewards and mutation rolls stay untouched.
   - Mutations already work on MeshParts: `Config.ApplyMutationLook` clears `TextureID` and recolours.
2. **Stations.** `ProfessionalForest.dressBuilding` places the shells on each station `Foundation`. A KayKit building per station role would be placed through `HavenMakeover`, keeping the foundations, prompts and the station cards.
3. **Props and resources.** Placed by `HavenMakeover` with collision off, no physics and clear paths.

## Remaining blockers

1. **Upload directory approval in Studio** (owner action, see above).
2. Owner review of the Village composition note (4 fences + 17 props; no bridge or stage pieces are shortlisted).
3. Carried over: physical-device testing, two-client travel checks, and the floating-label, panel-overlap and rare-tree-lighting issues from the 2026-11-29 audit.

## Git

- Branch `art/claude-premium-makeover`. Editor claim `2d91d36`; M1-A preparation and handoff `8537224` (pushed).
