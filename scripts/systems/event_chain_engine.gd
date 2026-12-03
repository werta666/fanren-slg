extends RefCounted
class_name EventChainEngine
## Runtime engine for multi-stage branching event chains.

const EventChainsData := preload("res://scripts/data/event_chains_data.gd")


static func _get_first_stage_id(stages: Dictionary) -> String:
	var keys: Array = stages.keys()
	for k in keys:
		var sk: String = String(k)
		if sk.begins_with("act1"):
			return sk
	if not keys.is_empty():
		return String(keys[0])
	return ""


static func _is_chain_active(active_situations: Array, chain_id: String) -> bool:
	for raw_sit in active_situations:
		if raw_sit is Dictionary:
			var sit: Dictionary = raw_sit
			if String(sit.get("chain_id", "")) == chain_id:
				return true
	return false


static func try_start_chain(gs: Node, chain_id: String = "") -> Dictionary:
	if gs == null:
		return {}
	var era: int = int(gs.current_era)
	var active_sits: Array = gs.active_situations
	var completed: Array = gs.completed_chains
	var candidates: Array[String] = []

	if not chain_id.is_empty():
		if not EventChainsData.CHAINS.has(chain_id):
			return {}
		var cfg: Dictionary = EventChainsData.CHAINS[chain_id]
		if era < int(cfg.get("min_era", 0)):
			return {}
		if _is_chain_active(active_sits, chain_id) or completed.has(chain_id):
			return {}
		candidates.append(chain_id)
	else:
		for raw_id in EventChainsData.CHAINS.keys():
			var cid: String = String(raw_id)
			var cfg: Dictionary = EventChainsData.CHAINS[cid]
			if era < int(cfg.get("min_era", 0)):
				continue
			if _is_chain_active(active_sits, cid) or completed.has(cid):
				continue
			candidates.append(cid)

	if candidates.is_empty():
		return {}

	var picked_id: String = candidates[0]
	if candidates.size() > 1:
		var idx: int = int(gs.rng.randi_range(0, candidates.size() - 1))
		picked_id = candidates[idx]

	var chain_cfg: Dictionary = EventChainsData.CHAINS[picked_id]
	var stages: Dictionary = chain_cfg.get("stages", {})
	var first_stage: String = _get_first_stage_id(stages)
	if first_stage.is_empty():
		return {}

	var stage_cfg: Dictionary = stages.get(first_stage, {})
	var delay: int = int(stage_cfg.get("delay_months", 0))
	var sit_id: String = "sit_%s_%d_%d" % [picked_id, int(gs.year), int(gs.rng.randi_range(100, 999))]
	var sit: Dictionary = {
		"id": sit_id,
		"chain_id": picked_id,
		"title": String(chain_cfg.get("title", picked_id)),
		"stage": first_stage,
		"months_left": delay,
		"flags": [],
		"ready_prompt": delay <= 0,
	}
	active_sits.append(sit)
	gs.log_message.emit("【风波初起】%s：新的宗门事态已悄然展开。" % String(sit["title"]), "info")
	return build_prompt_for_situation(sit)


static func tick_month(gs: Node) -> Array[Dictionary]:
	var ready_prompts: Array[Dictionary] = []
	if gs == null:
		return ready_prompts
	var active_sits: Array = gs.active_situations
	var emitted_this_tick: bool = false

	for i in range(active_sits.size()):
		var sit: Dictionary = active_sits[i]
		var months_left: int = int(sit.get("months_left", 0))
		if months_left > 0:
			months_left -= 1
			sit["months_left"] = months_left
		if months_left <= 0:
			sit["ready_prompt"] = true
		active_sits[i] = sit

		if bool(sit.get("ready_prompt", false)):
			var prompt: Dictionary = build_prompt_for_situation(sit)
			if not prompt.is_empty():
				ready_prompts.append(prompt)
				if not emitted_this_tick and gs.pending_encounter.is_empty():
					gs.pending_encounter = prompt
					gs.encounter_prompted.emit(prompt)
					emitted_this_tick = true

	return ready_prompts


static func build_prompt_for_situation(sit: Dictionary) -> Dictionary:
	var chain_id: String = String(sit.get("chain_id", ""))
	var stage_id: String = String(sit.get("stage", ""))
	if not EventChainsData.CHAINS.has(chain_id):
		return {}
	var chain_cfg: Dictionary = EventChainsData.CHAINS[chain_id]
	var stages: Dictionary = chain_cfg.get("stages", {})
	if not stages.has(stage_id):
		return {}
	var stage_cfg: Dictionary = stages[stage_id]
	var raw_choices: Array = stage_cfg.get("choices", [])
	var choices_out: Array[Dictionary] = []
	for raw_c in raw_choices:
		if raw_c is Dictionary:
			var c: Dictionary = raw_c
			choices_out.append({
				"id": String(c.get("id", "")),
				"label": String(c.get("label", "")),
			})

	return {
		"id": String(sit.get("id", "")),
		"kind": "event_chain",
		"situation_id": String(sit.get("id", "")),
		"chain_id": chain_id,
		"stage_id": stage_id,
		"title": "%s · %s" % [String(chain_cfg.get("title", "")), String(stage_cfg.get("title", ""))],
		"story": String(stage_cfg.get("story", "")),
		"choices": choices_out,
	}


static func resolve_choice(gs: Node, situation_id: String, choice_id: String) -> String:
	if gs == null:
		return ""
	var active_sits: Array = gs.active_situations
	var sit_idx: int = -1
	for i in range(active_sits.size()):
		var item: Dictionary = active_sits[i]
		if String(item.get("id", "")) == situation_id:
			sit_idx = i
			break
	if sit_idx < 0:
		return ""

	var sit: Dictionary = active_sits[sit_idx]
	var chain_id: String = String(sit.get("chain_id", ""))
	var stage_id: String = String(sit.get("stage", ""))
	if not EventChainsData.CHAINS.has(chain_id):
		return ""
	var chain_cfg: Dictionary = EventChainsData.CHAINS[chain_id]
	var stages: Dictionary = chain_cfg.get("stages", {})
	if not stages.has(stage_id):
		return ""
	var stage_cfg: Dictionary = stages[stage_id]
	var raw_choices: Array = stage_cfg.get("choices", [])

	var chosen: Dictionary = {}
	for raw_c in raw_choices:
		if raw_c is Dictionary:
			var c: Dictionary = raw_c
			if String(c.get("id", "")) == choice_id:
				chosen = c
				break
	if chosen.is_empty():
		return ""

	var effects: Dictionary = chosen.get("effects", {})
	if not effects.is_empty():
		gs.add_resources(effects)

	var flag: String = String(chosen.get("flag", ""))
	if not flag.is_empty():
		var flags: Array = sit.get("flags", [])
		if not flags.has(flag):
			flags.append(flag)
		sit["flags"] = flags

	var outcome_text: String = String(chosen.get("outcome_text", "事态有所推进。"))
	var next_stage: String = String(chosen.get("next_stage", ""))
	var chain_title: String = String(chain_cfg.get("title", chain_id))

	if not next_stage.is_empty() and stages.has(next_stage):
		var next_cfg: Dictionary = stages[next_stage]
		var delay: int = int(next_cfg.get("delay_months", 1))
		sit["stage"] = next_stage
		sit["months_left"] = delay
		sit["ready_prompt"] = delay <= 0
		active_sits[sit_idx] = sit
		gs.log_message.emit("【%s】%s" % [chain_title, outcome_text], "info")
	else:
		active_sits.remove_at(sit_idx)
		var completed: Array = gs.completed_chains
		if not completed.has(chain_id):
			completed.append(chain_id)
		gs.log_message.emit("【%s · 终局】%s" % [chain_title, outcome_text], "jade")

	return outcome_text
