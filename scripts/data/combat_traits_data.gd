extends RefCounted
class_name CombatTraitsData

const ManualRegistry := preload("res://scripts/systems/manual_registry.gd")

## Manual-derived combat traits for the Upper Layer Sect Prodigy.
## Maps each manual dao (剑道/炼体/丹鼎/魂道/阵道/驭兽) to an active combat mechanic.

const DAO_TRAITS: Dictionary = {
	"剑道": {
		"id": "sword_intent_stack",
		"dao": "剑道",
		"name": "剑意叠层",
		"desc": "每次出手叠1层剑意，满5层触发2.2倍破甲斩杀并附带目标15%已损血量",
		"color": "#f0cc7a",
		"max_stacks": 5,
	},
	"炼体": {
		"id": "indomitable_thorns",
		"dao": "炼体",
		"name": "不灭反震",
		"desc": "反弹22%所受首领伤害；血量低于35%触发2秒不灭金身（减伤80%）",
		"color": "#e06d3b",
		"max_stacks": 1,
	},
	"丹鼎": {
		"id": "elixir_sustain",
		"dao": "丹鼎",
		"name": "丹蕴生息",
		"desc": "战阵补给额外回复12%血量，丹药消耗降低35%",
		"color": "#3ea88e",
		"max_stacks": 1,
	},
	"魂道": {
		"id": "soul_banner_harvest",
		"dao": "魂道",
		"name": "万魂招幡",
		"desc": "敌阵每损20%血叠1层魂幡，提供护盾并削弱首领攻击（上限5层）",
		"color": "#9673e8",
		"max_stacks": 5,
	},
	"阵道": {
		"id": "array_disrupt",
		"dao": "阵道",
		"name": "阵困破法",
		"desc": "延缓首领蓄力速度40%并附带持续流血伤害",
		"color": "#5aa6e8",
		"max_stacks": 1,
	},
	"驭兽": {
		"id": "beast_pack_frenzy",
		"dao": "驭兽",
		"name": "万兽奔腾",
		"desc": "召唤契约灵兽协同扑咬，每3次出手撕裂敌阵护甲20%并附带流血",
		"color": "#6ec05f",
		"max_stacks": 3,
	},
}


static func get_trait_for_resident(res: Dictionary) -> Dictionary:
	var manual_id: String = String(res.get("manual", ""))
	var manual_cfg: Dictionary = ManualRegistry.get_manual(manual_id, 0)
	var dao: String = String(manual_cfg.get("dao", "剑道"))
	var trait_cfg: Dictionary = DAO_TRAITS.get(dao, DAO_TRAITS["剑道"])
	return trait_cfg.duplicate(true)
