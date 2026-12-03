class_name ManualVfxData
extends RefCounted
## Resolves cultivation manual dictionaries to VFX sheet IDs, tints, and scales.
## grade_tier >= 9 or explicit man_* -> custom VFX; grade_tier <= 8 -> tpl_* + school/grade tint & scale.

const TEMPLATE_IDS: PackedStringArray = [
	# Sword / Blade (4)
	"tpl_sword_slash", "tpl_blade_arc", "tpl_jianqi_thrust", "tpl_sword_rain",
	# Fire / Body (4)
	"tpl_fire_burst", "tpl_flame_wave", "tpl_body_quake", "tpl_fist_shock",
	# Ice / Water (4)
	"tpl_ice_lance", "tpl_frost_nova", "tpl_water_surge", "tpl_mist_coil",
	# Thunder / Wind (4)
	"tpl_thunder_strike", "tpl_lightning_arc", "tpl_wind_gale", "tpl_tempest_ring",
	# Wood / Poison / Alchemy (4)
	"tpl_wood_vine", "tpl_venom_cloud", "tpl_pill_aura", "tpl_lotus_bloom",
	# Shadow / Blood / Ghost (4)
	"tpl_shadow_claw", "tpl_blood_slash", "tpl_soul_wisp", "tpl_void_rift",
	# Holy / Array / Arcane (4)
	"tpl_holy_beam", "tpl_array_seal", "tpl_star_bolt", "tpl_qi_pulse",
]

const SCHOOL_TEMPLATES := {
	"sword": ["tpl_sword_slash", "tpl_blade_arc", "tpl_jianqi_thrust", "tpl_sword_rain"],
	"body": ["tpl_fist_shock", "tpl_body_quake", "tpl_blood_slash", "tpl_qi_pulse"],
	"fire": ["tpl_fire_burst", "tpl_flame_wave", "tpl_fist_shock", "tpl_qi_pulse"],
	"ice": ["tpl_ice_lance", "tpl_frost_nova", "tpl_water_surge", "tpl_mist_coil"],
	"thunder": ["tpl_lightning_arc", "tpl_thunder_strike", "tpl_tempest_ring", "tpl_wind_gale"],
	"wood": ["tpl_wood_vine", "tpl_lotus_bloom", "tpl_venom_cloud", "tpl_pill_aura"],
	"shadow": ["tpl_shadow_claw", "tpl_blood_slash", "tpl_soul_wisp", "tpl_void_rift"],
	"holy": ["tpl_holy_beam", "tpl_pill_aura", "tpl_lotus_bloom", "tpl_array_seal"],
	"alchemy": ["tpl_pill_aura", "tpl_fire_burst", "tpl_venom_cloud", "tpl_lotus_bloom"],
	"array": ["tpl_array_seal", "tpl_star_bolt", "tpl_qi_pulse", "tpl_tempest_ring"],
	"witch": ["tpl_blood_slash", "tpl_body_quake", "tpl_void_rift", "tpl_thunder_strike"],
	"pangu": ["tpl_body_quake", "tpl_holy_beam", "tpl_void_rift", "tpl_qi_pulse"],
	"arcane": ["tpl_qi_pulse", "tpl_star_bolt", "tpl_array_seal", "tpl_void_rift"],
}

const SCHOOL_CUSTOM_FALLBACK := {
	"sword": "man_tianjian_nine_swords",
	"body": "man_zhenwu_tortoise",
	"fire": "man_danxia_sun",
	"ice": "man_kunlun_frost",
	"thunder": "man_zixiao_tribulation",
	"wood": "man_yaochi_lotus",
	"shadow": "man_jiuyou_abyss",
	"holy": "man_wuliang_buddha",
	"alchemy": "man_danxia_sun",
	"array": "man_wanxiang_array",
	"witch": "man_witch_dijiang",
	"pangu": "man_pangu_axe",
	"arcane": "man_taixu_void",
}

const SCHOOL_TINTS := {
	"sword": "#7dd3fc",
	"body": "#fbbf24",
	"fire": "#fb7185",
	"ice": "#67e8f9",
	"thunder": "#c084fc",
	"wood": "#4ade80",
	"shadow": "#a855f7",
	"holy": "#fde047",
	"alchemy": "#34d399",
	"array": "#60a5fa",
	"witch": "#f87171",
	"pangu": "#facc15",
	"arcane": "#a78bfa",
}


static func resolve_vfx(manual_dict: Dictionary) -> Dictionary:
	var grade_tier: int = clampi(int(manual_dict.get("grade_tier", 0)), 0, 17)
	var school: String = String(manual_dict.get("school", "arcane")).to_lower()
	if not SCHOOL_TEMPLATES.has(school):
		school = "arcane"
	var explicit_vfx: String = String(manual_dict.get("vfx_id", ""))
	var witch_id: String = String(manual_dict.get("witch_id", ""))

	var is_custom := explicit_vfx.begins_with("man_") or not witch_id.is_empty() or grade_tier >= 9
	var vfx_id := ""

	if is_custom:
		if explicit_vfx.begins_with("man_"):
			vfx_id = explicit_vfx
		elif not witch_id.is_empty():
			if witch_id == "pangu":
				vfx_id = "man_pangu_creation" if grade_tier >= 15 else "man_pangu_axe"
			elif witch_id.begins_with("man_"):
				vfx_id = witch_id
			else:
				vfx_id = "man_witch_" + witch_id
		elif not explicit_vfx.is_empty() and not explicit_vfx.begins_with("tpl_"):
			vfx_id = explicit_vfx
		else:
			vfx_id = String(SCHOOL_CUSTOM_FALLBACK.get(school, "man_taixu_void"))
	else:
		if explicit_vfx.begins_with("tpl_"):
			vfx_id = explicit_vfx
		else:
			var pool: Array = SCHOOL_TEMPLATES[school]
			var idx: int = clampi(grade_tier / 3, 0, pool.size() - 1)
			vfx_id = String(pool[idx])

	var tint: Color = _resolve_tint(manual_dict.get("vfx_tint", null), school, grade_tier, is_custom)
	var raw_scale: float = float(manual_dict.get("vfx_scale", 0.0))
	var scale: float = raw_scale if raw_scale > 0.0 else _default_scale(grade_tier)

	return {
		"vfx_id": vfx_id,
		"tint": tint,
		"scale": scale,
		"is_custom": is_custom,
	}


static func _resolve_tint(raw_tint: Variant, school: String, grade_tier: int, is_custom: bool) -> Color:
	if raw_tint is Color:
		return raw_tint
	if typeof(raw_tint) == TYPE_STRING and not String(raw_tint).is_empty():
		return Color.from_string(String(raw_tint), Color.WHITE)
	if is_custom:
		return Color.WHITE
	var base := Color.from_string(String(SCHOOL_TINTS.get(school, "#ffffff")), Color.WHITE)
	# Subtle brightness/saturation lift across 凡(0..2) -> 黄(3..5) -> 玄(6..8)
	var boost: float = clampf(float(grade_tier) / 8.0, 0.0, 1.0) * 0.18
	return base.lerp(Color.WHITE, boost)


static func _default_scale(grade_tier: int) -> float:
	if grade_tier >= 9:
		return 1.15 + float(grade_tier - 9) * 0.04
	return 0.85 + float(grade_tier) * 0.05
