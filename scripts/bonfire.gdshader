shader_type spatial;
render_mode unshaded, cull_disabled;
varying float heat;
void vertex(){
	float t=clamp(VERTEX.y+.5,0.,1.);
	float seed=MODEL_MATRIX[3].z*11.4+MODEL_MATRIX[3].x*8.1;
	float cycle=TIME*(4.3+1.23*cos(seed))+seed;
	float pulse=.69+.18*sin(cycle)+.13*sin(cycle*1.75);
	float sway=sin(cycle-t*5.3)+.28*cos(cycle*1.36-t*9.);
	VERTEX.xz*=1.+.25*cos(cycle*1.7-9.*t);
	VERTEX.x+=t*(.32*sway+.34*t);
	VERTEX.z+=t*.29*cos(cycle*1.19-t*7.);
	VERTEX.y=t*pulse-.5;
	heat=t+.09*sin(4.*VERTEX.z+cycle*1.8)+.07*sin(cycle-7.*t);
}
void fragment(){
	float v=floor(heat*9.)/9.;
	vec3 gold=mix(vec3(3.1,1.89,.41),vec3(2.8,.45,.044),smoothstep(.06,.66,v));
	ALBEDO=mix(gold,vec3(1.66,.093,.012),smoothstep(.48,.97,v));
}
