shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float focus_center : hint_range(0.0, 1.0) = 0.50;
uniform float focus_width : hint_range(0.05, 0.5) = 0.28;
uniform float blur_strength : hint_range(0.0, 4.0) = 1.65;
uniform float vignette_strength : hint_range(0.0, 0.6) = 0.16;

void fragment() {
	float dist = abs(UV.y - focus_center);
	float dof = smoothstep(focus_width, 0.50, dist);
	vec2 px = SCREEN_PIXEL_SIZE * blur_strength * dof;

	vec4 col = texture(screen_texture, UV) * 0.28;
	col += texture(screen_texture, UV + vec2(px.x, 0.0)) * 0.14;
	col += texture(screen_texture, UV - vec2(px.x, 0.0)) * 0.14;
	col += texture(screen_texture, UV + vec2(0.0, px.y)) * 0.14;
	col += texture(screen_texture, UV - vec2(0.0, px.y)) * 0.14;
	col += texture(screen_texture, UV + vec2(px.x, px.y)) * 0.04;
	col += texture(screen_texture, UV + vec2(-px.x, px.y)) * 0.04;
	col += texture(screen_texture, UV + vec2(px.x, -px.y)) * 0.04;
	col += texture(screen_texture, UV + vec2(-px.x, -px.y)) * 0.04;

	float edge = length((UV - vec2(0.5)) * vec2(1.0, 1.15));
	float vig = 1.0 - smoothstep(0.45, 0.92, edge) * vignette_strength;
	COLOR = vec4(col.rgb * vig, col.a);
}
