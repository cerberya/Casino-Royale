extends RefCounted
const Smoke=preload("res://scripts/frank_smoke.gd")
const RELEASE=14.84
const TABLE=Vector3(-.674,.101,.496)
const TUMBLER=Vector3(-.321,1.319,.382)
var camera:Camera3D
var host
var head
var rig
var left
var right
var cigarette
var coal
var glow
var glass
var whiskey=ShaderMaterial.new()
var rain=ShaderMaterial.new()
var optics=[]
var key_light
var ember
var sparks=[]
var wisps=[]
var next_puff=0.
var last_tip=Vector3.ZERO
var still=Vector3(.325,1.378,.394)

func build(g,view):
	var stage=g.group(view)
	camera=Camera3D.new()
	view.add_child(camera)
	camera.near=.012
	camera.far=14
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("030508")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("7489ac")
	env.ambient_light_energy=.095
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.glow_enabled=true
	env.glow_intensity=.49
	camera.environment=env
	host=preload("res://art/frank.glb").instantiate()
	stage.add_child(host)
	head=host.find_child("Optics",true,false)
	# The face lights must be independent of Frank in the foyer.
	for i in head.mesh.get_surface_count():
		var mat=head.get_active_material(i)
		if mat is StandardMaterial3D and mat.emission_enabled:
			var lens=mat.duplicate()
			head.set_surface_override_material(i,lens)
			optics.append([lens,lens.emission_energy_multiplier])
	rig=host.find_children("*","Skeleton3D",true,false)[0]
	left=Smoke.Arm.new(rig,".L")
	right=Smoke.Arm.new(rig,".R")
	for side in [".L",".R"]:
		var thigh=rig.find_bone("Thigh"+side)
		var shin=rig.find_bone("Shin"+side)
		var hip=rig.get_bone_global_rest(thigh)
		var knee=rig.get_bone_global_rest(shin)
		var bend=Basis(Vector3.RIGHT,-1.46)
		rig.set_bone_global_pose(thigh,Transform3D(bend*hip.basis,hip.origin))
		rig.set_bone_global_pose(shin,Transform3D(knee.basis,hip.origin+bend*(knee.origin-hip.origin)))
	var oak=g.mat("281516",.16,.36)
	var hide=g.mat("30141a",.1,.57)
	var rail=g.mat("82603d",.6,.27)
	g.box(stage,Vector3(0,.456,0),Vector3(8,.08,7),oak)
	g.box(stage,Vector3(0,1.965,-1.69),Vector3(8,3,.09),g.mat("11212c"))
	for i in range(-10,11):
		g.box(stage,Vector3(i*.369,1.82,-1.623),Vector3(.028,2.64,.065),oak)
	g.box(stage,Vector3(0,1.398,-1.566),Vector3(8,.055,.086),rail)
	var window=g.group(stage,Vector3(1.116,1.99,-1.54))
	rain.shader=preload("res://scripts/memory_rain.gdshader")
	g.sheet(window,Vector3.ZERO,1.33,1.13,rain,true)
	for i in 12:
		var slat=g.box(window,Vector3(0,.501-.09*i,.038),Vector3(1.34,.021,.069),g.mat("18222c",.33,.46))
		slat.rotation.x=.49
	for x in [-.673,0,.673]:
		g.box(window,Vector3(x,0,.067),Vector3(.039,1.17,.03),oak)
	for y in [-.567,.567]:
		g.box(window,Vector3(0,y,.061),Vector3(1.437,.061,.143),oak)
	for x in [-.531,.531]:
		g.cyl(window,Vector3(x,0,.079),.004,1.128,rail)
	g.box(stage,Vector3(0,.941,0),Vector3(.72,.144,.582),hide)
	for i in range(-4,5):
		g.orb(stage,Vector3(.084*i,1.289,-.236),Vector3(.064,.415-.005*i*i,.089),hide)
	for s in [-1,1]:
		g.rod(stage,Vector3(.368*s,1.226,-.247),Vector3(.368*s,1.226,.199 if s<0 else .363),.059,hide)
		for z in [-.21,.226]:
			g.cyl(stage,Vector3(.326*s,.844,z),.038,.696,oak)
		g.cyl(stage,Vector3(.368*s,1.056,.155 if s<0 else .29),.032,.331,rail)
	# Low, round drinks table, offset to leave the knees in silhouette.
	var table=g.group(stage,TABLE)
	g.cyl(table,Vector3.UP*(.823-TABLE.y*.5),.063,.65+TABLE.y,rail)
	g.cyl(table,Vector3.UP*1.118,.449,.074,oak,1,64)
	g.hoop(table,Vector3.UP*1.142,.449,.006,rail)
	g.cyl(table,Vector3.UP*1.157,.43,.005,g.mat("131d1b",.14,.29),1,64)
	var bottle=g.group(table,Vector3(-.106,1.16,.051))
	for part in [[.114,.068,.218,"603019"],[.236,.067,.04,"8e4820"],[.277,.024,.055,"482613"],[.321,.027,.04,"9b6f41"]]:
		g.cyl(bottle,Vector3.UP*part[0],part[1],part[2],g.mat(part[3],.26,.22),.39 if part[0]==.236 else 1.,12)
	g.cyl(bottle,Vector3.UP*.116,.07,.125,g.mat("90704d",.1,.41,.13),1.,12)
	for y in [.067,.165]: g.hoop(bottle,Vector3.UP*y,.07,.002,rail)
	g.label3(bottle,Vector3(0,.088,.073),"1 9 4 5",.012,"241910")
	g.label3(bottle,Vector3(0,.12,.073),"RYE",.037,"241910")
	# Brass-edged ashtray, cigarette rests and a single spent match.
	var tray=g.group(table,Vector3(.099,1.169,.173))
	g.cyl(tray,Vector3.ZERO,.093,.018,g.ebony,1,32)
	g.hoop(tray,Vector3.UP*.014,.082,.016,rail)
	for k in 4:
		var a=k*PI/2
		g.box(tray,Vector3(.082*sin(a),.027,.082*cos(a)),Vector3(.02,.009,.032),g.ebony).rotation.y=a
	g.rod(tray,Vector3(-.031,.011,.004),Vector3(.018,.011,.025),.003,oak)
	g.orb(tray,Vector3(.018,.011,.025),Vector3.ONE*.004,g.ebony)
	var lamp=g.group(table,Vector3(-.043,1.16,-.249))
	g.cyl(lamp,Vector3.UP*.025,.107,.05,rail,.72)
	g.cyl(lamp,Vector3.UP*.224,.015,.422,rail)
	g.cyl(lamp,Vector3.UP*.447,.163,.192,g.mat("ffb56d",0,.38,.74),.64,48)
	for i in 32:
		var n=Vector3(sin(i*TAU/32.),0,cos(i*TAU/32.))
		g.rod(lamp,n*.163+Vector3.UP*.351,n*.105+Vector3.UP*.543,.0022,g.mat("ec9d51",.2,.54,.37),1.,6)
	for y in [.351,.543]: g.hoop(lamp,Vector3.UP*y,.164 if y<.4 else .106,.007,rail)
	key_light=g.bulb(stage,Vector3(-.493,1.69,.438),"ffb06d",.25,1.72)
	key_light.light_specular=.31
	g.bulb(stage,Vector3(.426,2.131,-.426),"7bbaff",.46,2.89).light_specular=.49
	g.bulb(stage,Vector3(.31,1.83,1.028),"719bc9",.046,1.9)
	glass=g.group(stage,Vector3.ZERO,"Whiskey")
	var crystal=StandardMaterial3D.new()
	crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.albedo_color=Color(.76,.87,.96,.19)
	crystal.roughness=.075
	var edge=g.mat("baa691",.46,.13,.18)
	g.cyl(glass,Vector3.ZERO,.049,.116,crystal,1.06,24)
	for y in [-.057,-.046,.058]: g.hoop(glass,Vector3.UP*y,.05,.0019,edge)
	whiskey.shader=preload("res://scripts/memory_rye.gdshader")
	g.cyl(glass,Vector3.ZERO,1.,1.,whiskey,1,48)
	for i in 12:
		var a=i*TAU/12.
		g.rod(glass,Vector3(.049*sin(a),-.056,.049*cos(a)),Vector3(.05*sin(a),-.016,.05*cos(a)),.0017,edge)
	cigarette=g.group(stage)
	g.cyl(cigarette,Vector3.UP*.013,.0056,.026,g.mat("bd7038"))
	g.cyl(cigarette,Vector3.UP*.052,.0055,.052,g.mat("ded7c4",0,.53,.15))
	coal=g.group(cigarette,Vector3.UP*.079)
	ember=g.mat("ff5516",0,.44,5.).duplicate()
	g.cyl(coal,Vector3.ZERO,.0057,.006,ember)
	for i in 5: sparks.append(g.orb(stage,Vector3.ZERO,Vector3.ONE*.0017,ember))
	g.cyl(coal,Vector3.UP*.005,.0056,.005,g.mat("766960"))
	glow=g.bulb(coal,Vector3.ZERO,"ff6024",.006,.24)

func beat(t,a,b,c,d):
	return smoothstep(a,b,t)-smoothstep(c,d,t)

func pose(t,dt):
	rain.set_shader_parameter("age",t)
	key_light.light_energy=.256+.048*beat(t,3.15,4.33,4.4,6.22)
	var sip=smoothstep(.71,1.92,t)-smoothstep(2.51,3.59,t)
	var tilt=smoothstep(1.81,2.32,t)-smoothstep(2.53,2.96,t)
	var draw=smoothstep(3.32,4.07,t)-smoothstep(4.86,5.68,t)
	var study=smoothstep(13.12,14.03,t)
	var meet=smoothstep(18.61,19.68,t)
	var war=beat(t,5.63,6.52,7.37,8.17)
	var everything=beat(t,8.15,9.34,9.45,10.44)
	var hesitate=beat(t,10.53,11.32,12.83,13.95)
	var world=beat(t,15.42,16.53,18.48,19.44)
	var recoil=beat(t,14.78,15.18,15.23,15.89)
	var rest=1.-smoothstep(10.81,11.43,t)
	head.rotation=Vector3(.174+.012*sin(t*1.8)*rest-.297*tilt-.156*draw+.438*study-.501*meet
			+.086*war-.043*everything+.089*hesitate-.111*world-.047*recoil,
		-.34+.219*max(sip,draw)+.72*study-.47*meet-.114*war+.098*everything+.127*recoil-.142*world,
		-.06+.142*meet-.052*hesitate+.037*world)
	var light=.62-.19*war-.46*hesitate-.23*study+.5*meet
	for optic in optics: optic[0].emission_energy_multiplier=optic[1]*light
	var port=head.transform*Vector3(.016,.042,.093)
	# Grip the outside of the tumbler. Pivot on the near lip throughout the sip.
	var turn=Basis(Vector3.RIGHT,-tilt*.86)
	var cup=TUMBLER.lerp(port-turn*Vector3(.006,.058,-.05),sip)
	cup+=Vector3(-.041,.064,.088)*sin(PI*sip)
	var grasp=turn*Vector3(.52,.015,.85).slerp(Vector3(.936,.18,.302),sip)
	var up=turn.y
	var offset=Vector3(.085,-.004,-.069)
	var hint=Vector3(-1.12,-1.36,.09).lerp(Vector3(-.96,-.95,-.18),sip)
	var palm=right.pose(cup,grasp,up,offset,1.,.89,hint)
	glass.position=palm.origin+right.frame(grasp,up)*offset
	glass.basis=turn
	var settle=maxf(0.,t-3.55)
	whiskey.set_shader_parameter("slope",tan(-glass.rotation.x)+.102*sin(27.*settle)*exp(-4.*settle))
	whiskey.set_shader_parameter("level",.006-.012*smoothstep(2.21,2.65,t))
	var flick=smoothstep(14.57,14.95,t)
	var fall=smoothstep(14.94,16.06,t)
	var thought=beat(t,7.42,9.49,10.49,11.56)
	var point=still.lerp(port,draw)+Vector3(.036,.178,.01)*study+Vector3(-.059,.101,.037)*thought
	point+=Vector3(.147,.061,-.053)*flick+Vector3(-.158,-.212,-.093)*fall
	var dir=Vector3(-.738,.26,.623).normalized().slerp(Vector3(-.72,-.16,.675).normalized(),draw).rotated(Vector3.BACK,-.32*thought)
	var grip=point+dir*.03
	var fingers=Vector3(-.67,.31,-.679).lerp(Vector3(-.91,.33,-.29),draw).rotated(Vector3.UP,2.72*flick)
	var wrist=left.pose(grip,fingers,Vector3.UP,Vector3.ZERO,1.,1.-.9*smoothstep(14.79,14.94,t)+.68*fall)
	point=wrist.origin+left.frame(fingers,Vector3.UP)*left.grip.transposed()*left.gap-dir*.03
	if t>=RELEASE:
		var s=t-RELEASE
		point=still+Vector3(.036,.178,.01)+Vector3(.147,.061,-.053)*smoothstep(14.57,14.95,RELEASE)+Vector3(1.43*s,.64*s-4.905*s*s,.31*s)
		dir=dir.rotated(Vector3.BACK,-s*21.)
	cigarette.position=point
	cigarette.quaternion=Quaternion(Vector3.UP,dir)
	cigarette.visible=t<15.375
	glow.light_energy=.002+.014*draw
	ember.emission_energy_multiplier=2.4+6.*draw+2.1*beat(t,14.77,14.87,14.91,15.16)
	for i in sparks.size():
		var age=t-RELEASE-.009*i
		var dust=sparks[i]
		dust.visible=age>0. and age<.32
		if dust.visible:
			dust.position=Vector3(.458,1.611,.397)+Vector3((.54+.176*i)*age,(.17+.57*sin(i*4.))*age-3.3*age*age,.18*age*cos(i))
			dust.scale=Vector3.ONE*.0034*(1.-age/.32)
	# Interpolate along the moving coal so the stream survives slower frame rates.
	var tip=coal.global_position
	while next_puff<=t and next_puff<15.29:
		var f=clampf((t-next_puff)/maxf(dt,.0001),0.,1.)
		puff(tip.lerp(last_tip,f),next_puff,false)
		if next_puff>5.04 and next_puff<5.97: puff(port,next_puff,true)
		next_puff+=.014
	last_tip=tip
	for w in wisps.duplicate():
		var a=t-w[1]
		if a>2.15:
			w[0].queue_free()
			wisps.erase(w)
			continue
		var size=.014+a*(.176 if w[3] else .052)
		var drift=.016*sin(7.*a+w[1]*1.43)*a+.013*sin(13.*a+w[1]*2.6)*a
		w[0].position=w[2]+Vector3(drift-(.225*a if w[3] else 0.),.18*a,.041*a)
		w[0].pixel_size=size/w[0].texture.get_width()
		w[0].modulate=Color(.64,.74,.87,(.033 if w[3] else .043)*(1.-a/2.15))
	shot(t)

func puff(p,t,exhale):
	var mist=Sprite3D.new()
	mist.texture=preload("res://art/mist.png")
	mist.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	host.add_child(mist)
	wisps.append([mist,t,p,exhale])

func shot(t):
	var pos:Vector3
	var target:Vector3
	if t<5.34:
		pos=Vector3(.82-.061*t,1.623,2.66-.166*t)
		target=Vector3(-.107,1.46+.026*t,.098)
		camera.fov=35.
	elif t<14.08:
		var push=smoothstep(5.34,11.88,t)
		pos=Vector3(-.643+.259*push,1.83,1.389-.257*push)
		target=Vector3(.053,1.76,.086).lerp(Vector3(.14,1.69,.149),smoothstep(12.68,14.08,t))
		camera.fov=29.+7.*smoothstep(12.68,14.08,t)
	elif t<15.58:
		pos=Vector3(.652,1.775,1.302)
		target=Vector3(.337+.285*smoothstep(14.64,15.24,t),1.543,.36)
		camera.fov=29.
	else:
		pos=Vector3(.035,1.85,1.109-.287*smoothstep(15.58,19.74,t))
		target=Vector3(0,1.854,.01)
		camera.fov=25.
	camera.position=pos
	camera.look_at(target)
