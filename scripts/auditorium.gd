extends RefCounted
const Plan=preload("res://scripts/cinema_floor.gd")
var velvet
var dark
var gold
var lamps
var wheels=[]
var interior=preload("res://scripts/palace_interior.gd").new()

func build(g,r,house):
	var hall=g.group(r,Vector3.ZERO,"Royale • stalls and balcony")
	velvet=g.mat("83152e",.04,.9,.096)
	dark=g.mat("120d19")
	gold=g.mat("a87339",.44,.34,.068)
	lamps=g.mat("ffab55",0,.5,.74)
	g.sheet(hall,Vector3(0,0,3.35),22,22.7,g.tex("carpet",13,14))
	g.sheet(hall,Vector3(0,.008,3.35),1.89,22.7,g.hospitality._plume(g,4,39))
	var plan=house.floorplan
	interior.build(g,r,hall,plan)
	for s in [-1,1]:
		g.box(hall,Vector3(s*10.9,3.75,3.35),Vector3(.24,7.5,22.7),velvet)
		plan.block(Vector2(10.92*s,3.35),Vector2(.48,11.68))
		g.box(hall,Vector3(s*7.56,1.67,7.52),Vector3(.24,3.35,10.62),velvet)
		g.box(hall,Vector3(s*8.98,1.7,2.22),Vector3(3.04,3.4,.24),velvet)
		g.box(hall,Vector3(s*.961,.013,3.35),Vector3(.034,.019,22.7),gold)
		for i in 21:
			g.box(hall,Vector3(s*.961,.024,14.25-i*.94),Vector3(.037,.011,.191),lamps)
		house.wash.append(g.bulb(hall,Vector3(3.1*s,3.18,-5.81),"ffe4bc",1.,8.6))
		g.bulb(hall,Vector3(4.52*s,2.56,4.23),"ff956a",1.02,4.4)
		g.bulb(hall,Vector3(2.79*s,2.48,.21),"ffb385",.79,4.89)
		for j in 4: row(g,r,hall,house,s,-1.46+j*1.92,0.)
		stairs(g,hall,s)
		# Separate the concessions foyer from the stalls, leaving a central passage.
		g.box(hall,Vector3(s*4.88,1.69,interior.DOOR_Z),Vector3(5.36,3.38,.19),g.wood)
		plan.block(Vector2(s*4.88,interior.DOOR_Z),Vector2(3.02,.43))
		for face in [-1,1]:
			var trim=g.group(hall,Vector3(0,0,interior.DOOR_Z))
			trim.rotation.y=PI if face<0 else 0.
			g.box(trim,Vector3(s*2.21,1.65,.123),Vector3(.12,3.3,.11),gold)
			g.box(trim,Vector3(s*2.147,1.65,.139),Vector3(.024,3.29,.05),lamps)
	for s in [-1,1]:
		row(g,r,hall,house,s,3.6,Plan.DECK)
		# Tier the rear bank so the bottom of the picture clears the rail and heads.
		for step in 4:
			var z=4.32+step*.21
			var height=.18*(step+1)
			g.box(hall,Vector3(s*3.7,Plan.DECK+height*.5,(6.03+z)*.5),Vector3(5.19,height,6.03-z),velvet)
			g.box(hall,Vector3(s*3.7,Plan.DECK+height-.019,z),Vector3(5.19,.032,.022),gold)
		row(g,r,hall,house,s,5.52,Plan.DECK+.72)
	var center=house.CENTER
	g.box(hall,center-Vector3.BACK*.17,Vector3(10.99,6.29,.18),gold)
	g.box(hall,center-Vector3.BACK*.072,Vector3(10.88,6.19,.129),g.ebony)
	for j in range(-13,14):
		g.orb(hall,Vector3(j*.396,7.18,-7.386),Vector3(.42,.376,.185),velvet)
	balcony(g,hall)
	lobby_lights(g,hall)
	projection_room(g,r,hall,plan)
	interior.console(g,r,hall,house.wash)
	g.batch(hall)
	var machine=preload("res://art/cinema/arc35.glb").instantiate()
	r.add_child(machine)
	machine.position=Vector3(-2.75,4.71,9.02)
	for id in ["Feed","Takeup"]:
		wheels.append(machine.find_child(id,true,false))
	g.zone_spot(r,"arc_lamp",Vector3(-2.75,5.22,9.39),"Use film projector",2.36)
	g.spot(r,Vector3(-2.75,5.17,8.21),Vector3(0,3.64,-7.5),"fff4cf",.53,17.,12.,false)
	g.bulb(r,Vector3(-2.13,5.87,9.85),"ffddab",1.58,3.2)

func row(g,r,hall,house,s,z,y):
	house.floorplan.block(Vector2(3.69*s,z),Vector2(2.77,.624),y>0)
	for i in 5:
		var x=(1.64+1.032*i)*s
		var chair=g.group(hall,Vector3(x,y,z),"Velvet stalls" if !y else "Balcony")
		house.seats.append(chair.global_position)
		chair.scale.y=.88
		chair.rotation.y=s*.025*i
		chair.add_child(preload("res://art/cinema/velvet.glb").instantiate())
		g.label3(chair,Vector3(0,1.078,.467),"%02d"%house.seats.size(),.062,"371320",0,false)
		g.zone_spot(r,"film",Vector3(x,y+1.,z),"Sit in the balcony" if y else "Sit and watch the show",1.71)
		g.box(chair,Vector3(0,.265,0),Vector3(.72,.48,.63),dark)
		g.box(chair,Vector3(0,1.08,.451),Vector3(.185,.08,.024),gold)
		for side in [-1,1]:
			g.box(chair,Vector3(.446*side,.48,.015),Vector3(.093,.553,.739),g.wood)
			g.box(chair,Vector3(.446*side,.697,-.352),Vector3(.091,.056,.022),lamps)

func stairs(g,hall,s):
	var x=9.16*s
	var steps=g.group(hall,Vector3(x,0,0),"Balcony stair")
	for j in 20:
		var z=Plan.TOE-.18-j*.36
		var h=(j+1)*.18
		g.box(steps,Vector3(0,h*.5,z),Vector3(3.2,h,.36),velvet)
		g.box(steps,Vector3(0,h-.018,z+.181),Vector3(3.18,.033,.02),gold)
		for side in [-1,1]:
			g.box(steps,Vector3(1.296*side,h+.006,z),Vector3(.049,.014,.33),lamps)
	for side in [-1,1]:
		for y in [.12,.92]:
			g.rod(steps,Vector3(side*1.49,y,Plan.TOE),Vector3(side*1.49,y+Plan.DECK,Plan.TOP),.045,gold)
		for j in 11:
			var p=Vector3(side*1.49,.36*j,Plan.TOE-.72*j)
			g.rod(steps,p,p+Vector3.UP*.94,.032,gold)
			g.orb(steps,p+Vector3.UP*.94,Vector3.ONE*.066,lamps)
	for j in 3:
		g.bulb(steps,Vector3(.85*s,1.83+j*1.21,11.9-j*2.4),"ffba73",.86,3.99)
	g.box(steps,Vector3(0,3.34,12.62),Vector3(3.29,.78,.12),gold)
	g.box(steps,Vector3(0,3.34,12.69),Vector3(3.2,.703,.05),dark)
	g.label3(steps,Vector3(0,3.468,12.727),"B A L C O N Y",.277,"ffd990")
	g.label3(steps,Vector3(0,3.167,12.727),"PROJECTION ROOM",.156,"ffdc9e",0,false)

func balcony(g,hall):
	g.box(hall,Vector3(0,3.42,8.45),Vector3(15.12,.34,12.5),dark)
	g.sheet(hall,Vector3(0,3.6,8.45),15.12,12.5,g.tex("carpet",9,8))
	g.sheet(hall,Vector3(0,3.61,5.14),1.84,5.87,g.hospitality._plume(g,3,11))
	g.box(hall,Vector3(0,3.62,2.23),Vector3(21.73,.72,.19),velvet)
	for y in [3.27,3.43,3.93,4.31]:
		g.rod(hall,Vector3(-10.75,y,2.113),Vector3(10.75,y,2.113),.037,lamps if y==3.43 else gold)
	for i in range(-14,15):
		g.cyl(hall,Vector3(i*.746,4.13,2.117),.022,.37,gold)
		g.box(hall,Vector3(i*.746,3.698,2.122),Vector3(.141,.141,.025),gold).rotation.z=PI/4
	for s in [-1,1]:
		g.box(hall,Vector3(9.16*s,3.42,3.9),Vector3(3.2,.36,3.4),velvet)
		for z in [3.31,6.69]:
			g.bulb(hall,Vector3(4.68*s,5.72,z),"ff9961",1.02,5.56)
		for j in 9:
			g.box(hall,Vector3(s*.911,3.626,2.6+j*.61),Vector3(.04,.019,.114),lamps)
		for y in [3.78,4.59]:
			g.rod(hall,Vector3(s*7.49,y,5.6),Vector3(s*7.49,y,14.6),.046,gold)
		for i in 13:
			g.cyl(hall,Vector3(s*7.49,4.09,5.6+i*.745),.031,1.02,gold)
		g.box(hall,Vector3(s*7.53,5.52,14.4),Vector3(6.67,3.81,.18),velvet)

func lobby_lights(g,hall):
	g.label3(hall,Vector3(0,2.952,14.479),"P R O M E N A D E",.237,"ffd990").rotation.y=PI
	g.box(hall,Vector3(0,2.951,14.549),Vector3(3.51,.44,.1),dark)
	g.label3(hall,Vector3(0,2.952,14.612),"BALCONY   •   SIDE STAIRS",.192,"ffe4a2")
	for s in [-1,1]:
		var guide=g.group(hall,Vector3(7.31*s,1.89,11.31),"Balcony directions")
		guide.rotation.y=-s*PI*.5
		g.box(guide,Vector3.ZERO,Vector3(2.73,.91,.06),gold)
		g.box(guide,Vector3.BACK*.041,Vector3(2.65,.83,.052),dark)
		g.label3(guide,Vector3(-.206*s,.146,.092),"BALCONY",.259,"ffdc90")
		g.label3(guide,Vector3(-.206*s,-.143,.092),"PROJECTION",.177,"ffeabb")
		for j in [-1,1]:
			g.box(guide,Vector3(s*.985,j*.069,.084),Vector3(.213,.045,.022),lamps).rotation.z=-j*s*PI*.25
		g.rod(hall,Vector3(s*7.36,.162,8.1),Vector3(s*7.36,.162,12.83),.028,lamps)
		g.rod(hall,Vector3(s*7.36,.162,12.83),Vector3(s*10.7,.162,12.83),.028,lamps)
		g.bulb(hall,Vector3(s*8.86,2.19,13.67),"ffba73",.81,3.6)
		for x in [2.37,5.89]:
			g.cyl(hall,Vector3(x*s,3.214,11.676),.393,.076,gold)
			g.cyl(hall,Vector3(x*s,3.156,11.676),.348,.042,lamps)
			g.bulb(hall,Vector3(x*s,2.76,11.676),"ffd6a1",.71,4.)
		var sign_x=4.84*s
		g.box(hall,Vector3(sign_x,2.61,14.46),Vector3(2.98,.62,.14),dark)
		var placard=g.group(hall,Vector3(sign_x,2.61,14.367))
		placard.rotation.y=PI
		g.label3(placard,Vector3.UP*.109,"BALCONY",.212,"ffe6a7")
		g.label3(placard,Vector3.DOWN*.126,"PROJECTION ROOM",.128,"ffc472")
		for j in [-1,1]:
			g.box(placard,Vector3(-s*1.21,j*.063,0),Vector3(.204,.036,.022),lamps).rotation.z=j*s*PI*.25

func projection_room(g,r,hall,plan):
	var booth=g.group(hall,Vector3(0,Plan.DECK,8.12),"Projection room")
	g.box(booth,Vector3(0,.46,0),Vector3(8.22,.92,.2),g.wood)
	g.box(booth,Vector3(0,3.02,0),Vector3(8.22,1.8,.2),g.wood)
	plan.block(Vector2(0,8.12),Vector2(4.43,.43),true)
	g.box(booth,Vector3(0,1.96,5.41),Vector3(8.23,3.95,.21),g.wood)
	plan.block(Vector2(0,13.53),Vector2(4.43,.46),true)
	for s in [-1,1]:
		for z in [.84,4.8]:
			g.box(booth,Vector3(4.1*s,1.94,z),Vector3(.22,3.88,1.68),g.wood)
			plan.block(Vector2(s*4.1,8.12+z),Vector2(.42,1.14),true)
		g.box(booth,Vector3(4.1*s,3.25,2.77),Vector3(.22,1.34,2.326),g.wood)
		var side=g.group(booth,Vector3(4.24*s,2.91,2.82))
		side.rotation.y=s*PI/2
		g.label3(side,Vector3.ZERO,"PROJECTION",.248,"ffdb98")
		for x in [1.98,4.05]: g.box(booth,Vector3(x*s,1.52,0),Vector3(.102,1.2,.22),gold)
		g.bulb(booth,Vector3(s*2.59,2.28,2.17),"ffd5a7",1.32,4.37)
		g.label3(booth,Vector3(s*2.63,2.52,-.126),"PROJECTION",.233,"ffca82").rotation.y=PI
		g.label3(booth,Vector3(s*5.6,1.74,6.127),"STAIRS",.29,"ffcb8c").rotation.y=PI
	for y in [.92,2.12]: g.box(booth,Vector3(0,y,0),Vector3(8.23,.065,.3),gold)
	g.label3(booth,Vector3(0,2.539,.121),"P R O J E C T I O N    R O O M",.242,"ffdd96")
	g.box(booth,Vector3(0,.52,.812),Vector3(7.12,1.04,1.14),dark)
	g.box(booth,Vector3(0,1.061,.81),Vector3(7.24,.095,1.16),gold)
	plan.block(Vector2(0,8.99),Vector2(3.89,.955),true)
	for i in 3:
		var x=(i-1)*1.455
		var control=g.group(booth,Vector3(x,1.199,1.19))
		control.rotation.x=-.29
		g.box(control,Vector3.ZERO,Vector3(1.374,.317,.31),g.ebony)
		g.label3(control,Vector3(0,.046,.166),["GRAND PRIX","YouTube","Moon Cheese"][i],.141,"ffeca9")
		g.box(control,Vector3(0,-.092,.164),Vector3(1.215,.023,.018),g.teal if i==1 else lamps)
		g.zone_spot(r,["prix","projector","moon"][i],Vector3(x,4.91,9.51),["Play Grand Prix","Open YouTube controls","Play Moon Cheese"][i],2.12)


