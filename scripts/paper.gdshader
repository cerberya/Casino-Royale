shader_type spatial;
render_mode unshaded, fog_disabled;
void fragment(){
	// Preserve clean white paper under both the amber lamps and cool table lights.
	vec3 n=normalize(NORMAL);
	float shade=clamp(.38+.62*dot(n,normalize(vec3(-.32,.76,.57))),.0,1.);
	float grain=fract(sin(dot(floor(UV*vec2(48.,296.)),vec2(72.9,34.7)))*32718.27)-.5;
	vec3 paper=mix(vec3(.53,.56,.60),vec3(1.09,1.10,1.12),shade);
	paper += vec3(.032*grain-.014*pow(abs(sin(UV.y*61.0)),8.));
	ALBEDO=paper;
}
