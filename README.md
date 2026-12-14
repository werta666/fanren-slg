# 万古仙途·道统演化

凡俗起微末 × 宗门模拟经营 × 天道卡牌羁绊 × 天骄修仙（v3.0 国风重构版）

一款 Godot 4 制作的中式修仙模拟经营游戏：从一座荒山小宗门开始，经营建筑与风水、培养弟子与血脉、抽卡结缘、抵御天灾、最终举派飞升。

## 环境要求

| 项目 | 说明 |
| --- | --- |
| 引擎版本 | **Godot 4.7 标准版**（不需要 .NET / C# 版） |
| 渲染后端 | GL Compatibility（工程已固定，低配机器与集成显卡也能运行） |
| 基准分辨率 | 1280 × 720，`canvas_items` 拉伸 + `expand` 适配 |

## 打开与运行

1. 克隆仓库到本地（路径尽量不要带空格）。
2. 打开 Godot 项目管理器 → **导入** → 选择根目录下的 `project.godot`。
3. 首次打开时 Godot 会自动导入全部素材，生成 `.godot/` 缓存目录，**此过程需要等待，属正常现象**。
4. 按 `F5` 运行；主场景为 `scenes/ui/title_screen.tscn`（标题界面 → 新游戏进入 `main_game.tscn`）。

## 目录结构

```
project.godot          工程配置：窗口、自动加载单例、渲染设置
export_presets.cfg     Windows 桌面导出预设
scenes/                24 个场景
  ├─ ui/               标题界面、HUD、18 个功能面板与弹窗
  ├─ world/            世界地图场景
  └─ cinematics/       三段过场动画
scripts/               106 个 GDScript
  ├─ autoload/         全局单例：GameData（静态数据）、GameState（运行时状态）、AudioManager
  ├─ data/             纯数据表：境界、天骄、血脉、建筑、卡牌、灾劫、丹药、风水等
  ├─ systems/          规则系统：修炼突破、遗传血脉、道统演化、编年史、存档
  ├─ world/            世界生成、地图、单位、战斗控制
  └─ ui/               各面板视图脚本（与 scenes/ui 一一对应）
assets/                原始素材（约 263 个资源）
  ├─ icons/ sprites/ tiles/ props/ ui/   美术资源
  ├─ audio/  videos/                     BGM、音效、过场视频
  ├─ shaders/ themes/                    水墨风着色器与 UI 主题
  └─ asset_manifest.json                 素材清单与配色规范
```

## 竹林开荒

开局有 20×20 格平整草地，中央为茅舍和农田留空。相同种子会生成相同的草木、石块和矿物。选中村民后右键点击资源，采尽即可在该格建造或铺路。大型建筑需要整片占地都空出来。

可建区和竹林之间留有两格宽的草地，不能建造或铺路。随纪元晋升，外围草地、竹林和迷雾一起向外移动，可建区依次扩到 32×32、48×48、64×64、80×80 格。边界外不生成地图区块。扩地和读档都会保留已有建筑、道路与采集进度。新地图使用独立的第 2 版存档，旧存档不会出现在读档列表中。

## NPC 驻岗与寻路

农民在田边耕作。伐木、采矿和采药等自动岗位各留一人往返搬运，全谷最多 4 名自动搬运工。全体采集指令共用一个岗位。其余工人到达采集点后驻岗，按距离和当地道路速度估算往返时间，照常扣减资源并结算入库。资源耗尽后会寻找新采集点。单独点选的采集、移动、营建和巡逻仍会实际移动。

可在 `scripts/world/world_map.gd` 调整自动搬运人数 `MAX_AUTO_HAULERS` 和每帧寻路次数 `MAX_UNIT_PATHS_PER_FRAME`。寻路累计耗时达到 `PATH_BUDGET_USEC` 后，剩余请求留到后续帧。

在 Godot 导入项目资源后，从项目根目录运行以下回归测试。三组测试均使用临时新局。

```sh
godot --headless --fixed-fps 60 --script res://tests/world_meadow.gd
godot --headless --fixed-fps 60 --script res://tests/world_navigation.gd
godot --headless --fixed-fps 60 --script res://tests/world_workforce.gd
```

## 协作约定

- **改数值先看 `scripts/data/`**：所有平衡性数据都在数据表里，与 UI 解耦，不需要动界面代码。
- **`assets/` 下的 `.import` 和 `.uid` 文件必须提交**。它们记录资源导入参数与唯一 ID，漏提交会导致队友那边大量资源丢失引用。
- **不要提交 `.godot/`**：这是引擎缓存（约 13MB、600+ 文件），每人本地自动生成，提交后反而引发导入冲突。
- **不要提交导出的 `.exe` / `.pck`**：发布包走 GitHub Releases 分发。
- 提交前建议在编辑器里按 `Ctrl+S` 保存全部场景，避免 `.tscn` 处于半修改状态。

## 导出 Windows 版

`export_presets.cfg` 已配置好 Windows Desktop 预设（x86_64、内嵌 pck）。注意其中的 `export_path` 指向作者本机路径，**第一次导出时请改成你自己的输出目录**，无需提交该修改。
