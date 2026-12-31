shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform float fade;
void fragment(){
	vec2 p=UV*2.-1.;
	vec3 col=texture(TEXTURE,UV).rgb;
	float grain=fract(sin(dot(floor(FRAGCOORD.xy)+floor(age*24.),vec2(12.9898,78.233)))*43758.54);
	col*=1.-.62*smoothstep(.19,1.79,dot(p,p));
	col=col*vec3(1.02,.99,.97)+vec3(.003,.006,.012)+(grain-.5)*.022;
	COLOR=vec4(col*(1.-fade)*step(abs(p.y),.805),1.);
}
