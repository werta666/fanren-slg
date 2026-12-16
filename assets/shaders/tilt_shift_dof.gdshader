shader_type canvas_item;

uniform float vignette_strength : hint_range(0.0, 0.5) = 0.14;

void fragment() {
	float edge = length((UV - vec2(0.5)) * vec2(1.0, 1.15));
	float vig = smoothstep(0.48, 0.96, edge) * vignette_strength;
	COLOR = vec4(0.03, 0.025, 0.02, vig);
}
