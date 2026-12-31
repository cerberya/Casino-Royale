extends RefCounted
## The arrival is staged beside the playable world. Everything, including the
## camera path, uses the sidewalk as local ground and the right door at -Z.
const DURATION := 6.4
const ENTRANCE_Z := -8.34
var stage: Node3D
var door: Node3D
var gates: Array[Node3D] = []
var g
var leather
var oxblood
var chrome
var aqua
var lacquer
var amber
var pearl
var marquee_lights: Array[StandardMaterial3D] = []
var cabin_light: OmniLight3D
var idle_time := 0.0

func build(game, root: Node3D) -> void:
	g = game
	stage = root
	leather = g.mat("411327",.08,.35)
	oxblood = g.mat("6b192b",.03,.43)
	chrome = g.mat("d3cee7",.48,.19)
	aqua = g.mat("4edcda",.1,.3,1.4)
	lacquer = g.mat("0a2830",.24,.21)
	amber = g.mat("ffae44",.1,.24,1.6)
	pearl = g.mat("ffe5a6",.1,.22,2.5)
	var body = g.group(stage,Vector3(0,.04,.071),"Brougham")
	_cabin(body)
	g.batch(body)
	door = g.group(stage,body.position+Vector3(-.73,0,-.82),"Rear passenger door")
	_passenger_door()
	g.batch(door)
	var hotel = g.group(stage,Vector3(0,0,ENTRANCE_Z),"Porte-cochère")
	_forecourt(hotel)
	_lobby(hotel)
	_marquee(hotel)
	g.batch(hotel)
	for side in [-1,1]:
		_front_door(side)

func _cabin(body: Node3D):
	# Moulded headliner, chromium rails, pillars and a tufted oxblood bench.
	g.box(body,Vector3(-.74,1.625,.12),Vector3(3.34,.127,2.06),leather)
	for i in 10:
		var x = -.04 - .177*i
		g.box(body,Vector3(x,1.556,.11),Vector3(.174,.026,1.69),oxblood)
		g.rod(body,Vector3(x-.088,1.55,-.76),Vector3(x-.088,1.55,.98),.007,leather)
	g.box(body,Vector3(-.34,1.55,-.803),Vector3(2.76,.08,.16),leather)
	for y in [1.524,1.541]:
		g.rod(body,Vector3(-1.66,y,-.715),Vector3(.74,y,-.715),.006,chrome)
	g.box(body,Vector3(0,.22,0),Vector3(3,.2,1.8),g.ebony)
	for side in [-1,1]:
		var x = -.14+side*.654
		g.box(body,Vector3(x,.91,-.811),Vector3(.13,1.34,.183),leather)
		g.box(body,Vector3(x+.054*side,1.2,-.675),Vector3(.103,.65,.13),leather)
		g.rod(body,Vector3(x-.051*side,.34,-.712),Vector3(x-.051*side,1.55,-.712),.009,g.gold)
		g.rod(body,Vector3(x-.011*side,.34,-.708),Vector3(x-.011*side,1.55,-.708),.005,g.bronze)
		# Padded rounded corners at the top of the window.
		g.rod(body,Vector3(x,1.375,-.81),Vector3(x-.19*side,1.565,-.81),.048,leather)
	g.box(body,Vector3(.597,.83,0),Vector3(.3,1.22,1.66),leather)
	g.box(body,Vector3(.178,.412,0),Vector3(.86,.29,1.51),leather)
	for i in 14:
		var z = .718 - i*.11
		g.orb(body,Vector3(.416,.951,z),Vector3(.116,.49,.073),oxblood)
		g.orb(body,Vector3(.123,.532,z),Vector3(.39,.076,.073),oxblood)
		for y in [.87,1.11]:
			g.orb(body,Vector3(.313,y,z),Vector3(.014,.014,.014),g.bronze)
	# Privacy partition and champagne cabinet.
	var wall = g.group(body,Vector3(-1.22,0,0),"Partition")
	wall.rotation.y = PI*.5
	g.box(wall,Vector3(0,.6,-.074),Vector3(1.74,.8,.172),g.wood)
	g.box(wall,Vector3(0,1.234,-.08),Vector3(1.74,.56,.095),g.mat("1f1d36",.25,.16))
	for y in [.963,1.496]:
		g.box(wall,Vector3(0,y,.022),Vector3(1.7,.055,.07),leather)
		g.box(wall,Vector3(0,y-.03,.042),Vector3(1.7,.014,.022),chrome)
	for i in 11:
		var x = .37 + .04*i
		g.cyl(wall,Vector3(x,1.22,.039+.021*sin(i*2.4)),.032,.491,leather,1,10)
	g.box(wall,Vector3(.556,1.144,.089),Vector3(.406,.026,.02),g.bronze)
	g.box(wall,Vector3(.332,.655,.169),Vector3(.918,.09,.37),g.wood)
	g.box(wall,Vector3(.332,.693,.356),Vector3(.91,.012,.012),g.gold)
	for i in 2:
		var x = .171 + .407*i
		var r = .047 if i==0 else .083
		g.hoop(wall,Vector3(x,.705,.237),r+.012,.009,chrome)
		g.cyl(wall,Vector3(x,.762,.237),r,.116,g.mat("9b461f",.19,.22),1,10)
		g.hoop(wall,Vector3(x,.82,.237),r,.004,pearl)
		if i==1:
			g.cyl(wall,Vector3(x,.842,.237),r,.049,chrome,.34,10)
			g.cyl(wall,Vector3(x,.887,.237),.028,.055,g.bronze)
			g.orb(wall,Vector3(x,.931,.237),Vector3(.041,.04,.041),g.gold)
			for j in 12:
				var a = j*TAU/12
				g.cyl(wall,Vector3(x+.08*cos(a),.758,.237+.08*sin(a)),.006,.105,g.gold,1,6)
	g.box(body,Vector3(-.982,.879,-.796),Vector3(.445,1.352,.153),leather)
	# Coach light on the door jamb.
	var lamp = Vector3(-.876,1.338,-.679)
	g.box(body,lamp,Vector3(.107,.173,.043),g.bronze)
	g.box(body,lamp+Vector3.BACK*.024,Vector3(.072,.14,.029),pearl)
	for y in [-.055,0,.055]:
		g.box(body,lamp+Vector3(0,y,.042),Vector3(.088,.006,.008),g.gold)
	g.bulb(body,lamp+Vector3(.06,-.04,.174),"ffae62",.28,1.11)
	g.bulb(body,Vector3(.265,1.3,-.287),"ff9855",.38,1.26)
	cabin_light = g.bulb(body,Vector3(-.33,.927,-.302),"8cc5ff",.27,.98)

func _passenger_door():
	g.box(door,Vector3(.588,.532,0),Vector3(1.172,.63,.121),g.ebony)
	for x in [.016,1.159]:
		g.box(door,Vector3(x,1.167,0),Vector3(.035,.705,.065),chrome)
		g.box(door,Vector3(x,1.167,.033),Vector3(.02,.705,.017),g.ebony)
	g.box(door,Vector3(.588,1.493,0),Vector3(1.17,.035,.055),chrome)
	g.box(door,Vector3(.588,.523,.068),Vector3(1.116,.488,.06),leather)
	for i in 18:
		var x = .083 + i*.0593
		g.cyl(door,Vector3(x,.512,.093),.034,.396,oxblood,1,12)
	for v in [[.864,.031,.071,.141,leather],[.843,.009,.08,.134,chrome],[.793,.084,.075,.115,g.wood],[.756,.008,.113,.058,g.gold],[.739,.019,.107,.053,g.bronze]]:
		g.box(door,Vector3(.585,v[0],v[2]),Vector3(1.146,v[1],v[3]),v[4])
	g.box(door,Vector3(.699,.593,.17),Vector3(.667,.081,.156),leather)
	g.box(door,Vector3(.699,.567,.248),Vector3(.666,.013,.017),chrome)
	g.rod(door,Vector3(.36,.64,.223),Vector3(1.03,.64,.223),.031,oxblood)
	# Cut chrome latch, armrest grab rail, manual window crank and lock.
	g.box(door,Vector3(.652,.795,.136),Vector3(.333,.069,.021),g.bronze)
	g.box(door,Vector3(.652,.795,.15),Vector3(.309,.054,.018),g.ebony)
	g.rod(door,Vector3(.776,.794,.151),Vector3(.57,.804,.192),.015,chrome,1.21)
	for x in [.421,.927]:
		g.rod(door,Vector3(x,.678,.084),Vector3(x,.676,.199),.026,chrome)
	g.rod(door,Vector3(.413,.676,.197),Vector3(.935,.676,.197),.02,chrome)
	g.rod(door,Vector3(.449,.676,.197),Vector3(.899,.676,.197),.023,leather)
	var crank = Vector3(.212,.656,.155)
	g.rod(door,crank-Vector3.BACK*.064,crank,.041,chrome,.8)
	g.rod(door,crank,crank+Vector3(-.091,-.053,.023),.018,chrome,.7)
	g.orb(door,crank+Vector3(-.091,-.053,.03),Vector3.ONE*.027,g.ebony)
	g.cyl(door,Vector3(.986,.891,.089),.009,.068,chrome)
	g.cyl(door,Vector3(.986,.923,.089),.018,.026,g.ebony)

func _forecourt(hotel: Node3D):
	g.box(hotel,Vector3(0,-.09,3.61),Vector3(38,.16,14),g.mat("2d2437",.21,.27))
	# Burgundy runner, champagne edging, brass posts and hanging velvet ropes.
	var runner = g.tex("carpet",1.6,5.8,.09)
	runner.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	g.sheet(hotel,Vector3(0,.001,3.555),2.34,7.19,runner)
	for side in [-1,1]:
		for width in [1.075,1.136]:
			g.box(hotel,Vector3(width*side,.003,3.55),Vector3(.018,.006,7.12),g.gold)
		for width in [1.48,1.58,3.72]:
			g.box(hotel,Vector3(width*side,-.004,3.92),Vector3(.021,.011,7.94),g.bronze)
		for i in 4:
			var p = Vector3(1.248*side,0,.725 + i*1.646)
			g.cyl(hotel,p+Vector3.UP*.056,.165,.091,g.gold,.4)
			g.cyl(hotel,p+Vector3.UP*.48,.037,.778,g.gold,.84)
			g.cyl(hotel,p+Vector3.UP*.805,.055,.101,g.bronze)
			g.orb(hotel,p+Vector3.UP*.878,Vector3.ONE*.079,g.gold)
			g.hoop(hotel,p+Vector3.UP*.827,.056,.01,amber)
			if i==3: break
			var prev = p+Vector3.UP*.832
			for j in range(1,11):
				var f = j*.1
				var cur = p+Vector3(0,.832-1.04*f*(1-f),1.646*f)
				g.rod(hotel,prev,cur,.033,g.wine)
				prev = cur
		for i in 7:
			g.box(hotel,Vector3(side*1.885,.001,i+.53),Vector3(.158,.006,.088),amber)
		for x in [2.34,5.37,8.4]:
			_pillar(hotel,Vector3(side*x,0,1.04))
		_palm(hotel,Vector3(3.55*side,0,2.27))
		_palm(hotel,Vector3(6.92*side,0,2.04))
		var skyline = g.group(hotel,Vector3(14*side,5,3),"Boulevard")
		skyline.rotation.y = -side*PI/2.0
		g.sheet(skyline,Vector3.ZERO,32,14,g.tex("strip",1,1,1.6),true)
		g.bulb(hotel,Vector3(side*1.68,1.697,4.39),"fb762d",1.54,4.84).light_specular=.106
		g.bulb(hotel,Vector3(side*4.38,1.799,2.919),"34eaff",2.84,4.84)
	g.bulb(hotel,Vector3(0,2.17,1.88),"ffd68a",3.83,4.56).light_specular=.018
	g.bulb(hotel,Vector3(0,2.739,3.66),"ff7356",2.26,4.83).light_specular=.031

func _pillar(parent,p):
	var col = g.group(parent,p,"Fluted marble")
	g.box(col,Vector3.UP*.094,Vector3(.688,.188,.688),lacquer)
	g.cyl(col,Vector3.UP*1.486,.251,2.678,g.marble,.9,24)
	for j in 12:
		var a = j*TAU/12
		var offset = Vector3(sin(a),0,cos(a))
		g.rod(col,offset*.242+Vector3.UP*.359,offset*.217+Vector3.UP*2.461,.032,g.marble,1,8)
	for v in [[.207,.304,.052,g.gold],[.267,.283,.056,amber],[.363,.279,.14,g.gold],[2.425,.263,.095,g.gold],[2.526,.28,.111,amber],[2.604,.312,.1,g.gold],[2.722,.365,.14,g.marble]]:
		g.cyl(col,Vector3.UP*v[0],v[1],v[2],v[3])

func _palm(parent,p):
	var palm = g.group(parent,p,"Fan palm")
	g.cyl(palm,Vector3.UP*.33,.284,.654,lacquer,1.34,16)
	for y in [.059,.57,.64]:
		g.hoop(palm,Vector3.UP*y,.283+y*.157,.023,g.gold)
	g.rod(palm,Vector3.UP*.574,Vector3.UP*1.769,.124,g.bronze,.65,10)
	for j in 22:
		var a = j*2.4
		var reach = .86+.241*cos(a*4)
		var height = .34+.42*sin(a*3)
		var prev = Vector3.UP*1.69
		var leaf = g.mat(["285450","246454","135650"][j%3])
		for i in range(1,5):
			var f = i*.25
			var cur = Vector3(cos(a)*reach*f,1.69+height*f+.303*sin(PI*f),sin(a)*reach*f)
			var piece = g.rod(palm,prev,cur,.016,leaf,.3 if i==4 else 1.0,6)
			piece.scale.x *= 4.2
			prev = cur

func _lobby(hotel: Node3D):
	# Stepped hotel elevation, dark glass and reflected pools of window light.
	g.box(hotel,Vector3(0,8.2,-2.8),Vector3(22,10.8,4.64),g.mat("101528"))
	g.box(hotel,Vector3(0,3.04,.25),Vector3(19.41,.504,2.516),lacquer)
	for y in [2.833,3.112,3.266]:
		g.box(hotel,Vector3(0,y,.31),Vector3(19.51,.047,2.514),g.gold)
	g.box(hotel,Vector3(0,2.945,1.508),Vector3(19.32,.057,.033),amber)
	for i in range(-39,40):
		g.orb(hotel,Vector3(i*.243,2.766,1.414),Vector3(.036,.048,.036),pearl)
	for i in range(-9,10):
		g.box(hotel,Vector3(i,7.76,-.316),Vector3(.087,9.81,.397),g.bronze)
		if i==9: continue
		for j in 3:
			var p = Vector3(i+.5,3.943+j*1.582,-.429)
			g.box(hotel,p,Vector3(.786,1.064,.157),g.bronze)
			var pane = lacquer
			if (i*i+3*j*i+4*j)%7 > 2:
				pane = g.mat("ec904a",0,.6,.44) if (i+j)%3 else g.mat("246779",0,.4,.68)
			g.box(hotel,p+Vector3.BACK*.067,Vector3(.738,.989,.121),pane)
			g.box(hotel,p+Vector3.BACK*.147,Vector3(.039,.991,.039),g.bronze)
			g.box(hotel,p+Vector3(0,.228,.147),Vector3(.738,.037,.039),g.bronze)
	for side in [-1,1]:
		g.box(hotel,Vector3(5.364*side,1.42,-.214),Vector3(8.707,2.87,.336),g.mat("10252f",.12,.14))
		for i in 3:
			var wall = g.group(hotel,Vector3((3.835+3.03*i)*side,0,-.002),"Salon windows")
			g.sheet(wall,Vector3(0,1.496,0),2.84,2.29,g.tex("strip",1,1,.81),true)
			for y in [.227,.419,2.366,2.637]:
				g.box(wall,Vector3(0,y,.022),Vector3(3.04,.058,.085),g.gold)
			for j in range(-3,4):
				g.box(wall,Vector3(j*.451,1.479,.04),Vector3(.038,2.661,.06),g.gold)
		var trim = g.group(hotel,Vector3(1.666*side,1.404,.09),"Flaming torch")
		g.box(trim,Vector3.ZERO,Vector3(1.122,2.841,.158),g.wood)
		g.box(trim,Vector3(0,0,.08),Vector3(.99,2.792,.041),lacquer)
		for x in [-.49,-.429,.429,.49]:
			g.box(trim,Vector3(x,0,.118),Vector3(.023,2.769,.031),g.gold)
		g.rod(trim,Vector3(0,-.611,.15),Vector3(0,.233,.15),.023,g.gold,5)
		for i in range(-2,3):
			g.cyl(trim,Vector3(i*.072,.564,.161),.033,.901-abs(i)*.146,pearl,1,8)
		g.bulb(trim,Vector3(0,.588,.451),"ff9656",1.173,2.319)
		g.box(hotel,Vector3(1.078*side,1.382,0),Vector3(.092,2.765,.366),g.gold)
		g.box(hotel,Vector3(1.114*side,1.382,.196),Vector3(.022,2.765,.026),amber)
	# A glimpse into the bright vestibule while the doors part.
	g.sheet(hotel,Vector3(0,0,-3.9),10.01,7.799,g.marble)
	g.box(hotel,Vector3(0,2.89,-4.3),Vector3(11,.2,8.99),g.mat("bd8535"))
	g.box(hotel,Vector3(0,1.5,-7.205),Vector3(11,3.1,.251),g.mat("452030"))
	for side in [-1,1]:
		for z in [-1.88,-4.93]:
			_pillar(hotel,Vector3(1.957*side,0,z))
		g.box(hotel,Vector3(2.84*side,1.46,-3.477),Vector3(.17,2.939,6.941),g.wine)
		for i in 9:
			g.cyl(hotel,Vector3(side*(.104+i*.22),1.429,-6.976),.168,2.799,g.wine)
	for y in [2.693,2.543,2.393]:
		g.cyl(hotel,Vector3(0,y,-3.667),.817-(2.7-y),.157,pearl)
		g.hoop(hotel,Vector3(0,y-.069,-3.667),.817-(2.7-y),.02,g.gold)
	g.bulb(hotel,Vector3(0,1.889,-3.262),"ffdfac",5.98,6.66)
	g.bulb(hotel,Vector3(0,1.961,-5.846),"ff942e",1.66,3.09)
	g.sheet(hotel,Vector3(0,1.453,-6.744),3.006,.926,g.tex("sign",1,1,2),true)

func _front_door(side:int):
	var pivot = g.group(stage,Vector3(side*1.04,0,ENTRANCE_Z),"Swinging glass")
	gates.append(pivot)
	var gate = g.group(pivot,Vector3(-side*.518,1.382,0))
	g.box(gate,Vector3.ZERO,Vector3(1.03,2.757,.105),g.gold)
	g.box(gate,Vector3(0,.038,.06),Vector3(.932,2.552,.044),g.mat("13303c",.32,.145))
	for x in [-.404,.404]:
		g.box(gate,Vector3(x,.036,.084),Vector3(.019,2.423,.026),g.gold)
	for y in [-1.171,1.243]:
		g.box(gate,Vector3(0,y,.084),Vector3(.826,.019,.026),g.gold)
	for turn in [-1,1]:
		for width in [.68,.75,.831]:
			var center = Vector3(turn*.512,.061,.093)
			var prev = center - Vector3.UP*width
			for j in range(1,25):
				var a = PI*j/24
				var end = center-Vector3(turn*sin(a),cos(a),0)*width
				g.rod(gate,prev,end,.011,g.gold,1,8)
				prev = end
	# Semi-circular sunburst comes together when the doors meet.
	var origin = Vector3(-side*.502,.017,.104)
	for i in range(-7,8):
		var a = i*PI/16
		g.rod(gate,origin,origin+Vector3(side*cos(a),sin(a),0)*(.843 if i%2==0 else .57),.015,g.gold,.35)
	g.rod(gate,origin,origin+Vector3.BACK*.11,.027,g.gold)
	for y in [-.291,.298]:
		g.rod(gate,Vector3(-side*.336,y,.1),Vector3(-side*.336,y,.222),.034,g.bronze)
	g.cyl(gate,Vector3(-side*.336,0,.222),.033,.781,g.gold)
	g.batch(pivot)

func _marquee(hotel: Node3D):
	var sign = g.group(hotel,Vector3(0,3.576,1.537),"Casino Royale")
	for i in 6:
		marquee_lights.append(pearl.duplicate())
	# Stepped wings and illuminated trim, inspired by the 1960s Strip.
	g.box(sign,Vector3.ZERO,Vector3(4.142,1.504,.294),g.gold)
	g.box(sign,Vector3(0,0,.146),Vector3(4.046,1.405,.069),lacquer)
	g.box(sign,Vector3(0,0,.184),Vector3(3.934,1.286,.037),g.mat("071c26"))
	for side in [-1,1]:
		for i in range(4):
			var w = 1.312-.177*i
			var y = .384-.205*i
			g.box(sign,Vector3(side*(2.046+w*.5),y,0),Vector3(w,.176,.213),lacquer)
			g.box(sign,Vector3(side*(2.046+w*.5),y,.11),Vector3(w,.059,.059),aqua)
			g.box(sign,Vector3(side*(2.046+w*.5),y-.068,.119),Vector3(w,.033,.031),g.gold)
		for i in 12:
			g.orb(sign,Vector3(side*2.003,(i-5.5)*.112,.191),Vector3.ONE*.03,marquee_lights[i%6])
		for i in range(-15,16):
			g.orb(sign,Vector3(i*.127,side*.669,.191),Vector3.ONE*.03,marquee_lights[absi(i)%6])
		_burst(sign,Vector3(side*2.537,.04,.197))
		for i in 3:
			var x = side*(1.273+i*.143)
			g.rod(sign,Vector3(x,.348,.21),Vector3(x+side*.162,.348,.211),.015,g.gold)
	# Unshaded labels retain sharp edges from the rear seat.
	g.label3(sign,Vector3(.014,-.206,.216),"ROYALE",.775,"803111",2)
	g.label3(sign,Vector3(0,-.18,.232),"ROYALE",.775,"ffde83",0)
	g.label3(sign,Vector3(0,.347,.226),"C A S I N O",.356,"fff3de",0,false)
	g.bulb(sign,Vector3(0,.22,1.183),"ffab47",1.217,3.763).light_specular=.036

func _burst(parent,p):
	var star = g.group(parent,p,"Atomic star")
	for i in 16:
		var a = PI*i/8
		var extent = .818 if i%4==0 else (.543 if i%2==0 else .357)
		var pt = Vector3(sin(a)*.81,cos(a),0)*extent
		g.rod(star,Vector3.ZERO,pt,.046,amber,.05,6)
		g.orb(star,pt,Vector3.ONE*.038,pearl)
	g.hoop(star,Vector3.BACK*.043,.249,.022,g.gold).rotation.x = PI*.5
	g.orb(star,Vector3.BACK*.094,Vector3.ONE*.142,pearl)

func pose(cam: Camera3D, t: float, departing: bool) -> void:
	# The head dips past the sill, lifts to street level, then walks steadily.
	var s := clampf(t,0,DURATION) if departing else 0.0
	var turn := smoothstep(.18,1.62,s)
	var lean := smoothstep(.14,1.04,s)-smoothstep(1.19,1.94,s)
	var stand := smoothstep(1.18,1.958,s)
	var stride := maxf(s-1.69,0.0)
	var p := Vector3(0,1.114,0)
	p.x = -.138*lean
	p.y += -.119*lean + .55*stand
	# Match the end speed of the exit to the forward walking speed.
	var u := clampf((s-.53)/1.16,0.0,1.0)
	p.z = -1.448*smoothstep(0,1,u)-1.638*(1.16*u*u*(u-1.0)+stride)
	var yaw := .384*(1.0-turn)
	var pitch := .02 - .098*lean + .217*(smoothstep(1.52,2.44,s)-smoothstep(2.68,4.43,s))
	var roll := -.047*lean
	if !departing:
		idle_time = t
	var phase := idle_time + s
	var breath := 1.0-smoothstep(.0,.54,s)
	p.y += .0038*sin(1.44*phase)*breath
	yaw += .0037*sin(.612*phase)*breath
	pitch += .003*sin(1.27*phase)*breath
	# Running bulbs use six shared materials. No extra draw calls per light.
	for i in marquee_lights.size():
		var pulse := .5 + .5*cos(i*TAU/marquee_lights.size() - phase*5.58)
		marquee_lights[i].emission_energy_multiplier = .42 + 4.7*pow(pulse,3)
	cabin_light.light_energy = .27 + .042*cos(phase*2.79)
	door.rotation.y = 1.389*smoothstep(.06,1.117,s)
	for gate in gates:
		gate.rotation.y = -signf(gate.position.x)*1.522*smoothstep(4.578,5.713,s)
	cam.fov = 68.0+2.0*stand
	cam.global_transform = stage.global_transform*Transform3D(Basis.from_euler(Vector3(pitch,yaw,roll)),p)

