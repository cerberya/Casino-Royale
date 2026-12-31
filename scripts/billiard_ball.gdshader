shader_type spatial;
render_mode unshaded;
uniform vec4 enamel : source_color;
uniform bool striped;
varying float band;
void vertex(){
	band=VERTEX.x;
}
void fragment(){
	vec3 paint=enamel.rgb;
	if (striped) {
		float edge=smoothstep(.232,.257,abs(band));
		paint=mix(paint,vec3(.99,.916,.772),edge);
	}
	vec3 n=normalize(NORMAL);
	float lit=max(dot(n,normalize(vec3(-.34,.67,.67))),0.);
	float shine=pow(max(dot(n,normalize(vec3(-.28,.46,.91))),0.),52.);
	ALBEDO=paint*(.48+.67*lit)+vec3(.95,.9,.8)*shine*.73;
}
