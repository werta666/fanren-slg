shader_type canvas_item;

// Prodigy / Five-Element Spirit Convergence gold-jade flowing outline shader.
uniform vec4 glow_color_a : source_color = vec4(0.941, 0.800, 0.478, 1.0); // #f0cc7a
uniform vec4 glow_color_b : source_color = vec4(0.243, 0.659, 0.557, 1.0); // #3ea88e
uniform float outline_width : hint_range(0.0, 4.0) = 1.5;
uniform float flow_speed : hint_range(0.0, 6.0) = 2.4;
uniform float glow_intensity : hint_range(0.0, 2.5) = 1.3;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.32;

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	vec2 px = TEXTURE_PIXEL_SIZE * outline_width;

	float n_max = 0.0;
	float n_min = 1.0;

	vec2 offsets[8] = vec2[8](
		vec2(px.x, 0.0),
		vec2(-px.x, 0.0),
		vec2(0.0, px.y),
		vec2(0.0, -px.y),
		vec2(px.x, px.y),
		vec2(-px.x, px.y),
		vec2(px.x, -px.y),
		vec2(-px.x, -px.y)
	);

	for (int i = 0; i < 8; i++) {
		vec2 suv = UV + offsets[i];
		float in_bounds = step(0.0, suv.x) * step(suv.x, 1.0) * step(0.0, suv.y) * step(suv.y, 1.0);
		float a = texture(TEXTURE, clamp(suv, vec2(0.0), vec2(1.0))).a * in_bounds;
		n_max = max(n_max, a);
		n_min = min(n_min, a);
	}

	// Flowing gold-jade wave along diagonal UV + time
	float wave = 0.5 + 0.5 * sin((UV.x * 8.0 + UV.y * 6.0) - TIME * flow_speed);
	float pulse = 0.85 + 0.15 * sin(TIME * (flow_speed * 1.4));
	vec3 flow_col = mix(glow_color_b.rgb, glow_color_a.rgb, wave) * glow_intensity * pulse;

	if (base.a <= 0.15 && n_max > 0.25 && outline_width > 0.0) {
		float edge_alpha = clamp(n_max * (0.7 + 0.3 * wave), 0.0, 1.0) * COLOR.a;
		COLOR = vec4(flow_col, edge_alpha);
	} else if (base.a > 0.15) {
		float inner_rim = (1.0 - smoothstep(0.15, 0.85, n_min)) * rim_strength;
		vec3 lit_rgb = mix(base.rgb, flow_col, inner_rim * 0.65);
		COLOR = vec4(lit_rgb, base.a);
	} else {
		COLOR = base;
	}
}
