shader_type spatial;
varying vec3 coord;
varying vec3 dye;
varying float key;
void vertex(){
	coord=VERTEX;
	dye=COLOR.rgb;
	key=INSTANCE_CUSTOM.x;
}
void fragment(){
	vec2 p=coord.xy;
	float y=p.y+.5;
	float grain=fract(sin(dot(floor(p*vec2(13.,49.)),vec2(12.57,37.934)))*3467.9);
	vec3 c=dye*(.86+grain*.15);
	float band=step(abs(y-.095),.019)+step(abs(y-.893),.015)+step(abs(y-.837),.009);
	float lock=step(abs(y-.67),.09)*step(abs(p.x),.40);
	c*=1.-.59*lock;
	float letters=step(.68,grain)*step(.32,fract(y*22.))*lock;
	float crest=1.-smoothstep(.14,.21,abs(p.x)+4.*abs(y-.34-key*.075));
	float foil=min(1.,band+letters+crest);
	c=mix(c,vec3(.74,.398,.11),foil*(.54+key*.36));
	c*=.77+.32*cos(p.x*4.);
	ALBEDO=c;
	EMISSION=c*.19;
	ROUGHNESS=.52;
}
