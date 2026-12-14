shader_type canvas_item;

#include "res://assets/shaders/meadow_wind.gdshaderinc"

uniform vec2 projection = vec2(0.27, -0.42);
uniform vec4 shadow_color : source_color = vec4(0.03, 0.04, 0.08, 0.34);
uniform bool sway = false;

void vertex() {
	// Project the entire silhouette from the ground contact in local pixels.
	float height = 10.0 - VERTEX.y;
	if (sway) {
		VERTEX.x += height * meadow_bend(MODEL_MATRIX[3].xy, TIME);
	}
	VERTEX = vec2(VERTEX.x, 10.0) + height * projection;
	COLOR.a *= 1.0 - 0.46 * clamp(height * TEXTURE_PIXEL_SIZE.y, 0.0, 1.0);
}

void fragment() {
	COLOR = vec4(shadow_color.rgb, shadow_color.a * COLOR.a * mix(0.22, 1.0, meadow_sunlight));
}
