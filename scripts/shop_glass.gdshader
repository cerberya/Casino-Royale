shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never;
void fragment() {
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),3.);
	float sheen=UV.x+.34*UV.y;
	float ribbon=smoothstep(.34,.343,sheen)*(1.-smoothstep(.46,.465,sheen));
	ribbon+=smoothstep(.485,.49,sheen)*(1.-smoothstep(.516,.52,sheen));
	ALBEDO=vec3(.26,.55,.58);
	ROUGHNESS=.11;
	SPECULAR=.62;
	EMISSION=vec3(.3,.52,.54)+vec3(.49,.45,.38)*ribbon;
	ALPHA=.105+.25*edge+.065*ribbon;
}
