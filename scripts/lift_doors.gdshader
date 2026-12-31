shader_type canvas_item;
render_mode unshaded;
#include "lift_finish.gdshaderinc"
uniform float gap=0.;
void fragment(){
 vec2 uv=UV;
 float side=sign(uv.x-.5);
 uv.x-=side*gap*.5;
 vec3 brass=lift_finish(uv,1.77778,side*gap*.42);
 if(abs(UV.x-.5)<gap*.5) discard;
 COLOR=vec4(pow(max(brass,vec3(0.)),vec3(.55)),1.);
}
