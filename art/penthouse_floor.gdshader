shader_type spatial;

// A single plane carries the bookmatched timber and two fitted wool rugs.
uniform sampler2D grain : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cloth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plume : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool dressing_room = false;
varying vec2 room;

void vertex(){
	room=dressing_room ? VERTEX.xz*vec2(4.14,5.58) : VERTEX.xz*vec2(12.,10.)+vec2(0.,2.);
}

float stroke(float d,float w,float aa){
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}

float octagon(vec2 p,vec2 radius,float cut){
	vec2 q=abs(p)-radius;
	return max(max(q.x,q.y),(q.x+q.y+cut)*.7071);
}

void fragment(){
	vec2 p=room;
	float aa=clamp(length(fwidth(p))*.42,.001,.055);
	float edge=max(abs(p.x)-5.69,abs(p.y-2.)-4.69);
	vec2 plank=(dressing_room ? vec2(p.y-8.79,4.93-p.x) : p)*3.7;
	plank.y+=abs(fract(plank.x*.5)-.5)*2.;
	vec2 key=floor(plank);
	float shade=fract(dot(key,vec2(.4356,.6972)));
	vec2 uv=vec2(plank.x,plank.y*.36)+shade;
	vec3 wood=mix(vec3(.108,.038,.020),vec3(.205,.079,.039),shade);
	wood*=texture(grain,uv).rgb*1.48;
	vec2 seam=abs(fract(plank)-.5);
	wood*=1.-.38*stroke(max(seam.x,seam.y)-.5,.008,aa*3.7);
	vec3 inlay=vec3(.62,.298,.069);
	wood=mix(wood,inlay,max(stroke(edge,.017,aa),stroke(edge+.066,.006,aa)));
	vec2 bed=p-vec2(-3.28,1.08);
	vec2 salon=p-vec2(4.076,1.072);
	float a=octagon(bed,vec2(2.54,2.76),.55);
	float b=octagon(salon,vec2(1.695,1.897),.564);
	float d=min(a,b);
	vec2 rug=a<b?bed:salon;
	vec3 pattern=texture(plume,rug*.94).rgb;
	vec3 base=a<b?vec3(.006,.053,.062):vec3(.107,.012,.034);
	if(dressing_room){
		d=octagon(p-vec2(0.,.07),vec2(1.115,2.398),.285);
		pattern=texture(plume,p*.78).rgb;
		base=vec3(.004,.051,.056);
	}
	vec3 wool=base+pattern*.117;
	if(dressing_room){
		d*=1.94;
		aa*=1.94;
		// Paired lozenges and a fine repeated brass thread down the runner.
		vec2 repeat_cell=abs(vec2(p.x,mod(p.y+.07+.54,1.08)-.54));
		float motif=repeat_cell.x+repeat_cell.y*.71;
		float border=max(stroke(motif-.30,.006,aa*.5),stroke(motif-.335,.004,aa*.5));
		float star=stroke(repeat_cell.x+repeat_cell.y*.33,.046,aa*.5);
		wool=mix(wool,inlay*.68,max(border,star));
	}
	if(d>-.41) wool=base*.44;
	if(d>-.319 && d<-.123) wool=pattern*.86;
	float braid=max(stroke(d+.064,.015,aa),stroke(d+.386,.011,aa));
	braid=max(braid,max(stroke(d+.126,.007,aa),stroke(d+.317,.007,aa)));
	braid=max(braid,stroke(d+.454,.004,aa));
	wool=mix(wool,inlay,braid);
	wool*=texture(cloth,p*2.51).rgb*1.59;
	float rug_mask=1.-smoothstep(-aa,aa,d);
	vec3 floor_color=mix(wood,wool,rug_mask);
	float shadow=min(octagon(p-vec2(-4.15,1.08),vec2(1.596,1.526),.17),
		octagon(p-vec2(5.307,1.072),vec2(.538,1.33),.25));
	shadow=min(shadow,length((p-vec2(3.927,1.072))*vec2(.84,1.))-.435);
	shadow=min(shadow,octagon(p-vec2(2.57,-1.45),vec2(.58,.302),.12));
	shadow=min(shadow,octagon(vec2(p.x+4.88,abs(bed.y)-2.096),vec2(.43),.1));
	shadow=min(shadow,length(vec2(abs(p.x)-5.375,p.y+2.045))-.339);
	shadow=min(shadow,octagon(p-vec2(5.38,4.635),vec2(.498,1.15),.1));
	shadow=min(shadow,octagon(vec2(abs(p.x)-4.76,p.y+2.705),vec2(1.22,.135),.09));
	if(dressing_room) shadow=min(1.486-abs(p.x),p.y+2.56);
	ALBEDO=floor_color*mix(.22,1.,smoothstep(-.159,.358,shadow));
	ROUGHNESS=mix(.445,.93,rug_mask);
	SPECULAR=mix(.31,.075,rug_mask);
}
