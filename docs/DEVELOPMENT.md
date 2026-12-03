# BridgeSpan 开发、验收与发布

本仓库维护《文明 VI》自由造桥。贡献者和项目级 [Codex Skill](../.agents/skills/bridgespan-dev-release/SKILL.md) 共用本手册。以下命令在仓库根目录执行。

## 1. 定位改动和复现入口

从当前 `origin/main` 开一个主题分支。工作区里有其他版本或未提交修改时，可用独立 worktree。用 `git remote -v` 确认仓库为 `civs6-mods/BridgeSpan`，用 `mod/BridgeSpan.modinfo` 确认版本。对线上问题，同时记下玩家使用的工坊版本、游戏规则集、渲染器、第三方模组和复现步骤。存档问题优先使用触发前的存档副本。

| 要改的行为 | 仓库入口 |
| --- | --- |
| 桥位、朝向、预览、点击确认 | `mod/BridgeSpan_DistrictCommon.lua`、`mod/WorldInput_BridgeSpan.lua`、`mod/BridgeSpan_PlacementPicker.lua` |
| 城市施工、桥段完工、受损与维修、读档恢复 | `mod/BridgeSpan_DistrictGameplay.lua`、`mod/Districts.sql`、`mod/Worksites.sql` |
| 生产和购买列表、第三方生产面板 | `mod/BridgeSpan_ProductionList.lua`、`mod/ProductionPanel_BridgeSpan.lua`、`mod/ToolTipLoader_BridgeSpanUI.lua` |
| 科技、名称与提示 | `mod/Unlock.sql`、`mod/Text.xml` |
| 美术 | `mod/ArtDefs/`、`mod/Platforms/`，受损模型的可编辑源和构建流程在 `art/damage/` |

`mod/` 是完整安装目录。新增运行时文件要同步 `.modinfo` 的文件声明及相应加载动作。v47 起，游戏通过桥面建筑登记通行能力，移动和商路由原版核心计算。`native/` 保留早期实现。

**自定义生产面板。** 从 v52 起，BridgeSpan 通过直接或间接加载 `ToolTipHelper` 的上下文接入 `GetData`、`GetDataHelper`、`GetPanelData` 或 `View(data)`。自定义面板也可在自身上下文加载 `include("BridgeSpan_ProductionList")`，绘制前调用 `local visible = BridgeSpan_FilterProductionData(data)`。传入当前展示的 `City` 和原版格式的 `DistrictItems`、`DistrictPurchases` 或合并的 `Districts`。用返回值绘制，保留原始缓存和面板自己的购买、队列回调。地图选址依赖当前 `WorldInput` 的区域放置函数。

## 2. 本地验证与实机验收

准备 Python 3.10+、Node.js、npm。在干净发布基线上可先运行 `python scripts/verify.py`。开发时运行：

```sh
npm ci --ignore-scripts
python scripts/test.py
```

离线套件直接加载 `mod/`，覆盖 Lua 界面、SQL 规则、本地化、桥梁登记和美术文件。改动安装文件后，与上一版冻结清单的哈希差异是预期结果。审查实际改动后，在准备候选时才更新清单。

**在 Windows Steam《风云变幻》单人局复现。** 退出游戏，将候选 `mod/` 的内容放入测试用的 `Documents/My Games/Sid Meier's Civilization VI/Mods/BridgeSpan/`。工坊版与手动版共享模组 ID。使用单独测试环境或临时模组配置，确保只加载目标副本。通过 `Modding.log` 的加载路径、模组版本和实际文件哈希确认运行的是本次候选。若借用日常配置，先备份将动到的模组配置、选项和存档；结束后退出游戏、移走测试副本，恢复并核对备份。

按改动选择场景，保留一条能判定通过的观察：

| 改动 | 实机检查 |
| --- | --- |
| 地图兼容或选址 | 在目标地图自己的地块上从城市生产选桥，检查合法与禁建格、方向、确认、完工。声称支持 1～3 格时分别测三种跨度，并核对原有河湖地貌。 |
| 寻路或桥面规则 | 让陆军从一岸走到另一岸，让船实际穿过桥身。记录下令前后位置；商路、受损状态或读档有改动时追加对应场景。 |
| UI 兼容 | 分别启用反馈中的模组和版本。打开对应视图，实际点击建造、购买或队列操作，并从城市生产、单位数量或资源变化确认结果。 |
| 美术或存档迁移 | 在受影响的游戏视图查看施工、完工或损坏状态；用变更前存档副本载入、触发目标操作并再次读档。 |

将影响玩家的结论写入 [实机验收记录](VERIFICATION.md)，注明候选版本、环境、实际操作、结果和覆盖边界。调试接口若用于准备城市、科技或推进生产，记录其用途。原始日志、个人存档及本机路径可留在测试工作区。

## 3. 冻结候选与同步说明

1. 选定本次正式整数版本。保留既有模组 ID 和工坊条目 ID。更新 `mod/BridgeSpan.modinfo`、`workshop/item.json` 和 `release-manifest.json` 中的版本。清单的 `files` 使用相对 `mod/` 的路径和原始字节的 SHA-256。用 Git 差异核对新增、删除及变更文件，保留其余清单字段。
2. 将准备发出的文件与实际验收的副本逐项比较。若候选带有调试脚本或不同测试 ID，记录这些差别并确认正式包内容；玩法或界面文件在验收后又有实质变动时，复测相应场景。
3. 在 [CHANGELOG.md](../CHANGELOG.md) 顶部按 `## 数字版本 (YYYY-MM-DD)` 写中英文变更。同步 [英文首页](../README.md)、[英文镜像](../README.en.md)、[中文首页](../README.zh-CN.md) 的下载链接、规则、兼容范围；对应证据写入验收记录。工坊有玩家可见变化时同步 `workshop/description.zh-CN.bbcode`、`description.en-US.bbcode`、`description.bilingual.bbcode`。图片有变动时核对封面、画廊顺序及正文图链。
4. 在已冻结候选上执行下列 PowerShell 命令。打包器同时校验模组 ID、工坊元数据、声明文件集合、逐文件哈希和更新日志首条版本。它会读取生成的 ZIP 再核对内部文件。

```powershell
$releaseVersion = (Get-Content -Raw release-manifest.json | ConvertFrom-Json).version
$releaseTag = "v$releaseVersion"
python scripts/test.py
if ($LASTEXITCODE) { throw 'Offline regressions failed' }
python scripts/package.py --tag $releaseTag
if ($LASTEXITCODE) { throw 'Release package failed verification' }
```

产物为 `dist/BridgeSpan-v数字.zip` 和 `dist/release-notes.md`。ZIP 顶层是 `BridgeSpan/`，其中直接包含 `BridgeSpan.modinfo`。只改项目说明时，更新相关文档、验证链接并走 PR 即可。仅改线上工坊图文时走下文的页面更新流程。

## 4. GitHub 发布

提交主题分支并向 `main` 发起 PR，在说明中写出玩家可见变化和验收范围。等 [PR 工作流](../.github/workflows/pr-regression.yml) 的 `BridgeSpan offline regressions` 通过后合并。

需要发布安装包时，先刷新远端并从已合并的 PR 获取**准确的合并提交 SHA**。确认该提交包含验收的 `mod/` 和清单，读取该提交的版本。以下示例在 PowerShell 中执行，`$mergeSha` 填实际合并提交：

```powershell
git fetch origin main --tags
$releaseVersion = (git show "${mergeSha}:release-manifest.json" | ConvertFrom-Json).version
$releaseTag = "v$releaseVersion"
git ls-remote --tags origin "refs/tags/$releaseTag" "refs/tags/$releaseTag^{}"
```

确认远端尚无该标签，且提交属于 `origin/main` 后，运行 `git tag -a $releaseTag $mergeSha -m "BridgeSpan $releaseTag"` 与 `git push origin $releaseTag`。已有标签时先核对其指向和发布状态。诊断工具使用独立的 `diagnostics-v*` 标签。

[发布工作流](../.github/workflows/release.yml) 在标签提交上重新打包、跑回归并将 ZIP 附到对应 Release。等工作流完成，从 [GitHub Releases](https://github.com/civs6-mods/BridgeSpan/releases) 下载该版附件，与同一提交本地生成的 ZIP 比对 SHA-256，并从两个语言首页检查下载链接。已有标签遇到临时故障时，可在 Actions 里手动运行 **Publish BridgeSpan release** 并填该标签；已有附件会被下载比对。已公开的安装包需要更正时，使用新的整数版本。

## 5. Steam 工坊部署

工坊由有维护权限的 Steam 账号更新。GitHub 标签工作流只负责 GitHub Release。两边共用同一份已验收安装文件。

1. **准备上传内容。** 把同一发布 ZIP 解压到独立暂存目录。将直接包含 `BridgeSpan.modinfo` 的内层 `BridgeSpan/` 作为上传内容目录。列出其中全部相对路径并与冻结清单逐文件比对 SHA-256。上传器、日志和测试存档留在该目录外。
2. **核对目标。** 在已登录的发布工具中打开既有工坊条目。游戏 App ID 是 `289070`，Published File ID 是 `3838759919`。核对条目、账号权限、当前可见性及最近更新时间，避免覆盖其他维护者刚提交的修改。
3. **提交更新。** 使用支持更新已有条目的工坊发布工具。Steamworks 流程为 `StartItemUpdate` → `SetItemContent`（传上一步目录）→ `SubmitItemUpdate`（中英文更新说明）。等返回成功结果；若提示需接受工坊协议，由相应账号完成后再核对状态。仓库不分发维护者的本机上传器或凭据。
4. **同步页面。** 仅改图文时直接编辑指定语言的现有页面，保留安装内容；发布内容包也要按需另行同步有变化的标题、正文、封面或画廊。打开[中文工坊页](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919&l=schinese)和[英文工坊页](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919&l=english)，检查实际显示的语言、图片加载、顺序及可见性。
5. **模拟订阅者验收。** 通过 Steam 刷新或重新下载该条目，等下载结束。在相应 Steam 库的 `steamapps/workshop/content/289070/3838759919/` 读取实际文件集、`.modinfo` 版本和 SHA-256，逐项与发布清单比对。若本次涉及加载、安装或初始化，冷启动游戏，从日志确认实际加载的订阅副本，再走一次受影响入口。

在仓库根目录用 PowerShell 核对暂存目录或实际订阅副本。先把 `$contentDir` 设为直接包含 `BridgeSpan.modinfo` 的实际目录；仅在订阅目录执行后才能记录为回下载验证。

```powershell
$manifest = Get-Content -Raw release-manifest.json | ConvertFrom-Json
$expected = $manifest.files.PSObject.Properties
$root = (Resolve-Path -LiteralPath $contentDir -ErrorAction Stop).Path
$actual = @(Get-ChildItem -LiteralPath $root -File -Recurse -Force | ForEach-Object {
    $_.FullName.Substring($root.Length + 1).Replace('\', '/')
})
if (Compare-Object @($expected.Name) $actual -CaseSensitive) { throw 'File list differs' }
foreach ($entry in $expected) {
    $digest = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root $entry.Name)).Hash
    if ($digest -ne $entry.Value) { throw "SHA-256 mismatch: $($entry.Name)" }
}
"Verified v$($manifest.version), $($actual.Count) files"
```

**失败与收尾。** 工坊回调超时，先查原条目的更新时间、变更记录和订阅副本，再决定是否重试。若两个平台中只有一个成功，记录已成功的平台、版本和附件或条目，仅补做失败环节。若已发布包本身有问题，以修复后的新版本重新验收并同步两个平台。交付时给出 PR、标签或 Release、工坊条目，以及本次确实执行的测试和回下载结果。
