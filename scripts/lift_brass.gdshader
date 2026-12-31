shader_type spatial;
render_mode unshaded;
uniform float offset=0.;
uniform float aspect=1.;
#include "lift_finish.gdshaderinc"
void fragment(){
 ALBEDO=lift_finish(vec2(UV.x*.5+offset,UV.y),aspect,dot(normalize(VIEW),normalize(TANGENT)));
}

