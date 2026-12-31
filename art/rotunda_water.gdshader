shader_type spatial;

varying vec2 position;
void vertex(){
	position=VERTEX.xz*1.55;
}
void fragment(){
	vec2 p=position;
	float r=length(p);
	float a=atan(p.y,p.x);
	float t=TIME;
	// Fold the distance field around the twelve landing points.
	float sector=mod(a,0.52359878)-0.26179939;
	vec2 delta=r*vec2(cos(sector),sin(sector))-vec2(1.13,0.0);
	float d=length(delta);
	float wave=sin(97.0*d-9.0*t)*exp(-6.0*d);
	float noise=sin(p.x*23.0+t*1.6+sin(p.y*32.0))*cos(p.y*28.0-t*1.4+sin(p.x*19.0));
	float swell=wave+noise*0.36+0.35*sin(44.0*r+3.0*t+1.5*sin(16.0*a));
	vec3 reflected=reflect(-VIEW,normalize(NORMAL+vec3(noise,swell,wave)*0.14));
	float light=pow(max(0.,cos(19.0*reflected.x+11.0*reflected.y+2.0*swell)),9.);
	float foam=1.-smoothstep(.016,.063,d+.012*noise);
	vec3 pool=mix(vec3(.003,.059,.072),vec3(.024,.34,.315),smoothstep(.98,1.43,r));
	ALBEDO=pool;
	ROUGHNESS=.18;
	SPECULAR=.58;
	EMISSION=pool*(.55+.35*swell)+vec3(.44,.88,1.)*(.68*foam+.26*max(wave,0.))+vec3(.99,.76,.37)*light*.39;
}
