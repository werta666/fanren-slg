extends RefCounted
## Lightweight, fast binary Save/Load system using FASTLZ-compressed Godot Variant serialization
## plus a tiny separate .meta header file so slot lists load in <1 ms.

const VERSION := 2
const SLOT_ORDER: Array[String] = ["auto", "slot_1", "slot_2", "slot_3", "slot_4"]
const SLOT_LABELS: Dictionary = {
	"auto": "自动存档",
	"slot_1": "存档槽 1",
	"slot_2": "存档槽 2",
	"slot_3": "存档槽 3",
	"slot_4": "存档槽 4",
}

static func _sav_path(slot_id: String) -> String:
	return "user://wangu_v%d_%s.sav" % [VERSION, slot_id]

static func _meta_path(slot_id: String) -> String:
	return "user://wangu_v%d_%s.meta" % [VERSION, slot_id]

static func save_slot(slot_id: String, meta: Dictionary, payload: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var f_sav := FileAccess.open_compressed(_sav_path(slot_id), FileAccess.WRITE, FileAccess.COMPRESSION_FASTLZ)
	if f_sav == null:
		return {"ok": false, "message": "无法写入存档文件（错误 %d）" % FileAccess.get_open_error()}
	f_sav.store_var(payload, false)
	f_sav.close()

	var f_meta := FileAccess.open(_meta_path(slot_id), FileAccess.WRITE)
	if f_meta != null:
		f_meta.store_var(meta, false)
		f_meta.close()

	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	return {"ok": true, "slot_id": slot_id, "elapsed_ms": ms}

static func load_slot(slot_id: String) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var path := _sav_path(slot_id)
	if not FileAccess.file_exists(path):
		return {"ok": false, "message": "存档不存在"}
	var f_sav := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_FASTLZ)
	if f_sav == null:
		return {"ok": false, "message": "读取存档失败（错误 %d）" % FileAccess.get_open_error()}
	var data: Variant = f_sav.get_var(false)
	f_sav.close()
	if not (data is Dictionary):
		return {"ok": false, "message": "存档数据已损坏"}
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	return {"ok": true, "slot_id": slot_id, "payload": data, "elapsed_ms": ms}

static func delete_slot(slot_id: String) -> bool:
	var removed := false
	for p in [_sav_path(slot_id), _meta_path(slot_id)]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
			removed = true
	return removed

static func get_slot_meta(slot_id: String) -> Dictionary:
	var base := {
		"slot_id": slot_id,
		"label": String(SLOT_LABELS.get(slot_id, slot_id)),
		"exists": FileAccess.file_exists(_sav_path(slot_id)),
	}
	if not bool(base.exists):
		return base
	var mpath := _meta_path(slot_id)
	if FileAccess.file_exists(mpath):
		var fm := FileAccess.open(mpath, FileAccess.READ)
		if fm != null:
			var m: Variant = fm.get_var(false)
			fm.close()
			if m is Dictionary:
				for k in (m as Dictionary).keys():
					base[k] = m[k]
	return base

static func list_slots() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sid in SLOT_ORDER:
		out.append(get_slot_meta(sid))
	return out
