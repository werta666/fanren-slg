extends Node2D
class_name UnitAura
## Looping cultivation VFX around a unit (contract B), driven by VfxLibrary.
## VfxLibrary is loaded at runtime so this no-ops while vfx_library.gd is absent.

const VFX_LIB_PATH := "res://scripts/world/vfx_library.gd"
const DAO_AURA := {
	"剑道": "aura_sword", "炼体": "aura_body", "丹鼎": "aura_alchemy",
	"魂道": "aura_soul", "阵道": "aura_array", "驭兽": "aura_beast",
}
const SCHOOL_AURA := {
	"sword": "aura_sword",
	"body": "aura_body",
	"witch": "aura_body",
	"pangu": "aura_body",
	"alchemy": "aura_alchemy",
	"wood": "aura_alchemy",
	"shadow": "aura_soul",
	"array": "aura_array",
	"arcane": "aura_array",
	"holy": "aura_array",
	"fire": "aura_sword",
	"ice": "aura_array",
	"thunder": "aura_sword",
}

static var _lib: Script = null
static var _lib_checked: bool = false

var body_height: float = 40.0
var _key: String = ""
var _loops: Array[Node] = []
var _dust_t: float = 0.0
const DUST_INTERVAL := 0.38


static func lib() -> Script:
	if not _lib_checked:
		_lib_checked = true
		if ResourceLoader.exists(VFX_LIB_PATH):
			var s: Resource = load(VFX_LIB_PATH)
			if s is Script:
				_lib = s
	return _lib


static func realm_aura_id(order: int) -> String:
	if order >= 5:
		return "aura_realm_nascent"
	if order == 4:
		return "aura_realm_core"
	if order == 3:
		return "aura_realm_foundation"
	return ""


func _attach(id: String, off: Vector2, z: int, opts: Dictionary = {}) -> Node2D:
	var l := lib()
	if l == null or id.is_empty() or not bool(l.call("has", id)):
		return null
	var n: Variant = l.call("attach_loop", self, id, off, z, opts) if not opts.is_empty() else l.call("attach_loop", self, id, off, z)
	return n as Node2D


## Rebuilds loops only when dao / realm / flame / form / school changed.
func refresh(dao: String, realm_order: int, flame_id: String, form_vfx: String = "", form_scale: float = 1.0, school: String = "", school_tint: String = "") -> void:
	var key := "%s|%d|%s|%s|%.2f|%s|%s" % [dao, realm_order, flame_id, form_vfx, form_scale, school, school_tint]
	if key == _key:
		return
	_key = key
	for n in _loops:
		if is_instance_valid(n):
			n.queue_free()
	_loops.clear()
	var mid := Vector2(0.0, -body_height * 0.45)

	# Prefer v7 realm-form aura (form_*), graceful fallback to legacy aura_realm_*
	var realm_n: Node2D = null
	if not form_vfx.is_empty():
		var f_opts: Dictionary = {"scale": form_scale} if absf(form_scale - 1.0) > 0.01 else {}
		realm_n = _attach(form_vfx, Vector2.ZERO, -1, f_opts)
	if realm_n == null:
		realm_n = _attach(realm_aura_id(realm_order), Vector2.ZERO, -1)
	if realm_n:
		_loops.append(realm_n)

	# Manual school aura or dao aura
	if realm_order >= 1:
		var dao_vfx := String(DAO_AURA.get(dao, ""))
		if dao_vfx.is_empty() and not school.is_empty():
			dao_vfx = String(SCHOOL_AURA.get(school, ""))
		if not dao_vfx.is_empty():
			var d_opts: Dictionary = {"tint": school_tint} if not school_tint.is_empty() else {}
			var dao_n := _attach(dao_vfx, mid, 1, d_opts)
			if dao_n:
				_loops.append(dao_n)

	if not flame_id.is_empty():
		var fl := _attach("flame_" + flame_id, Vector2(14.0, -body_height * 0.55), 1)
		if fl:
			_loops.append(fl)


## Kicks a one-shot `footstep_dust` puff into the world layer every DUST_INTERVAL while walking.
func step(dt: float, walking: bool) -> void:
	if not walking:
		_dust_t = 0.0
		return
	_dust_t -= dt
	if _dust_t > 0.0:
		return
	_dust_t = DUST_INTERVAL
	var l := lib()
	var unit := get_parent() as Node2D
	if l == null or unit == null or unit.get_parent() == null or not bool(l.call("has", "footstep_dust")):
		return
	l.call("spawn", unit.get_parent(), "footstep_dust", unit.position, {"z": 0})


func breakthrough() -> void:
	var l := lib()
	if l == null:
		return
	var p := get_parent()
	if p == null:
		return
	for id in ["breakthrough_glow", "breakthrough_lightning"]:
		if bool(l.call("has", id)):
			l.call("spawn", p, id, Vector2.ZERO, {"z": 3})
