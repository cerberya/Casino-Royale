shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

void fragment(){
	vec2 p=abs(UV-.5);
	float contact=length((p-vec2(.174,.015))*vec2(6.0,3.5));
	float ambient=length(p*vec2(2.,2.3));
	ALBEDO=vec3(.016,.008,.011);
	ALPHA=.58*(1.-smoothstep(.0,1.,contact))+.36*(1.-smoothstep(.0,1.,ambient));
}
