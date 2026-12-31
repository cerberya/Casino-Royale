shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;

uniform sampler2D image : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform int layer = 0;
uniform vec3 tint = vec3(1.0);

float seed(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 76.614))) * 1792.123);
}

void fragment() {
	vec3 col;
	if (layer == 0) {
		vec3 ray = mat3(INV_VIEW_MATRIX) * -VIEW;
		vec2 p = vec2(atan(ray.x,-ray.z)/TAU + 0.5, 0.5-asin(clamp(ray.y,-1.0,1.0))/PI);
		col = textureLod(image,p,0.0).rgb;
		float shimmer = sin(TIME*1.35+seed(floor(p*vec2(3072.,1536.)))*TAU);
		col *= 1.12 + 0.24*shimmer*smoothstep(.455,.51,p.y);
		// At street level, continue the moving traffic grid out to the horizon.
		if (ray.y < -.065) {
			vec2 ground = ray.xz * (17.72 / -ray.y);
			vec2 grid = abs(mod(ground+3.,6.)-3.);
			float d = min(grid.x,grid.y);
			float traffic = seed(floor(ground*1.8));
			float striplights = smoothstep(.065,.205,-ray.y);
			col += vec3(.12,.059,.077) * striplights * traffic;
			col += vec3(.87,.28,.065) * exp(-d*3.2) * striplights * (.1+traffic);
			if (abs(ground.x)<.85) {
				float glow = sin(32.*ground.y+TIME*sign(ground.x)*3.);
				col += (ground.x>0. ? vec3(.84,.09,.13) : vec3(.83,.63,.45)) * striplights * (.57+.42*glow);
			}
		}
	} else if (layer == 1) {
		float light = seed(floor(UV*vec2(16.,32.)));
		col = texture(image,UV).rgb * tint * (.89 + .27*sin(TIME*(light+0.4)+light*TAU));
		col *= 1.1 - UV.y * .72;
	} else {
		// Perspective boulevard with two lanes of headlights and tail lights.
		vec2 p = (UV-0.5) * 44.;
		vec2 block = abs(mod(p + 3., 6.) - 3.);
		float d = min(block.x,block.y);
		float r = seed(floor(p*7.));
		col = vec3(.009,.007,.018);
		if (d < .68) {
			bool along = block.x < block.y;
			float x = mod((along ? p.x : p.y)+3.,6.)-3.;
			float y = along ? p.y : p.x;
			float k = abs(x);
			if (k > .59) col += vec3(1.,.46,.08) * (.4+.25*r);
			if (k < .013) col += vec3(.3,.14,.06);
			float t = fract((y-TIME*sign(x)*(.72+.13*floor(x*3.)))*.62);
			if (abs(k-.32)<.05 && t<.16)
				col += x>0. ? vec3(3.,2.,.94) : vec3(2.,.08,.15);
		} else if (r>.82) {
			col += vec3(1.,.54,.27)*pow(r,18.)*.54;
		}
	}
	ALBEDO = col;
}
