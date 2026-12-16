shader_type canvas_item;

// Ink-wash vignette + Blood Moon & Dearth global atmosphere post-process shader.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

uniform float blood_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float dearth_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.45;
uniform float vignette_radius : hint_range(0.2, 1.5) = 0.82;
uniform float ink_grain_strength : hint_range(0.0, 0.2) = 0.025;
uniform vec4 ink_tint : source_color = vec4(0.047, 0.059, 0.078, 1.0);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 src = texture(screen_tex, uv);
	vec3 col = src.rgb;

	// Keep the village in warm sunlight, with mineral blue-green in the forest shadows.
	float foliage = smoothstep(0.02, 0.22, col.g - max(col.r, col.b));
	float sunlight = smoothstep(0.35, 0.85, col.g);
	vec3 jade = mix(vec3(-0.045, -0.005, 0.09), vec3(0.07, 0.025, 0.025), sunlight);
	col += jade * foliage;

	// 1. Dearth (末法灵潮枯竭): Rec.709 desaturation + cold ash-ink shift
	float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
	vec3 ash_col = mix(vec3(luma), vec3(luma * 0.84, luma * 0.88, luma * 0.95), 0.45);
	col = mix(col, ash_col, dearth_intensity * 0.78);

	// 2. Ink-wash vignette (墨韵暗角)
	float dist = distance(uv, vec2(0.5, 0.5));
	float inner_r = vignette_radius * 0.48;
	float outer_r = max(inner_r + 0.05, vignette_radius);
	float vig_mask = 1.0 - smoothstep(inner_r, outer_r, dist);

	// 3. Blood Moon (血月太古妖潮): crimson-cinnabar edge glow + dark contrast
	vec3 blood_grade = vec3(col.r * 1.18 + 0.04, col.g * 0.72, col.b * 0.68);
	col = mix(col, blood_grade, blood_intensity * 0.65);
	vec3 blood_rim = vec3(0.820, 0.302, 0.227); // #d14d3a cinnabar
	float edge_factor = 1.0 - vig_mask;
	col = mix(col, mix(col, blood_rim * (0.45 + 0.55 * luma), 0.55), blood_intensity * edge_factor * 0.85);

	// Apply ink vignette darkened edges
	float effective_vig = clamp(vignette_strength + blood_intensity * 0.22 + dearth_intensity * 0.18, 0.0, 0.95);
	col = mix(mix(col * 0.35, ink_tint.rgb, 0.65), col, mix(1.0 - effective_vig, 1.0, vig_mask));

	// Subtle Xuan-paper ink grain
	float grain = (hash12(floor(uv * vec2(640.0, 360.0)) + vec2(fract(TIME * 0.15))) - 0.5) * ink_grain_strength;
	col = clamp(col + vec3(grain), 0.0, 1.0);

	COLOR = vec4(col, src.a) * COLOR;
}
