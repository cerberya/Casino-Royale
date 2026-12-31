shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_tex: hint_screen_texture, repeat_disable, filter_nearest;
uniform vec3 transmission = vec3(1.0);
void fragment(){
	vec3 c=textureLod(screen_tex,SCREEN_UV,0.0).rgb;
	vec2 p=SCREEN_UV*2.0-1.0;
	float v = 1.0 - 0.22*smoothstep(0.29,1.7,dot(p,p));
	float dust=fract(sin(dot(floor(FRAGCOORD.xy/2.),vec2(12.9898,78.233))+floor(TIME*18.))*43758.5453)-.5;
	c=max((c-vec3(.013,.011,.009))*1.055,vec3(0.));
	COLOR=vec4(c*transmission*v+vec3(.003,.001,.002)+dust*.008,1.);
}
