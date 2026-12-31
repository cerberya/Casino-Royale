shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
uniform vec3 tint : source_color;
uniform float opacity = .76;

void fragment() {
	// Warm reflections from the ceiling and a thin bright meniscus.
	float edge = pow(1.0 - max(0.0, dot(NORMAL,VIEW)), 2.7);
	float bands = pow(max(0.,sin(NORMAL.x*13. + NORMAL.z*2.)), 20.);
	float surface = abs(NORMAL.y);
	float light = 0.6 + 0.38 * UV.y + 0.5 * surface;
	vec3 color = tint * light;
	vec3 glint = vec3(1.,.85,.58) * (0.09 * bands + edge * .26);
	ALBEDO = color;
	EMISSION = color * .41 + glint;
	SPECULAR = .34;
	ROUGHNESS = .21;
	ALPHA = min(1.,opacity+edge*.35+bands*.08);
}
