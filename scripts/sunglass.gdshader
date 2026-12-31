shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;

uniform vec3 tint : source_color;
uniform float density;
instance uniform float lens_visibility = 1.0;
varying float height;

void vertex() {
	height = smoothstep(1.682, 1.728, VERTEX.y);
}

void fragment() {
	// A soft reflection moves over the curved surface as the face turns.
	vec3 reflection = reflect(-VIEW, NORMAL);
	float sky = smoothstep(-0.12, 0.46, reflection.y);
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);
	float glint = 1.0 - smoothstep(0.0, 0.09, abs(reflection.x - 0.44 * reflection.y + 0.37));
	ALBEDO = tint * (1.12 - 0.64 * height);
	EMISSION = vec3(0.74, 0.85, 1.0) * (0.038 * sky + 0.092 * glint * sky + 0.054 * edge);
	ROUGHNESS = 0.19;
	SPECULAR = 0.26;
	ALPHA = lens_visibility * clamp(density + (height - 0.45) * 0.16 + edge * 0.28, 0.1, 1.0);
}
