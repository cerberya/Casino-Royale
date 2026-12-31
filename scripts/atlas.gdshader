shader_type spatial;
varying vec3 globe;
void vertex(){ globe=normalize(VERTEX); }
void fragment(){
	vec3 p=floor(normalize(globe)*40.)/40.;
	float field=sin(5.*p.x+2.*sin(6.*p.y))+cos(4.*p.z-2.*p.x)+.5*cos(13.*p.y+5.*p.z)+.26*cos(21.*p.x-14.*p.y);
	float land=step(.33,field);
	vec3 c=mix(vec3(.044,.102,.114),vec3(.56,.31,.09),land);
	float lines=max(step(.966,cos(asin(clamp(p.y,-1.,1.))*12.)),step(.978,cos(atan(p.x,p.z+.00001)*16.)));
	c=mix(c,vec3(.81,.58,.27),lines*.53);
	ALBEDO=c;
	EMISSION=c*.21;
	ROUGHNESS=.54;
}
