extends "res://dev/level_check.gd"

func mouse(pt,down,btn=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.position=pt
	e.button_index=btn
	e.pressed=down
	g._input(e)

func putt(p,to,sink):
	var dest=p.pixel(g,to)
	var dist=p.pos.distance_to(to)+(.24 if sink else 0.)
	var duration=(sqrt(2.*p.DRAG*dist)-.49)/6.12/.76
	mouse(dest,true)
	assert(p.charging)
	for j in floori(duration*60.): g._process(1./60.)
	g._process(fmod(duration,1./60.))
	mouse(dest,false)
	assert(p.swing>0)
	tick(4.2)
	print("Putt ",p.hole+1,"   ",p.pos,"   Cup ",p.sunk)
	assert(p.sunk==sink)
	if !sink: assert(p.pos.distance_to(to)<.06)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	face(7.4,-6.39,-PI/4,"suite")
	tap(KEY_4)
	tick(1.)
	assert(g.zone=="roof" and g.seat=="floor")
	var r=g.rooftop
	var p=r.putt
	var energy=r.fire.light.light_energy
	var drop=r.drops[0].position
	walk(3.9)
	assert(g.walk.z>.47 and g.walk.z<.52 and drop!=r.drops[0].position and r.fire.light.light_energy!=energy)
	assert(r.chairs.size()==6)
	for c in r.chairs:
		var at=c.position
		var angle=atan2(-at.x,-1.1-at.z)
		if c.name.begins_with("Velvet"): angle-=.87
		var pt=at+Vector3(sin(angle),0,cos(angle))*1.76
		face(pt.x,pt.z,angle,"sofa")
		assert(g.seat=="sofa" and g.cam.position.distance_to(c.global_position)<1.4,str([at,pt,g.walk,g.cam.position,c.global_position]))
		tap(KEY_E)
		tick(.66)
	print("Rooftop arrival, hearth collision, moving fountain and six seats passed")
	face(-8.89,-3.34,0.,"order")
	for i in 4:
		tap(KEY_1+i)
		tick(2.43)
		assert(g.service.stage=="served" and g.service.glass.get_parent()==r.bar)
	tap(KEY_E)
	tick(.87)
	assert(g.service.in_hand() and g.service.index==3)
	print("Nectar bar, four pours and carry-away drink passed")
	face(8.91,6.06,0.,"putt")
	assert(g.seat=="putt")
	mouse(Vector2(968,451),true)
	tick(.42)
	mouse(Vector2(968,451),true,MOUSE_BUTTON_RIGHT)
	mouse(Vector2(968,451),false)
	assert(!p.charging and !p.total())
	putt(p,p.HOLES[0],true)
	tap(KEY_SPACE)
	putt(p,Vector2(-.7,-1.75),false)
	putt(p,p.HOLES[1],true)
	tap(KEY_SPACE)
	putt(p,Vector2(-2.75,1.04),false)
	putt(p,Vector2(.3,-.48),false)
	putt(p,Vector2(2.85,-.6),false)
	putt(p,p.HOLES[2],true)
	assert(p.best==7 and p.total()==7)
	tap(KEY_R)
	assert(p.hole==0 and p.idle() and p.total()==0)
	tap(KEY_E)
	tick(.81)
	face(0,8.6,PI,"lift")
	tap(KEY_2)
	tick(1.)
	assert(g.zone=="gallery" and g.service.in_hand())
	face(7.94,0,-PI/2,"lift")
	tap(KEY_4)
	tick(1.)
	assert(g.zone=="roof")
	face(0,8.6,PI,"lift")
	tap(KEY_3)
	tick(1.)
	assert(g.zone=="suite")
	face(0,5.88,PI,"foyer")
	tap(KEY_4)
	tick(1.)
	assert(g.zone=="roof")
	face(0,8.6,PI,"lift")
	tap(KEY_1)
	tick(1.)
	assert(g.zone=="foyer")
	print("PELIDES PASSED • all lift routes, full three-hole scorecard, cancel, replay and carrying a drink")
	quit()
