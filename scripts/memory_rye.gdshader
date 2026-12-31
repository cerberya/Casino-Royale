shader_type spatial;
uniform float slope;
uniform float level;
void vertex(){
	// A unit cylinder in glass space. The meniscus stays horizontal in the room.
	float y=clamp(level+slope*VERTEX.z*.047,-.044,.055);
	VERTEX.y=mix(-.044,y,VERTEX.y+.5);
	VERTEX.xz*=.047;
	if(NORMAL.y>.5) NORMAL=normalize(vec3(0.,1.,-slope));
}
void fragment(){
	float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.);
	ALBEDO=vec3(.32,.064,.004);
	EMISSION=mix(vec3(.16,.035,.001),vec3(.77,.28,.018),edge);
	ROUGHNESS=.19;
	SPECULAR=.72;
}
