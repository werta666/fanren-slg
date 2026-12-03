extends PanelContainer
class_name PanelCaveWorld
## HUD overlay panel for exploring & upgrading an active Cave World outpost.

signal exit_requested()
signal upgrade_completed(b_id: String)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")
const CaveWorldsData := preload("res://scripts/data/cave_worlds_data.gd")
const CaveWorldSystem := preload("res://scripts/systems/cave_world_system.gd")

@onready var _lbl_title: Label = $Margin/VBox/Header/LblTitle
@onready var _lbl_aura: Label = $Margin/VBox/Header/LblAura
@onready var _lbl_explored: Label = $Margin/VBox/Header/LblExplored
@onready var _btn_exit: Button = $Margin/VBox/Header/BtnExitCave
@onready var _lbl_biome_info: Label = $Margin/VBox/LblBiomeInfo
@onready var _lbl_team: Label = $Margin/VBox/LblTeam
@onready var _upgrades_vbox: VBoxContainer = $Margin/VBox/UpgradesBox

var _outpost: Dictionary = {}


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "lacquer")
	if _btn_exit:
		XianxiaTheme.apply_button_variant(_btn_exit, "cinnabar")
		_btn_exit.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			exit_requested.emit()
		)
	refresh_ui()


func bind_outpost(outpost: Dictionary) -> void:
	_outpost = outpost
	refresh_ui()


func refresh_ui() -> void:
	if _outpost.is_empty():
		return
	var biome_id: String = String(_outpost.get("biome_id", "moss_grotto"))
	var biome_cfg: Dictionary = CaveWorldsData.get_biome(biome_id)
	var aura_val: float = CaveWorldSystem.compute_aura(_outpost)
	var exp_pct: float = float(_outpost.get("explored_pct", 0.0))

	if _lbl_title:
		_lbl_title.text = String(_outpost.get("name", "洞府秘境"))
	if _lbl_aura:
		_lbl_aura.text = "灵气浓度：%.0f" % aura_val
	if _lbl_explored:
		_lbl_explored.text = "探索度：%.0f%%" % exp_pct
	if _lbl_biome_info:
		var hazard: Dictionary = biome_cfg.get("hazard", {})
		_lbl_biome_info.text = "地貌：%s ｜ 险地：%s（%s）" % [
			String(biome_cfg.get("name", "古窟")),
			String(hazard.get("name", "无")),
			String(hazard.get("desc", "风平浪静")),
		]
	if _lbl_team:
		var team_uids: Array = _outpost.get("team_uids", [])
		_lbl_team.text = "驻扎探险队：%d 人（左键地面移动 · 点击宝物采集 · 点击妖兽交战）" % team_uids.size()

	_rebuild_upgrades()


func _rebuild_upgrades() -> void:
	if _upgrades_vbox == null:
		return
	for ch in _upgrades_vbox.get_children():
		ch.queue_free()

	var bldgs: Dictionary = _outpost.get("buildings", {})
	var cave_uid: int = int(_outpost.get("cave_uid", -1))

	for raw_id in CaveWorldsData.OUTPOST_UPGRADES.keys():
		var b_id: String = String(raw_id)
		var cfg: Dictionary = CaveWorldsData.OUTPOST_UPGRADES[b_id]
		var cur_lv: int = int(bldgs.get(b_id, 0))
		var max_lv: int = int(cfg.get("max_level", 3))

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var lbl: Label = Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.text = "%s (Lv.%d/%d) — %s" % [String(cfg.get("name", b_id)), cur_lv, max_lv, String(cfg.get("desc", ""))]
		row.add_child(lbl)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(130, 26)
		btn.add_theme_font_size_override("font_size", 11)
		if cur_lv >= max_lv:
			btn.text = "已满级"
			btn.disabled = true
		else:
			var cost: Dictionary = CaveWorldSystem.get_upgrade_cost(b_id, cur_lv)
			var parts: Array[String] = []
			for ck in cost.keys():
				parts.append("%s %d" % [GameData.get_res_cn(String(ck)), int(cost[ck])])
			btn.text = "扩建 (%s)" % "/".join(parts)
			XianxiaTheme.apply_compact_button_variant(btn, "jade")
			btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				var res: Dictionary = CaveWorldSystem.upgrade_outpost_building(GameState, cave_uid, b_id)
				if bool(res.get("ok", false)):
					if GameState.cave_outposts.has(cave_uid):
						_outpost = GameState.cave_outposts[cave_uid]
					refresh_ui()
					upgrade_completed.emit(b_id)
			)
		row.add_child(btn)
		_upgrades_vbox.add_child(row)
