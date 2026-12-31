shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_color : hint_screen_texture, repeat_disable, filter_linear;
uniform float amount;
void fragment() {
	vec2 u = SCREEN_UV;
	float radius = amount * (2.15 + .30*sin(TIME*1.76)) / 810.;
	vec2 x = vec2(radius * SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y,0.);
	vec2 y = vec2(0.,radius);
	vec3 col = texture(screen_color,u).rgb * 4.;
	col += 2.*(texture(screen_color,u+x).rgb+texture(screen_color,u-x).rgb+texture(screen_color,u+y).rgb+texture(screen_color,u-y).rgb);
	col += texture(screen_color,u+x+y).rgb+texture(screen_color,u-x+y).rgb+texture(screen_color,u+x-y).rgb+texture(screen_color,u-x-y).rgb;
	COLOR = vec4(col/16.,1.);
}
