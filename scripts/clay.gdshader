shader_type spatial;
uniform vec4 tint : source_color;
varying vec3 p;
varying float top;
void vertex(){
	p=VERTEX;
	top=abs(NORMAL.y);
}
float line(float x,float w){
	float aa=max(fwidth(x)*.65,.006);
	return 1.-smoothstep(w-aa,w+aa,abs(x));
}
void fragment(){
	float r=length(p.xz);
	float a=atan(p.z,p.x+.000001);
	vec3 gold=vec3(.95,.57,.15);
	vec3 ivory=vec3(1.,.88,.64);
	vec3 dye=tint.rgb;
	float ivory_mark=smoothstep(.31,.57,cos(a*8.));
	float stripe=smoothstep(.91,.98,cos(a*8.));
	vec3 edge=mix(dye,ivory,ivory_mark);
	edge=mix(edge,gold,stripe);
	vec3 c=mix(dye,edge,smoothstep(.71,.77,r));
	c=mix(c,gold,line(r-.672,.023));
	c=mix(c,ivory,line(r-.54,.035));
	c=mix(c,ivory*.97,(1.-smoothstep(.44,.49,r)));
	float star=.244+.094*cos(a*4.);
	c=mix(c,dye,1.-smoothstep(star-.042,star+.042,r));
	c=mix(c,gold,1.-smoothstep(.065,.11,r));
	vec3 wall=edge*(1.-.58*smoothstep(.32,.49,abs(p.y)));
	c=mix(wall,c,top);
	ALBEDO=c;
	EMISSION=c*.31;
	ROUGHNESS=.46;
	SPECULAR=.32;
}
