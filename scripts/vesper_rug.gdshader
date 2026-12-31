shader_type spatial;
uniform sampler2D wool : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
float band(float v,float w){
	float aa=max(.001,fwidth(v)*.55);
	return 1.-smoothstep(w-aa,w+aa,abs(v));
}
void fragment(){
	vec2 p=(UV-.5)*vec2(17.,16.4);
	vec2 q=p-vec2(0.,1.55);
	float r=length(q*vec2(.86,1.));
	float a=atan(q.y,q.x*.86+.0001);
	vec3 navy=vec3(.012,.023,.064);
	vec3 blue=vec3(.021,.08,.129);
	vec3 gold=vec3(.61,.316,.079);
	vec3 rose=vec3(.265,.036,.067);
	vec2 t=vec2(p.x+p.y,p.x-p.y);
	vec2 cell=fract(t*1.45)-.5;
	float diamond=abs(cell.x)+abs(cell.y);
	vec3 dye=mix(navy,blue,.19+.44*band(diamond-.44,.045));
	dye+=gold*.154*band(diamond,.063);
	float outer=abs(p.x)-5.38;
	dye=mix(dye,rose*.48,band(outer,.151));
	float edge=band(outer-.156,.017)+band(outer+.156,.018)+band(abs(outer)+abs(fract(p.y*2.12)-.5)*.25-.105,.012);
	// A scalloped oval follows the poker rail and frames the chairs.
	dye=mix(dye,blue*.73,1.-smoothstep(3.08,3.10,r));
	dye=mix(dye,navy,band(r-2.89,.232));
	float fan=abs(fract(a*24./6.2831853+.5)-.5);
	edge+=band(r-3.129,.014)+band(r-3.065,.025)+band(r-2.701,.011);
	edge+=band(length(vec2(fan*.73,r-2.72))-.286,.015)*step(2.725,r);
	edge+=band(abs(r-2.837)+fan*.55-.079,.014);
	dye=mix(dye,gold,.88*min(edge,1.));
	float occlusion=1.-smoothstep(1.28,2.36,r);
	occlusion+=.8*(1.-smoothstep(.67,1.37,abs(abs(p.x)-7.7)));
	float weave=texture(wool,p*1.17).r;
	ALBEDO=dye*(.72+1.5*weave)*(1.-occlusion*.53);
	ROUGHNESS=.94;
	EMISSION=dye*.067;
}
