extends RefCounted
class_name RegionTownGenerator
## Delegates town generation to OrthoTownGenerator (Tang-Song block-based painted zero-grid towns).

const OrthoTownGeneratorScript := preload("res://scripts/world/ortho_town_generator.gd")


static func generate_town(region: Dictionary, region_state: Dictionary = {}) -> Dictionary:
	return OrthoTownGeneratorScript.generate_town(region, region_state)
