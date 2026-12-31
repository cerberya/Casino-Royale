shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float age;

float seed(vec2 v){
	return fract(sin(dot(v,vec2(23.627,78.939)))*3191.37);
}

float rain(vec2 uv,float scale){
	vec2 grid=uv*vec2(65.,3.)*scale;
	float col=seed(vec2(floor(grid.x),4.));
	grid.y-=age*(.36+.9*col)+col*15.;
	vec2 p=fract(grid);
	float y=p.y-.72;
	float x=p.x-.23-.52*seed(floor(grid));
	return smoothstep(-.41,0.,y)*(1.-smoothstep(0.,.062,y))*(1.-smoothstep(0.,.078,abs(x)));
}

void fragment(){
	vec2 uv=UV;
	float water=rain(uv,1.)+.54*rain(uv+vec2(.4,.1),1.73);
	vec3 sky=mix(vec3(.012,.028,.061),vec3(.095,.205,.345),uv.y);
	vec2 tiles=uv*vec2(9.,6.);
	vec2 id=floor(tiles);
	float k=seed(id);
	vec2 p=fract(tiles)-.5+.27*vec2(sin(k*32.),cos(k*52.));
	float bokeh=(1.-smoothstep(.09,.39,length(p)))*step(.54,k)*smoothstep(.17,.75,uv.y);
	sky+=mix(vec3(.14,.34,.6),vec3(.96,.39,.09),step(.79,k))*bokeh;
	sky+=vec3(.21,.32,.44)*water;
	// A car passes below the window, briefly catching the rain.
	sky+=vec3(.69,.36,.16)*exp(-18.*pow(abs(uv.x-1.65+.19*age),2.))*uv.y*uv.y;
	ALBEDO=sky*(.43+.32*sin(uv.x*3.14));
}
