# M1-A — KayKit asset import log

**Author:** Claude · **Date:** 2026-11-29 (PST) · **Machine:** owner's new MSI Windows laptop · **Branch:** `art/claude-premium-makeover`
**Owner approval:** 2026-11-29, for exactly three private packages: `BF_StyleA_Forest` (44), `BF_StyleA_Village` (36), `BF_StyleA_Resources` (10).

## Status

| Step | Status |
|---|---|
| Download the three free KayKit packs from the official creator pages | ✅ Done |
| Verify archives and every extracted file against the vault SHA-256 records | ✅ Done, 3/3 archives and 2,580/2,580 files identical |
| Verify source, version and licence | ✅ Done (CC0 1.0, commercial use allowed, `License.txt` kept) |
| Reconstruct the 44 / 36 / 10 member lists from the approved shortlist | ✅ Done, all 90 members on the shortlist, no duplicates |
| Build the three GLB packages | ✅ Done |
| Validate geometry, normals, UVs, textures, dependencies | ✅ Done (no failures) |
| **Upload to Roblox** | ✅ **Done 2026-11-29**, 3/3 approved by Roblox moderation (see §5) |
| Import into the private dev place quarantine and inspect | ✅ Done (`ServerStorage.M1AQuarantine`, 0 scripts) |
| Runtime asset bank | ✅ `ServerStorage.StyleAAssets` (Verified) |
| Integration | ✅ See [M1_A_INTEGRATION_RESULTS.md](M1_A_INTEGRATION_RESULTS.md) |

**Owner approvals (2026-11-29):** the three uploads, and the Village composition adjustment (4 fences + 17 props, shortlist assets only).

## 1. Sources (official creator pages, Kay Lousberg, itch.io)

| Pack | Page | Free file | Archive | SHA-256 (matches vault `pack.json`) |
|---|---|---|---|---|
| KayKit Forest Nature Pack 1.0 (free) | https://kaylousberg.itch.io/kaykit-forest | 6.1 MB, dated Apr 28 2025 | `KayKit_Forest_Nature_Pack_1.0_FREE.zip` | `2ee83e63bb7695f2d884ec27ddf6fce020789a452e7d5c5b0bbdfc4f6ea1fc8c` |
| KayKit Medieval Hexagon Pack 1.0 (free) | https://kaylousberg.itch.io/kaykit-medieval-hexagon | free tier | `KayKit_Medieval_Hexagon_Pack_1.0_FREE.zip` | `4fbb374c45732c88522bd3439e9415bf568c683236ede336b4e61d161155ba12` |
| KayKit Resource Bits 1.0 (free) | https://kaylousberg.itch.io/resource-bits | 8.1 MB, dated Apr 3 2025 | `KayKit_ResourceBits_1.0_FREE.zip` | `7056f1310896a4612a67703fd6d5af389fcccdeb46df0a89e2322aa8e3bcfcf7` |

- Downloaded through the desktop app's built-in browser with the free "No thanks, just take me to the downloads" path. Nothing was purchased.
- All three pages state CC0, free for personal and commercial use, no attribution required. Each archive's `License.txt` is preserved.
- Per-file check: every one of the 2,580 extracted files matches the path and SHA-256 recorded in the vault's `library-metadata/manifest/assets.csv` (the vault paths omit the local `files/` folder level). No extra or missing files.

## 2. Local library on the MSI

```
C:\Users\mario\Documents\HEX-Forge-Asset-Library\
  originals\kaykit\<pack>\archive\<original zip>     (preserved, unmodified)
  originals\kaykit\<pack>\files\...                  (extracted)
  originals\kaykit\SHA256SUMS.txt                      (2,580 per-file hashes)
  working\M1-A\BF_StyleA_Forest.glb
  working\M1-A\BF_StyleA_Village.glb
  working\M1-A\BF_StyleA_Resources.glb
  working\M1-A\build_m1a.py, M1A_build_report.json
```

The binaries are not committed to GitHub (vault rule: no binary asset library in Git).

## 3. Build

- Tool: `tools/makeover/build_m1a.py` (committed). Same method as the vault's `_tools/pack_glb.py` (buffers and image embedded into one GLB, textures capped at 1024 px), extended to merge many models into one package. Each member becomes one top-level node, so Roblox imports it as one MeshPart or a small Model, named after the source model. Members sit on an 8 m inspection grid. Geometry, normals and UVs are copied byte for byte from the originals. One shared material and one embedded texture per package. No extensions and no external URIs.
- 7 Village members have sub-parts that keep their original transforms: lumbermill (saw, top), windmill (top, fan), watermill (wheel), tower A and B (tops), and both gate fences (door).
- Independent check of each GLB: valid GLB 2.0 header and chunks; all accessors inside the buffer; indices in range; 0 non-unit normals; 0 degenerate triangles; UVs within 0–1; exactly 1 image, 1 material, 1 texture.

| Package | Models | Nodes | Triangles | Bytes | SHA-256 |
|---|---:|---:|---:|---:|---|
| BF_StyleA_Forest | 44 | 44 | 23,304 | 880,632 | `bc00e733c807a2d4…` |
| BF_StyleA_Village | 36 | 45 | 28,645 | 1,587,048 | `180940e9f647ccce…` |
| BF_StyleA_Resources | 10 | 10 | 7,556 | 478,944 | `1c906ad9786e1b39…` |

Full hashes, per-member triangles and sizes: [M1A_build_report.json](M1A_build_report.json).

### Composition note (for owner review)

The M0/M1 plan described Village as "11 buildings, 5 fences, bridges and stages, 16 props, 4 stumps". The approved shortlist has **no bridge or stage pieces**, only 4 fence pieces. To avoid adding unreviewed assets, Village has **4 fences and 17 props** (the 17th is `resource_lumber`, which the M0/M1 plan named as a pick). The total stays 36. Of the 12 shortlisted blue buildings, the mine is left out (Timber Haven has no mining). Scale: KayKit units are metres. The buildings are about 3–6 studs tall at import scale and will be scaled about ×5 to the 20 × 16 station footprints during integration.

## 4. Members

### BF_StyleA_Forest — 44 models, 23,304 triangles, texture `forest_texture.png` 1024×1024

File `BF_StyleA_Forest.glb`, 880,632 bytes, SHA-256 `bc00e733c807a2d4c3daa9e4e3f2713da0c649a03a3bbcaabb1b9b0b357e502c`

| # | short_id | Model | Group | Triangles | Parts | Size (m) |
|---|---|---|---|---:|---:|---|
| 1 | `a4a3072d5e20` | Tree_1_A_Color1 | tree | 530 | 1 | 3.181 × 4.161 × 3.251 |
| 2 | `f33c03e79d74` | Tree_1_B_Color1 | tree | 636 | 1 | 4.007 × 4.93 × 3.445 |
| 3 | `9816a7916fbf` | Tree_1_C_Color1 | tree | 1,364 | 1 | 6.691 × 7.814 × 5.753 |
| 4 | `f33e293a089d` | Tree_2_A_Color1 | tree | 336 | 1 | 2.6 × 4.675 × 2.0 |
| 5 | `33a129558004` | Tree_2_B_Color1 | tree | 492 | 1 | 3.7 × 6.042 × 2.1 |
| 6 | `ad470c400603` | Tree_2_C_Color1 | tree | 648 | 1 | 4.6 × 6.92 × 3.4 |
| 7 | `a3af7ca0a683` | Tree_2_D_Color1 | tree | 1,428 | 1 | 4.74 × 8.088 × 4.034 |
| 8 | `e2a97ef2677e` | Tree_2_E_Color1 | tree | 1,560 | 1 | 6.051 × 8.792 × 5.677 |
| 9 | `1b2b2e90e499` | Tree_3_A_Color1 | tree | 978 | 1 | 3.093 × 3.507 × 3.093 |
| 10 | `3497da7d34ce` | Tree_3_B_Color1 | tree | 988 | 1 | 4.129 × 4.353 × 4.129 |
| 11 | `68788efa6539` | Tree_3_C_Color1 | tree | 2,228 | 1 | 5.632 × 5.792 × 4.625 |
| 12 | `5eb7d2c7028c` | Tree_4_A_Color1 | tree | 404 | 1 | 2.007 × 5.274 × 2.004 |
| 13 | `bbb5f1c9ea87` | Tree_4_B_Color1 | tree | 522 | 1 | 2.574 × 6.943 × 2.27 |
| 14 | `7c3b2ff53503` | Tree_4_C_Color1 | tree | 982 | 1 | 3.735 × 10.774 × 2.869 |
| 15 | `c90a41e78cf4` | Tree_Bare_1_A_Color1 | bare | 324 | 1 | 1.129 × 2.857 × 1.034 |
| 16 | `67c7aaddf7f5` | Tree_Bare_1_B_Color1 | bare | 332 | 1 | 1.965 × 3.251 × 1.451 |
| 17 | `0741ee6c2489` | Tree_Bare_1_C_Color1 | bare | 936 | 1 | 3.737 × 5.255 × 2.074 |
| 18 | `e55cbdd064c4` | Tree_Bare_2_A_Color1 | bare | 404 | 1 | 1.196 × 3.843 × 0.6 |
| 19 | `4486ca8127ac` | Tree_Bare_2_B_Color1 | bare | 448 | 1 | 1.788 × 5.542 × 0.664 |
| 20 | `c54c14a3589d` | Tree_Bare_2_C_Color1 | bare | 634 | 1 | 1.578 × 7.614 × 1.104 |
| 21 | `208520ceed31` | Bush_1_E_Color1 | bush | 552 | 1 | 1.575 × 0.808 × 1.317 |
| 22 | `86df089c5ede` | Bush_3_A_Color1 | bush | 208 | 1 | 1.033 × 0.485 × 1.033 |
| 23 | `1b3ab9620be2` | Bush_1_C_Color1 | bush | 168 | 1 | 1.204 × 0.807 × 1.204 |
| 24 | `bf2e7deb1c3e` | Bush_2_C_Color1 | bush | 108 | 1 | 1.32 × 1.32 × 1.32 |
| 25 | `c3bb3accec3e` | Bush_2_E_Color1 | bush | 476 | 1 | 2.348 × 1.332 × 2.006 |
| 26 | `183cc716bb8f` | Bush_3_C_Color1 | bush | 272 | 1 | 2.49 × 1.151 × 2.49 |
| 27 | `c46afb9b93fa` | Bush_4_C_Color1 | bush | 108 | 1 | 1.581 × 1.302 × 1.581 |
| 28 | `0e186e9ff5f9` | Bush_4_E_Color1 | bush | 284 | 1 | 2.696 × 1.302 × 2.279 |
| 29 | `4f163642914e` | Rock_1_J_Color1 | rock | 521 | 1 | 3.391 × 3.356 × 3.757 |
| 30 | `4337604abbf0` | Rock_3_K_Color1 | rock | 168 | 1 | 2.608 × 2.223 × 2.59 |
| 31 | `5d3ca5ae6731` | Rock_1_K_Color1 | rock | 529 | 1 | 3.689 × 3.648 × 3.13 |
| 32 | `692ae3b59e8d` | Rock_1_M_Color1 | rock | 528 | 1 | 3.905 × 3.516 × 2.711 |
| 33 | `f930b914202a` | Rock_1_N_Color1 | rock | 355 | 1 | 2.305 × 4.498 × 2.243 |
| 34 | `ef36cd2b0640` | Rock_1_P_Color1 | rock | 405 | 1 | 2.208 × 4.006 × 1.838 |
| 35 | `742829d5f500` | Rock_2_E_Color1 | rock | 438 | 1 | 3.168 × 2.862 × 3.307 |
| 36 | `f3a25ee66e34` | Rock_2_G_Color1 | rock | 488 | 1 | 3.093 × 3.196 × 3.729 |
| 37 | `91fe1a879ac2` | Rock_3_B_Color1 | rock | 84 | 1 | 0.819 × 1.028 × 0.847 |
| 38 | `8a4871791242` | Rock_3_G_Color1 | rock | 168 | 1 | 1.862 × 2.0 × 1.734 |
| 39 | `f8ae61af31d8` | Rock_3_M_Color1 | rock | 320 | 1 | 3.434 × 3.6 × 2.809 |
| 40 | `ed84dd3a75d9` | Rock_3_Q_Color1 | rock | 320 | 1 | 4.65 × 3.717 × 4.478 |
| 41 | `4f284dccfda5` | Grass_2_C_Singlesided_Color1 | grass | 168 | 1 | 0.872 × 0.934 × 0.738 |
| 42 | `ace95c72bb91` | Grass_1_C_Singlesided_Color1 | grass | 126 | 1 | 0.734 × 0.58 × 0.725 |
| 43 | `a58e4c82ac12` | Grass_1_D_Singlesided_Color1 | grass | 168 | 1 | 1.042 × 0.584 × 1.186 |
| 44 | `515521f2cd25` | Grass_2_D_Singlesided_Color1 | grass | 168 | 1 | 1.083 × 0.934 × 1.343 |

### BF_StyleA_Village — 36 models, 28,645 triangles, texture `hexagons_medieval.png` 1024×1024

File `BF_StyleA_Village.glb`, 1,587,048 bytes, SHA-256 `180940e9f647ccceb23a67ef2c7bb00bafad94b3c46e083ff337577724a8e0d7`

| # | short_id | Model | Group | Triangles | Parts | Size (m) |
|---|---|---|---|---:|---:|---|
| 1 | `d6be04f2adef` | building_market_blue | building | 3,125 | 1 | 1.799 × 0.982 × 1.316 |
| 2 | `7d965075dbd6` | building_blacksmith_blue | building | 2,410 | 1 | 1.288 × 0.985 × 1.245 |
| 3 | `ae022406de00` | building_lumbermill_blue | building | 3,170 | 3 | 1.367 × 1.054 × 1.027 |
| 4 | `275a50521f39` | building_tavern_blue | building | 2,992 | 1 | 1.172 × 1.397 × 1.332 |
| 5 | `babba4cf0762` | building_tower_A_blue | building | 2,138 | 2 | 0.93 × 1.5 × 1.111 |
| 6 | `1ca54cf08de6` | building_tower_B_blue | building | 2,418 | 2 | 0.93 × 1.5 × 1.111 |
| 7 | `c3ba4792d246` | building_home_A_blue | building | 1,011 | 1 | 0.792 × 0.93 × 0.854 |
| 8 | `901723909489` | building_home_B_blue | building | 1,393 | 1 | 0.875 × 1.28 × 1.099 |
| 9 | `9f1fb649d89e` | building_well_blue | building | 726 | 1 | 0.652 × 0.826 × 0.751 |
| 10 | `9c5010ea9218` | building_windmill_blue | building | 2,653 | 3 | 1.126 × 0.685 × 0.794 |
| 11 | `fafd3a5c9a10` | building_watermill_blue | building | 1,921 | 2 | 0.989 × 1.568 × 1.236 |
| 12 | `737a3af41d59` | fence_wood_straight | fence | 212 | 1 | 0.1 × 0.55 × 1.155 |
| 13 | `3ec0a77e9a4b` | fence_wood_straight_gate | fence | 308 | 2 | 0.14 × 0.65 × 1.155 |
| 14 | `77f22fce16c0` | fence_stone_straight | fence | 284 | 1 | 0.2 × 0.269 × 1.155 |
| 15 | `11a5010d3896` | fence_stone_straight_gate | fence | 296 | 2 | 0.2 × 0.269 × 1.155 |
| 16 | `510c75dd0f39` | tree_single_A_cut | stump | 16 | 1 | 0.17 × 0.33 × 0.162 |
| 17 | `ff5cb04fb25e` | tree_single_B_cut | stump | 38 | 1 | 0.181 × 0.237 × 0.19 |
| 18 | `25b6f0830285` | trees_A_cut | stump | 288 | 1 | 1.664 × 0.21 × 1.685 |
| 19 | `9cf756f9fc27` | trees_B_cut | stump | 266 | 1 | 1.402 × 0.173 × 1.461 |
| 20 | `9c89a1591700` | barrel | prop | 240 | 1 | 0.201 × 0.212 × 0.201 |
| 21 | `836b0e3cda1f` | bucket_empty | prop | 128 | 1 | 0.14 × 0.125 × 0.14 |
| 22 | `39791011fed1` | bucket_water | prop | 128 | 1 | 0.14 × 0.105 × 0.14 |
| 23 | `5cd4fb4ff5dd` | crate_A_big | prop | 132 | 1 | 0.21 × 0.21 × 0.21 |
| 24 | `7da5bd2cbb55` | crate_A_small | prop | 132 | 1 | 0.14 × 0.14 × 0.14 |
| 25 | `6583b1455e94` | crate_B_big | prop | 132 | 1 | 0.21 × 0.21 × 0.21 |
| 26 | `eaf243aefbe0` | crate_long_A | prop | 522 | 1 | 0.4 × 0.15 × 0.2 |
| 27 | `f17238cdaf1f` | crate_long_C | prop | 266 | 1 | 0.4 × 0.199 × 0.2 |
| 28 | `f28727cbff29` | crate_open | prop | 260 | 1 | 0.332 × 0.206 × 0.2 |
| 29 | `d364dfeaf2ce` | flag_blue | prop | 48 | 1 | 0.055 × 0.277 × 0.264 |
| 30 | `ed997af181ed` | ladder | prop | 84 | 1 | 0.253 × 0.77 × 0.051 |
| 31 | `2e9da9fab30c` | pallet | prop | 72 | 1 | 0.3 × 0.08 × 0.3 |
| 32 | `ccbad5817510` | sack | prop | 92 | 1 | 0.107 × 0.065 × 0.16 |
| 33 | `25e3bd866873` | tent | prop | 86 | 1 | 0.516 × 0.516 × 0.516 |
| 34 | `2fd88c5beac0` | weaponrack | prop | 42 | 1 | 0.2 × 0.24 × 0.13 |
| 35 | `cdf778581e89` | wheelbarrow | prop | 396 | 1 | 0.238 × 0.188 × 0.506 |
| 36 | `d72ac01f2d9b` | resource_lumber | prop | 220 | 1 | 0.686 × 0.21 × 0.33 |

### BF_StyleA_Resources — 10 models, 7,556 triangles, texture `resource_bits_texture.png` 1024×1024

File `BF_StyleA_Resources.glb`, 478,944 bytes, SHA-256 `1c906ad9786e1b39d1a3cacf99d15113df1054018d465ce1507e8af4578ee56e`

| # | short_id | Model | Group | Triangles | Parts | Size (m) |
|---|---|---|---|---:|---:|---|
| 1 | `a07d85518deb` | Wood_Log_A | wood | 756 | 1 | 0.721 × 0.733 × 1.35 |
| 2 | `8e4fb1916d1f` | Wood_Log_B | wood | 580 | 1 | 0.549 × 0.551 × 1.35 |
| 3 | `ce24860bc28c` | Wood_Log_Stack | wood | 3,576 | 1 | 1.677 × 1.498 × 1.5 |
| 4 | `b3a52b6bda12` | Wood_Plank_A | wood | 28 | 1 | 0.4 × 0.15 × 1.5 |
| 5 | `dab15d077ab2` | Wood_Plank_B | wood | 52 | 1 | 0.4 × 0.15 × 1.5 |
| 6 | `2565507f7444` | Wood_Plank_C | wood | 76 | 1 | 0.4 × 0.15 × 1.5 |
| 7 | `281c84a9a3b1` | Wood_Planks_Stack_Large | wood | 1,176 | 1 | 1.666 × 1.223 × 1.615 |
| 8 | `a53743328785` | Wood_Planks_Stack_Medium | wood | 704 | 1 | 1.666 × 0.623 × 1.615 |
| 9 | `568c96d26e85` | Wood_Planks_Stack_Small | wood | 248 | 1 | 0.846 × 0.323 × 1.6 |
| 10 | `883724c44118` | Gold_Nuggets | reward | 360 | 1 | 0.929 × 0.475 × 0.85 |


## 5. Upload results

The first two attempts were refused by Studio because the upload folder was not approved. Studio's MCP Permissions listed `C:/Windows/System32` instead. The owner corrected the approved directory, and the uploads then succeeded:

| Package | Roblox asset ID | Type | Creator | Moderation | Revision time (UTC) |
|---|---|---|---|---|---|
| BF_StyleA_Forest | **73726476288726** | Model | user 394034825 | Approved | 2026-11-29T21:56:18Z |
| BF_StyleA_Village | **119167768377579** | Model | user 394034825 | Approved | 2026-11-29T21:56:27Z |
| BF_StyleA_Resources | **113951786971731** | Model | user 394034825 | Approved | 2026-11-29T21:56:24Z |

Open Cloud reports `isPublished: true`, which for a Model means it exists in the owner's inventory. Creator Store distribution was not requested.

## 6. Quarantine inspection (private dev place)

Imported with `GetObjects` into `ServerStorage.M1AQuarantine` (kept as the import record):

| Package | Members | MeshParts | Untextured | Missing mesh | Scripts | Other classes |
|---|---:|---:|---:|---:|---:|---|
| Forest | 44 | 44 | 0 | 0 | 0 | none (Model only) |
| Village | 36 | 45 | 0 | 0 | 0 | none |
| Resources | 10 | 10 | 0 | 0 | 0 | none |

- **Scale:** imported 1 metre = 1 stud, so all members are scaled during integration.
- **Orientation:** Y up; building fronts face −Z, the same side as the station counters.
- **Pivots:** at the source origin (trunk base for trees).
- **Imported defaults:** parts came in unanchored with collision on. The runtime bank sets them anchored, with no touch, and collision only where stated.

The 14 tree templates were baked with a `SurfaceAppearance` tint per rarity, then rebuilt as fresh Models at base scale 1. Without that rebuild, the existing tree code's absolute `ScaleTo` shrank the crowns back to their 1-metre size; this was found in Play and fixed.
