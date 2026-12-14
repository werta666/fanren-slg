// A travelling gust and a smaller, faster flutter. Coordinates are in world pixels.
global uniform float meadow_wind;
global uniform float meadow_sunlight;

float meadow_bend(vec2 root, float time) {
	float phase = dot(root, vec2(0.008, 0.005));
	float gust = sin(phase - time * 1.75);
	float flutter = sin(phase * 2.2 - time * 3.2 + root.y * 0.032);
	return (0.013 + 0.040 * gust + 0.017 * flutter) * meadow_wind;
}
