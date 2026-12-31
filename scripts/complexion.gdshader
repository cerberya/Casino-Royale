shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 skin : source_color = vec4(.718,.44,.30,1.);
void fragment(){
	ALBEDO=skin.rgb;
	ROUGHNESS=.63;
	SPECULAR=.28;
}
