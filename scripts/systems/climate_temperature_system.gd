extends RefCounted
class_name ClimateTemperatureSystem
## Spatial temperature field & monthly heating fuel settlement.

const BuildingDataScript := preload("res://scripts/data/building_data.gd")

const PASSIVE_HEAT_BUILDINGS: Dictionary = {
	"village_kiln": {"radius": 3, "power": 9.0},
	"village_smithy": {"radius": 3, "power": 10.0},
	"city_bathhouse": {"radius": 4, "power": 12.0},
	"alchemy_pavilion": {"radius": 4, "power": 12.0},
	"cave_flame_chamber": {"radius": 5, "power": 14.0},
	"demon_pool": {"radius": 4, "power": 12.0},
	"smithy": {"radius": 4, "power": 10.0},
}


static func rebuild_heat_field(buildings: Array, _ambient_temp: float) -> Dictionary:
	var heat_map: Dictionary = {}
	var frost_map: Dictionary = {}
	var lit_count := 0
	var sources: Array[Dictionary] = []

	for b in buildings:
		if not (b is Dictionary) or bool(b.get("under_construction", false)):
			continue
		var bid := String(b.get("id", ""))
		var cfg: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)

		# Housing insulation applies to footprint regardless of active fire source
		var ins := float(cfg.get("insulation", 0.0))
		if ins > 0.0:
			heat_map[bpos] = maxf(float(heat_map.get(bpos, 0.0)), ins)

		var radius := int(cfg.get("heat_radius", 0))
		var power := float(cfg.get("heat_power", 0.0))
		var frost_prot := bool(cfg.get("frost_protect", false))
		var is_lit := bool(b.get("heating_active", false))

		if radius <= 0 and PASSIVE_HEAT_BUILDINGS.has(bid):
			var ph: Dictionary = PASSIVE_HEAT_BUILDINGS[bid]
			radius = int(ph.radius)
			power = float(ph.power)
			is_lit = true

		if radius <= 0 or power <= 0.0 or not is_lit:
			continue

		lit_count += 1
		sources.append({"uid": int(b.get("uid", 0)), "id": bid, "grid_pos": bpos, "radius": radius, "power": power, "frost_protect": frost_prot})
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				var dist := absi(dx) + absi(dy)
				if dist > radius:
					continue
				var g := bpos + Vector2i(dx, dy)
				var falloff := 1.0 - (float(dist) / float(radius + 1)) * 0.55
				var add_t := power * falloff
				heat_map[g] = maxf(float(heat_map.get(g, 0.0)), add_t)
				if frost_prot:
					frost_map[g] = true

	return {
		"heat_map": heat_map,
		"frost_map": frost_map,
		"lit_count": lit_count,
		"sources": sources,
	}


static func sample_temperature(grid_pos: Vector2i, ambient_temp: float, heat_map: Dictionary) -> float:
	return snappedf(ambient_temp + float(heat_map.get(grid_pos, 0.0)), 0.1)


static func is_frost_protected(grid_pos: Vector2i, frost_map: Dictionary) -> bool:
	return bool(frost_map.get(grid_pos, false))


static func tick_monthly_heating(game_state: Node) -> Dictionary:
	if game_state == null:
		return {"lit": 0, "starved": 0}
	var ambient := float(game_state.get("ambient_temp"))
	var need_heat := ambient < 10.0
	var lit := 0
	var starved := 0

	for i in range(game_state.buildings.size()):
		var b: Dictionary = game_state.buildings[i]
		if bool(b.get("under_construction", false)):
			continue
		var bid := String(b.get("id", ""))
		var cfg: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		var fuel_dict: Dictionary = cfg.get("heat_fuel", {})
		if fuel_dict.is_empty():
			if PASSIVE_HEAT_BUILDINGS.has(bid):
				b["heating_active"] = true
				game_state.buildings[i] = b
			continue

		var should_burn := need_heat or bool(b.get("force_heat", false))
		if not should_burn:
			b["heating_active"] = false
			game_state.buildings[i] = b
			continue

		var paid := false
		if game_state.can_afford(fuel_dict):
			game_state.spend_resources(fuel_dict)
			paid = true
		elif fuel_dict.has("coal"):
			# Furnace fallback: burn wood when coal is depleted
			var wood_fb := {"wood": float(fuel_dict["coal"]) * 2.1}
			if game_state.can_afford(wood_fb):
				game_state.spend_resources(wood_fb)
				paid = true

		b["heating_active"] = paid
		game_state.buildings[i] = b
		if paid:
			lit += 1
		else:
			starved += 1

	return {"lit": lit, "starved": starved}
