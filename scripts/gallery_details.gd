extends RefCounted

var booths=[]
var hands=[]
var last_second=-1
var gilt
var jade
var pearl

static func carpet(lounge):
	var m=ShaderMaterial.new()
	m.shader=preload("res://scripts/royale_weave.gdshader")
	m.set_shader_parameter("lounge",lounge)
	m.set_shader_parameter("weave",preload("res://art/cloth.png"))
	return m

func build(g):
	gilt=g.mat("d3a354",.56,.31,.23)
	jade=g.mat("103936",.24,.34,.13)
	pearl=g.mat("ffdda3",.08,.35,1.27)
	var enamel=StandardMaterial3D.new()
	enamel.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	enamel.albedo_color=Color("ffe7b9")
	var ink=enamel.duplicate()
	ink.albedo_color=Color("231628")
	var hall=g.group(g.room,Vector3(0,0,g.SECOND.z*.5),"The Clock Gallery")
	var fixed=g.group(hall)
	for side in [-1,1]:
		# Split the east support to frame the route under the clock.
		for offset in ([0.] if side<0 else [-2.62,2.62]):
			var pillar=g.group(fixed,Vector3(side*5.83,0,offset))
			g.column(pillar,0,false)
			g.zone_obstacle(g.room,Vector2(5.83*side,hall.position.z+offset),Vector2(.65,.65))
			for face in [-1,1]:
				sconce(g,g.group(pillar,Vector3(0,2.36,.47*face)))
		if side>0: g.box(fixed,Vector3(5.83,5.04,0),Vector3(.87,.72,6.18),g.wood)
		for sign_z in [-1,1]:
			var couch=g.group(fixed,Vector3(9.37*side,0,sign_z*(3.34 if side>0 else 2.22)),"Clock gallery booth")
			couch.rotation.y=-side*PI*.5
			g.hospitality._banquette(g,couch,Vector3.ZERO,0,g.mat("16584c",.04,.61,.085))
			booths.append(couch)
			var p=couch.global_position
			g.zone_obstacle(g.room,Vector2(p.x,p.z),Vector2(.81,1.58))
			g.zone_obstacle(g.room,Vector2(p.x-side*1.34,p.z),Vector2(.84,.84))
			g.spots.casino.append(["sofa",couch.to_global(Vector3(0,1,.4)),"Sit by the window",3.12])
			g.bulb(couch,Vector3(0,2.25,.6),"ffdbad",1.12,3.45).light_specular=.09
			g.hospitality._pendant(g,couch,Vector3(0,2.8,1.34),pearl)
			g.rod(couch,Vector3(0,4.12,1.34),Vector3(0,5.42,1.34),.016,gilt)
		if side<0: g.plant(Vector3(8.87*side,0,hall.position.z))
	# The clock and lettering read from both approaches.
	g.box(fixed,Vector3(0,4.83,0),Vector3(12.18,1.24,.52),g.wood)
	for y in [4.19,5.33]:
		g.box(fixed,Vector3(0,y,0),Vector3(12.3,.094,.73),gilt)
		g.box(fixed,Vector3(0,y-.058,0),Vector3(12.15,.023,.67),pearl)
	for side in [-1,1]:
		var face=g.group(fixed,Vector3(0,4.74,.27*side))
		if side<0: face.rotation.y=PI
		for s in [-1,1]:
			g.box(face,Vector3(s*3.12,0,0),Vector3(5.53,1.01,.1),jade)
			g.label3(face,Vector3(s*3.25,0,.084),"C A S I N O" if s<0 else "R O Y A L E",.491,"ffdf99")
			for sign_y in [-1,1]:
				g.box(face,Vector3(s*3.12,.453*sign_y,.067),Vector3(5.48,.022,.024),gilt)
				for k in 3:
					g.box(face,Vector3(s*(1.03-.086*k),sign_y*(.087+k*.101),.11),Vector3(1.13-k*.17,.031,.055),gilt)
			g.starburst(face,Vector3(s*5.49,0,.12)).scale=Vector3.ONE*.77
		var dial=g.group(face,Vector3(0,-.31,.16))
		for spec in [[.945,0.,g.wood],[.913,.052,gilt],[.859,.104,g.ebony],[.75,.156,enamel]]:
			g.cyl(dial,Vector3.BACK*spec[1],spec[0],.087,spec[2],1.,64).rotation.x=PI*.5
		g.hoop(dial,Vector3.BACK*.167,.797,.018,gilt).rotation.x=PI*.5
		for i in 60:
			var tick=g.group(dial)
			tick.rotation.z=TAU*i/60.
			g.box(tick,Vector3(0,.662,.204),Vector3(.042 if i%5==0 else .014,.135 if i%5==0 else .041,.012),ink)
		var pivot=g.group(hall,Vector3(0,4.43,.644*side))
		if side<0: pivot.rotation.y=PI
		for i in 2:
			var hand=g.group(pivot)
			hands.append(hand)
			g.box(hand,Vector3(0,.167+i*.103,.019*i),Vector3(.067-i*.027,.49+i*.21,.014),ink)
		g.orb(pivot,Vector3.BACK*.044,Vector3(.073,.073,.033),g.bronze)
		g.bulb(face,Vector3(0,-.8,1.37),"ffcf87",.65,4.8).light_specular=.035
	tick(g)
	g.batch(fixed)

func tick(g):
	if last_second==int(g.clock): return
	last_second=int(g.clock)
	var now=Time.get_time_dict_from_system()
	for i in hands.size():
		hands[i].rotation.z=-TAU*((now.hour+now.minute/60.)/12. if i%2==0 else (now.minute+now.second/60.)/60.)

func closest(p):
	var best=booths[0]
	for c in booths:
		if c.global_position.distance_squared_to(p)<best.global_position.distance_squared_to(p): best=c
	return best

func sconce(g,lamp):
	g.cyl(lamp,Vector3.ZERO,.099,.86,pearl,1.,12)
	for s in [-1,1]:
		g.cyl(lamp,Vector3.UP*.46*s,.141,.083,gilt)
		g.orb(lamp,Vector3.UP*.54*s,Vector3.ONE*.067,gilt)
	for i in 4:
		var a=TAU*i/4.
		g.cyl(lamp,Vector3(sin(a)*.11,0,cos(a)*.11),.012,.89,gilt,1.,6)
	g.bulb(lamp,Vector3.ZERO,"ffb964",.93,3.26).light_specular=.13

func green_room(g,hall):
	# Deep green coffers and a brass rail around the picture window.
	for side in [-1,1]:
		var rack=g.group(hall,Vector3(3.03*side,0,-7.97),"House cues")
		cue_rack(g,rack)
		g.zone_obstacle(g.roots.coin,Vector2(3.03*side,-7.97),Vector2(.79,.57))
		for x in [1.39,5.76,9.49]:
			g.box(hall,Vector3(side*x,4.706,0),Vector3(.209,.178,16.84),g.wood)
			g.box(hall,Vector3(side*x,4.61,0),Vector3(.145,.025,16.84),gilt)
		for z in [2.74,7.92]:
			g.box(hall,Vector3(0,4.69,side*z),Vector3(19.8,.187,.227),g.wood)
			g.box(hall,Vector3(0,4.587,side*z),Vector3(19.8,.024,.125),gilt)
		for x in [1.39,5.76]:
			for z in [-2.74,2.74]:
				var p=Vector3(side*x,4.55,z)
				g.cyl(hall,p,.254,.096,gilt,1.,8)
				g.cyl(hall,p-Vector3.UP*.056,.192,.05,jade,1.,8)
				g.orb(hall,p-Vector3.UP*.113,Vector3(.114,.063,.114),pearl)
		var shade=g.group(hall,Vector3(side*3.56,3.67,.56))
		for face in [-1,1]:
			var badge=g.group(shade,Vector3(0,0,face*.13))
			if face<0: badge.rotation.y=PI
			g.box(badge,Vector3.ZERO,Vector3(2.28,.255,.051),gilt)
			g.box(badge,Vector3.BACK*.031,Vector3(2.225,.211,.023),jade)
			g.label3(badge,Vector3.BACK*.052,"T A B L E    N°    0"+("1" if side<0 else "2"),.135,"ffdf99")
			for s in [-1,1]:
				for k in 3:
					g.box(badge,Vector3(s*(.874+k*.07),0,.058),Vector3(.049,.049,.017),pearl).rotation.z=PI*.25
		for k in [-1,0,1]:
			var p=Vector3(k*.852,-.321,0)
			for item in [[.31,.226],[.21,.282],[.133,.344]]:
				g.hoop(shade,p+Vector3.UP*item[1],item[0]*.49,.012,gilt)
			g.hoop(shade,p-Vector3.UP*.022,.341,.017,gilt)
			for j in 12:
				var a=(j+.5)*TAU/12.
				var edge=Vector3(sin(a),0,cos(a))
				g.rod(shade,p+edge*.376-Vector3.UP*.06,p+edge*.115+Vector3.UP*.237,.008,gilt,1,6)
	g.sheet(hall,Vector3(0,2.32,-8.45),19.93,3.26,g.skyline.glass,true)
	for z in [-4.14,4.44]:
		var disk=Vector3(0,4.737,z)
		g.cyl(hall,disk,1.56,.033,jade,1.,48)
		for i in 20:
			var a=TAU*i/20.
			var beam=g.group(hall,disk)
			beam.rotation.y=a
			g.box(beam,Vector3(0,-.038,.91),Vector3(.04,.023,.97),gilt)
		g.hoop(hall,disk-Vector3.UP*.057,.51,.033,gilt)
		g.orb(hall,disk-Vector3.UP*.08,Vector3(.434,.171,.434),pearl)

func cue_rack(g,rack):
	g.box(rack,Vector3(0,1.39,0),Vector3(1.055,2.78,.139),g.wood)
	g.box(rack,Vector3(0,1.49,.083),Vector3(.959,2.443,.042),gilt)
	g.box(rack,Vector3(0,1.49,.115),Vector3(.901,2.385,.026),jade)
	for y in [.23,1.75,2.76]:
		g.box(rack,Vector3(0,y,.12),Vector3(1.11,.096,.352),g.wood)
		g.box(rack,Vector3(0,y+.046,.122),Vector3(1.126,.021,.365),gilt)
	for i in 6:
		var p=Vector3((i-2.5)*.148,.293,.214)
		g.cyl(rack,p+Vector3.UP*.802,.026,1.604,g.silk,.47,10)
		g.cyl(rack,p+Vector3.UP*.293,.032,.586,g.bronze if i%2 else g.wood,.86,10)
		for h in [.055,.518,.56]: g.cyl(rack,p+Vector3.UP*h,.033,.02,gilt,1.,10)
		g.cyl(rack,p+Vector3.UP*1.61,.015,.02,g.teal)
	var triangle=g.group(rack,Vector3(0,2.24,.192))
	var corners=[Vector3(-.36,-.234,0),Vector3(.36,-.234,0),Vector3(0,.394,0)]
	for i in 3: g.rod(triangle,corners[i],corners[(i+1)%3],.028,gilt)
	for row in 3:
		for j in row+1:
			g.orb(triangle,Vector3((j-row*.5)*.163,.193-row*.143,0),Vector3.ONE*.078,[g.neon,g.wine,g.ebony,g.teal,g.silk,g.ruby][row*(row+1)/2+j])
	g.bulb(rack,Vector3(0,2.26,.61),"ffcb85",.82,2.7)
