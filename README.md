# BridgeSpan — Build Your Own Bridges

[![Current Steam Workshop subscribers and public rating](https://raw.githubusercontent.com/civs6-mods/.github/main/assets/workshop/BridgeSpan.en.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919) [![Latest release](https://img.shields.io/github/v/release/civs6-mods/BridgeSpan?include_prereleases&sort=date&label=Latest%20release&color=2563a1)](https://github.com/civs6-mods/BridgeSpan/releases) [![GitHub downloads](https://img.shields.io/github/downloads-pre/civs6-mods/BridgeSpan/total?label=GitHub%20downloads&color=08765f)](https://github.com/civs6-mods/BridgeSpan/releases)

[简体中文](README.zh-CN.md) · **English** · [Subscribe to v55 on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919) · [Download v55](https://github.com/civs6-mods/BridgeSpan/releases/download/v55/BridgeSpan-v55.zip)

**Build your own bridges across the coast and lakes in Civilization VI.** Connect the shores for land units and traders, while ships can still travel through the bridge's water tiles.

- Build **one-tile stone bridges** and **two- or three-tile sea bridges** through city production.
- Build several bridges in one city; preview the bridge and both shores before confirming a layout.
- See bridges under construction, then repair them through city production if they are pillaged.

For **Windows Steam · Gathering Storm · single-player**. Supports Harmony in Diversity. In-game controls follow your game language: English or Simplified Chinese.

> Enjoy building bridges with this mod? A **⭐ Star** at the top right of this page is a simple way to support the open-source project. Thank you!

## See it in game

A completed three-tile sea bridge, captured in Civilization VI. Click the image to watch the gameplay demo.

[![A three-tile sea bridge connecting two shores in Civilization VI](workshop/gallery/01-three-tile-sea-bridge.jpg)](https://www.youtube.com/watch?v=GI03Ihe2g_Y)

| One-tile stone bridge | Ships can still pass through |
| --- | --- |
| ![One-tile stone bridge in game](workshop/gallery/02-one-tile-stone-bridge.jpg) | ![A ship travelling through the water tiles of a sea bridge](workshop/gallery/08-naval-crossing.jpg) |

[Watch the gameplay demo on YouTube](https://www.youtube.com/watch?v=GI03Ihe2g_Y): routes before and after construction, land and naval passage, and all three bridge lengths.

## Current release

[Download BridgeSpan v55 for manual installation](https://github.com/civs6-mods/BridgeSpan/releases/download/v55/BridgeSpan-v55.zip) · [All mod releases](https://github.com/civs6-mods/BridgeSpan/releases)

**v55 · December 13, 2026**

Bridges can now replace eligible bonus resources such as Fish and Crabs. Review resources, features and improvements by tile before building. Cancelling leaves them intact. Construction clears the listed items from all bridge tiles as soon as work starts. Bridges already under construction in older saves keep their original clearing schedule. No harvest yields are awarded.

## Installation & use

Subscribe on Steam Workshop, wait for the download to finish, and enable BridgeSpan in Additional Content. No external launcher is required.

For manual installation, exit the game and extract the release ZIP into `Documents/My Games/Sid Meier's Civilization VI/Mods`. Check that `Mods/BridgeSpan/BridgeSpan.modinfo` exists, then enable BridgeSpan in Additional Content. For an upgrade, replace the entire previous mod folder. Use one installation method: the local copy and Workshop subscription share the same mod ID.

Stone bridges require **Engineering** in the standard technology tree, or **Arch** with Harmony in Diversity. Sea bridges require **Steel**. Both types also require **Shipbuilding**. Select a bridge in city production, choose a valid water tile, and confirm the layout, cost and removal warnings.

Choose a straight line of shallow water belonging to the city building the bridge, with usable land at both ends. Luxuries, strategic resources and other districts block placement. Keep BridgeSpan enabled in saves containing its bridges.

<details>
<summary>More about movement, damage and repair</summary>

Land units, ships and traders use standard game pathfinding, including entry, exit and embarkation at the side of a bridge. Pillaging any segment damages the entire bridge and removes its crossing components. Standard movement still applies: in testing, a Warrior walked onto a damaged bridge tile and a Galley sailed into the middle tile. City production repairs one bridge per district repair order, like a Canal. Each bridge in the same city has its own condition. When upgrading a Workshop v43 save, a partially damaged bridge becomes damaged along its full span.

</details>

## Map and UI compatibility

| Mod | What to expect |
| --- | --- |
| Real Rivers for Random Maps | On generated Great Rivers and lakes, choose shallow tiles that allow districts. Construction preserves the river or lake feature. |
| Northeast Asia | Build on Great River ferry tiles (大江（渡口）). Ordinary Great River tiles (大江（普通）) block districts. |
| Concise UI Reloaded 1.8.2 | Both production views show one Stone Bridge entry and one Sea Bridge entry. |
| CQUI Community Edition 3.1 | Gold and Faith purchases and the single-city and multi-city queues work with BridgeSpan enabled. |

In-game map tests covered all three spans. A Warrior walked across each completed bridge and a Galley sailed through its water tiles. [Test scope](docs/VERIFICATION.md) · [Changelog](CHANGELOG.md)

<details>
<summary>Development, repository layout and packaging</summary>

## Repository layout

| Path | Contents |
| --- | --- |
| `mod/` | Complete v55 installable package: Lua, SQL, UI, and compiled art |
| `art/damage/` | Editable damaged Blender models, build scripts and resource templates for all three spans |
| `native/` | Historical game-core sources for v46 and earlier |
| `tests/` | Offline placement, picker, clearance, technology, damage and repair regressions |
| `scripts/` | Package verification, offline tests and ZIP packaging |
| `workshop/` | English, Simplified Chinese and combined descriptions, cover, screenshots and gallery order |
| `release-manifest.json` | SHA-256 hashes for the 69 v55 package files |

Quick verification and packaging:

```sh
python scripts/verify.py
npm ci
python scripts/test.py
python scripts/package.py
```

The ZIP is written to `dist/BridgeSpan-v55.zip`. See the [development guide](docs/DEVELOPMENT.md).

</details>

## Diagnostics

[Download the one-click diagnostics client](https://github.com/civs6-mods/BridgeSpan/releases/tag/diagnostics-v1.0.0). After encountering a problem, click **生成诊断包** (Create diagnostics package) and send the desktop ZIP plus an error screenshot to the author. Log selection is automatic; no installation or automatic upload. The current UI is in Simplified Chinese. [Source and details](support/diagnostics/README.md).

## Contributing

Use [Issues](https://github.com/civs6-mods/BridgeSpan/issues) for bug reports and feature suggestions. Pull requests for translations, testing, Lua / UI development, and bridge models or art are welcome.

Read the [development and packaging guide](docs/DEVELOPMENT.md) before starting. For reports, include the game version, ruleset, enabled mods, bridge screenshots and reproduction steps; a save from before the issue is especially useful. For pull requests, explain the purpose of the change and how it was verified, including the results.

## Feedback & license

For bug reports, include screenshots, reproduction steps and enabled mods. A save from before the issue helps.

Project code is [MIT licensed](LICENSE). MinHook retains its own license and attribution; see [third-party notices](native/THIRD_PARTY_NOTICES.txt).
