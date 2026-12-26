<div align="center">

<img src="assets/ui/jade_valley.png" alt="万古仙途·道统演化" width="100%" />

# 万古仙途 · 道统演化

**凡俗起微末 × 宗门模拟经营 × 天道卡牌羁绊 × 诸天万宗天骄**

*一款基于 Godot 4 打造的中式青绿国风修仙模拟经营与大世界演化游戏*

[![Godot Engine](https://img.shields.io/badge/Godot-4.7_Standard-478CBF?style=flat-square&logo=godot-engine&logoColor=white)](https://godotengine.org/)
[![GDScript](https://img.shields.io/badge/Language-GDScript-355570?style=flat-square)](https://docs.godotengine.org/)
[![Renderer](https://img.shields.io/badge/Renderer-GL_Compatibility-3ea88e?style=flat-square)](#环境要求)
[![Resolution](https://img.shields.io/badge/Resolution-1280×720-c9a452?style=flat-square)](#环境要求)
[![Manuals](https://img.shields.io/badge/功法典籍-507_部-8a63d2?style=flat-square)](#内容规模一览)
[![Sects](https://img.shields.io/badge/诸天宗门-121_宗_/_435_名宿-d97706?style=flat-square)](#内容规模一览)
[![Tests](https://img.shields.io/badge/回归测试-11_组-22c55e?style=flat-square)](#回归测试)

[核心特色](#-核心特色) • [视觉预览](#-视觉预览) • [世界演进与架构](#-世界演进与架构) • [快速开始](#-快速开始) • [目录结构](#-目录结构) • [回归测试](#-回归测试) • [协作约定](#-协作约定)

</div>

---

## ✨ 核心特色

- **从凡俗部落到无上仙宗** — 开局仅三四凡人、毫无灵脉，从砍伐竹木、凿石打水、采摘野果起步；随自卫队探索迷雾、发现野生洞府、唤醒灵气时代，逐步走入筑基、金丹、元婴乃至飞升仙界。
- **青绿山水 × 无地块实景城坊** — 主山谷采用等距网格营造与迷雾开荒；九州大城、繁华商镇、宗门外市则切换为无地块手绘国风实景城坊，可自由纵览、领队游街、点击堂口交互与实景伐宗。
- **507 部功法典籍 × 六阶藏经阁** — 涵盖 **435 部策划精选典籍**（传承、盘古与十二祖巫、上古洞府失传、81 宗专属镇宗绝学、奇门孤本）与 **72 部按世界种子生成的散修小宗功法**，全数接入契合度、血脉门槛、炼体资格与战技特性计算。
- **121 宗诸天万派 × 435 名宗主/长老/天骄** — 绝世九宗、上流十八宗、中流二十七派、下流二十七派外加 40 座种子生成末流小宗，每宗皆配有完整 **宗主 · 太上/执事长老 · 宗门天骄** 名录（111 名手写名宿 + 种子生成），支持 **拜访请益、论道切磋、礼聘招揽** 与 **实景伐宗**。
- **天道卡牌与血脉遗传** — 纪元初始即可抽取天道卡牌构建羁绊；弟子拥有灵根、先天体质、血脉纯度（1~10 成）、性格、师徒/道侣关系与后代遗传体系，支持医治先天顽疾与放逐冗余人员。
- **真实时间九州行商与攻城** — 跨出山谷需真实赶路时间，激活城镇传送阵后可快速通商；支持针对邻邦重镇、九州城镇与敌对宗门发起实时攻城 / 伐宗战役，胜后纳入长期进贡。

---

## 🖼 视觉预览

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/sect_marketplace.jpg" alt="青绿山水宗门坊市" width="100%" /><br/>
      <sub><b>青绿国风 · 宗门坊市概念景</b> — 飞檐丹坊、灵光传送阵与远山古洞</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/gameplay_valley.png" alt="山谷开荒与战争迷雾" width="100%" /><br/>
      <sub><b>山谷开荒实机</b> — 纪元 0 凡俗部落、竹林迷雾、国风 HUD 与小地图</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/gameplay_city.png" alt="望江州城实景城坊" width="100%" /><br/>
      <sub><b>九州实景城坊</b> — 无地块手绘望江州城，126 处坊院、居民游走与堂口交互</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/gameplay_siege.png" alt="实景攻城战役" width="100%" /><br/>
      <sub><b>实景攻城战场</b> — 破城门、摧阵台、符阵齐袭与实景伐宗决战</sub>
    </td>
  </tr>
</table>

---

## 📊 内容规模一览

| 维度 | 统计数据 | 说明 |
| --- | --- | --- |
| 场景 (`scenes/`) | **26** 个 `.tscn` | 标题界面、HUD、18+ 功能面板与弹窗、世界地图、洞府/城坊/攻城实景、3 段过场 |
| 脚本 (`scripts/`) | **109** 个 `.gd` | `data` 25 · `systems` 33 · `ui` 22 · `world` 23 · autoload / 过场 / 入口 |
| 美术与音频 (`assets/`) | **761** 个源文件 | 角色/妖兽帧动画、建筑贴图、手绘城坊、洞府背景、国风 UI、BGM 与音效 |
| 功法典籍 (`ManualRegistry`) | **507** 部 | 435 部策划精选 + 72 部种子生成（覆盖凡下 ~ 帝上 `grade_tier 0..17`） |
| 诸天宗门 (`SectUniverseData`) | **121** 宗 | 绝世 9 · 上流 18 · 中流 27 · 下流 27 · 种子末流小宗 40 |
| 宗门名宿 (`SectRosterSystem`) | **435** 名 | 111 名手写宗主/长老/天骄 + 种子生成，均绑定所属宗门与本宗功法 |
| 自动化测试 (`tests/`) | **11** 组 | 覆盖开荒、城墙、寻路、驻岗、阶段门禁、迷雾外交、实景城坊、功法名录与 UI 流程 |

---

## 🧭 世界演进与架构

### 核心游玩演化流程

```mermaid
flowchart LR
    A["纪元 0 · 凡俗村落<br/>伐木采石 / 取水采果 / 天道卡牌"] --> B["探索迷雾 · 野生洞府<br/>组建自卫队 / 发现古修遗简"]
    B --> C["唤醒灵气 · 仙途初启<br/>吸引散修 / 宗门扶持 / 地下古墓"]
    C --> D["九州通商 · 实景城坊<br/>商镇坊市 / 传送阵 / 邻邦建交"]
    D --> E["诸天万宗 · 攻城伐宗<br/>拜访论道 / 礼聘天骄 / 镇宗绝学"]
    E --> F["渡劫飞升 · 道统永续<br/>灾劫考验 / 血脉传承 / 飞升仙界"]
```

### 工程分层架构

```mermaid
flowchart TD
    UI["UI 视图层 (scenes/ui + scripts/ui)<br/>标题 / HUD / 弟子 / 营造 / 外交名录 / 坊市 / 卡牌 / 编年史"]
    WORLD["世界与实景层 (scripts/world)<br/>主山谷 / 战争迷雾 / 手绘城坊 / 洞府秘境 / 实景攻城"]
    STATE["运行时状态 (GameState Autoload)<br/>历法 / 资源 / 居民 / 宗门宇宙 / 存档导出与导入"]
    SYS["纯规则系统 (scripts/systems)<br/>ManualRegistry · SectRosterSystem · ProdigySystem<br/>CultivationSystem · SiegeCampaignSystem · LivingWorldAI"]
    DATA["静态数据层 (scripts/data + GameData Autoload)<br/>境界 · 功法 · 宗门 · 名宿 · 建筑 · 卡牌 · 血脉 · 丹药 · 灾劫"]

    UI --> STATE
    WORLD --> STATE
    STATE --> SYS
    SYS --> DATA
    UI -.读取配置.-> DATA
    WORLD -.读取配置.-> DATA
```

---

## ⚙ 环境要求

| 项目 | 说明 |
| --- | --- |
| 引擎版本 | **Godot 4.7 标准版**（不需要 .NET / C# 版） |
| 渲染后端 | `GL Compatibility`（工程已固定，低配机器与集成显卡亦可流畅运行） |
| 基准分辨率 | `1280 × 720`，`canvas_items` 拉伸 + `expand` 适配 |

---

## 🚀 快速开始

1. 克隆仓库到本地（建议路径不含空格）：
   ```bash
   git clone https://github.com/werta666/fanren-slg.git
   cd fanren-slg
   ```
2. 打开 Godot 项目管理器 → **导入** → 选择根目录下的 `project.godot`。
3. 首次打开时 Godot 会自动导入全部素材并生成 `.godot/` 缓存目录，**请等待导入完成（属正常现象）**。
4. 按 `F5` 运行；启动场景为 `scenes/ui/title_screen.tscn`，点击新游戏进入 `main_game.tscn`。

---

## 📁 目录结构

```text
project.godot          工程配置：窗口、自动加载单例、渲染设置
export_presets.cfg     Windows 桌面导出预设
docs/
  └─ images/           README 展示用实机截图与概念插画
scenes/                26 个场景
  ├─ ui/               标题界面、HUD、功能面板与弹窗
  ├─ world/            世界地图、实景城坊、洞府与攻城场景
  └─ cinematics/       过场动画场景
scripts/               109 个 GDScript
  ├─ autoload/         GameData（静态门面）、GameState（运行时状态）、AudioManager
  ├─ data/             纯数据表：境界、功法、宗门、名宿、建筑、卡牌、血脉、灾劫等
  ├─ systems/          规则系统：ManualRegistry、SectRosterSystem、修炼、攻城、外交、存档
  ├─ world/            世界生成、等距城坊、手绘实景、洞府、单位与战斗控制
  └─ ui/               各面板视图脚本（与 scenes/ui 对应）
assets/                761 个源美术与音频资源
  ├─ anim/ sprites/ tiles/ props/ ui/ town_painted/ cave/
  ├─ audio/ videos/ shaders/ themes/
  └─ asset_manifest.json
tests/                 11 组 Godot 无头回归测试脚本
```

---

## 🌲 核心机制说明

### 竹林开荒与扩地
- 开局拥有 **20×20** 格平整草地，中央为茅舍和农田留空；相同种子生成相同的草木、石块与矿物。
- 选中村民后右键点击资源，采尽即可建造或铺路；大型建筑需整片占地为空。
- 可建区与竹林间留有两格草地缓冲带，不可建造或铺路。随纪元晋升，外围草地、竹林和迷雾同步外扩，可建区依次扩展为 **32×32 → 48×48 → 64×64 → 80×80** 格，已有建筑、道路与采集进度完整保留。

### NPC 驻岗与寻路性能预算
- 农民在田边耕作；伐木、采矿、采药等自动岗位各留一人往返搬运，全谷最多 `4` 名自动搬运工（`MAX_AUTO_HAULERS`），其余工人驻岗按距离与道路速度结算入库。
- 可在 `scripts/world/world_map.gd` 调整 `MAX_AUTO_HAULERS`、`MAX_UNIT_PATHS_PER_FRAME` 与寻路耗时预算 `PATH_BUDGET_USEC`。

### 功法与诸天万宗名录
- **宗门与功法绑定**：[sect_signature_manuals_data.gd](scripts/data/sect_signature_manuals_data.gd) 为全部 81 座固定宗门配置专属 `sect_id` 传承，[sect_generator.gd](scripts/systems/sect_generator.gd) 优先将本宗专属典籍编入其六阶藏经阁。
- **宗门名宿与互动**：[sect_roster_data.gd](scripts/data/sect_roster_data.gd) 与 [sect_roster_system.gd](scripts/systems/sect_roster_system.gd) 为 121 宗建立完整 **宗主 / 太上长老 / 长老 / 宗门天骄** 名录，可在「外交 → 诸天万宗图鉴」展开 `宗门人物(N)` 执行 **拜访请益 / 论道切磋 / 礼聘招揽**，并在实景伐宗时作为敌方主将与守山精英登场。

---

## 🧪 回归测试

导入项目资源后，可在项目根目录运行无头回归测试（均使用临时新局，不污染存档）：

```bash
godot --headless --fixed-fps 60 --script res://tests/world_meadow.gd
godot --headless --fixed-fps 60 --script res://tests/world_navigation.gd
godot --headless --fixed-fps 60 --script res://tests/world_workforce.gd
godot --headless --fixed-fps 60 --script res://tests/world_story_pillars.gd
godot --headless --fixed-fps 60 --script res://tests/world_expansion_richness.gd
godot --headless --fixed-fps 60 --script res://tests/world_fog_diplomacy.gd
godot --headless --fixed-fps 60 --script res://tests/world_living_towns.gd
godot --headless --fixed-fps 60 --script res://tests/world_progression_gating.gd
godot --headless --fixed-fps 60 --script res://tests/world_manuals_and_sect_roster.gd
godot --headless --fixed-fps 60 --script res://tests/world_walls.gd
godot --headless --fixed-fps 60 --script res://tests/ui_flow.gd
```

---

## 🤝 协作约定

- **改数值优先看 `scripts/data/`**：平衡性数据与 UI、规则系统解耦，一般无需改动界面代码。
- **必须提交 `.import` 与 `.uid`**：它们记录资源导入参数与 Godot 唯一 ID，漏提会导致队友资源引用丢失。
- **不要提交 `.godot/`**：本地引擎缓存会自动生成，提交易引发冲突。
- **不要提交导出产物（`.exe` / `.pck`）**：发布包通过 GitHub Releases 分发。
- 提交前请在编辑器内按 `Ctrl+S` 保存全部场景，避免 `.tscn` 处于半修改状态。

## 📦 导出 Windows 版

`export_presets.cfg` 已预设 Windows Desktop（`x86_64`、内嵌 `.pck`）。首次导出时请将 `export_path` 改为你本机的输出目录，无需提交该路径修改。
