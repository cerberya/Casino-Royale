shader_type spatial;
uniform sampler2D marble : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 eye;
varying vec3 pos;
void vertex(){
	vec3 dims=vec3(82.,1.,14.3);
	eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz*dims;
	pos=VERTEX*dims;
}

float stripe(float d,float radius,float aa) {
	return 1.-smoothstep(radius-aa,radius+aa,abs(d));
}

void fragment(){
	vec2 p=pos.xz;
	float aa=clamp(length(fwidth(p))*.4,.002,.09);
	vec2 grid=abs(fract(p/.975+.5)-.5);
	vec3 stone=texture(marble,p*.26).rgb;
	float grain=dot(stone,vec3(.29,.61,.1));
	float z=abs(p.y);
	float band=stripe(z-2.79,.19,aa)+stripe(z-6.33,.22,aa);
	float border=stripe(z-3.13,.028,aa)+stripe(z-2.478,.033,aa)+stripe(z-5.96,.035,aa);
	float repeat_x=abs(mod(abs(p.x)-11.+1.25,2.5)-1.25);
	float diamond=repeat_x+abs(z-2.79);
	float lining=stripe(diamond-.27,.045,aa);
	vec3 base=mix(vec3(.64,.51,.38),vec3(.025,.103,.113),clamp(band+stripe(diamond,.3,aa),0.,1.));
	base=mix(base,vec3(.76,.41,.134),clamp(lining+border,0.,1.));
	base*=.76+.57*grain;
	base*=1.-.24*stripe(min(grid.x,grid.y),.0055,aa);
	// Muted reflections of the long light rails and the transoms along both rows.
	vec3 ray=normalize(pos-eye);
	vec2 mirror=p+ray.xz*6.85/max(.015,-ray.y);
	float strip=stripe(abs(mirror.y)-3.9,.14,.25)*smoothstep(10.,13.,abs(mirror.x));
	float side=sign(ray.z);
	float t=(side*6.78-p.y)/max(.002,abs(ray.z))*side;
	vec2 facade=vec2(p.x+t*ray.x,-t*ray.y);
	float x=abs(mod(abs(facade.x)-11.,10.)-5.);
	float window=stripe(facade.y-1.7,1.3,.41)*stripe(x-3.09,1.26,.3);
	float trim=stripe(facade.y-4.82,.055,.145)+stripe(facade.y-3.52,.055,.145);
	float glow=(window*.046+trim*.135)*smoothstep(10.9,11.6,abs(facade.x))*step(abs(facade.x),41.);
	ALBEDO=base;
	METALLIC=.12;
	ROUGHNESS=.26+.11*grain;
	SPECULAR=.48;
	EMISSION=base*.086+vec3(1.,.68,.33)*(glow+.043*strip);
}
