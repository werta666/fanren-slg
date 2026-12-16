shader_type canvas_item;

uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform sampler2D clouds : filter_linear, repeat_enable;
uniform vec2 fog_origin_grid = vec2(0.0, 0.0);
uniform float fog_size = 128.0;
uniform float tile_w = 96.0;
uniform float tile_h = 48.0;

varying vec2 v_world_pos;

void vertex() {
	v_world_pos = VERTEX;
}

float sample_fog_blur(vec2 uv) {
	float d = 1.5 / fog_size;
	float c0 = texture(fog_mask, clamp(uv, 0.0, 1.0)).r;
	float c1 = texture(fog_mask, clamp(uv + vec2(d, 0.0), 0.0, 1.0)).r;
	float c2 = texture(fog_mask, clamp(uv - vec2(d, 0.0), 0.0, 1.0)).r;
	float c3 = texture(fog_mask, clamp(uv + vec2(0.0, d), 0.0, 1.0)).r;
	float c4 = texture(fog_mask, clamp(uv - vec2(0.0, d), 0.0, 1.0)).r;
	float c5 = texture(fog_mask, clamp(uv + vec2(d, d) * 0.7, 0.0, 1.0)).r;
	float c6 = texture(fog_mask, clamp(uv + vec2(-d, d) * 0.7, 0.0, 1.0)).r;
	float c7 = texture(fog_mask, clamp(uv + vec2(d, -d) * 0.7, 0.0, 1.0)).r;
	float c8 = texture(fog_mask, clamp(uv - vec2(d, d) * 0.7, 0.0, 1.0)).r;
	return c0 * 0.24 + (c1 + c2 + c3 + c4) * 0.115 + (c5 + c6 + c7 + c8) * 0.075;
}

void fragment() {
	float half_w = tile_w * 0.5;
	float half_h = tile_h * 0.5;
	float gx = (v_world_pos.x / half_w + v_world_pos.y / half_h) * 0.5;
	float gy = (v_world_pos.y / half_h - v_world_pos.x / half_w) * 0.5;
	vec2 fuv = (vec2(gx, gy) - fog_origin_grid + vec2(0.5)) / fog_size;

	float in_win = step(0.0, fuv.x) * step(fuv.x, 1.0) * step(0.0, fuv.y) * step(fuv.y, 1.0);
	float vis = sample_fog_blur(fuv) * in_win;

	vec2 uv = v_world_pos / vec2(2200.0, 620.0);
	float vapor = texture(clouds, uv - vec2(TIME * 0.0018, 0.0)).r;
	float wisps = texture(clouds, uv * 2.4 + vec2(TIME * 0.0032, 0.3)).r;
	float cloud = smoothstep(0.22, 0.74, mix(vapor, wisps, 0.32));

	// 0.0 = unexplored wispy mountain mist, ~0.5 = explored Civ6 shroud, 1.0 = active vision
	float edge_w = vis + (cloud - 0.46) * 0.28;
	float unexplored_w = 1.0 - smoothstep(0.06, 0.54, edge_w);
	float explored_w = (1.0 - unexplored_w) * (1.0 - smoothstep(0.58, 0.94, vis + (cloud - 0.5) * 0.12));

	vec3 jade_deep = vec3(0.34, 0.53, 0.51);
	vec3 mist_luminous = vec3(0.80, 0.89, 0.82);
	vec3 mist_col = mix(jade_deep, mist_luminous, cloud);
	vec3 shroud_col = mix(vec3(0.42, 0.60, 0.57), vec3(0.78, 0.86, 0.80), cloud);

	float unexplored_a = unexplored_w * mix(0.76, 0.96, cloud);
	float explored_a = explored_w * mix(0.14, 0.24, cloud);
	float alpha = clamp(unexplored_a + explored_a, 0.0, 0.96);
	vec3 final_col = mix(shroud_col, mist_col, unexplored_w / max(0.001, unexplored_w + explored_w));
	COLOR = vec4(final_col, alpha);
}
