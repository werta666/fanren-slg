extends RefCounted
class_name RealmStatsSystem
## Computes unit max HP, max MP, MP regen, ATK bonus, and active visual form
## from cultivation realm + equipped/foundation manual multipliers.

const RealmData := preload("res://scripts/data/realm_data.gd")


static func _lookup_manual(manual_id: String, manuals_catalog: Dictionary) -> Dictionary:
	if manual_id.is_empty():
		return {}
	if not manuals_catalog.is_empty() and manuals_catalog.has(manual_id):
		var v: Variant = manuals_catalog[manual_id]
		return v if v is Dictionary else {}
	if GameData != null and GameData.MANUALS.has(manual_id):
		var gv: Variant = GameData.MANUALS[manual_id]
		return gv if gv is Dictionary else {}
	return {}


static func resolve_manual_mults(resident: Dictionary, manuals_catalog: Dictionary = {}) -> Dictionary:
	var primary_id := String(resident.get("manual", ""))
	var foundation_id := String(resident.get("foundation_manual", ""))
	var primary: Dictionary = _lookup_manual(primary_id, manuals_catalog)
	var foundation: Dictionary = _lookup_manual(foundation_id, manuals_catalog) if foundation_id != primary_id else {}

	var hp_mult: float = float(primary.get("hp_mult", 1.0))
	var mp_mult: float = float(primary.get("mp_mult", 1.0))
	var atk_mult: float = float(primary.get("atk_mult", 1.0))

	if not foundation.is_empty():
		hp_mult += maxf(0.0, float(foundation.get("hp_mult", 1.0)) - 1.0) * 0.35
		mp_mult += maxf(0.0, float(foundation.get("mp_mult", 1.0)) - 1.0) * 0.35
		atk_mult += maxf(0.0, float(foundation.get("atk_mult", 1.0)) - 1.0) * 0.35

	var school := String(primary.get("school", ""))
	if school.is_empty() and not foundation.is_empty():
		school = String(foundation.get("school", ""))

	return {
		"hp_mult": clampf(hp_mult, 1.0, 2.0),
		"mp_mult": clampf(mp_mult, 1.0, 2.2),
		"atk_mult": clampf(atk_mult, 1.0, 1.85),
		"manual_dict": primary,
		"school": school,
	}


static func get_active_form(realm_id: String) -> Dictionary:
	var rdata: Dictionary = RealmData.get_realm(realm_id)
	return {
		"form_id": String(rdata.get("form_id", "")),
		"form_label": String(rdata.get("form_label", "")),
		"form_aura_vfx": String(rdata.get("form_aura_vfx", "")),
		"form_scale": float(rdata.get("form_scale", 1.0)),
	}


static func compute_unit_stats(resident: Dictionary, manuals_catalog: Dictionary = {}) -> Dictionary:
	var raw_realm := String(resident.get("realm", "mortal"))
	var realm_id := RealmData.normalize_realm_id(raw_realm)
	var rdata: Dictionary = RealmData.get_realm(realm_id)
	var realm_order := int(rdata.get("order", 0))
	var sub_idx := maxi(0, int(resident.get("sub_stage", resident.get("realm_sub", 0))))
	var sub_scale := 1.0 + 0.08 * float(sub_idx)

	var base_hp := float(rdata.get("base_hp", 80.0)) * sub_scale
	var base_mp := float(rdata.get("base_mp", 0.0)) * sub_scale
	var base_regen := float(rdata.get("mp_regen", 0.0)) * (1.0 + 0.05 * float(sub_idx))
	var base_power := float(rdata.get("power", 25.0)) * sub_scale

	var mults := resolve_manual_mults(resident, manuals_catalog)
	var hp_mult := float(mults.get("hp_mult", 1.0))
	var mp_mult := float(mults.get("mp_mult", 1.0))
	var atk_mult := float(mults.get("atk_mult", 1.0))

	var max_hp := roundf(base_hp * hp_mult)
	var max_mp := roundf(base_mp * mp_mult)
	var mp_regen := snappedf(base_regen * mp_mult, 0.1)
	var atk_bonus := roundf(base_power * 0.25 * (atk_mult - 1.0))

	return {
		"realm_id": realm_id,
		"realm_order": realm_order,
		"max_hp": max_hp,
		"max_mp": max_mp,
		"mp_regen": mp_regen,
		"atk_bonus": atk_bonus,
		"hp_mult": hp_mult,
		"mp_mult": mp_mult,
		"atk_mult": atk_mult,
		"school": String(mults.get("school", "")),
		"manual_dict": mults.get("manual_dict", {}),
		"form_id": String(rdata.get("form_id", "")),
		"form_label": String(rdata.get("form_label", "")),
		"form_aura_vfx": String(rdata.get("form_aura_vfx", "")),
		"form_scale": float(rdata.get("form_scale", 1.0)),
	}
