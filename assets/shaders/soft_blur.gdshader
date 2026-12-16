shader_type canvas_item;

uniform float blur_radius : hint_range(0.0, 8.0) = 2.6;
uniform vec4 tint_color : source_color = vec4(1.0, 0.99, 0.95, 0.94);

void fragment() {
	vec2 ps = TEXTURE_PIXEL_SIZE * blur_radius;
	vec4 sum = texture(TEXTURE, UV) * 0.24;
	sum += texture(TEXTURE, UV + vec2(ps.x, 0.0)) * 0.12;
	sum += texture(TEXTURE, UV - vec2(ps.x, 0.0)) * 0.12;
	sum += texture(TEXTURE, UV + vec2(0.0, ps.y)) * 0.12;
	sum += texture(TEXTURE, UV - vec2(0.0, ps.y)) * 0.12;
	sum += texture(TEXTURE, UV + vec2(ps.x, ps.y)) * 0.07;
	sum += texture(TEXTURE, UV + vec2(-ps.x, ps.y)) * 0.07;
	sum += texture(TEXTURE, UV + vec2(ps.x, -ps.y)) * 0.07;
	sum += texture(TEXTURE, UV + vec2(-ps.x, -ps.y)) * 0.07;
	COLOR = vec4(sum.rgb * tint_color.rgb, sum.a * tint_color.a);
}
