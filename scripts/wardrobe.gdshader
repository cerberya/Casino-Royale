shader_type spatial;
render_mode cull_disabled;
// Bind coordinates keep the checks and stripes attached to moving limbs.
uniform sampler2D cloth_atlas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D folds : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec4 fabric : source_color;
uniform vec4 poplin : source_color;
uniform int garment = 0; // 0 jacket, 1 loose shirt, 2 trousers, 3 wool sleeves, 4 fitted shirt
uniform int style = 0;
uniform bool bengal = false;
uniform bool double_breasted = false;
varying vec3 cut;

void vertex(){
	cut=(garment==0 || garment==4) ? VERTEX : vec3(UV2, COLOR.r-.5);
}

float thread(float x,float width){
	float d=max(.001,fwidth(x));
	return (1.-smoothstep(width-d*.5,width+d*.5,abs(fract(x+.5)-.5)))*(1.-smoothstep(.25,.95,d));
}

void fragment(){
	float x=abs(cut.x);
	float h=cut.y;
	float z=cut.z;
	vec3 c=fabric.rgb;
	float rough=style==6 ? .54 : .74;
	float across=cut.x;
	float down=h;
	if(garment==2){
		float seam=.093+(.963-h)*.101;
		across=(x-seam)*(cut.x<0.?-1.:1.);
		if(style==1){
			float braid=(1.-smoothstep(.007,.023,abs(z+.07*clamp((.96-h)/.87,0.,1.))))*smoothstep(.027,.05,x-seam);
			c*=1.-.59*braid;
			rough-=.43*braid;
		}
	}
	if((garment==1 || garment==3) && x>.17){
		across=COLOR.g*.192;
		down=x;
	}
	float fine=thread(across/.024,.026);
	float bars=thread(across/.065,.034)+thread(down/.065,.034);
	float checks=thread(across/.013,.07)+thread(down/.013,.07);
	float overcheck=thread((across+.006)/.065,.019)+thread((down+.006)/.065,.019);
	float stripe=thread(across/.015,.19);
	if(garment==4){
		c=poplin.rgb*vec3(.842,.805,.753);
		if(bengal && h<1.513) c=mix(c,vec3(.056,.13,.26),stripe*.8);
		// Subtle contact shading along the turned-in side of each lapel.
		float opening=double_breasted ? (h-1.256)*.341 : (h-1.193)*.282;
		float edge=min(.087,opening)-.012*smoothstep(1.485,1.54,h)-x;
		c*=.78+.22*smoothstep(-.003,.021,edge);
		rough=.69;
	}
	if(style==3) c=mix(c,vec3(.43,.49,.59),.26*fine);
	if(style==5){
		c*=1.-.22*checks;
		c*=1.-.34*bars;
		c+=vec3(.071,.045,.016)*overcheck;
	}
	if(garment==1 || garment==2){
		vec3 paint=texture(cloth_atlas,UV).rgb;
		NORMAL_MAP=texture(folds,UV).rgb;
		NORMAL_MAP_DEPTH=.84;
		if(garment==2){
			c*=clamp(paint.b/.031,.11,1.45);
			if(style==0) c=paint;
		}else{
			c=poplin.rgb*paint;
			if(bengal && h<1.513) c=mix(c,vec3(.056,.13,.26),stripe*.8);
			rough=.69;
		}
	}
	ALBEDO=c;
	ROUGHNESS=rough;
	SPECULAR=.25;
}
