shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Rest-space nail, joint fold and knuckle masks travel with the skinned vertices.
uniform vec4 complexion : source_color = vec4(.699,.346,.229,1.);
varying float nail;
varying float warmth;
varying float fold;

void vertex() {
	nail = COLOR.r;
	warmth = COLOR.b;
	fold = COLOR.g;
}

void fragment() {
	vec3 skin = complexion.rgb * mix(vec3(1.),vec3(1.08,.81,.79),warmth);
	skin *= 1. - .23*fold;
	vec3 pink = mix(complexion.rgb,vec3(.98,.63,.52),.19);
	ALBEDO = mix(skin,pink,nail);
	ROUGHNESS = mix(.64,.43,nail);
	SPECULAR = .28;
}
