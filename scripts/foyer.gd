extends RefCounted
# The rotunda. All dimensions and navigation anchors are in foyer-local metres.
const ARTEMIS = preload("res://art/foyer_artemis.obj")
const INLAY = preload("res://art/foyer_floor.png")
var trim

func build(g, root:Node3D) -> void:
	trim=preload("res://scripts/rotunda.gd").new(g)
	g.zone_bounds(root,Vector2(10.4,9.45))
	var floor_material=ShaderMaterial.new()
	floor_material.shader=Shader.new()
	# Project the chandelier onto the polished marble, with rough edges from
	# the grain. This reflection is view dependent even without screen tracing.
	floor_material.shader.code="""
shader_type spatial;
uniform sampler2D inlay : source_color,filter_nearest_mipmap_anisotropic;
uniform bool gallery=false;
varying vec3 local;
varying vec3 eye;
void vertex(){
	vec3 size=gallery ? vec3(13.63,1.,4.) : vec3(22.,1.,22.);
	vec3 center=gallery ? vec3(0.,0.,-13.) : vec3(0.);
	local=VERTEX*size+center;
	eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz*size+center;
}
// Mirror the three marquee frames at full resolution.
float reflected_frame(vec3 dir,vec2 center,vec2 n,float warp){
	float t=dot(local.xz-center,n)/max(.001,-dot(dir.xz,n));
	vec2 delta=local.xz+t*dir.xz-center;
	vec2 p=vec2(dot(delta,vec2(n.y,-n.x)),-t*dir.y);
	vec2 edge=abs(p-vec2(0.,2.02))-vec2(1.72,2.02);
	float d=abs(max(edge.x,edge.y)+warp);
	float soften=.064+.032*max(p.y,0.);
	return (1.-smoothstep(.012,soften,d))*smoothstep(.08,.72,p.y);
}
void fragment(){
	vec2 st=UV;
	if(gallery){
		// Mirror the outer diamonds about their centres. The original artwork
		// uses 136 units per half tile on a 2048-unit square.
		float pitch=136./2048.;
		vec2 tile=local.xz/(22.*pitch);
		vec2 corner=5.+abs(mod(tile-1.,4.)-2.);
		st=.5+corner*pitch;
	}
	vec3 stone=texture(inlay,st).rgb;
	vec3 ray=normalize(local-eye);
	float speckle=fract(sin(dot(floor(UV*768.),vec2(61.2,14.7)))*943.);
	float dust=(speckle-.5)*.085;
	vec2 image=local.xz-ray.xz*5.76/min(-.09,ray.y);
	float radius=length(image)+dust;
	float rim=1.-smoothstep(.06,.25,abs(radius-1.36));
	float glow=1.-smoothstep(.6,2.35,radius);
	float corners=1.-smoothstep(6.2,13.,length(local.xz));
	float lit=smoothstep(.73,1.37,length(local.xz));
	float frames=reflected_frame(ray,vec2(0.,-14.6),vec2(0.,1.),dust)
		+reflected_frame(ray,vec2(-8.6,-7.6),vec2(.707,.707),dust)
		+reflected_frame(ray,vec2(8.6,-7.6),vec2(-.707,.707),dust);
	ALBEDO=stone*mix(.38,1.,lit);
	ROUGHNESS=.134+dust*.49;
	SPECULAR=.76;
	float grazing=.069*pow(1.-abs(ray.y),2.);
	EMISSION=(vec3(1.,.79,.48)*(.16*rim+.27*glow+frames*.44+grazing)+stone*(.08+.035*corners))*lit;
}
"""
	floor_material.set_shader_parameter("inlay",INLAY)
	g.sheet(root,Vector3.ZERO,22,22,floor_material)
	monument(g,root)
	ceiling(g,root)
	candelabrum(g,root)
	gallery(g,root,floor_material)
	# Two aisles frame the statue without concealing any destination signs.
	for side in [-1,1]:
		for point in [Vector2(4.76,-6.41),Vector2(7.71,-2.37),Vector2(7.71,2.37),Vector2(4.21,6.79)]:
			pillar(g,root,Vector2(point.x*side,point.y))
	g.batch(root)
	trim=null

func monument(g,r):
	var base=g.group(r,Vector3.ZERO,"Artemis")
	trim.fountain(g,r)
	var onyx=g.mat("242030",.27,.18)
	for spec in [[.056,1.02,.11,onyx],[.124,.99,.04,g.gold],[.168,.948,.066,onyx],
			[.535,.886,.754,onyx],[.22,.901,.028,g.gold],[.84,.901,.031,g.gold],
			[.925,.954,.09,g.gold],[.986,.999,.045,g.marble],[1.068,.915,.123,g.marble],
			[1.151,.792,.062,g.marble]]:
		g.cyl(base,Vector3.UP*spec[0],spec[1],spec[2],spec[3],1,64)
	var stone=ShaderMaterial.new()
	stone.shader=Shader.new()
	stone.shader.code="""
shader_type spatial;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	float vein=cos(dot(pos,vec3(29.,17.,44.))+2.1*sin(pos.z*14.+pos.x*7.+pos.y*3.)+sin(pos.y*27.));
	vec3 alabaster=vec3(.76,.735,.70)*(1.-.1*pow(max(0.,vein),24.));
	// U holds the light reaching each fold. Godot flips the OBJ's V axis.
	float gilt=1.-UV.y;
	ALBEDO=mix(alabaster,vec3(.95,.51,.13),gilt)*pow(clamp(UV.x,.18,1.),1.55);
	METALLIC=.72*gilt;
	ROUGHNESS=mix(.49,.27,gilt);
	SPECULAR=.32;
	EMISSION=mix(vec3(.048,.047,.07),vec3(.22,.1,.02),gilt)*UV.x;
}
"""
	var huntress=g.mesh_obj(base,ARTEMIS,Vector3.UP*1.18,stone)
	huntress.rotation.y=deg_to_rad(-13.)
	for i in 24:
		var a=i*TAU/24
		var mark=g.group(base,Vector3(sin(a)*.885,.53,cos(a)*.885),"Inlay")
		mark.rotation.y=a
		g.box(mark,Vector3.ZERO,Vector3(.015,.56,.012),g.bronze)
		g.box(mark,Vector3.ZERO,Vector3(.058,.058,.018),g.gold).rotation.z=PI*.25
	for s in [-1,1]:
		var plaque=g.group(base,Vector3(0,.53,s*.906),"Dedicatory plaque")
		if s<0: plaque.rotation.y=PI
		g.box(plaque,Vector3.ZERO,Vector3(.854,.315,.086),g.gold)
		g.box(plaque,Vector3(0,0,.044),Vector3(.813,.269,.017),onyx)
		g.label3(plaque,Vector3(0,.043,.06),"A R T E M I S",.091,"ffdfa2")
		g.label3(plaque,Vector3(0,-.064,.06),"GODDESS OF THE HUNT",.054,"edc883")
	g.spot(base,Vector3(-2.25,5.28,2.82),Vector3(0,2.59,0),"fff2d8",4.1,8,27)
	g.spot(base,Vector3(1.82,3.77,-2.35),Vector3(0,2.57,0),"bedaff",4.,6.1,29,false)
	g.bulb(base,Vector3(1.64,1.46,1.3),"bad7fc",.77,3.25)

func ceiling(g,r):
	var vault=g.group(r,Vector3.ZERO,"The Celestial Gallery")
	g.box(vault,Vector3(0,6.97,0),Vector3(22.6,.21,20.6),g.wood)
	var fresco=g.tex("foyer_fresco",1,1,.48)
	fresco.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	g.sheet(vault,Vector3.UP*6.85,16.04,16.04,fresco).rotation.x=PI
	for ring in [[7.72,6.76,.19,g.gold],[7.43,6.77,.125,g.marble],[7.31,6.77,.052,g.opal],
			[7.11,6.8,.094,g.gold],[4.37,6.79,.12,g.gold],[4.1,6.69,.238,g.marble],
			[3.95,6.49,.055,g.neon],[3.61,6.48,.11,g.gold],[3.43,6.5,.19,g.marble],
			[3.27,6.55,.048,g.neon],[2.32,6.82,.14,g.marble],[2.18,6.77,.044,g.gold]]:
		g.hoop(vault,Vector3.UP*ring[1],ring[0],ring[2],ring[3])
	g.cyl(vault,Vector3.UP*6.635,4.04,.28,g.marble,1,64)
	g.cyl(vault,Vector3.UP*6.493,3.44,.02,g.mat("edc99a",.13,.26),1,64)
	g.cyl(vault,Vector3.UP*6.473,2.41,.033,g.gold,1,64)
	g.cyl(vault,Vector3.UP*6.45,2.31,.028,g.mat("ffd59b",0,.45,.53),1,64)
	trim.canopy(g,vault)
	for i in 32:
		var a=i*TAU/32
		var p=Vector3(sin(a)*2.86,6.472,cos(a)*2.86)
		g.cyl(vault,p,.119,.046,g.gold)
		g.cyl(vault,p-Vector3.UP*.023,.076,.03,trim.pearl)
	# Stepped cornice around the octagonal outer galleries.
	for i in 64:
		var sector=g.group(vault,Vector3.ZERO,"Cornice")
		sector.rotation.y=i*TAU/64
		for line in [[5.01,7.87,.15,.48,g.gold],[5.155,7.89,.18,.56,g.marble],
				[5.29,7.87,.071,.65,g.neon],[5.63,7.94,.644,.56,g.wood],
				[5.982,7.92,.092,.704,g.gold],[6.25,7.86,.46,.66,g.marble],
				[6.51,7.87,.113,.83,g.gold],[6.615,7.92,.073,.91,g.neon]]:
			g.box(sector,Vector3(0,line[0],-line[1]),Vector3(.803,line[2],line[3]),line[4])
		g.sheet(sector,Vector3(0,5.632,-7.65),.755,.53,g.tex("greek",1,1,.29),true)
		g.box(sector,Vector3(0,6.232,-7.52),Vector3(.153,.324,.16),trim.gilt)
		g.box(sector,Vector3(0,6.232,-7.428),Vector3(.074,.216,.036),trim.jade)
		g.box(sector,Vector3(.369,6.232,-7.493),Vector3(.138,.138,.139),trim.gilt).rotation.z=PI/4
		g.box(sector,Vector3(0,5.242,-10.64),Vector3(1.346,.12,5.78),g.mat("61342c"))

func candelabrum(g,r):
	var lamp=g.group(r,Vector3.ZERO,"Crystal cascade")
	var brass=g.mat("e6ad64",.4,.23,.28)
	var glint=g.mat("ffe2ac",0,.27,.82)
	var crystal=g.mat("b2e1ec",.23,.17,.69)
	for tier in [[1.63,6.421,5.62,80],[1.38,5.69,5.39,64],[1.08,5.441,5.228,52],[.69,5.319,5.127,36]]:
		var radius=tier[0]
		var top=tier[1]
		var base=tier[2]
		g.hoop(lamp,Vector3.UP*top,radius,.069,brass)
		g.hoop(lamp,Vector3.UP*base,radius,.045,g.gold)
		g.hoop(lamp,Vector3.UP*(base+.093),radius,.023,brass)
		for j in tier[3]:
			var a=j*TAU/tier[3]
			var q=Vector3(sin(a),0,cos(a))*radius
			var tint=[trim.pearl,glint,crystal,glint][j%4]
			g.cyl(lamp,q+Vector3.UP*((top+base)/2),.043,top-base,tint,.9,6)
			g.cyl(lamp,q+Vector3.UP*(base-.113),.012,.155+.08*(j%2),tint,4.,6)
			if j%2==0:
				g.cyl(lamp,q*1.022+Vector3.UP*((top+base)/2),.023,top-base,brass,1,8)
				g.orb(lamp,q*1.025+Vector3.UP*base,Vector3.ONE*.061,brass)
	g.orb(lamp,Vector3.UP*5.276,Vector3(.735,.269,.735),glint)
	for spec in [[.545,5.095,.068,trim.gilt],[.409,5.047,.057,trim.jade],[.326,5.015,.037,trim.gilt]]:
		g.cyl(lamp,Vector3.UP*spec[1],spec[0],spec[2],spec[3],1.,48)
	g.hoop(lamp,Vector3.UP*4.995,.273,.017,trim.jade)
	g.orb(lamp,Vector3.UP*5.007,Vector3(.231,.112,.231),trim.pearl)
	for j in 4:
		var a=j*PI*.5
		g.bulb(lamp,Vector3(1.82*sin(a),5.04,1.82*cos(a)),"ffdbad",1.88,7.26)

func pillar(g,r,point,collider=true):
	var p=g.group(r,Vector3(point.x,0,point.y),"Fluted column")
	if collider: g.zone_obstacle(r,point,Vector2(.78,.78))
	var shaft=trim.jade if trim else g.mat("eabe75",.31,.31)
	if trim: trim.fluting(g,p)
	g.box(p,Vector3.UP*.119,Vector3(1.09,.236,1.09),g.marble)
	g.cyl(p,Vector3.UP*2.514,.39,4.27,shaft,.91)
	for i in 18:
		var a=i*TAU/18
		var v=Vector3(sin(a),0,cos(a))
		g.rod(p,v*.366+Vector3.UP*.571,v*.343+Vector3.UP*4.414,.066,shaft,.91,8)
		g.orb(p,v*.401+Vector3.UP*4.57,Vector3(.064,.146,.064),g.gold)
	for band in [[.27,.54,.094,g.gold],[.39,.482,.16,g.marble],[.5,.469,.076,g.gold],
			[.559,.438,.035,g.bronze],[4.36,.421,.086,g.gold],[4.485,.414,.171,g.bronze],
			[4.668,.492,.135,g.gold],[4.791,.56,.126,g.marble],[4.93,.599,.154,g.gold]]:
		g.cyl(p,Vector3.UP*band[0],band[1],band[2],band[3])
	g.hoop(p,Vector3.UP*.427,.468,.043,g.marble)
	g.hoop(p,Vector3.UP*4.61,.448,.033,g.neon)


func gallery(g,r,floor_material):
	var north=g.group(r,Vector3(0,0,-15),"North gallery")
	for side in [-1,1]: wall(g,north,Vector3(side*4.2,0,0),0.,5.23)
	g.box(north,Vector3(0,4.95,-.13),Vector3(3.17,3.9,.26),trim.shadow)
	for spec in [[4.51,.226,g.wood],[4.68,.137,g.marble],[4.79,.066,g.neon],[4.94,.216,g.marble]]:
		g.box(north,Vector3(0,spec[0],.044),Vector3(3.17,spec[1],.169),spec[2])
	g.sheet(north,Vector3(0,4.5,.145),3.17,.22,g.tex("greek",2.27,1,.17),true)
	var extension=floor_material.duplicate()
	extension.set_shader_parameter("gallery",true)
	g.sheet(north,Vector3(0,0,2),13.63,4.,extension)
	g.box(north,Vector3(0,5.32,2.5),Vector3(13.63,.16,5),g.wood)
	for s in [-1,1]:
		var flank=wall(g,north,Vector3(s*6.815,0,2.5),-s*PI/2,5.)
		window(g,flank,0,3.2)
		g.bulb(north,Vector3(s*3.25,3.65,2.5),"ffcc88",2.,5.)
		trim.lamp(g,north,5.86*s,2.89,.089)
		var seal=g.group(north,Vector3(4.04*s,2.572,.143),"House seal")
		g.cyl(seal,Vector3.ZERO,.688,.142,g.wood,1,48).rotation.x=PI/2
		g.hoop(seal,Vector3.FORWARD*-.086,.691,.033,g.gold).rotation.x=PI/2
		g.hoop(seal,Vector3.FORWARD*-.086,.635,.012,g.neon).rotation.x=PI/2
		g.label3(seal,Vector3(0,.068,.1),"CR",.521,"ffe8b7")
		g.label3(seal,Vector3(0,-.239,.1),"M C M L X V I",.088,"ffd186")
	var south=wall(g,r,Vector3(0,0,10),PI,13.63)
	portal(g,south,0,"menu","EXIT")
	g.zone_spot(r,"menu",Vector3(0,1.5,9.55),"Return to the limo",2.8)
	for s in [-1,1]:
		window(g,south,s*4.49,3.19)
		trim.lamp(g,south,s*2.589,2.584,.089)
		var side
		if s<0: side=wall(g,r,Vector3(s*11,0,0),-s*PI*.5,11.64)
		else:
			side=g.group(r,Vector3(11,0,0))
			side.rotation.y=-PI*.5
			for sign_z in [-1,1]: wall(g,side,Vector3(sign_z*4.46,0,0),0.,2.72)
			g.box(side,Vector3(0,5.452,-.16),Vector3(6.23,2.986,.26),g.mat("ae7954"))
			for spec in [[4.51,.226,g.wood],[4.68,.137,g.marble],[4.79,.066,g.neon],[4.94,.216,g.marble]]:
				g.box(side,Vector3(0,spec[0],.044),Vector3(6.225,spec[1],.169),spec[2])
			g.sheet(side,Vector3(0,4.5,.145),6.225,.22,g.tex("greek",4.45,1,.17),true)
			g.zone_spot(r,"chronos",Vector3(10.64,1.5,0),"Enter Chronos",3.45)
		if s<0:
			portal(g,side,0,"restroom","RESTROOM")
			g.zone_spot(r,"restroom",Vector3(-10.48,1.5,0),"Enter restroom",2.82)
		for h in [-1,1]:
			window(g,side,4.578*h,1.95)
			if h>0 and s<0:
				# The west stair meets the concourse without a door transition.
				var stair=g.group(r,Vector3(-8.9,0,7.9),"Cinema stair")
				stair.rotation.y=PI*.75
				for end in [-1,1]:
					wall(g,stair,Vector3(end*2.4,0,0),0.,1.24)
					g.box(stair,Vector3(end*1.81,1.94,.04),Vector3(.15,3.88,.32),g.gold)
					g.box(stair,Vector3(end*1.73,1.94,.168),Vector3(.04,3.88,.04),g.neon)
				g.box(stair,Vector3(0,5.29,-.086),Vector3(3.65,3.28,.27),g.wood)
				g.box(stair,Vector3(0,4.12,.069),Vector3(4.3,1.04,.26),g.gold)
				g.box(stair,Vector3(0,4.12,.211),Vector3(4.22,.95,.052),g.ebony)
				g.label3(stair,Vector3(0,4.25,.26),"C I N E M A",.42,"ffebbc")
				g.label3(stair,Vector3(0,3.86,.26),"S T A I R S     T O     L E V E L    V",.142,"ffcc82")
				for sign_x in [-1,1]:
					trim.lamp(g,stair,sign_x*2.361,2.68,.084)
				continue
			var corner=wall(g,r,Vector3(s*8.9,0,h*7.9),atan2(-s,-h),5.978,0. if s>0 and h<0 else INF)
			# Stair-step boundary along the diagonals, including door jambs.
			for i in 12:
				var x=6.389+i*.36
				var z=15.92-x
				g.zone_obstacle(r,Vector2(s*(x+11.1)/2,h*(z+10.)/2),Vector2((11.1-x)/2,(10.-z)/2))
			if h>0:
				g.sheet(corner,Vector3(0,2.5,.05),4.26,3.59,g.tex("hotel_print",1,1,.19),true)
				for side_x in [-1,1]:
					trim.lamp(g,corner,2.49*side_x,2.653,.076)
					g.box(corner,Vector3(2.146*side_x,2.671,.149),Vector3(.058,3.348,.075),trim.gilt)
				for y in [1.04,4.315]:
					g.box(corner,Vector3(0,y,.149),Vector3(4.35,.068,.075),trim.gilt)
			elif s<0:
				portal(g,corner,0,"bar","POKER")
				g.zone_spot(r,"bar",Vector3(-8.58,1.5,-7.58),"Texas Hold’em & bar",2.8)
			else:
				portal(g,corner,0,"suite","ELEVATOR")
				g.zone_spot(r,"suite",Vector3(8.58,1.5,-7.58),"Call the elevator",2.8)
			if h<0:
				for sign_x in [-1,1]:
					trim.lamp(g,corner,sign_x*2.619,2.529,.089)
		g.bulb(r,Vector3(s*7.76,3.68,.03),"ffd792",2.08,6.71)
		g.bulb(r,Vector3(s*5.3,3.62,6.51),"ffa66c",1.55,5.83)
		palm(g,r,Vector2(s*6.06,-8.78))
		palm(g,r,Vector2(s*9.89,5.3))

func wall(g,r,pos,angle,w,opening=INF):
	var face=g.group(r,pos,"Gallery")
	face.rotation.y=angle
	if opening!=INF:
		for side in [-1,1]:
			var span=w*.5-side*opening-1.13
			wall(g,face,Vector3(opening+side*(1.13+span*.5),0,0),0.,span)
		g.box(face,Vector3(opening,4.77,-.134),Vector3(2.26,4.32,.26),g.wood)
		return face
	g.box(face,Vector3(0,3.46,-.134),Vector3(w,6.93,.26),trim.shadow if trim else g.mat("ae7954"))
	for spec in [[.111,.221,g.wood],[.256,.056,g.gold],[.614,.646,g.marble],[.977,.084,g.gold],
			[4.51,.226,g.wood],[4.68,.137,g.marble],[4.79,.066,g.neon],[4.94,.216,g.marble]]:
		g.box(face,Vector3(0,spec[0],.044),Vector3(w,spec[1],.169),spec[2])
	g.sheet(face,Vector3(0,4.5,.145),w,.22,g.tex("greek",w/1.4,1,.17),true)
	return face

func portal(g,wall_node,x,id,title,landing=0,faces={}):
	var door=g.group(wall_node,Vector3.RIGHT*x,"Door • "+title)
	var lift=id=="suite"
	if trim and !lift: trim.panel(g,door,id,faces)
	var face= g.mat("cf954f",.65,.28) if lift else g.mat("361824",.29,.25)
	var panel=g.mat("362134",.12,.32)
	var hot=g.mat("ffeaa3",0,.32,1.91)
	var bright=g.mat("fff2bf",0,.43,1.4)
	var accent=g.teal if id=="bar" else hot
	if !lift and faces.is_empty(): g.box(door,Vector3(0,1.927,.165),Vector3(4.48,3.854,.119),g.wood)
	for s in [-1,1]:
		var leaf=faces.get(s,door)
		if !lift: g.box(leaf,Vector3(s*.79,1.493,.237),Vector3(1.559,2.988,.106),face)
		for tier in [[1.635,.11,.38,g.gold],[1.72,.049,.4,g.neon],[1.91,.301,.275,g.marble],
				[2.112,.088,.376,g.gold],[2.235,.111,.388,g.marble]]:
			g.box(door,Vector3(s*tier[0],1.98,.245),Vector3(tier[1],3.96,tier[2]),tier[3])
		if !lift:
			for y in [.104,2.862]:
				g.box(leaf,Vector3(s*.783,y,.305),Vector3(1.52,.099,.042),g.gold)
			g.box(leaf,Vector3(s*.81,1.523,.298),Vector3(1.371,2.463,.042),panel)
			for slot in [.116,1.49]:
				g.box(leaf,Vector3(s*slot,1.543,.328),Vector3(.054,2.503,.044),g.gold)
			for y in [.311,2.738]:
				g.box(leaf,Vector3(.812*s,y,.328),Vector3(1.404,.056,.04),g.gold)
			for h in [.825,1.457]:
				g.box(leaf,Vector3(.222*s,h,.389),Vector3(.068,.078,.144),g.gold)
			g.box(leaf,Vector3(.222*s,1.142,.455),Vector3(.073,.813,.074),g.gold)
			door_art(g,leaf,id,s*.798,accent)
	g.box(door,Vector3(0,3.462,.25),Vector3(3.426,.994,.248),g.gold)
	g.box(door,Vector3(0,3.465,.374),Vector3(3.286,.813,.088),g.ebony)
	var lettering=g.label3(door,Vector3(0,3.466,.429),title,.314 if id=="coin" else (.439 if title.length()>7 else .524),"ffefb8")
	lettering.modulate=Color(1.72,1.34,.72)
	for band in [[4.012,4.724,.128,g.gold],[4.126,4.93,.088,g.marble],[4.218,4.965,.034,g.neon]]:
		g.box(door,Vector3(0,band[0],.26),Vector3(band[1],band[2],.496),band[3])
	for i in 21:
		g.orb(door,Vector3((i-10)*.218,4.038,.525),Vector3.ONE*.039,bright)
	if lift:
		preload("res://scripts/lift_trim.gd").install(g,door,landing)
	var tint="ffd095" if id!="bar" else "b5ffef"
	g.bulb(door,Vector3(0,2.687,1.828),tint,1.91,5.4).light_specular=.059 if lift else .16
	g.bulb(door,Vector3(0,4.31,1.39),"ffda93",1.38,4.7).light_specular=.084

func door_art(g,p,id,x,m):
	var art=g.group(p,Vector3(x,1.86,.351),"Crest")
	g.hoop(art,Vector3.ZERO,.435,.015,g.gold).rotation.x=PI/2
	match id:
		"cinema":
			g.hoop(art,Vector3.ZERO,.306,.018,m).rotation.x=PI/2
			for j in 5:
				var a=j*TAU/5.
				g.cyl(art,Vector3(.19*sin(a),.19*cos(a),.009),.067,.025,m).rotation.x=PI/2
			g.orb(art,Vector3.ZERO,Vector3.ONE*.044,g.neon)
		"coin":
			g.hoop(art,Vector3.ZERO,.273,.023,m).rotation.x=PI/2
			g.label3(art,Vector3.ZERO,"8",.342,"ffe496")
			for i in 20:
				var a=i*TAU/20
				g.orb(art,Vector3(sin(a)*.36,cos(a)*.36,0),Vector3.ONE*.016,g.gold)
		"bar":
			for v in [ [Vector2(-.277,.211),Vector2(.277,.211)],[Vector2(-.277,.211),Vector2.ZERO],
					[Vector2(.277,.211),Vector2.ZERO],[Vector2.ZERO,Vector2(0,-.24)],
					[Vector2(-.153,-.24),Vector2(.153,-.24)],[Vector2(.23,.332),Vector2(.064,.079)] ]:
				g.rod(art,Vector3(v[0].x,v[0].y,0),Vector3(v[1].x,v[1].y,0),.013,m)
			g.orb(art,Vector3(.095,.124,.029),Vector3.ONE*.057,g.ruby)
		"casino":
			g.label3(art,Vector3.ZERO,"♠" if x<0 else "♥",.619,"fff0bd" if x<0 else "ff6773",0,false)
		_:
			g.label3(art,Vector3.ZERO,"CR",.361,"ffe5aa")
	for sign_y in [-1,1]:
		g.box(art,Vector3(0,sign_y*.561,0),Vector3(.082,.082,.027),m).rotation.z=PI*.25
	return art

func window(g,parent,x,w):
	var win=g.group(parent,Vector3(x,2.704,.037),"Night gallery")
	g.sheet(win,Vector3.ZERO,w,3.318,g.tex("strip",1,1,1.16),true)
	if trim:
		trim.drapes(g,win,w)
		return
	for side in [-1,1]:
		for j in 3:
			g.cyl(win,Vector3(side*(w*.5-j*.095),0,.094),.097,3.466,g.wine,1,10)
		g.box(win,Vector3(side*w*.494,-.401,.143),Vector3(.422,.091,.187),g.gold)
		if w>3.35: g.box(win,Vector3(side*w*.168,0,.096),Vector3(.063,3.312,.079),g.gold)
	g.box(win,Vector3(0,1.284,.096),Vector3(w,.052,.065),g.gold)

func bench(g,parent):
	var sofa=g.group(parent,Vector3(0,0,.76),"Conversation seat")
	g.box(sofa,Vector3(0,.23,0),Vector3(3.36,.299,.91),g.wood)
	g.box(sofa,Vector3(0,.42,0),Vector3(3.336,.064,.887),g.gold)
	g.box(sofa,Vector3(0,.785,-.418),Vector3(3.351,.903,.241),g.wine)
	for i in 10:
		g.orb(sofa,Vector3((i-4.5)*.308,.864,-.326),Vector3(.19,.466,.133),g.wine)
		g.orb(sofa,Vector3((i-4.5)*.308,.89,-.191),Vector3.ONE*.024,g.gold)
	for i in 3:
		g.box(sofa,Vector3((i-1)*1.018,.535,.073),Vector3(.987,.184,.833),g.wine)
	for s in [-1,1]:
		g.box(sofa,Vector3(1.621*s,.592,0),Vector3(.213,.492,1.062),g.wine)
		g.rod(sofa,Vector3(1.621*s,.827,-.52),Vector3(1.621*s,.827,.524),.099,g.wine)
		g.orb(sofa,Vector3(1.621*s,.827,.524),Vector3(.099,.099,.033),g.gold)

func palm(g,r,point):
	var p=g.group(r,Vector3(point.x,0,point.y),"Fan palm")
	g.zone_obstacle(r,point,Vector2(.587,.587))
	g.cyl(p,Vector3.UP*.421,.23,.842,g.ebony,1.62)
	for h in [.124,.69,.866]:
		g.hoop(p,Vector3.UP*h,.236+.165*h,.025,g.gold)
	for i in 19:
		var v=Vector3(sin(i*2.4),0,cos(i*2.4))
		var h=.92+.56*sin(i*1.31)
		var last=Vector3.UP*.81
		for k in 5:
			var t=(k+1)*.2
			var next=v*(.846-.186*h)*t*t+Vector3.UP*(.8+h*t*(2.72-1.96*t))
			g.rod(p,last,next,.022+.057*sin(t*PI),g.mat("174833" if i%2 else "316043"),.72,6)
			last=next
