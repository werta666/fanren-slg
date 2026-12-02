shader_type canvas_item;

// Chinese ink-wash horizontal scroll reveal shader.
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float edge_softness : hint_range(0.005, 0.2) = 0.06;
uniform float ink_bleed_amp : hint_range(0.0, 0.1) = 0.035;
uniform vec4 gold_edge_color : source_color = vec4(0.847, 0.682, 0.345, 1.0); // #d8ae58
uniform vec4 ink_edge_color : source_color = vec4(0.047, 0.059, 0.078, 1.0);  // #0c0f14
uniform bool reverse_direction = false;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	vec4 tex_col = texture(TEXTURE, UV) * COLOR;
	float axis = reverse_direction ? (1.0 - UV.x) : UV.x;

	// Scale edge band by sin(progress * PI) so progress 0.0 and 1.0 have zero edge artifacts.
	float active_band = sin(clamp(progress, 0.0, 1.0) * 3.14159265);
	float ink_noise = (value_noise(vec2(UV.x * 18.0, UV.y * 28.0)) - 0.5) * 2.0;
	float bleed = ink_noise * ink_bleed_amp * active_band;
	float soft = max(0.001, edge_softness * active_band);

	float head = progress * (1.0 + soft * 2.0) - soft;
	float reveal = 1.0 - smoothstep(head - soft, head + soft, axis + bleed);

	// Thin golden scroll-axis glow right on the ink edge while revealing
	float edge_peak = smoothstep(0.0, 0.5, reveal) * (1.0 - smoothstep(0.5, 1.0, reveal)) * active_band;
	vec3 edge_tint = mix(ink_edge_color.rgb, gold_edge_color.rgb, 0.72);
	vec3 final_rgb = mix(tex_col.rgb, edge_tint, edge_peak * 0.75);

	COLOR = vec4(final_rgb, tex_col.a * reveal);
}
