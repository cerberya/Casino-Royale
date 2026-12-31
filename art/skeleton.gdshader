shader_type spatial;
render_mode unshaded;
uniform sampler2D dial : source_color, filter_linear_mipmap_anisotropic;
uniform vec2 balance;
uniform vec2 train;
uniform vec2 pinion;

// Rotate only the wheel interiors. Bezels, bridges and the date remain fixed.
vec2 rotate_wheel(vec2 pt, vec2 hub, float radius, float angle) {
	vec2 d = pt - hub;
	if (dot(d,d) >= radius*radius) return pt;
	float c = cos(angle);
	float s = sin(angle);
	return hub + vec2(c*d.x-s*d.y, s*d.x+c*d.y);
}

void fragment() {
	vec2 pt = (UV - 0.5)*1024.0;
	vec2 sample_pt = rotate_wheel(pt,balance,130.0,1.75*sin(TIME*18.849556));
	if (distance(pt,train)<96.0) sample_pt = rotate_wheel(pt,train,96.0,-TIME*0.78539816);
	if (distance(pt,pinion)<70.0) sample_pt = rotate_wheel(pt,pinion,70.0,TIME*1.57079633);
	vec4 col = textureGrad(dial,sample_pt/1024.0+0.5,dFdx(UV),dFdy(UV));
	if (col.a<0.4) discard;
	ALBEDO = col.rgb;
}
