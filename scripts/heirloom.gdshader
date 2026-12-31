shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 tint : source_color;
uniform float polish = 0.8;
uniform float grain = 0.0;
varying vec3 local_pos;
void vertex() { local_pos = VERTEX; }
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	vec3 r = reflect(-v,n);
	vec3 p = floor(local_pos * 1600.) * .625;
	float burl = p.x * 1.7 + p.z * .72 + 4.*sin(.073*p.y+.095*p.x) + 1.7*sin(.23*p.y-.14*p.z);
	float fiber = sin(burl)*.34 + .29*sin(burl*2.16) + .18*sin(burl*.37);
	float l = .42+.5*max(dot(n,normalize(vec3(-.45,.85,.5))),0.)+.15*n.y;
	float edge = pow(clamp(1.-abs(dot(n,v)),0.,1.),3.);
	float band = pow(max(0.,1.-abs(r.y+.22*r.x-.54)),9.)+.54*pow(max(0.,1.-abs(r.y+.22*r.x+.55)),15.);
	float gleam = pow(max(0.,dot(r,normalize(vec3(-.64,.52,.62)))),25.);
	vec3 base = tint.rgb * max(.15,1.+grain*fiber);
	vec3 spec = mix(vec3(.72,.76,.84),sqrt(base),.66*polish);
	ALBEDO = base*(l+polish*(band+.24*edge)) + spec*(polish*(.47*band+.39*edge+.78*gleam)+.035*band);
}
