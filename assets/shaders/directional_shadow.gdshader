shader_type canvas_item;

uniform float sun_skew_x : hint_range(-1.6, 1.6) = 0.35;
uniform float shadow_scale_y : hint_range(0.2, 0.85) = 0.42;
uniform vec4 shadow_color : source_color = vec4(0.03, 0.04, 0.08, 0.34);
uniform float base_uv_y : hint_range(0.1, 1.0) = 0.95;

void fragment() {
	float dy = base_uv_y - UV.y;
	if (dy < 0.0) {
		discard;
	}
	float src_y = base_uv_y - (dy / max(0.18, shadow_scale_y));
	if (src_y < 0.0 || src_y > 1.0) {
		discard;
	}
	float src_x = UV.x - (base_uv_y - src_y) * sun_skew_x * 0.55;
	if (src_x < 0.0 || src_x > 1.0) {
		discard;
	}
	vec4 samp = texture(TEXTURE, vec2(src_x, src_y));
	if (samp.a < 0.12) {
		discard;
	}
	COLOR = vec4(shadow_color.rgb, shadow_color.a * samp.a);
}
