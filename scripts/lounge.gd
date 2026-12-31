extends RefCounted
const Pool=preload("res://scripts/billiards.gd")
const Darts=preload("res://scripts/darts.gd")
var pools=[]
var boards=[]
var couches=[]
var aquarium=preload("res://scripts/aquarium.gd").new()
var recline=Vector2.ZERO
var rng=RandomNumberGenerator.new()
var current
var bar
var mixer=preload("res://scripts/hospitality.gd").new()
var duels=preload("res://scripts/duels.gd").new()
var games=preload("res://scripts/lounge_party.gd").new()

func build(g,root):
	rng.seed=1966
	g.zone_bounds(root,Vector2(9.03,7.64))
	var hall=g.group(root,Vector3.ZERO,"The Green Room")
	var dark=g.mat("132023")
	var trim=g.mat("c59b56",.51,.29,.1)
	g.sheet(hall,Vector3.ZERO,20,17,preload("res://scripts/gallery_details.gd").carpet(true))
	g.box(hall,Vector3(0,4.9,0),Vector3(20,.2,17),g.mat("2b151c"))
	for s in [-1,1]:
		for x in [.99,1.09,5.95,6.06,9.41]:
			g.box(hall,Vector3(s*x,4.771,0),Vector3(.052,.075,17),trim)
		for z in [2.41,2.52,7.99]:
			g.box(hall,Vector3(0,4.764,z*s),Vector3(20,.072,.055),trim)
		var wall=g.group(hall,Vector3(s*10,0,0))
		wall.rotation.y=-s*PI/2
		var sign_x=-s*4.01
		wall_unit(g,wall,17)
		bottles(g,wall,0.,16.72,sign_x)
		for z in ([.16,4.61] if s<0 else [.16]):
			var c=g.group(hall,Vector3(s*8.71,0,z),"Velvet sofa")
			c.rotation.y=-s*PI/2
			g.hospitality._banquette(g,c,Vector3.ZERO,0,g.wine)
			couches.append(c)
			g.zone_obstacle(root,Vector2(s*8.71,z),Vector2(.81,1.53))
			g.zone_obstacle(root,Vector2(s*7.37,z),Vector2(.84,.84))
			g.zone_spot(root,"sofa",Vector3(s*8.29,1,z),"Sit on the couch",3.04)
			g.hospitality._pendant(g,hall,Vector3(s*7.36,3.09,z),g.neon)
			g.bulb(hall,Vector3(s*7.26,2.48,z),"ffc177",1.76,4.89)
		var alcove=g.group(hall,Vector3(5.62*s,0,-6.86))
		alcove.rotation.y=-s*.39
		g.hospitality._banquette(g,alcove,Vector3.ZERO,0,g.mat("13675b"))
		couches.append(alcove)
		g.zone_obstacle(root,Vector2(s*5.62,-6.86),Vector2(1.63,1.09))
		g.zone_obstacle(root,Vector2(s*5.11,-5.62),Vector2(.8,.8))
		g.zone_spot(root,"sofa",Vector3(5.48*s,1,-6.5),"Sit by the window",3.11)
		g.bulb(hall,Vector3(s*5.57,2.08,-5.71),"ffb187",1.86,4.22)
		var pos=Vector3(3.56*s,0,.56)
		var pool=Pool.new()
		pool.build(g,root,pos,pools.size())
		g.zone_obstacle(root,Vector2(pos.x,pos.z),Vector2(1.91,1.17))
		for i in [-1,0,1]: g.zone_spot(root,"pool"+str(pools.size()),pos+Vector3(i*1.13,1,0),"Play billiards",2.53)
		pools.append(pool)
		var board=Darts.new()
		var target=Vector3(s*9.32,1.73,-4.01)
		board.build(g,root,target,-s*PI/2)
		g.zone_spot(root,"darts"+str(boards.size()),target,"Play darts",3.94)
		g.zone_obstacle(root,Vector2(s*9.44,-4.01),Vector2(.54,1.31))
		boards.append(board)
	var door=g.group(hall,Vector3(0,0,8.51))
	door.rotation.y=PI
	for s in [-1,1]:
		wall_unit(g,g.group(door,Vector3(5.7925*s,0,0)),8.415)
		bottles(g,door,6.25*s,7.34,4.15*s)
	g.box(door,Vector3(0,3.94,-.12),Vector3(3.17,1.88,.24),g.wood)
	var atm=Vector3(4.15,0,7.53)
	g.atms.coin=g.machine(hall,atm)
	g.atms.coin.rotation.y=PI
	g.zone_spot(root,"atm",atm+Vector3.UP*1.5,"Use the ATM",2.68)
	var tank=Vector3(-4.15,0,7.64)
	aquarium.build(g,root,tank)
	g.zone_obstacle(root,Vector2(tank.x,tank.z),Vector2(1.63,.76))
	# Brass mullions frame the same three-dimensional skyline seen from the suite.
	g.box(hall,Vector3(0,-.125,0),Vector3(20,.235,17),dark)
	g.sheet(hall,Vector3(0,2.32,-8.53),20,3.45,g.skyline.vista,true)
	g.box(hall,Vector3(0,.32,-8.47),Vector3(20,.64,.21),g.wood)
	for y in [.09,.62,.704,3.98,4.11,4.56]:
		g.box(hall,Vector3(0,y,-8.33),Vector3(20,.06,.31),trim if y!=4.11 else g.neon)
	g.box(hall,Vector3(0,4.45,-8.51),Vector3(20,.9,.16),dark)
	for i in range(-8,9):
		g.box(hall,Vector3(i*1.24,2.32,-8.41),Vector3(.062,3.43,.095),trim)
		if i%4==0 and i!=0:
			for j in range(-3,4):
				g.cyl(hall,Vector3(i*1.24+.124*j,2.39,-8.18+.061*sin(j*2)),.122,4.52,g.wine,1.,10)
			g.box(hall,Vector3(i*1.24,1.46,-8.06),Vector3(.966,.068,.16),trim)
	var marquee=g.group(hall,Vector3(0,3.18,-7.96))
	for s in [-1,1]: g.cyl(marquee,Vector3(1.86*s,.91,0),.022,1.54,g.gold)
	g.box(marquee,Vector3.ZERO,Vector3(5.09,1.08,.15),trim)
	g.box(marquee,Vector3(0,0,.055),Vector3(5.02,1.008,.078),dark)
	g.label3(marquee,Vector3(0,.115,.111),"THE GREEN ROOM",.411,"ffe59f")
	g.label3(marquee,Vector3(0,-.257,.117),"B I L L I A R D S     •     D A R T S",.154,"87ffe1")
	for s in [-1,1]:
		g.starburst(marquee,Vector3(2.24*s,0,.115)).scale=Vector3.ONE*.47
		g.bulb(marquee,Vector3(s*1.9,-.32,.66),"ffc889",.7,2.38)
	for z in [-4.14,4.44]:
		g.hoop(hall,Vector3(0,4.69,z),1.49,.03,g.neon)
		g.hoop(hall,Vector3(0,4.69,z),1.58,.048,g.gold)
		g.bulb(hall,Vector3(0,3.67,z),"ffbc8c",2.91,7.2)
	g.gallery_details.green_room(g,hall)
	g.batch(hall)
	build_bar(g,root)

func build_bar(g,root):
	bar=g.group(root,Vector3(5.,0,4.33),"The Break")
	bar.rotation.y=-PI/2
	var r=g.group(bar,Vector3(0,0,-3.1))
	g.zone_obstacle(root,Vector2(8.76,4.33),Vector2(1.49,2.43))
	for x in [-1.53,0,1.53]:
		g.zone_spot(root,"order",bar.transform*Vector3(x,1.34,-2.62),"Drinks   •   The Break",2.34)
	var green=g.mat("104435",.14,.37,.12)
	g.box(r,Vector3(0,.55,0),Vector3(4.37,1.09,.78),g.wood)
	for i in range(-26,27):
		g.cyl(r,Vector3(i*.081,.54,.395),.042,.97,g.bronze if i%6==0 else green,1,10)
	for y in [.12,.936,1.01]:
		g.box(r,Vector3(0,y,.45),Vector3(4.41,.036,.05),g.gold if y!=.936 else g.neon)
	g.box(r,Vector3(0,1.07,0),Vector3(4.48,.09,1.),g.ebony)
	g.rod(r,Vector3(-2.12,.23,.628),Vector3(2.12,.23,.628),.026,g.gold)
	g.cyl(r,Vector3(0,1.125,.15),.143,.02,g.silk)
	g.hoop(r,Vector3(0,1.135,.15),.123,.005,g.gold)
	for side in [-1,1]:
		for j in 4: g.hospitality._bottle(g,r,Vector3(side*(1.23+j*.183),1.116,-.156),j+7,rng)
		for j in [1.,2.]: g.rod(r,Vector3(j*side,.23,.4),Vector3(j*side,.23,.628),.026,g.gold)
		g.hospitality._pendant(g,r,Vector3(side*1.53,2.89,.076),g.neon)
		g.bulb(r,Vector3(side*1.16,2.29,.55),"ffcb89",1.24,3.79)
	g.box(r,Vector3(0,3.09,-1.21),Vector3(4.28,.91,.14),g.gold)
	g.box(r,Vector3(0,3.09,-1.127),Vector3(4.21,.84,.065),green)
	g.label3(r,Vector3(0,3.176,-1.076),"THE BREAK",.379,"ffdf98")
	g.label3(r,Vector3(0,2.862,-1.075),"C O C K T A I L S    •    O N    T H E    H O U S E",.095,"bdfff1")
	for side in [-1,1]: g.starburst(r,Vector3(side*1.68,3.09,-1.05)).scale=Vector3.ONE*.45
	g.batch(r)
	mixer._mixologist(g,bar,"LOU")

func wall_unit(g,wall,width):
	g.box(wall,Vector3(0,2.42,-.12),Vector3(width,4.92,.24),g.wood)
	for y in [.14,.84,3.72,4.27,4.47,4.62]:
		g.box(wall,Vector3(0,y,.147),Vector3(width,.08,.37),g.neon if y==4.47 else g.gold)
	g.sheet(wall,Vector3(0,3.997,.076),width,.444,g.tex("greek",8,1,.13),true)

func bottles(g,wall,center,width,gap):
	var unit=width/roundi(width/1.34)
	for i in roundi(width/unit):
		var x=center-width/2+unit*(i+.5)
		if absf(x-gap)<1.38: continue
		g.box(wall,Vector3(x,2.21,.028),Vector3(unit,2.83,.1),g.mat("11423e",.1,.26,.27))
		for s in [-1,1]:
			g.box(wall,Vector3(x+s*unit*.485,2.22,.26),Vector3(.047,2.87,.435),g.bronze)
		for j in 6:
			var y=.895+.55*j
			g.box(wall,Vector3(x,y,.269),Vector3(unit,.056,.39),g.wood)
			g.box(wall,Vector3(x,y,.464),Vector3(unit,.025,.015),g.gold)
			if j==5: break
			g.box(wall,Vector3(x,y+.059,.117),Vector3(unit*.942,.072,.036),g.mat("ffb461",0,.21,1.32))
			for k in 6:
				g.hospitality._bottle(g,wall,Vector3(x+(k-2.5)*unit*.15,y+.031,.293),rng.randi_range(0,23),rng)

func closest(p):
	var best=couches[0]
	for c in couches:
		if c.global_position.distance_squared_to(p)<best.global_position.distance_squared_to(p): best=c
	return best

func uses(seat):
	return seat in ["sofa","pool0","pool1","darts0","darts1","darts2"]

func cancel():
	if current: current.cancel()

func reset():
	games.clear()
	duels.reset()
	for board in boards: board.best=0
	for item in pools+boards: item.reset()
	current=null

func view(g):
	duels.clear_call()
	if g.seat=="sofa":
		current=null
		var c=g.rooftop.chair_at(g.walk,g.yaw) if g.zone=="roof" else closest(g.walk)
		if g.zone=="bar": c=g.hospitality.vesper.closest(g.walk)
		if g.zone=="casino": c=g.gallery_details.closest(g.walk)
		if g.zone=="library": c=g.library.seat_at(g.walk,g.yaw)
		if g.zone=="cinema": c=g.cinema.palace.shops.closest_seat(g.walk)
		g.aim_pos=c.to_global(Vector3(0,1.236,.141))
		g.aim_rot=Vector3(-.097,c.global_rotation.y+PI,0)
		g.aim_fov=69
		recline=Vector2.ZERO
	else:
		current=(pools if g.seat.begins_with("pool") else boards)[int(g.seat.right(1))]
		current.view(g)

func look(g,motion):
	recline.x=clampf(recline.x-motion.x,-1.83,1.83)
	recline.y=clampf(recline.y-motion.y,-1.17,1.)
	g.cam.rotation=g.aim_rot+Vector3(recline.y,recline.x,0)

func input(g,e):
	if !current or g.transitioning: return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if e.pressed:
			for button in g.hud.buttons:
				if button[0].has_point(e.position): return false
		g.hud.cursor=e.position
		if !duels.click(g,current,e.position,e.pressed): current.click(g,e.position,e.pressed)
		return true
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT:
		cancel()
		duels.clear_call()
	return false

func tick(g,dt):
	aquarium.tick(g.clock)
	if !g.party.online:
		games.tick(g,dt)
		duels.tick(g,dt)

func restart(g):
	if current and !g.transitioning:
		if (current.rolling if g.seat.begins_with("pool") else current.flight>0): return
		games.play(g)
		g.sfx("tap",-12)

func draw(h):
	h.anchor(0,0,true)
	if !current:
		h.plate(493,733,454,48)
		h.type_at(493,757,454,"B   Read a book    •    Mouse   Look    •    E   Stand" if h.game.zone=="library" else "Mouse   Look around      •      E   Stand up",18,h.IVORY,h.bold)
	else:
		h.button(28,108,208,42,"E    Step away","leave",false,true,h.PANEL,17)
		current.draw(h)
