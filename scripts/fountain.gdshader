shader_type spatial;
render_mode unshaded;
varying vec2 local;
void vertex() { local=VERTEX.xz; }
void fragment() {
	vec2 p=floor(local*100.)/100.;
	float a=atan(p.y,p.x);
	float r=length(p);
	float swell=sin(46.*r-4.*TIME+.5*sin(a*9.+TIME));
	float shimmer=sin(41.*p.x+sin(37.*p.y-TIME)*1.88+TIME*2.7);
	float ripples=sin(63.*length(vec2(abs(fract(1.43239*a+.5)-.5)*.62,r-.88))-TIME*7.);
	vec3 c=mix(vec3(.019,.109,.14),vec3(.019,.49,.49),.5+.23*swell+.14*shimmer+.115*ripples);
	c+=vec3(.46,.71,.69)*smoothstep(1.44,1.95,shimmer+ripples)*smoothstep(.49,.91,r);
	ALBEDO=c;
}
