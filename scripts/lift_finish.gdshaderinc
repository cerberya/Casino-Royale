// Bilateral engraving in fired enamel on brushed brass. The inset image stays
// fixed while the broad bands of reflected light travel with the viewer.
float grain(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float stroke(float d,float r,float aa){
	return 1.-smoothstep(r-aa,r+aa,abs(d));
}
vec3 lift_finish(vec2 uv,float panel_ratio,float pan){
	vec2 p=vec2(uv.x-.5,.5-uv.y);
	float aa=max(fwidth(p.x),fwidth(p.y))*.55;
	vec2 q=(floor(p*512.)+.5)/512.;
	float x=abs(q.x), y=q.y;
	float shift=.14*pan+p.x;
	float brush=grain(floor(vec2(p.x*18.,p.y*1040.)))-.5;
	float satin=.53+.18*sin(shift*21.+.5)+.12*cos(shift*39.-.9);
	satin+=.46*exp(-180.*pow(abs(shift+.21),2.))+.11*brush;
	satin+=.22*exp(-44.*pow(abs(y-.383),2.));
	satin*=.96+.33*y;
	vec3 brass=vec3(.93,.505,.162)*satin;
	vec3 gold=vec3(1.,.702,.285)*(.89+.32*satin+brush*.17);
	vec3 bronze=vec3(.224,.085,.035)*satin;
	vec3 jade=vec3(.013,.064,.061)*(.61+satin*.77+.16*brush);
	vec3 black=vec3(.014,.009,.012);
	vec3 col=brass;
	float v=y+.015;
	float radius=length(vec2(x*panel_ratio,v));
	float theta=atan(v,x*panel_ratio);
	float ray=abs(fract(theta*10.1859+.5)-.5);
	float outer=max(x-.42,abs(y)-.451);
	// Long alternating rays with two narrow key lines framing the sun.
	if(outer<0.) {
		float wedge=fract(theta*5.09296+.25);
		float line=stroke(ray*radius*.098, .0016,aa);
		col=brass*(.96+.13*step(.5,wedge));
		col=mix(col,bronze,line*.78);
		col=mix(col,gold,stroke((ray-.076)*radius*.098,.00085,aa)*.63);
		float cut=abs(x)+.83*abs(v)-.488;
		if(cut>0.) {
			col=mix(jade,bronze,stroke(fract(cut*32.)-.5,.075,.023));
			col=mix(col,gold,stroke(cut-.009,.0025,aa));
		}
	}
	// Vertical reeding and cut corner trim.
	if (x>.437 && x<.487){
		float t=fract((x-.437)*117.);
		col=mix(bronze,gold,.16+.73*pow(t,2.));
	}
	if(outer>=0. && outer<.016) col=jade;
	col=mix(col,gold,stroke(outer-.005,.0017,aa));
	col=mix(col,bronze,stroke(outer+.004,.0014,aa));
	if(abs(y)>.476) col=bronze;
	col=mix(col,gold,stroke(abs(y)-.48,.0024,aa));
	// A round cloisonne seal, stepped bevel and minute track.
	if(radius<.172) col=bronze;
	if(radius<.165) col=gold;
	if(radius<.16) col=jade;
	if(radius<.155 && radius>.142) col=mix(col,gold,stroke(fract(theta*15.2789)-.5,.098,.05));
	col=mix(col,gold,stroke(radius-.138,.0026,aa));
	if(radius<.131) col=jade*(1.25+.28*cos(theta*24.));
	if(x<.009 && radius>.172) col=bronze;
	col=mix(col,gold,stroke(x-.012,.0014,aa)*step(.172,radius));
	col=mix(col,black,stroke(x,.0026,aa));
	return col;
}

