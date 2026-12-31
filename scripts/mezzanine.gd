extends RefCounted

const FLOORS=["foyer","gallery","suite","roof","cinema"]
const ROOMS=["lanes","arcade","sports"]
const VIEWS=["bowl","gallery_game","tickets","putt"]
var elevator=preload("res://scripts/elevator.gd").new()
var bowl=preload("res://scripts/tenpin.gd").new()
var midway=preload("res://scripts/marksman.gd").new()
var book=preload("res://scripts/sportsbook.gd").new()
var network=preload("res://scripts/club_party.gd").new()

func build(g):
	concourse(g)
	var r=g.roots.lanes
	interior(g,r,8.,13.,"481730","40d4cd")
	bowl.build(g,r)
	r=g.roots.arcade
	interior(g,r,7.,8.,"153839","ff6251")
	midway.build(g,r)
	r=g.roots.sports
	interior(g,r,9.,8.,"28363a","fdb649")
	book.build(g,r)



func placard(g,r,p,w,title,fs):
	g.box(r,p,Vector3(w,fs*1.95,.11),g.gold)
	g.box(r,p+Vector3.BACK*.062,Vector3(w-.056,fs*1.95-.056,.04),g.ebony)
	g.label3(r,p+Vector3.BACK*.098,title,fs,"ffe09b")

func interior(g,r,x,z,wall,glow):
	g.zone_bounds(r,Vector2(x-.55,z-.65))
	g.sheet(r,Vector3.ZERO,x*2,z*2,g.tex("carpet",x*.54,z*.54))
	g.box(r,Vector3(0,5.52,0),Vector3(x*2,.22,z*2),g.ebony)
	for s in [-1,1]:
		for j in 2:
			var w=g.group(r,Vector3(0,0,z*s) if !j else Vector3(x*s,0,0))
			w.rotation.y=(0 if s<0 else PI) if !j else -s*PI*.5
			var l=x if !j else z
			g.box(w,Vector3(0,2.72,-.106),Vector3(2*l,5.52,.211),g.mat(wall))
			for v in [[.58,1.16,g.wood],[.14,.044,g.gold],[1.16,.075,g.gold],[4.87,.3,g.wood],[5.07,.046,g.mat(glow,0,.3,2.25)]]:
				g.box(w,Vector3(0,v[0],.038),Vector3(2*l,v[1],.115),v[2])
			for m in range(-int(l)+1,int(l),2):
				g.box(w,Vector3(m,3.,.046),Vector3(.026,3.6,.037),g.bronze)
		for i in range(-int(z)+2,int(z),4):
			var pos=Vector3(s*x*.55,5.27,i)
			g.box(r,pos,Vector3(3.32,.14,.56),g.gold)
			g.box(r,pos-Vector3.UP*.081,Vector3(3.22,.06,.44),g.opal)
			g.bulb(r,pos-Vector3.UP*.58,"ffdab8",1.39,8.).light_specular=.18
	var door=g.group(r,Vector3(0,0,z))
	door.rotation.y=PI
	for s in [-1,1]:
		g.box(door,Vector3(.71*s,1.54,.17),Vector3(1.4,3.08,.21),g.gold)
		g.box(door,Vector3(.71*s,1.54,.29),Vector3(1.29,2.98,.061),g.wood)
		g.box(door,Vector3(.19*s,1.31,.396),Vector3(.056,.62,.13),g.gold)
	placard(g,door,Vector3(0,3.36,.19),3.05,"LEVEL   II",.32)
	g.zone_spot(r,"gallery",Vector3(0,1.6,z-.52),"Return to Level II",3.03)

func concourse(g):
	var r=g.roots.gallery
	var palace=preload("res://scripts/foyer.gd").new()
	g.zone_bounds(r,Vector2(9.38,6.34))
	g.sheet(r,Vector3.ZERO,20,14,g.tex("stone",5,4,.076))
	g.sheet(r,Vector3.UP*.009,11.,11.,g.tex("foyer_floor",1,1,.135))
	g.box(r,Vector3.UP*5.94,Vector3(20,.16,14),g.wood)
	for s in [-1,1]:
		palace.wall(g,r,Vector3(0,0,s*7.),PI if s>0 else 0.,20.)
		var side=palace.wall(g,r,Vector3(s*10.,0,0),-s*PI/2,14.,0. if s>0 else INF)
		for j in [-1,1]:
			palace.window(g,side,j*4.68,3.45)
			palace.pillar(g,r,Vector2(s*3.26,j*4.42))
		if s>0:
			palace.portal(g,side,0,"suite","ELEVATOR",1)
			g.zone_spot(r,"lift",Vector3(9.42,1.56,0),"Call the elevator",3.05)
		else:
			palace.portal(g,side,0,"library","LIBRARY")
			g.zone_spot(r,"library",Vector3(-9.42,1.56,0),"Enter the Royale Library",3.18)
	var back=g.group(r,Vector3(0,0,7.))
	back.rotation.y=PI
	palace.window(g,back,0.,6.9)
	palace.bench(g,back)
	g.zone_obstacle(r,Vector2(0,6.16),Vector2(2.08,1.02))
	placard(g,back,Vector3(0,3.78,.23),4.18,"LEVEL II    •    SPORTS CLUB",.24)
	for i in 3:
		var door=g.group(r,Vector3((i-1)*6.41,0,-7))
		palace.portal(g,door,0,ROOMS[i],["BOWLING","RANGE","SPORTSBOOK"][i])
		g.zone_spot(r,ROOMS[i],Vector3(door.position.x,1.54,-6.43),["Enter ten-pin bowling","Enter shooting range","Enter sportsbook"][i],3.28)
	for i in 3:
		g.hoop(r,Vector3.UP*(5.62-i*.25),3.25-i*.42,.089,g.gold)
		g.hoop(r,Vector3.UP*(5.55-i*.25),3.24-i*.42,.048,g.neon)
	for i in 24:
		var pos=Vector3(sin(i*TAU/24),0,cos(i*TAU/24))*2.4
		g.cyl(r,pos+Vector3.UP*4.94,.064,.79,g.opal)
		g.orb(r,pos+Vector3.UP*4.51,Vector3.ONE*.092,g.gold)
	g.bulb(r,Vector3.UP*4.17,"ffe5b7",3.,11)
	g.batch(r)

func arrive(g,previous):
	if g.zone=="gallery":
		if previous=="library":
			g.walk=g.roots.gallery.to_global(Vector3(-7.21,1.72,0))
			g.yaw=-PI/2
		elif previous in ROOMS:
			g.walk=g.roots.gallery.to_global(Vector3((ROOMS.find(previous)-1)*6.41,1.72,-4.02))
			g.yaw=PI
		else:
			g.walk=g.roots.gallery.to_global(Vector3(7.24,1.72,0))
			g.yaw=1.02
	elif g.zone=="cinema":
		g.yaw=g.roots.cinema.rotation.y+.46
	elif g.zone=="foyer" and previous in ["gallery","roof","cinema"]:
		g.walk=g.roots.foyer.to_global(Vector3(6.92,1.72,-6.11))
		g.yaw=-.85

func view(g):
	match g.seat:
		"putt": g.rooftop.putt.view(g)
		"bowl": bowl.view(g)
		"gallery_game": midway.view(g)
		"tickets": book.view(g)
	if g.party.online and g.seat in network.duel.SEATS: network.duel.view(g)

func tick(g,dt):
	elevator.tick(g,dt)
	if g.zone=="roof": g.rooftop.tick(g,dt)
	if g.party.online and !network.duel.practice: return
	if g.seat=="bowl": bowl.tick(g,dt)
	if g.seat=="gallery_game": midway.tick(g,dt)
	if g.seat=="tickets": book.tick(g,dt)

func draw(h):
	if h.game.seat=="putt" and !h.game.party.online:
		h.game.rooftop.putt.draw(h)
		return
	if h.game.party.online and h.game.seat!="lift":
		network.draw(h)
		return
	match h.game.seat:
		"bowl": bowl.draw(h)
		"gallery_game": midway.draw(h)
		"tickets": book.draw(h)

func action(g,id):
	if id=="leave":
		g.leave()
		return
	if g.seat=="putt" and !g.party.online:
		g.rooftop.putt.action(g,id)
		return
	if g.party.online and g.seat!="lift":
		if g.seat=="tickets": network.tote.action(g,id)
		else: network.duel.action(g,id)
		return
	match g.seat:
		"bowl": bowl.action(g,id)
		"gallery_game": midway.action(g,id)
		"tickets": book.action(g,id)

func input(g,e):
	if e is InputEventKey and e.pressed and !e.echo:
		var k=e.keycode
		if k in [KEY_ESCAPE,KEY_F11,KEY_M,KEY_V,KEY_N]: return false
		if k==KEY_E:
			action(g,"leave")
			return true
		elif k in [KEY_ENTER,KEY_SPACE,KEY_KP_ENTER] and g.seat not in ["bowl","putt"]: action(g,"go")
		elif (g.seat=="tickets" or (g.party.online and g.seat in network.duel.SEATS)) and k in [KEY_MINUS,KEY_EQUAL,KEY_PLUS]: action(g,"minus" if k==KEY_MINUS else "plus")
	if e is InputEventMouseMotion: g.hud.cursor=e.position
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT and g.hud.click(e.position): return true
		if g.seat=="tickets" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			action(g,"plus" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "minus")
	if !g.transitioning:
		if g.party.online and g.seat in network.duel.SEATS:
			network.duel.input(g,e)
			return true
		if g.seat=="putt": g.rooftop.putt.input(g,e)
		if g.seat=="bowl": bowl.input(g,e)
		if g.seat=="gallery_game": midway.input(g,e)
	return true

func leave(g):
	if g.seat=="putt" and !g.party.online:
		g.rooftop.putt.cancel()
		return true
	if g.party.online:
		if g.seat in network.duel.SEATS: return network.duel.leave(g,network.duel.SEATS.find(g.seat))
		if g.seat=="tickets" and network.tote.pending and !g.party.closing: return false
		return true
	if g.seat=="tickets": book.close(g)
	if g.seat=="gallery_game": midway.cancel()
	if g.seat=="bowl": bowl.close(g)
	return true
