extends RefCounted
# Suite coordinates. The dressing room runs west from the entrance beside the phone.
const MIRROR=Vector3(-11.35,1.36,4.93)
const SIZE=Vector2(2.68,2.56)
const WEST=-10.75
const GLASS_LAYER=1<<16
const Wardrobe=preload("res://scripts/wardrobe.gd")
const Look=preload("res://scripts/appearance.gd")

static func build(g,r,floor_finish:ShaderMaterial):
	var room=g.group(r,Vector3(MIRROR.x,0,MIRROR.z),"Dressing room")
	room.rotation.y=PI/2
	var teal=g.mat("10413f",0,.66)
	var walnut=g.mat("492827",.08,.46)
	var edge=g.mat("c4924a",.58,.32,.045)
	var glow=g.mat("ffe0ab",0,.25,1.72)
	# The west wall has a 2.46 m opening. Its mouldings end at the jambs.
	g.box(r,Vector3(-6.1,1.81,.5),Vector3(.2,3.64,7.),g.wood)
	g.box(r,Vector3(-6.1,1.81,6.73),Vector3(.2,3.64,.54),g.wood)
	g.box(r,Vector3(-6.1,3.225,5.23),Vector3(.2,.81,2.46),g.wood)
	for y in [.175,3.332,3.5]:
		var span=7. if y<1 else 10.
		g.box(r,Vector3(-5.928,y,span/2-3),Vector3(.073,.059,span),g.neon if y>3.4 else g.gold)
	var portal=g.group(r,Vector3(-6,0,5.23),"Maison Royale • entrance")
	portal.rotation.y=PI/2
	for s in [-1,1]:
		var x=1.262*s
		g.box(portal,Vector3(x,1.42,0),Vector3(.198,2.84,.396),walnut)
		g.box(portal,Vector3(x-s*.083,1.412,.21),Vector3(.022,2.817,.029),glow)
		for j in 4:
			g.cyl(portal,Vector3(x+s*(j*.041-.036),1.438,.21),.022,2.584,edge if j==0 else g.wood,1,12)
		for y in [.12,2.748]:
			g.box(portal,Vector3(x,y,.066),Vector3(.247,.19,.381),teal)
			for offset in [-.091,.091]:
				g.box(portal,Vector3(x,y+offset,.064),Vector3(.254,.026,.401),edge)
	g.box(portal,Vector3(0,.009,0),Vector3(2.454,.02,.244),edge)
	g.box(portal,Vector3(0,3.025,.036),Vector3(2.84,.418,.363),walnut)
	g.box(portal,Vector3(0,3.025,.227),Vector3(2.766,.364,.026),edge)
	g.box(portal,Vector3(0,3.025,.247),Vector3(2.727,.331,.023),teal)
	for s in [-1,1]:
		for j in 3:
			g.box(portal,Vector3((1.053+.09*j)*s,3.022,.267),Vector3(.041+.017*j,.041+.017*j,.014),edge).rotation.z=PI*.25
	g.label3(portal,Vector3(0,3.025,.273),"D R E S S I N G   R O O M",.14,"ffdc95",1)
	# Centre the inner transom on the aisle. The door itself is offset toward the phone.
	g.box(room,Vector3(0,3.089,5.132),Vector3(2.955,.393,.044),edge)
	g.box(room,Vector3(0,3.089,5.10),Vector3(2.908,.351,.029),teal)
	g.box(room,Vector3(0,3.089,5.074),Vector3(.145,.145,.032),edge).rotation.z=PI*.25
	for s in [-1,1]:
		for j in 3:
			var w=.986-j*.123
			g.box(room,Vector3(s*(w*.5+.169),3.089+(j-1)*.058,5.076),Vector3(w,.013,.021),edge)
			g.box(portal,Vector3(s*(1.185+j*.069),1.425,-.208),Vector3(.016,2.812,.029),edge)
		for y in [.125,2.731]:
			g.box(portal,Vector3(s*1.259,y,-.228),Vector3(.207,.19,.026),teal)
			g.box(portal,Vector3(s*1.259,y,-.249),Vector3(.083,.083,.021),edge).rotation.z=PI*.25
	g.zone_obstacle(r,Vector2(-8.4,-1.84),Vector2(2.79,5.68))
	g.zone_obstacle(r,Vector2(-8.4,6.71),Vector2(2.79,.7))
	g.zone_obstacle(r,Vector2(-6.06,3.97),Vector2(.45,.42))
	g.zone_obstacle(r,Vector2(-6.06,6.48),Vector2(.45,.42))
	# The silvered pane remains a game surface at local Z=0.
	var floor_mat=floor_finish.duplicate()
	floor_mat.set_shader_parameter("dressing_room",true)
	g.sheet(room,Vector3(0,0,2.56),4.14,5.58,floor_mat)
	room.add_child(preload("res://art/closet.glb").instantiate())
	g.label3(room,Vector3(0,2.857,.139),"M A I S O N    R O Y A L E",.121,"ffdd9c",1)
	for s in [-1,1]:
		g.box(room,Vector3(2.09*s,1.8,2.56),Vector3(.08,3.61,5.58),walnut)
		g.bulb(room,Vector3(1.19*s,1.88,.24),"ffe1ba" if s<0 else "e5f2ff",1.18,3.975).light_specular=.21
		var rack=g.group(room,Vector3(2.027*s,0,2.598),"Millinery")
		rack.rotation.y=-s*PI/2
		display_hats(rack,s)
		for z in [1.072,2.598,4.124]:
			g.bulb(room,Vector3(s*1.134,2.246,z),"ffdfb0",.316,1.816).light_specular=.13
	for z in [1.587,3.861]:
		g.bulb(room,Vector3(0,2.827,z),"ffe5c3",1.419,4.07).light_specular=.18
	g.zone_spot(r,"mirror",MIRROR,"Change appearance",4.96)
	g.zone_spot(r,"wardrobe",Vector3(-8.35,1.5,3.44),"Open wardrobe",1.94)
	g.zone_spot(r,"wardrobe",Vector3(-8.35,1.5,6.42),"Open wardrobe",1.94)
	var glass=g.sheet(room,Vector3.UP*MIRROR.y,SIZE.x,SIZE.y,g.ebony,true)
	glass.name="Looking glass"
	glass.layers=GLASS_LAYER
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return glass

# A folding screen behind the fitting pose keeps the bright suite lamps
# out of the portrait. It is only visible to the dressing camera.
static func screen(g,r,layer):
	var backdrop=g.group(r,Vector3(-6.72,0,MIRROR.z),"Fitting screen")
	backdrop.rotation.y=-PI/2
	var velvet=StandardMaterial3D.new()
	velvet.albedo_color=Color("0b3436")
	velvet.roughness=.94
	var gilt=g.mat("cc994b",.53,.37,.11)
	var rib=g.mat("134647",0,.86)
	var piping=g.mat("f5be70",.25,.42,.31)
	g.box(backdrop,Vector3(0,1.8,0),Vector3(2.896,3.6,.045),velvet)
	for s in [-1,1]:
		for i in 7:
			var x=.825+.094*i
			g.cyl(backdrop,Vector3(s*x,1.817,.044),.053,3.538,rib,1.,14)
		for x in [.728,.759,1.389,1.414]:
			g.box(backdrop,Vector3(x*s,1.8,.099),Vector3(.014,3.6,.012),gilt)
		for j in 3:
			var w=.155+j*.063
			for top in [-1,1]:
				g.rod(backdrop,Vector3(1.076*s,1.687+top*w*1.83,.118),Vector3(s*(1.076-w),1.687,.118),.007,gilt)
				g.rod(backdrop,Vector3(1.076*s,1.687+top*w*1.83,.118),Vector3(s*(1.076+w),1.687,.118),.007,gilt)
		g.box(backdrop,Vector3(1.076*s,1.687,.119),Vector3(.105,.105,.022),piping).rotation.z=PI*.25
	for y in [.114,.148,3.294,3.33]:
		g.box(backdrop,Vector3(0,y,.104),Vector3(2.825,.015,.018),gilt)
	for obj in backdrop.get_children():
		obj.layers=layer
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backdrop.hide()
	return backdrop

# These seven hats share the player's mesh library and sit on the Blender plinths.
static func display_hats(rack,side):
	for bay in [-1,0,1]:
		for s in [-1,1]:
			if s!=side and !(bay==0 and side<0): continue
			var id=7 if s!=side else (2+bay if side<0 else 5+bay)
			var hat=MeshInstance3D.new()
			hat.name=Look.HAT_NAMES[id]
			hat.mesh=Wardrobe.pattern(Look.HAT,id)
			rack.add_child(hat)
			hat.position=Vector3(bay*1.526+s*.326,2.787,.318)
			hat.rotation=Vector3(.144,-.326*s,0.)
			hat.scale=Vector3.ONE*1.22
