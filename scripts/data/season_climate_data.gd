extends RefCounted
class_name SeasonClimateData
## Real-world 12-month calendar seasons (Spring 3-5, Summer 6-8, Autumn 9-11, Winter 12,1,2),
## weather rolls, temperature tables, and sun shadow geometry parameters.

const MONTH_CLIMATE: Dictionary = {
	1:  {"season": "冬", "solar_term": "大寒", "base_temp": -12.0, "sun_max_elev": 26.0, "weather_weights": {"snow": 40, "blizzard": 35, "cold_overcast": 25}},
	2:  {"season": "冬", "solar_term": "立春前寒", "base_temp": -7.0, "sun_max_elev": 32.0, "weather_weights": {"snow": 35, "cold_overcast": 40, "blizzard": 15, "clear": 10}},
	3:  {"season": "春", "solar_term": "惊蛰", "base_temp": 9.0, "sun_max_elev": 48.0, "weather_weights": {"clear": 50, "spring_rain": 35, "cold_overcast": 15}},
	4:  {"season": "春", "solar_term": "清明", "base_temp": 15.0, "sun_max_elev": 56.0, "weather_weights": {"clear": 55, "spring_rain": 35, "golden_wind": 10}},
	5:  {"season": "春", "solar_term": "立夏前暖", "base_temp": 20.0, "sun_max_elev": 64.0, "weather_weights": {"clear": 60, "spring_rain": 30, "heatwave": 10}},
	6:  {"season": "夏", "solar_term": "芒种", "base_temp": 25.0, "sun_max_elev": 72.0, "weather_weights": {"clear": 50, "spirit_rain": 30, "heatwave": 20}},
	7:  {"season": "夏", "solar_term": "大暑", "base_temp": 32.0, "sun_max_elev": 75.0, "weather_weights": {"heatwave": 45, "clear": 35, "spirit_rain": 20}},
	8:  {"season": "夏", "solar_term": "处暑", "base_temp": 29.0, "sun_max_elev": 68.0, "weather_weights": {"clear": 45, "heatwave": 30, "spirit_rain": 25}},
	9:  {"season": "秋", "solar_term": "白露", "base_temp": 21.0, "sun_max_elev": 56.0, "weather_weights": {"clear": 55, "golden_wind": 35, "spirit_rain": 10}},
	10: {"season": "秋", "solar_term": "寒露", "base_temp": 14.0, "sun_max_elev": 48.0, "weather_weights": {"clear": 50, "golden_wind": 35, "early_frost": 15}},
	11: {"season": "秋", "solar_term": "立冬前霜", "base_temp": 6.0, "sun_max_elev": 38.0, "weather_weights": {"early_frost": 40, "cold_overcast": 35, "clear": 25}},
	12: {"season": "冬", "solar_term": "冬至", "base_temp": -3.0, "sun_max_elev": 28.0, "weather_weights": {"snow": 40, "cold_overcast": 40, "blizzard": 20}},
}

const WEATHERS: Dictionary = {
	"clear":         {"id": "clear",         "name": "晴朗",     "temp_delta": 0.0,  "snow_amount": 0.0,  "crop_bonus": 0.0,  "tint": Color(1.00, 1.00, 0.98, 1.0)},
	"spring_rain":   {"id": "spring_rain",   "name": "春雨",     "temp_delta": -1.0, "snow_amount": 0.0,  "crop_bonus": 0.15, "tint": Color(0.92, 0.98, 0.96, 1.0)},
	"heatwave":      {"id": "heatwave",      "name": "酷暑热浪", "temp_delta": 6.0,  "snow_amount": 0.0,  "crop_bonus": -0.05,"tint": Color(1.06, 0.98, 0.88, 1.0)},
	"spirit_rain":   {"id": "spirit_rain",   "name": "灵雨",     "temp_delta": -2.0, "snow_amount": 0.0,  "crop_bonus": 0.18, "tint": Color(0.90, 0.98, 1.02, 1.0)},
	"golden_wind":   {"id": "golden_wind",   "name": "金风送爽", "temp_delta": 0.0,  "snow_amount": 0.0,  "crop_bonus": 0.10, "tint": Color(1.04, 0.97, 0.88, 1.0)},
	"early_frost":   {"id": "early_frost",   "name": "初霜",     "temp_delta": -5.0, "snow_amount": 0.25, "crop_bonus": -0.10,"tint": Color(0.94, 0.96, 1.03, 1.0)},
	"cold_overcast": {"id": "cold_overcast", "name": "阴寒",     "temp_delta": -3.0, "snow_amount": 0.35, "crop_bonus": 0.0,  "tint": Color(0.90, 0.94, 1.02, 1.0)},
	"snow":          {"id": "snow",          "name": "降雪",     "temp_delta": -5.0, "snow_amount": 0.72, "crop_bonus": 0.0,  "tint": Color(0.92, 0.97, 1.06, 1.0)},
	"blizzard":      {"id": "blizzard",      "name": "暴雪寒潮", "temp_delta": -9.0, "snow_amount": 1.00, "crop_bonus": -0.15,"tint": Color(0.86, 0.93, 1.08, 1.0)},
}


static func get_season_for_month(month: int) -> String:
	var m := clampi(month, 1, 12)
	if m >= 3 and m <= 5:
		return "春"
	if m >= 6 and m <= 8:
		return "夏"
	if m >= 9 and m <= 11:
		return "秋"
	return "冬"


static func get_month_info(month: int) -> Dictionary:
	return MONTH_CLIMATE.get(clampi(month, 1, 12), MONTH_CLIMATE[3])


static func get_weather_info(weather_id: String) -> Dictionary:
	return WEATHERS.get(weather_id, WEATHERS["clear"])


static func roll_weather(month: int, rng: RandomNumberGenerator) -> Dictionary:
	var minfo := get_month_info(month)
	var weights: Dictionary = minfo.get("weather_weights", {"clear": 100})
	var total := 0
	for k in weights.keys():
		total += int(weights[k])
	var pick := rng.randi_range(1, maxi(1, total)) if rng != null else 1
	var acc := 0
	var chosen := "clear"
	for k in weights.keys():
		acc += int(weights[k])
		if pick <= acc:
			chosen = String(k)
			break
	var w := get_weather_info(chosen).duplicate(true)
	w["ambient_temp"] = float(minfo.get("base_temp", 15.0)) + float(w.get("temp_delta", 0.0))
	return w


static func get_sun_params(month: int, day_phase: float) -> Dictionary:
	var minfo := get_month_info(month)
	var max_elev := float(minfo.get("sun_max_elev", 50.0))
	# day_phase 0.0..1.0: 0.0-0.72 daytime arc, 0.72-1.0 dusk/night
	var p := fposmod(day_phase, 1.0)
	var is_night := p > 0.76
	var sun_t := clampf(p / 0.76, 0.0, 1.0) if not is_night else 0.5
	var arc := sin(sun_t * PI)
	var elev_deg := maxf(14.0, max_elev * arc) if not is_night else 28.0
	# Morning sun in East -> shadow leans West (-skew); afternoon sun in West -> shadow leans East (+skew)
	var skew_x := lerpf(-0.95, 0.95, sun_t) if not is_night else 0.35
	# Lower elevation (winter / morning / evening) casts longer shadow (larger scale_y)
	var scale_y := clampf(0.28 + (1.0 - elev_deg / 80.0) * 0.44, 0.28, 0.72)
	var season := get_season_for_month(month)
	var shadow_col := Color(0.03, 0.04, 0.08, 0.36)
	var light_tint := Color(1.0, 0.99, 0.96, 1.0)
	if is_night:
		shadow_col = Color(0.02, 0.04, 0.10, 0.24)
		light_tint = Color(0.74, 0.79, 0.92, 1.0)
	elif sun_t < 0.22 or sun_t > 0.78:
		shadow_col = Color(0.06, 0.04, 0.07, 0.32)
		light_tint = Color(0.97, 0.87, 0.78, 1.0)
	elif season == "冬":
		shadow_col = Color(0.04, 0.06, 0.12, 0.34)
		light_tint = Color(0.92, 0.96, 1.03, 1.0)
	elif season == "夏":
		light_tint = Color(1.02, 1.00, 0.95, 1.0)
	return {
		"skew_x": skew_x,
		"scale_y": scale_y,
		"shadow_color": shadow_col,
		"light_tint": light_tint,
		"is_night": is_night,
		"elev_deg": elev_deg,
	}
