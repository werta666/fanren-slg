shader_type canvas_item;

uniform sampler2D fog : repeat_enable, filter_linear;
uniform vec2 radius;
varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float edge = abs(local_pos.y) + abs(local_pos.x) * radius.y / radius.x - radius.y;
	vec2 uv = local_pos / vec2(4900.0, 1180.0);
	float vapor = texture(fog, uv - vec2(TIME * 0.0015, 0.0)).r;
	float wisps = texture(fog, uv * 2.7 + vec2(TIME * 0.003, 0.3)).r;
	float cloud = smoothstep(0.1, 0.88, mix(vapor, wisps, 0.3));
	float haze = smoothstep(-15.0, 215.0, edge + 132.0 * (cloud - 0.37));
	vec3 jade = mix(vec3(0.33, 0.53, 0.51), vec3(0.72, 0.82, 0.74), cloud);
	COLOR = vec4(jade, 0.16 + 0.84 * haze);
}
