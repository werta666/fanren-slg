extends RefCounted
class_name EconomySinkSystem
## Monthly maintenance upkeep for high-tier cave_mansion & sect buildings.

const HIGH_TIER_UPKEEP: Dictionary = {
	"spirit_array": {"spirit_stone": 8},
	"sect_main_hall": {"spirit_stone": 16, "spirit_jade": 1},
	"immortal_palace": {"spirit_stone": 28, "spirit_jade": 2},
	"soul_altar": {"spirit_stone": 12},
	"soul_pagoda": {"spirit_stone": 10},
	"sect_sword_terrace": {"spirit_stone": 14},
	"sword_stele": {"spirit_stone": 10},
	"alchemy_pavilion": {"coal": 1.0, "spirit_stone": 4},
	"sect_pill_sanctuary": {"coal": 2.0, "spirit_stone": 12},
	"spirit_vein_mine": {"coal": 1.5},
}


static func tick_monthly_building_upkeep(gs: Node) -> Dictionary:
	if gs == null:
		return {"paid_count": 0, "starved_count": 0}
	var paid_cnt := 0
	var starved_cnt := 0
	for i in range(gs.buildings.size()):
		var b: Dictionary = gs.buildings[i]
		if bool(b.get("under_construction", false)):
			continue
		var bid := String(b.get("id", ""))
		if not HIGH_TIER_UPKEEP.has(bid):
			continue
		var cost: Dictionary = HIGH_TIER_UPKEEP[bid]
		if gs.can_afford(cost):
			gs.spend_resources(cost)
			b["upkeep_starved"] = false
			paid_cnt += 1
		else:
			b["upkeep_starved"] = true
			starved_cnt += 1
		gs.buildings[i] = b
	if starved_cnt > 0:
		gs.log_message.emit("【阵台欠护】本月有 %d 座高阶灵阵/仙殿因灵石或焦煤不足而降为半效运转！" % starved_cnt, "warn")
	return {"paid_count": paid_cnt, "starved_count": starved_cnt}
