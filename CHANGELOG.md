# Changelog

## 55 (2026-12-13)

### 简体中文

- 确认并开工时，整座桥一次清除提示中列出的加成资源、地貌和改良设施。取消选址会保留原状。
- 旧版存档中已开工的桥沿用原来的清理时间。新桥完工时不会再次清理施工期间新出现的资源或设施。

### English

- Starting a bridge now clears the listed bonus resources, features and improvements from every tile at once. Cancelling placement leaves all tiles untouched.
- Bridges already in progress in older saves keep their original clearing schedule. Completing a new bridge cannot use the same approval to remove new resources or improvements.

## 54 (2026-12-13)

### 简体中文

- 造桥时可覆盖允许移除的鱼、螃蟹等加成资源。确认框按桥格列出要移除的资源、地貌和改良设施。取消会保留原状。
- 首格在开工时移除，中间格和末格在完工时移除。不会获得收获收益。不能覆盖战略资源、奢侈资源或其他区域。
- 修正同类桥已建成后，另一座桥的后续格可能因渔船等改良设施被错误排除的问题。

### English

- Bridges can replace eligible bonus resources such as Fish and Crabs. The confirmation lists resources, features and improvements by tile. Cancelling leaves them intact.
- The first tile is cleared at placement and the remaining tiles at completion. There are no harvest yields. Strategic resources, luxuries and other districts still block placement.
- Fixed valid bridge sites being excluded on improved water tiles after a similar bridge was built.

## 53 (2026-12-03)

### 简体中文

- 支持在《真实河流（地图生成）》允许建区域的大河与湖泊浅水格上造桥，完工后保留原有地貌。
- 支持在东北亚地图的「大江（渡口）」上造桥。「大江（普通）」仍沿用地图的区域建造限制。
- 已在真实河流自然生成的大河和东北亚原图渡口分别实测一格、两格、三格桥。每座桥均可完工，勇士全程步行过桥，桨帆船也能穿过桥格。

### English

- Bridges preserve river and lake features on shallow tiles that allow districts in Real Rivers for Random Maps.
- Bridges can span ferry tiles on the Northeast Asia map. The map's district restriction still applies to ordinary Great River tiles.
- In-game tests covered one-, two- and three-tile bridges on generated Great Rivers and on the Northeast Asia map's original ferry tiles. Warriors crossed each completed bridge on foot and galleys sailed through.

## 52 (2026-12-03)

### 简体中文

- Concise UI Reloaded 1.8.2 的新旧生产面板均只显示一个石桥入口和一个跨海大桥入口。已实测选定方向并开始生产石桥。
- CQUI Community Edition 3.1 的金币、信仰购买和生产队列可正常使用。实测购买了侦察兵和自然学家，并在单城和多城市队列间切换。

### English

- Fixed duplicate bridge entries in both production views of Concise UI Reloaded 1.8.2. Verified stone bridge placement and construction start in game.
- Restored gold and faith purchases and production queue access with CQUI Community Edition 3.1. Verified both purchases and switching between city and multi-city queues in game.

## 51 (2026-11-20)

### 简体中文

- 修复部分改良设施无法选择合法地块或点击建造的问题。已实测秦长城、穿山隧道和滑雪场。
- 地图钉保留石桥和跨海大桥两种图标。地图搜索合并重复桥名并按正确桥型匹配桥面。
- 地块提示、城市明细、收支报告和文明百科隐藏内部桥梁组件。城市逐座列桥，收支汇总保留原值。
- 金币和信仰购买列表隐藏只能通过生产建造的桥梁区域。

### English

- Restore valid placement targets and construction for improvements such as mountain tunnels and ski resorts, including with Harmony in Diversity.
- Show one map tack and one search suggestion for each visible bridge type. Index sea bridge segments under the sea bridge name.
- Hide internal bridge components in plot tooltips, city details, reports and the Civilopedia while retaining individual bridges and report totals.
- Exclude production-only bridge districts from Gold and Faith purchase options.

## 47 (2026-11-19)

- Use standard game movement for land units, ships and trade routes, including approaches at the side of the bridge.
- Remove BridgeSpan's game-core DLL, core selection, path updates and DLL health monitor from the installable package.
- A pillage removes the crossing components of one entire bridge. A native district repair restores them. Entry and embarkation on damaged tiles follow the game rules.
- Preserve the new bridge district and its spans when a delayed removal event arrives for a replaced legacy district.

## 44

- Add damaged models for all three spans, with each damaged segment reflected independently across all six directions.
- Replace per-segment repair entries with one city project per bridge. Completing it repairs every damaged segment of that bridge; other bridges are unaffected.
- Include all external texture payloads in the package and verify their manifest entries. Editable Blender sources and the asset build pipeline are included in the repository.
- Native crossing DLL and placement rules are unchanged. See [damaged-art and whole-bridge repair verification](docs/DAMAGED-BRIDGE-V44.md).

## 43

- One pillage damages one bridge tile and pays once. The internal crossing component shares the district's damaged state.
- Repairing the district restores its crossing component and land passage. Existing saves with a damaged internal component gain a normal district repair target.
- Support tiles have native repair entries without allowing standalone support construction. Separate bridge repair entries remain visible.
- Windows Steam DX12 three-tile bridge playtest and offline regressions: see [single-layer pillage verification](docs/SINGLE-LAYER-PILLAGE.md).

## 40

- Simplify the bilingual Workshop description and in-game summary.
- No gameplay or asset changes from version 39.

## 39

- Restore numbered bridge-layout choices and A/B shore previews.
- Confirm eligible feature/improvement removal before construction.
- Preserve confirmed support clearances across save/load and protect changed plots.
- Synchronize the in-game name and bilingual construction instructions.

Earlier experiments remain in the original development workspace; this repository starts with the verified version 40 package.
