shader_type canvas_item;
#include "res://assets/shaders/meadow_wind.gdshaderinc"

// One world-space light field across the chunk atlas, bamboo verge and props.
uniform sampler2D clouds : repeat_enable, filter_linear;
uniform int layer = 0; // 0 grass mesh, 1 border, 2 foliage, 3 minerals
uniform vec2 footsteps[8];
uniform int foot_count = 0;
varying vec2 light_uv;

void vertex() {
	vec2 root = MODEL_MATRIX[3].xy;
	vec2 pos = root + VERTEX;
	if (layer == 0 && COLOR.a < 0.5) {
		// The two blade tips are tagged in the mesh. Ground and roots stay put.
		COLOR.a = 1.0;
		float sway = meadow_bend(pos, TIME);
		VERTEX.x += 52.0 * sway;
		COLOR.rgb *= 1.14 + sway;
		// Only the nearest foot bends the blade, even in a crowd.
		float nearest_sq = 35.0 * 35.0;
		float offset_x = 0.0;
		for (int i = 0; i < foot_count; i++) {
			vec2 delta = (pos + vec2(0.0, 15.0) - footsteps[i]) * vec2(1.0, 1.65);
			float dist_sq = dot(delta, delta);
			if (dist_sq < nearest_sq) {
				nearest_sq = dist_sq;
				offset_x = delta.x;
			}
		}
		float push = 1.0 - smoothstep(8.0 * 8.0, 35.0 * 35.0, nearest_sq);
		VERTEX.xy += vec2(clamp(offset_x * 0.35, -6.0, 6.0), 7.0) * push;
	} else if (layer == 1 && TEXTURE_PIXEL_SIZE.x > 0.012 && TEXTURE_PIXEL_SIZE.x < 0.1) {
		// The 80px bamboo and 32px flowers are narrower than the 96px floor.
		VERTEX.x += (1.0 - UV.y) * meadow_bend(pos, TIME) / TEXTURE_PIXEL_SIZE.y;
	} else if (layer == 2) {
		VERTEX.x += (10.0 - VERTEX.y) * meadow_bend(root, TIME);
		COLOR.rgb *= mix(vec3(1.14, 1.10, 1.01), vec3(0.90, 0.96, 1.0), UV.y);
	}
	light_uv = pos / vec2(3400.0, 1820.0) - vec2(0.006, 0.002) * TIME;
}

void fragment() {
	float sun_patch = texture(clouds, light_uv).r;
	float light = smoothstep(0.31, 0.70, sun_patch) * meadow_sunlight;
	COLOR.rgb *= mix(vec3(0.80, 0.90, 0.98), vec3(1.26, 1.13, 0.94), light);
}
