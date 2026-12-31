shader_type spatial;
varying vec2 point;
void vertex(){point=VERTEX.xz;}
void fragment(){
	float r=length(point);
	float a=atan(point.y,point.x+.0001);
	vec2 weave=floor(point*vec2(1040.,644.));
	float nap=fract(sin(dot(weave,vec2(22.139,78.233)))*24658.);
	vec3 c=mix(vec3(.014,.19,.132),vec3(.003,.059,.075),smoothstep(.33,1.,r));
	c*=.94+nap*.12;
	vec2 q=point*vec2(31.,18.);
	float tile=abs(sin(q.x+q.y)*sin(q.x-q.y));
	c+=vec3(.006,.021,.012)*smoothstep(.89,.98,tile);
	float arc=smoothstep(.603,.613,r)*(1.-smoothstep(.887,.90,r));
	c*=1.-.28*arc*smoothstep(.88,1.,cos(a*32.+r*20.));
	float border=smoothstep(.906,.911,r)*(1.-smoothstep(.929,.934,r));
	float key=1.-smoothstep(.45,.62,abs(fract(a*15.278)-.5)*2.+abs(r-.92)*62.);
	c=mix(c,vec3(.78,.48,.17),border*key);
	ALBEDO=c;
	EMISSION=c*.195;
	ROUGHNESS=.93;
}
