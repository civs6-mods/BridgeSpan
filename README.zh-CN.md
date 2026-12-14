# BridgeSpan 自由造桥

[![Steam 创意工坊当前订阅人数及公开评分](https://raw.githubusercontent.com/civs6-mods/.github/main/assets/workshop/BridgeSpan.zh-CN.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919) [![最新版本](https://img.shields.io/github/v/release/civs6-mods/BridgeSpan?include_prereleases&sort=date&label=%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC&color=2563a1)](https://github.com/civs6-mods/BridgeSpan/releases) [![GitHub 下载量](https://img.shields.io/github/downloads-pre/civs6-mods/BridgeSpan/total?label=GitHub%20%E4%B8%8B%E8%BD%BD%E9%87%8F&color=08765f)](https://github.com/civs6-mods/BridgeSpan/releases)

[English](README.md) · **简体中文** · [Steam 创意工坊订阅 v55](https://steamcommunity.com/sharedfiles/filedetails/?id=3838759919) · [下载 v55 安装包](https://github.com/civs6-mods/BridgeSpan/releases/download/v55/BridgeSpan-v55.zip)

**在《文明 VI》的浅海和湖面上，自由修建连接两岸的桥梁。** 陆军和商人可以过桥，船只仍可穿过桥身水格。

- **1 格石桥、2 格和 3 格跨海大桥**，直接由城市生产。
- 同一城市可以造多座桥；确认前预览桥身和两岸，有多个合法方案时自由选择。
- 普通地图上可见施工中的桥，遭到掠夺后可在城市生产面板维修。

适用于 **Windows Steam 版 ·《风云变幻》· 单人游戏**，支持与《和而不同》搭配使用。游戏内按钮与提示支持简体中文和英语，跟随游戏语言切换。

> 如果你喜欢在《文明6》里自由造桥，也欢迎点一下本页右上角的 **⭐ Star**，支持这个开源项目。谢谢！

## 实机展示

三格跨海大桥连接两岸，截图来自《文明 VI》游戏内。点击图片可观看实机演示。

[![游戏内的三格跨海大桥，连接水域两端的陆地](workshop/gallery/01-three-tile-sea-bridge.jpg)](https://www.youtube.com/watch?v=GI03Ihe2g_Y)

| 一格石桥 | 船只仍可通行 |
| --- | --- |
| ![游戏内的一格石桥](workshop/gallery/02-one-tile-stone-bridge.jpg) | ![船只经过跨海大桥的桥身水格](workshop/gallery/08-naval-crossing.jpg) |

[观看实机演示（YouTube）](https://www.youtube.com/watch?v=GI03Ihe2g_Y)：修桥前后路径对比、水陆通行，以及三种跨度的桥梁效果。

## 当前版本

[直接下载自由造桥 v55 安装包](https://github.com/civs6-mods/BridgeSpan/releases/download/v55/BridgeSpan-v55.zip) · [查看历史版本](https://github.com/civs6-mods/BridgeSpan/releases)

**v55 · 2026 年 12 月 13 日**

桥身可以覆盖鱼、螃蟹等可移除的加成资源。选好路线后，确认框会逐格列出将移除的资源、地貌和改良设施。取消后保留原状。确认并开工时，整座桥一次清除清单中的所有内容，不会获得收获收益。旧版存档中已开工的桥沿用原来的清理时间。

## 安装与使用

订阅工坊，等待下载完成，在“额外内容”启用即可使用完整功能，不需要外部启动器。

手动安装时，先退出游戏，将下载的 ZIP 解压到 `Documents/My Games/Sid Meier's Civilization VI/Mods`。确认文件路径为 `Mods/BridgeSpan/BridgeSpan.modinfo`，再到“额外内容”启用自由造桥。手动升级时请整体替换旧模组文件夹。工坊版和本地版使用同一模组 ID，请保留一种安装方式。

石桥在原版科技树需要“工程”，在《和而不同》中需要“拱券”；跨海大桥需要“钢铁”。两类桥都需要“造船术”。在城市生产面板选桥，点击合法水格，检查方案、费用和移除提示后确认。

沿直线选择属于生产城市的连续浅水格，两端都要有可用陆地。奢侈资源、战略资源和其他区域会阻挡桥位。建有桥梁的存档请保持模组启用。

<details>
<summary>通行、受损与维修规则</summary>

陆军、船只和商路都由游戏寻路，包括从桥身侧面离开或登船。掠夺任意一格会损坏整座桥并移除各格的通行标记，受损后仍按原版规则移动。实测勇士可以走上受损桥格，桨帆船可以驶入桥身中间的水格。在城市生产面板使用区域维修，每完成一次修好一座桥。同城多座桥各自计算。载入工坊 v43 存档时，原来局部损坏的桥会转为整桥损坏。

</details>

## 地图与界面兼容性

| 模组 | 游戏内表现 |
| --- | --- |
| 真实河流（地图生成） | 地图生成的大河或湖泊中，允许建区域的浅水格可以造桥。完工后保留河流或湖泊地貌。 |
| 东北亚地图 | 选「大江（渡口）」可以造桥。「大江（普通）」沿用地图的区域禁建规则。 |
| Concise UI Reloaded 1.8.2 | 新旧生产面板都各显示一个石桥入口、一个跨海大桥入口。 |
| CQUI Community Edition 3.1 | 可以用金币和信仰购买单位，也可以切换单城和多城市生产队列。 |

两张地图都实测了 1、2、3 格桥。勇士从一岸步行到另一岸，桨帆船穿过桥身水格。[实测范围](docs/VERIFICATION.md) · [更新日志](CHANGELOG.md)

<details>
<summary>开发说明、仓库结构与打包</summary>

## 仓库结构

| 路径 | 内容 |
| --- | --- |
| `mod/` | v55 完整可安装包，含 Lua、SQL、界面、编译美术资源 |
| `art/damage/` | 三种跨度的可编辑 Blender 受损模型、构建脚本和资源模板 |
| `native/` | v46 及更早版本使用的游戏核心源码 |
| `tests/` | 选址、方案面板、清理、科技解锁、损坏与维修的离线回归 |
| `scripts/` | 包完整性验证、离线测试与 ZIP 打包 |
| `workshop/` | 工坊中英文说明、封面、截图及顺序 |
| `release-manifest.json` | v55 的 69 个安装文件 SHA-256 清单 |

快速验证与打包：

```sh
python scripts/verify.py
npm ci
python scripts/test.py
python scripts/package.py
```

生成 `dist/BridgeSpan-v55.zip`。打包命令见[开发说明](docs/DEVELOPMENT.md)。

</details>

## 问题诊断

[下载一键诊断工具](https://github.com/civs6-mods/BridgeSpan/releases/tag/diagnostics-v1.0.0)：遇到问题后打开客户端，点击“生成诊断包”，将桌面的 ZIP 和报错截图发给作者即可。工具自动查找并整理日志，无需安装，不会自动上传。[源码与说明](support/diagnostics/README.md)。

## 参与开发

欢迎通过 [Issues](https://github.com/civs6-mods/BridgeSpan/issues) 提交 Bug 和功能建议，也欢迎通过 Pull Request 参与翻译、测试、Lua / UI 开发及桥梁模型美术。

开始前请阅读[开发与打包说明](docs/DEVELOPMENT.md)。反馈问题时请提供游戏版本、规则集、启用模组、桥位截图和复现步骤；有问题发生前的存档更好。提交改动时请说明修改目的、验证方式和结果。

## 反馈与许可

反馈时请附桥位截图、复现步骤和启用模组；有问题发生前的存档更好。

项目代码采用 [MIT](LICENSE)。MinHook 保留其独立许可证和署名，见 [第三方说明](native/THIRD_PARTY_NOTICES.txt)。
