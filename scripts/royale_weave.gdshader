shader_type spatial;
render_mode cull_disabled;
uniform bool lounge=false;
uniform sampler2D weave : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec2 pos;
void vertex(){ pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz; }
float stroke(float d,float w){
	float aa=max(.001,fwidth(d)*.58);
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}
float star(vec2 p,float size){
	float a=atan(p.y,p.x);
	float r=length(p)/size;
	float edge=(1.+.24*cos(a*4.))/(1.+1.75*abs(sin(a*4.)));
	return stroke((r-edge)*size,.016);
}
void fragment(){
	vec2 p=lounge ? (UV-.5)*vec2(20.,17.) : pos+vec2(0.,10.5);
	vec3 wool=texture(weave,pos*1.5).rgb;
	vec3 base= lounge ? vec3(.011,.085,.074) : vec3(.165,.012,.026);
	vec3 ink= lounge ? vec3(.006,.022,.028) : vec3(.042,.008,.022);
	vec3 yarn= lounge ? vec3(.5,.31,.112) : vec3(.66,.337,.094);
	float lane=abs(p.x);
	float border=lane-1.36;
	if(lounge){
		// Two table surrounds share a narrow clear strip between them.
		vec2 q=abs(vec2(lane-3.56,p.y-.56))-vec2(2.2,1.48);
		border=max(max(q.x,q.y),(q.x+q.y+.33)*.707);
	}
	vec2 tile=vec2(p.x+p.y,p.x-p.y);
	vec2 cell=abs(fract(tile*1.6)-.5);
	float line=stroke(min(cell.x,cell.y),.032);
	vec3 dye=mix(base,ink,.25*line+.12)+yarn*.14*stroke(length(cell)-.09,.034);
	dye=mix(dye,ink,1.-smoothstep(-.012,.012,border));
	if(!lounge) dye=mix(dye,base*.77,1.-smoothstep(-.27,-.25,border));
	float edge=stroke(border,.023)+stroke(border-.061,.009)+stroke(border+.226,.012);
	float bead=abs(fract((lounge ? p.x+p.y : p.y)*3.)-.5)*.23;
	edge+=stroke(abs(border+.115)+bead-.068,.011);
	if(!lounge){
		vec2 q=vec2(p.x,mod(p.y+3.5,7.)-3.5);
		float r=length(q);
		dye=mix(dye,ink,1.-smoothstep(.72,.73,r));
		edge+=stroke(r-.765,.015)+stroke(r-.702,.01)+star(q,.512)+stroke(r-.09,.024);
		edge+=stroke(abs(q.x)+abs(q.y)-1.04,.013);
	}else{
		vec2 q=vec2(p.x,abs(p.y-.15)-4.48);
		float r=length(q);
		dye=mix(dye,ink,1.-smoothstep(1.35,1.37,r));
		edge+=stroke(r-1.36,.028)+stroke(r-1.26,.009)+stroke(r-.78,.012)+star(q,.83);
		float a=atan(q.y,q.x);
		edge+=stroke(r-1.02-.15*cos(a*24.),.016);
	}
	dye=mix(dye,yarn,clamp(edge,0.,1.)*.79);
	// Soft contact shade beneath the rail, pedestals and clock columns.
	float shade=0.;
	if(lounge){
		vec2 q=abs(vec2(lane-3.56,p.y-.56));
		shade=.48*(1.-smoothstep(.0,.68,length(max(q-vec2(1.26,.61),0.))));
		shade+=.31*(1.-smoothstep(.09,.32,length(q-vec2(1.197,.576))));
	}else{
		float z=mod(pos.y+10.5,21.)-10.5;
		float rail=length(max(abs(vec2(lane-3.75,z+3.2))-vec2(1.38,.73),0.));
		float game=length(vec2(lane-3.75,z-4.85));
		float pillar=length(vec2(lane-5.83,p.y));
		shade=.51*(1.-smoothstep(.0,.79,min(rail,min(game-1.08,pillar-.4))));
	}
	ALBEDO=dye*(.56+1.7*wool.r)*(1.-shade);
	EMISSION=dye*.048;
	ROUGHNESS=.97;
}
