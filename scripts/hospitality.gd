extends RefCounted

# The two rooms are built in local coordinates. Only moving parts stay unbatched.
const CITY = preload("res://art/hotel_city.gdshader")
var shaker:Node3D
var stream:Node3D
var arms=[]
var suite_mirror:MeshInstance3D

func _plume(g,x,y,light=0.0):
	var cloth=g.tex("hotel_plume",x,y,light)
	cloth.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	return cloth

func _door(g,root,z,lift,destination="foyer"):
	var title="C A S I N O" if destination=="casino" else "F O Y E R"
	var entry=g.group(root,Vector3(0,0,z),"Lift to rotunda" if lift else "Lounge doors")
	entry.rotation.y=PI
	if !lift: g.box(entry,Vector3(0,1.48,.11),Vector3(2.6,2.96,.22),g.gold)
	if !lift: g.box(entry,Vector3(0,1.47,.23),Vector3(2.48,2.88,.075),g.ebony)
	g.box(entry,Vector3(0,2.68,.28),Vector3(2.16,.026,.02),g.neon)
	g.label3(entry,Vector3(0,2.822,.28),"E L E V A T O R" if lift else title,.154,"ffdf9a",1,false)
	for s in [-1,1]:
		if lift: continue
		g.box(entry,Vector3(.568*s,1.31,.27),Vector3(1.126,2.62,.08),g.bronze if lift else g.wood)
		g.box(entry,Vector3(.568*s,1.33,.319),Vector3(.946,2.46,.02),g.gold)
		g.box(entry,Vector3(.568*s,1.33,.334),Vector3(.898,2.394,.02),g.ebony)
		g.rod(entry,Vector3(.17*s,1.07,.41),Vector3(.17*s,1.62,.41),.023,g.gold)
		for y in [1.07,1.62]:
			g.rod(entry,Vector3(.17*s,y,.33),Vector3(.17*s,y,.41),.021,g.gold)
		g.starburst(entry,Vector3(.57*s,1.69,.395)).scale=Vector3.ONE*.56
	if lift: preload("res://scripts/lift_trim.gd").install(g,entry,2)
	g.zone_spot(root,destination,Vector3(0,1.42,z-.35),"Call the elevator" if lift else "Return to the "+destination,2.8)

func _art(g,wall):
	g.box(wall,Vector3.ZERO,Vector3(1.41,1.83,.08),g.gold)
	g.box(wall,Vector3(0,0,.043),Vector3(1.35,1.77,.028),g.silk)
	g.sheet(wall,Vector3(0,0,.063),1.2,1.6,g.tex("hotel_print",1,1,.19),true)
	g.box(wall,Vector3(0,.96,.135),Vector3(.85,.05,.2),g.bronze)
	g.box(wall,Vector3(0,.932,.17),Vector3(.74,.022,.105),g.neon)

func _pendant(g,root,p,tone):
	g.rod(root,p,Vector3(p.x,4.13,p.z),.017,g.gold)
	g.cyl(root,p,.199,.1,g.gold,.58)
	g.orb(root,p-Vector3.UP*.175,Vector3(.194,.23,.194),tone)
	g.hoop(root,p-Vector3.UP*.174,.195,.014,g.gold)
	g.cyl(root,p-Vector3.UP*.411,.064,.055,g.bronze,1.7)

func _banquette(g,root,origin,angle,velvet):
	var b=g.group(root,origin,"Channel tufted settee")
	b.rotation.y=angle
	g.box(b,Vector3(0,.216,0),Vector3(2.57,.28,.91),g.wood)
	g.box(b,Vector3(0,.342,0),Vector3(2.59,.052,.934),g.gold)
	g.box(b,Vector3(0,.786,-.39),Vector3(2.55,1.02,.15),velvet)
	for i in range(-6,7):
		g.cyl(b,Vector3(i*.178,.98,-.292),.126,.786,velvet,1,12)
		g.orb(b,Vector3(i*.178,1.376,-.292),Vector3(.126,.062,.126),velvet)
	for s in [-1,1]:
		g.box(b,Vector3(1.192*s,.604,0),Vector3(.19,.55,.98),velvet)
		g.box(b,Vector3(.537*s,.476,.142),Vector3(1.064,.214,.715),velvet)
		g.rod(b,Vector3(1.192*s,.868,-.419),Vector3(1.192*s,.868,.488),.094,velvet)
	g.cyl(b,Vector3(0,.065,1.34),.34,.13,g.bronze,.34)
	g.cyl(b,Vector3(0,.393,1.34),.074,.67,g.gold)
	g.cyl(b,Vector3(0,.725,1.34),.577,.071,g.marble)
	g.hoop(b,Vector3(0,.7,1.34),.578,.019,g.gold)
	g.cyl(b,Vector3(0,.776,1.34),.103,.03,g.bronze)
	g.cyl(b,Vector3(0,.856,1.34),.082,.156,g.neon,.79)
	g.hoop(b,Vector3(0,.936,1.34),.066,.008,g.gold)
	g.bulb(b,Vector3(0,1.04,1.34),"f98a48",.39,1.8)

func _bottle(g,base,p,index,rng):
	var h=rng.randf_range(.183,.282)
	var r=rng.randf_range(.043,.064)
	var drink=g.mat(["2d8871","c16016","751f46","278989","193154","94331e"][index%6],.21,.19,.32)
	var label=[g.silk,g.ebony,g.gold][index%3]
	var sides=8 if index%3==2 else 12
	g.cyl(base,p+Vector3.UP*(h/2),r,h,drink,1,sides)
	g.cyl(base,p+Vector3.UP*(h+.028),r,.058,drink,.37,sides)
	g.cyl(base,p+Vector3.UP*(h+.096),r*.37,.08,drink)
	g.cyl(base,p+Vector3.UP*(h+.138),r*.42,.028,g.gold)
	g.cyl(base,p+Vector3.UP*(h*.49),r+.002,h*.41,label,1,sides)
	g.box(base,p+Vector3(0,h*.5,r+.003),Vector3(r*.74,h*.24,.006),g.bronze)

func _back_bar(g,root):
	var shelf=g.group(root,Vector3(0,0,-5.38),"Illuminated spirits")
	var rng=RandomNumberGenerator.new()
	rng.seed=1967
	g.box(shelf,Vector3(0,1.385,0),Vector3(8.83,2.77,.21),g.ebony)
	g.box(shelf,Vector3(0,1.76,.12),Vector3(8.53,1.52,.07),g.mat("104152",.28,.27,.36))
	g.box(shelf,Vector3(0,.48,.22),Vector3(8.61,.952,.43),g.wood)
	for x in [-4.31,-2.53,-.83,.83,2.53,4.31]:
		g.box(shelf,Vector3(x,1.68,.283),Vector3(.075,1.62,.278),g.gold)
	for i in 4:
		var y=.952+i*.522
		g.box(shelf,Vector3(0,y,.298),Vector3(8.8,.068,.384),g.bronze)
		g.box(shelf,Vector3(0,y-.004,.49),Vector3(8.8,.015,.01),g.neon)
		if i==3: break
		g.box(shelf,Vector3(0,y+.043,.195),Vector3(8.49,.066,.062),g.teal)
		for k in range(-2,3):
			for j in range(-3,4):
				var p=Vector3(k*1.72+j*.21+rng.randf_range(-.019,.019),y+.035,.305)
				_bottle(g,shelf,p,rng.randi_range(1,24),rng)
	g.box(shelf,Vector3(0,3.22,.263),Vector3(4.28,1.26,.159),g.ebony)
	g.sheet(shelf,Vector3(0,3.22,.348),4.24,1.208,g.tex("hotel_vesper",1,1,1.5),true)
	for s in [-1,1]:
		g.bulb(shelf,Vector3(2.52*s,2.08,.873),"5dfee6",1.75,3.02)

func _counter(g,root):
	var rail=g.group(root,Vector3(0,0,-3.1),"Onyx and brass bar")
	g.box(rail,Vector3(0,.551,0),Vector3(8.68,1.042,.756),g.wood)
	g.sheet(rail,Vector3(0,.532,.381),8.63,.79,_plume(g,13,1.32,.09),true)
	g.box(rail,Vector3(0,1.051,0),Vector3(8.91,.127,.98),g.ebony)
	for y in [.102,.932,.99,1.102]:
		g.box(rail,Vector3(0,y,.411 if y<.96 else .49),Vector3(8.87,.033,.048),g.gold)
	g.box(rail,Vector3(0,.96,.419),Vector3(8.71,.026,.06),g.neon)
	g.rod(rail,Vector3(-4.21,.213,.576),Vector3(4.21,.213,.576),.034,g.gold)
	for i in range(-5,6):
		g.box(rail,Vector3(.84*i,.504,.409),Vector3(.033,.866,.075),g.bronze)
		g.rod(rail,Vector3(.84*i,.213,.392),Vector3(.84*i,.213,.576),.024,g.gold)
	g.cyl(rail,Vector3(0,1.125,.15),.143,.02,g.silk)
	g.hoop(rail,Vector3(0,1.135,.15),.126,.004,g.gold)
	g.hoop(rail,Vector3(0,1.135,.15),.112,.002,g.bronze)
	for s in [-1,1]:
		for x in [1.31,2.55,3.79]:
			var p=Vector3(x*s,0,1.02)
			g.cyl(rail,p+Vector3.UP*.052,.254,.101,g.bronze,.5)
			g.cyl(rail,p+Vector3.UP*.427,.063,.685,g.gold)
			g.hoop(rail,p+Vector3.UP*.32,.217,.021,g.gold)
			g.cyl(rail,p+Vector3.UP*.733,.311,.051,g.gold)
			g.cyl(rail,p+Vector3.UP*.825,.305,.151,g.wine)
			g.hoop(rail,p+Vector3.UP*.878,.306,.008,g.bronze)
			g.zone_obstacle(root,Vector2(x*s,-2.08),Vector2(.468,.478))
		var rng=RandomNumberGenerator.new()
		rng.seed=13+s
		for i in 3:
			_bottle(g,rail,Vector3(s*(.784+.162*i),1.115,-.189),i+1,rng)
		g.cyl(rail,Vector3(1.64*s,1.21,.11),.106,.19,g.mat("b9bac5",.66,.29),1.23)
		g.hoop(rail,Vector3(1.64*s,1.303,.11),.128,.009,g.gold)
		for j in 5:
			g.orb(rail,Vector3(1.64*s+.066*cos(j*1.26),1.302+.017*(j%2),.064*sin(j*1.26)+.11),Vector3.ONE*.049,g.mat("d6881d"))

var vesper=preload("res://scripts/vesper_room.gd").new()

func build_bar(g,root:Node3D):
	arms.clear()
	g.zone_bounds(root,Vector2(7.98,10.32))
	g.zone_obstacle(root,Vector2(0,-3.96),Vector2(8.6,1.683))
	g.zone_spot(root,"order",Vector3(0,1.5,-3.1),"Order a drink",3.45)
	vesper.build(g,root)
	g.box(root,Vector3(0,4.21,2.7),Vector3(17,.21,16.4),g.mat("25142a"))
	for s in [-1,1]:
		g.box(root,Vector3(0,2.05,s*5.6+maxi(0,s)*5.4),Vector3(17,4.13,.2),g.wood)
		g.sheet(root,Vector3(0,2.05,5.49*s+maxi(0,s)*5.4),17,4.1,_plume(g,17,5.4),true).rotation.y=PI if s>0 else 0
		for y in [.17,1.61,3.73,3.91]:
			var m=g.gold if y<3.88 else g.neon
			g.box(root,Vector3(0,y,s*5.429+maxi(0,s)*5.4),Vector3(17,.061,.09),m)
			g.box(root,Vector3(8.43*s,y,2.7),Vector3(.072,.061,16.4),m)
		var alcove=g.group(root,Vector3(8.37*s,2.531,-3.684),"Starburst alcove")
		alcove.rotation.y=-s*PI/2
		g.sheet(alcove,Vector3.ZERO,2.83,2.018,_plume(g,4,3,.09),true)
		for i in [-1,1]:
			g.box(alcove,Vector3(1.4*i,0,.02),Vector3(.055,2.039,.128),g.gold)
			g.box(alcove,Vector3(0,.985*i,.02),Vector3(2.845,.058,.128),g.gold)
		g.starburst(alcove,Vector3(0,0,.141)).scale=Vector3.ONE*1.32
		g.bulb(alcove,Vector3(0,0,.471),"ff964e",1.342,2.91)
		for z in [-.676,2.653,6.34,9.24]:
			vesper.booth(g,root,s,z)
			g.zone_obstacle(root,Vector2(7.21*s,z),Vector2(1.1,1.43))
			g.zone_obstacle(root,Vector2(6.49*s,z),Vector2(.81,.81))
			_pendant(g,root,Vector3(6.45*s,3.08,z),vesper.opal)
			g.bulb(root,Vector3(6.51*s,2.45,z),"ff9c69",1.55,3.69)
		for x in [2.3,4.7]:
			g.starburst(root,Vector3(x*s,2.57,10.58)).rotation.y=PI
			g.box(root,Vector3(x*s,4.048,2.7),Vector3(.062,.123,16.4),g.bronze)
		g.bulb(root,Vector3(2.36*s,2.54,3.92),"f37d67",1.81,3.9)
		g.spot(root,Vector3(2.856*s,3.497,-2.37),Vector3(2.749*s,.98,-3.211),"ffcd91",4.1,5,39,false)
	g.bulb(root,Vector3(0,3.41,-4.38),"fa5275",1.64,2.74)
	g.bulb(root,Vector3(0,2.19,-2.782),"ffe5b3",.85,2.81)
	g.spot(root,Vector3(0,3.612,-1.46),Vector3(0,1.36,-3.656),"ffdfac",4.72,4.55,31)
	g.bulb(root,Vector3(0,2.76,.19),"ffe0b1",1.49,4.71)
	_door(g,root,10.89,false)
	_back_bar(g,root)
	_counter(g,root)
	vesper.bar(g,root)
	g.batch(root)
	_mixologist(g,root)

const MIXOLOGISTS={
	"FELIX":preload("res://art/staff/felix.glb"),
	"LOU":preload("res://art/staff/lou.glb"),
	"IRIS":preload("res://art/staff/iris.glb")
}

func _mixologist(g,root,badge="FELIX"):
	var b=MIXOLOGISTS[badge].instantiate()
	root.add_child(b)
	b.name=badge+" | mixologist"
	b.position=Vector3(0,0,-3.88)
	var prefix=badge.capitalize()
	var face=b.find_child(prefix+"Head",true,false)
	var nod=face.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	for angle in [Vector3(.11,-.18,.05),Vector3(.035,.09,-.04),Vector3(.16,.23,-.08),Vector3.ZERO]:
		nod.tween_property(face,"rotation",angle,1.95)
	shaker=b.find_child(prefix+"Shaker",true,false)
	arms.clear()
	for s in [-1,1]:
		var side="L" if s<0 else "R"
		arms.append({
			"side":s, "shoulder":Vector3(.299*s,1.48,0),
			"sleeve":b.find_child(prefix+"Sleeve"+side,true,false),
			"forearm":b.find_child(prefix+"Arm"+side,true,false),
			"elbow":b.find_child(prefix+"Elbow"+side,true,false),
			"grip":shaker.get_node(prefix+"Grip"+side)
		})
	stream=g.cyl(b,Vector3.ZERO,.008,.09,g.mat("ffdc8d",0,.18,1.38))
	mix(0.0)

func _stretch(node:Node3D,a:Vector3,b:Vector3):
	node.position=(a+b)/2
	node.scale.y=a.distance_to(b)
	node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

# The glass and shaker share the service clock so pausing also freezes the pour.
func mix(t:float=0.0):
	var lift=smoothstep(0.0,.24,t)-smoothstep(.98,1.32,t)
	var serve=smoothstep(1.14,1.46,t)-smoothstep(1.9,2.15,t)
	var flick=sin(t*32)*lift
	shaker.position=Vector3(-.32,1.347,.365)+Vector3(-.039*flick,.248*lift+.066*flick,.048*flick)
	shaker.position=shaker.position.lerp(Vector3(0,1.555,.796),serve)
	shaker.rotation=Vector3(2.17*serve,0,(.82+.217*flick)*(1.0-serve))
	for arm in arms:
		var wrist=shaker.transform*arm.grip.position
		var elbow=(wrist+arm.shoulder)*.5 + Vector3(arm.side*.164,-.215+.09*serve,-.04)
		arm.elbow.position=elbow
		_stretch(arm.sleeve,arm.shoulder,elbow)
		_stretch(arm.forearm,elbow,wrist)
	stream.visible=t>=1.45 and t<1.9
	if stream.visible:
		_stretch(stream,shaker.transform*(Vector3.UP*.146),Vector3(0,1.194,.93))

func _telephone(g,stand):
	var phone=g.group(stand,Vector3(0,.839,.223),"Front desk")
	var body=g.mat("bc2734",.2,.24)
	g.box(phone,Vector3(0,.023,0),Vector3(.359,.053,.282),g.ebony)
	g.box(phone,Vector3(0,.077,0),Vector3(.342,.078,.277),body)
	var dial=g.group(phone,Vector3(0,.113,.04),"Rotary dial")
	dial.rotation.x=.285
	g.cyl(dial,Vector3.ZERO,.103,.037,g.bronze)
	g.cyl(dial,Vector3.UP*.024,.092,.012,g.gold)
	g.cyl(dial,Vector3.UP*.032,.049,.009,g.silk)
	for j in 10:
		var a=j*TAU/11.0
		g.cyl(dial,Vector3(.071*cos(a),.032,.071*sin(a)),.014,.005,g.ebony,1,8)
	g.rod(phone,Vector3(-.161,.215,-.09),Vector3(.161,.215,-.09),.031,body)
	for s in [-1,1]:
		g.box(phone,Vector3(.099*s,.15,-.088),Vector3(.029,.069,.074),body)
		g.cyl(phone,Vector3(.159*s,.182,-.089),.063,.097,body,.696)
		g.cyl(phone,Vector3(.159*s,.134,-.089),.063,.017,g.gold)
	for i in 18:
		var a=i*PI*.77
		var p=Vector3(.16+.013*i,.169-.163*sin(PI*i/34.0)+.013*sin(a),-.09+.013*cos(a))
		g.hoop(phone,p,.019,.006,g.ebony).rotation.z=PI/2
	g.box(stand,Vector3(0,1.251,-.032),Vector3(.74,.204,.05),g.gold)
	g.box(stand,Vector3(0,1.251,-.002),Vector3(.712,.174,.026),g.ebony)
	g.label3(stand,Vector3(0,1.25,.015),"SAVE GAME",.084,"ffebc2",1)
	for s in [-1,1]:
		g.cyl(stand,Vector3(s*.286,1.01,-.041),.015,.34,g.gold)
	g.bulb(stand,Vector3(0,1.39,.32),"ffb777",.35,1.51).light_specular=.025

func _bed(g,root):
	# The bed, lights and cabinets share the source model's local coordinates.
	var bed=g.group(root,Vector3(-5.81,0,1.08),"Bedside service")
	bed.rotation.y=PI/2
	for s in [-1,1]:
		var stand=g.group(bed,Vector3(s*2.096,0,.93),"Nightstand")
		g.bulb(stand,Vector3(0,1.822,-.242),"ffb670",1.17,3.1).light_specular=.092
		if s==-1: _telephone(g,stand)
		else:
			var tray=g.group(stand,Vector3(0,.84,.196),"Smoking accessories")
			g.box(tray,Vector3.UP*.022,Vector3(.64,.044,.362),g.gold)
			g.box(tray,Vector3.UP*.045,Vector3(.609,.01,.326),g.ebony)
			g.box(tray,Vector3(-.103,.09,0),Vector3(.239,.078,.261),g.wine)
			g.box(tray,Vector3(-.103,.13,0),Vector3(.224,.009,.246),g.gold)
			g.label3(tray,Vector3(-.103,.137,0),"CR",.084,"4b1520").rotation.x=-PI/2
			g.box(tray,Vector3(.139,.133,0),Vector3(.116,.166,.049),g.bronze)
			g.box(tray,Vector3(.139,.193,0),Vector3(.118,.05,.052),g.gold)
			g.label3(tray,Vector3(0,.021,.183),"S M O K E S",.033,"281717")
			g.zone_spot(root,"case_drawer",Vector3(-4.65,1.05,-.94),"Change smokes & lighter",2.55)
		g.zone_obstacle(root,Vector2(-4.89,1.08-s*2.096),Vector2(.913,.741))
	g.zone_obstacle(root,Vector2(-4.313,1.08),Vector2(1.946,1.75))
	g.zone_spot(root,"save",Vector3(-4.65,1.05,3.1),"Save game at the telephone",2.6)

func _sky_mat(layer,atlas,tint=Vector3.ONE):
	var material=ShaderMaterial.new()
	material.shader=CITY
	material.set_shader_parameter("image",atlas)
	material.set_shader_parameter("layer",layer)
	material.set_shader_parameter("tint",tint)
	return material

func _city(g,root):
	var city=g.group(root,Vector3(0,0,-6),"The Strip")
	var sky=preload("res://art/hotel_night.png")
	var windows=preload("res://art/hotel_windows.png")
	g.orb(city,Vector3.ZERO,Vector3.ONE*31,_sky_mat(0,sky)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.sheet(city,Vector3(0,-16,0),44,44,_sky_mat(2,sky)).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var facades=[_sky_mat(1,windows,Vector3(1.3,.86,.58)),_sky_mat(1,windows,Vector3(.54,.94,1.37)),_sky_mat(1,windows,Vector3(.82,.47,.89))]
	var lights=[g.neon,g.ruby,g.teal]
	var rng=RandomNumberGenerator.new()
	rng.seed=196604
	for s in [-1,1]:
		for row in range(-3,3):
			for col in 3:
				if col==0 and row>=-1: continue
				var x=(3+col*6)*s
				var z=3+row*6
				var y=rng.randf_range(-9.3,-1.72)
				if col==1 and row==-3: y=2.17 if s==1 else 1.21
				if col==0 and row==-3: y=-.8 if s==1 else -1.32
				if col==2 and row==-1: y=2.56
				var w=rng.randf_range(2.374,4.15)
				var d=rng.randf_range(2.182,4.21)
				var color=lights[rng.randi_range(0,2)]
				var tower=g.group(city,Vector3(x,y,z),"Strip tower")
				var h=y+16.03
				g.box(tower,Vector3(0,-h/2,0),Vector3(w,h,d),facades[rng.randi_range(0,2)]).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				g.box(tower,Vector3.ZERO,Vector3(w+.05,.136,d+.05),g.ebony)
				g.box(tower,Vector3(0,.18,0),Vector3(w*.55,.33,d*.63),g.ebony)
				g.box(tower,Vector3(0,-.103,0),Vector3(w+.079,.057,d+.079),color)
				for i in [-1,1]:
					g.box(tower,Vector3(-s*w/2,-h/2,i*d/2),Vector3(.05,h,.05),color)
				if row==-3 and col<2:
					var nameplate=["S O L","E D E N","M I R A","S T A R"][col*2+(1 if s==1 else 0)]
					g.box(tower,Vector3(0,.527,0),Vector3(w,.83,.121),g.ebony)
					g.label3(tower,Vector3(0,.53,.07),nameplate,.419,"ffb88c" if s<0 else "99f4fc",3,false)
					for i in [-1,1]:
						g.box(tower,Vector3(0,.53+.342*i,.073),Vector3(w-.146,.027,.026),color)
						g.box(tower,Vector3((w*.5-.08)*i,.53,.073),Vector3(.029,.707,.027),color)
					if col==1:
						for j in range(-2,3):
							g.cyl(tower,Vector3(.214*j,1.118,0),.054,1.31-.448*abs(j),color,.14,6)
				else:
					g.cyl(tower,Vector3.UP*.749,.046,1.45,g.bronze,.27)
					g.orb(tower,Vector3.UP*1.475,Vector3.ONE*.065,g.ruby)

func _patio(g,root):
	var tile=g.tex("stone",6,2).duplicate()
	tile.albedo_color=Color("a9a1a3")
	tile.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	g.sheet(root,Vector3(0,.003,-5),12,4,tile)
	var joint=g.mat("463438",.07,.54)
	for i in range(-8,9):
		g.box(root,Vector3(.72*i,.004,-5),Vector3(.012,.004,4),joint)
	for i in 6:
		g.box(root,Vector3(0,.004,-3-i*.72),Vector3(12,.004,.012),joint)
	for z in [-3.,-3.117,-6.796]:
		g.box(root,Vector3(0,.012,z),Vector3(12,.016,.038),g.gold)
	for s in [-1,1]:
		var balustrade=g.group(root,Vector3(s*5.93,0,-5),"Brass side railing")
		balustrade.rotation.y=PI/2
		_rail(g,balustrade,4)
		g.zone_obstacle(root,Vector2(5.154*s,-2.92),Vector2(1.371,.487))
		g.zone_obstacle(root,Vector2(5.372*s,-2.04),Vector2(.663,.646))
		g.bulb(root,Vector3(4.938*s,2.881,-4.035),"6ba4ef",1.34,4.89)
		g.zone_obstacle(root,Vector2(4.735*s,-4.885),Vector2(.904,1.418))
		# Recessed brass step lights graze the patio edge.
		for z in [-3.63,-6.168]:
			g.cyl(root,Vector3(5.615*s,.022,z),.134,.035,g.bronze)
			g.cyl(root,Vector3(5.615*s,.047,z),.102,.018,g.neon)
			g.bulb(root,Vector3(5.615*s,.233,z),"ffb66a",.46,1.62)
	_rail(g,g.group(root,Vector3(0,0,-6.957),"Patio railing"),12)
	_city(g,root)

func _rail(g,base,width):
	for y in [.113,.476,.82,1.062]:
		g.box(base,Vector3(0,y,0),Vector3(width,.066 if y>1 else .024,.068),g.gold if y>1 else g.bronze)
	for i in width+1:
		g.cyl(base,Vector3(i-width*.5,.517,0),.026,1.041,g.bronze)

func _suite_trim(g,root):
	var onyx=g.mat("141223",.16,.47)
	var teal=g.mat("102e35",.06,.69)
	var rim=g.mat("c08646",.48,.34,.09)
	var cove=g.mat("ffc67e",.1,.33,1.88)
	# Pelmet projects over the deepest folds of the gathered curtains.
	g.box(root,Vector3(0,3.383,-2.663),Vector3(12,.432,.203),onyx)
	for y in [3.186,3.254,3.522]:
		g.box(root,Vector3(0,y,-2.549),Vector3(12,.022,.026),rim)
	for i in range(-5,6):
		for layer in [0,1]:
			g.box(root,Vector3(.992*i,3.382,-2.543+layer*.018),Vector3.ONE*(.108-layer*.039),rim if layer==0 else teal).rotation.z=PI*.25
	# A recessed tray with a continuous cove around the chandelier.
	g.box(root,Vector3(0,3.711,2),Vector3(12,.22,10),g.mat("4f2d32",0,.82))
	for dim in [[3.94,4.276,3.512,.267,.152,onyx],[3.819,4.152,3.505,.042,.069,rim],
			[3.753,4.082,3.537,.061,.037,cove],[3.561,3.886,3.587,.033,.025,rim]]:
		for s in [-1,1]:
			g.box(root,Vector3(dim[0]*s,dim[2],2),Vector3(dim[3],dim[4],2*dim[1]),dim[5])
			g.box(root,Vector3(0,dim[2],2+dim[1]*s),Vector3(2*dim[0]+dim[3],dim[4],dim[3]),dim[5])
	# Deep inset panels and reeded mahogany pilasters behind the furniture.
	for s in [-1,1]:
		var wall=g.group(root,Vector3(5.965*s,0,1.074),"Fluted panelling")
		wall.rotation.y=-s*PI*.5
		g.box(wall,Vector3(0,1.754,.002),Vector3(5.392,3.08,.056),teal)
		for y in [.259,3.235]:
			g.box(wall,Vector3(0,y,.046),Vector3(5.38,.028,.035),rim)
		for i in [-1,1]:
			for j in 8:
				var x=i*(2.051+j*.078)
				g.cyl(wall,Vector3(x,1.75,.056),.052,2.966,g.wood,1,12)
			for x in [1.975,2.674]:
				g.box(wall,Vector3(i*x,1.75,.071),Vector3(.027,2.994,.041),rim)
			if s>0:
				g.box(wall,Vector3(i*1.72,1.751,.058),Vector3(.458,2.924,.05),onyx)
				for off in [-.211,.211]:
					g.box(wall,Vector3(i*1.72+off,1.751,.102),Vector3(.015,2.924,.025),rim)
				g.bulb(wall,Vector3(i*1.72,2.12,.41),"ffbb79",.69,2.376)
	# A warm pool over the central aisle and cool light at the doors.
	var center=g.bulb(root,Vector3(0,2.719,1.35),"ffd3a1",1.64,5.188)
	center.light_specular=.15
	g.bulb(root,Vector3(3.91,1.12,1.27),"ffab5a",.29,1.534)
	for s in [-1,1]:
		g.spot(root,Vector3(3.35*s,3.26,-2.079),Vector3(4.963*s,1.19,-2.226),"ffbc74",3.3,4.4,31,false)

func build_suite(g,root:Node3D):
	g.zone_bounds(root,Vector2(5.61,6.43))
	var furnishings=preload("res://art/penthouse.glb").instantiate()
	root.add_child(furnishings)
	var floor_finish=ShaderMaterial.new()
	floor_finish.shader=preload("res://art/penthouse_floor.gdshader")
	floor_finish.set_shader_parameter("grain",preload("res://art/oak.png"))
	floor_finish.set_shader_parameter("cloth",preload("res://art/cloth.png"))
	floor_finish.set_shader_parameter("plume",preload("res://art/hotel_plume.png"))
	g.sheet(root,Vector3(0,0,2),12,10,floor_finish)
	_suite_trim(g,root)
	g.box(root,Vector3(0,3.15,7.1),Vector3(12,1.08,.2),g.mat("20373a"))
	g.box(root,Vector3(0,3.382,-2.98),Vector3(12,.437,.222),g.wood)
	g.box(root,Vector3(0,3.164,-2.833),Vector3(12,.049,.09),g.gold)
	for s in [-1,1]:
		g.box(root,Vector3(3.565*s,1.305,7.1),Vector3(4.87,2.61,.2),g.mat("20373a"))
		if s>0: g.box(root,Vector3(6.1,1.811,2),Vector3(.2,3.633,10),g.wood)
		g.box(root,Vector3(5.066*s,1.811,-3),Vector3(1.849,3.633,.2),g.wood)
		g.box(root,Vector3(4.045*s,1.583,-3.04),Vector3(.123,3.166,.162),g.gold)
		for y in [.175,3.332,3.5]:
			var m=g.neon if y>3.4 else g.gold
			g.box(root,Vector3(3.565*s,y,6.914),Vector3(4.87,.059,.08),m)
			if s>0: g.box(root,Vector3(5.928,y,2),Vector3(.073,.059,10),m)
		for z in ([-2.281,4.027,5.604] if s>0 else [-2.281]):
			g.box(root,Vector3(5.946*s,1.766,z),Vector3(.069,3.177,.045),g.bronze)
		g.starburst(root,Vector3(3.035*s,2.387,6.804)).rotation.y=PI
		# Keep the pendant pair above the record player's close-up camera.
		_pendant(g,root,Vector3(2.883*s,3.385,4.976),g.neon)
		g.bulb(root,Vector3(2.883*s,3.026,4.976),"ffae7a",2.167,4.617)
	g.zone_obstacle(root,Vector2(4.798,1.072),Vector2(.942,1.556))
	g.zone_obstacle(root,Vector2(3.979,1.072),Vector2(.801,.801))
	var print_frame=g.group(root,Vector3(5.79,2.324,1.072),"Lithograph")
	print_frame.rotation.y=-PI*.5
	print_frame.scale=Vector3.ONE*.812
	_art(g,print_frame)
	var crest=g.starburst(root,Vector3(-5.78,3.012,1.08))
	crest.rotation.y=PI*.5
	crest.scale=Vector3.ONE*.425
	g.bulb(root,Vector3(4.42,2.52,1.072),"ffd59b",1.973,4.119)
	g.bulb(root,Vector3(-2.98,2.716,1.21),"ffc889",2.131,4.712)
	g.bulb(root,Vector3(0,2.665,-2.48),"91c7fa",1.393,5.914).light_specular=.06
	g.bulb(root,Vector3(0,2.84,3.15),"ffbc8b",1.785,5.512)
	_door(g,root,6.99,true)
	_bed(g,root)
	_patio(g,root)
	suite_mirror=preload("res://scripts/closet.gd").build(g,root,floor_finish)
	g.batch(root)
