shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 tint : source_color;
uniform vec4 skin : source_color;
uniform bool stubble = false;
uniform bool facial = false;
uniform bool connected = false;
varying vec3 strand;

void vertex(){
	strand=VERTEX;
}

// Filtering the fine grain keeps it from sparkling at table distances.
float speckle(vec3 p) {
	p=fract(p*.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z)-.5;
}

// Red carries root shading, green the density at the hairline and blue
// separates the short undercoat, combed sections and buzz cut.
void fragment(){
	// Convert both attachment frames to millimetres from the same head origin.
	vec3 p=strand*1000.+(facial ? vec3(0.,1615.,99.) : vec3(0.,1759.,12.));
	float height=p.y;
	float depth=p.z;
	float rear=1.-smoothstep(-64.,9.,depth);
	float side=max(rear,smoothstep(46.,68.,abs(p.x)))*(1.-smoothstep(54.,79.,depth));
	float combed=1.-smoothstep(.09,.31,abs(COLOR.b-.5));
	float buzz=smoothstep(.81,.95,COLOR.b);
	float density=COLOR.g;
	float shade=COLOR.r;
	// Fade follows the ear, higher over the temple and lower at the back.
	float clip_line=1715.+.1*min(depth-33.,0.)-6.*smoothstep(47.,69.,depth)-rear*12.;
	float crown=smoothstep(clip_line-rear*6.,clip_line+56.,height);
	float cheek=facial ? 1.-smoothstep(clip_line-68.,clip_line-4.,height) : 0.;
	float root=side*(1.-max(crown,cheek));
	if(facial) {
		if(stubble) density*=.43;
		if(!connected) density*=1.-smoothstep(1673.,1720.,height);
	} else {
		density*=1.-.05*buzz;
		if(!connected) density*=1.-side*smoothstep(2.,23.,depth)*(1.-smoothstep(1697.,1737.,height));
	}
	// Short hair reveals the skin gradually on both sides of the seam.
	float coverage=mix(.29,stubble ? .43 : 1.,cheek);
	coverage=mix(coverage,.97,crown);
	coverage*=mix(1.,.27+.73*smoothstep(1640.,1708.,height),rear);
	float crossover=smoothstep(1672.,1699.,height)*(1.-smoothstep(1726.,1769.,height));
	if(connected) {
		density=mix(density,coverage,side*crossover*smoothstep(2.,22.,depth));
		shade=mix(shade,.69,side*crossover*smoothstep(2.,22.,depth));
	}
	density=min(density,mix(1.,coverage,side));
	float detail=1.-smoothstep(.65,1.9,length(fwidth(p)));
	float fuzz=speckle(floor(p*vec3(2.10,1.47,2.10)))*detail;
	float fiber=UV.x+.12*sin(UV.x*1.24+UV.y*4.);
	float grain=sin(fiber*5.2+1.2*sin(fiber*2.1))+.66*sin(fiber*9.85-.45);
	float fine=1.-smoothstep(.24,.96,fwidth(fiber));
	float silky=combed*(1.-root);
	shade*=1.+silky*(.18*grain*fine+.07*cos(fiber*2.6+UV.y));
	float short_hair=max(root,max(buzz,facial && stubble ? 1. : 0.));
	density=clamp(density+fuzz*min(.11+.22*short_hair,1.12*(1.-density)),0.,1.);
	vec3 base=tint.rgb*shade*(1.+.12*fuzz);
	vec3 pigment=mix(sqrt(skin.rgb),sqrt(max(base,vec3(.0))),density);
	ALBEDO=pigment*pigment;
	ROUGHNESS=mix(.74,.68+.04*grain*fine,silky);
	SPECULAR=.17;
}
