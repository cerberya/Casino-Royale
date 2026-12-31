extends SceneTree
var g

func _initialize():
	run.call_deferred()

func key(k,on=true):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=on
	g._input(ev)

func tap(k):
	key(k)
	key(k,false)

func tick(seconds):
	for i in ceili(seconds*60): g._process(1./60.)

func click(p,down=true,button=MOUSE_BUTTON_LEFT):
	var ev=InputEventMouseButton.new()
	ev.pressed=down
	ev.position=p
	ev.button_index=button
	g._input(ev)

func at_table(seat,local_point,angle):
	g.walk=g.roots.coin.to_global(local_point)
	g.yaw=angle
	g.nearest()
	assert(g.focus==seat,"Got "+g.focus+" for "+seat)
	tap(KEY_E)
	tick(.6)
	assert(g.seat==seat)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("coin")
	var l=g.lounge
	assert(l.couches.size()==5 and l.aquarium.fish.size()==9)
	var fish=l.aquarium.fish[0][0]
	var old=fish.position
	tick(.8)
	assert(fish.position.distance_to(old)>.08)
	for c in l.couches:
		var loc=g.roots.coin.to_local(c.to_global(Vector3(0,1.72,2.46)))
		at_table("sofa",loc,c.global_rotation.y)
		assert(g.cam.position.distance_to(c.global_position)<1.4)
		var rot=g.cam.rotation
		l.look(g,Vector2(.2,-.1))
		assert(g.cam.rotation.distance_to(rot)>.1)
		tap(KEY_E)
		tick(.6)
		assert(g.walk.distance_to(g.roots.coin.to_global(loc))<.02)
	at_table("order",Vector3(6.25,1.72,4.33),-PI/2)
	tap(KEY_1)
	tick(2.6)
	assert(g.service.stage=="served" and g.service.glass.get_parent()==l.bar)
	tap(KEY_E)
	tick(.62)
	assert(g.service.carrying() and g.service.remaining==4)
	g.service.clear()
	print("SOFAS, REEF AND LOUNGE COCKTAILS PASSED")
	for i in 2:
		var side=i*2-1
		at_table("pool"+str(i),Vector3(side*3.56,1.72,2.56),0.)
		var pool=l.current
		var p=g.cam.unproject_position(pool.base.to_global(Vector3(.446,1.038,0)))
		click(p)
		tick(1.19)
		click(p,false)
		assert(pool.rolling and pool.shots==1 and pool.vel[0].length()>5.)
		tick(6.)
		print("Break ",pool.rolling," ",pool.sunk," ",pool.pos[4])
		assert(!pool.rolling and (pool.pos[4].distance_to(Vector2(.723,.154))>.26 or pool.sunk>0))
		tap(KEY_R)
		assert(!pool.shots and !pool.sunk)
		pool.pos[0]=Vector2(0.,.585)
		pool.pos[1]=Vector2(0.,-.585)
		pool.vel[1]=Vector2(0.,-1.)
		pool.strike(g,Vector2(0.,1.))
		tick(.35)
		assert(!pool.rolling and pool.scratch and !pool.balls[0].visible and !pool.balls[1].visible and pool.sunk==1)
		var invalid=g.cam.unproject_position(pool.balls[8].global_position)
		click(invalid)
		click(invalid,false)
		assert(pool.scratch)
		var dest=Vector2(.37,.39)
		var point=g.cam.unproject_position(pool.base.to_global(pool.xyz(dest)))
		click(point)
		click(point,false)
		assert(!pool.scratch and pool.balls[0].visible and pool.pos[0].distance_to(dest)<.002 and !pool.rolling)
		pool.potted={12:3}
		pool.finish_practice()
		assert(pool.practice_group==2)
		pool.potted={8:0}
		pool.finish_practice()
		assert(pool.result==-1)
		tap(KEY_R)
		assert(!pool.result and !pool.practice_group)
		print("Practice scratch, blocked spot, free placement, stripes and early 8 passed")
		tap(KEY_E)
		tick(.6)
		at_table("darts"+str(i),Vector3(side*6.95,1.72,-4.01),-side*PI/2)
		var board=l.current
		for shot in [Vector3.ZERO,Vector3(0,.273,0),Vector3(.451,0,0)]:
			var pt=g.cam.unproject_position(board.base.to_global(shot))
			var aim=pt-board.aim(g,Vector2.ZERO)
			click(aim)
			click(aim,false)
			tick(.41)
		assert(board.total==122 and board.scores==[50,60,12] and board.best==122)
		tap(KEY_R)
		assert(!board.total and board.scores.is_empty())
		tap(KEY_E)
		tick(.6)
	print("POOL AND DARTS PASSED")
	g.enter_zone("casino")
	g.choose_view("roulette")
	tick(.65)
	var red=g.cam.unproject_position(g.r_table.global_position+g.chip_position(0,-1))
	var odd=g.cam.unproject_position(g.r_table.global_position+g.chip_position(3,-1))
	var straight=g.cam.unproject_position(g.r_table.global_position+g.chip_position(9,17))
	for pt in [red,red,odd]:
		click(pt)
		click(pt,false)
	assert(g.bank.on_felt()==750)
	click(red)
	click(Vector2.ZERO,false)
	assert(g.bank.chips[0][0]==0 and g.bank.on_felt()==750)
	click(red)
	click(straight,false)
	assert(g.bank.chips==[[9,17,250],[9,17,250],[3,-1,250]])
	click(straight)
	click(odd,false)
	assert(g.bank.chips==[[3,-1,250],[3,-1,250],[3,-1,250]])
	click(odd,true,MOUSE_BUTTON_RIGHT)
	assert(g.bank.on_felt()==500)
	g.party.live.locked=true
	g.party.online=true
	click(odd)
	click(red,false)
	assert(g.bank.chips==[[3,-1,250],[3,-1,250]])
	g.party.online=false
	g.party.live.locked=false
	g.leave()
	tick(.68)
	print("ROULETTE DRAG PASSED")
	var s=g.service
	s.restore(g,{"drink":"Martini","sips":4})
	tap(KEY_G)
	tick(2.03)
	assert(s.remaining==3 and s.in_hand())
	key(KEY_G)
	tick(5.25)
	assert(!s.carrying() and s.remaining==0)
	key(KEY_G,false)
	tap(KEY_C)
	tick(2.)
	assert(g.lit and g.drags_used==0)
	tap(KEY_C)
	tick(2.)
	assert(g.drags_used==1 and !g.drag_t)
	key(KEY_C)
	tick(2.21)
	key(KEY_C,false)
	tick(2.)
	assert(g.drags_used==3)
	key(KEY_C)
	tick(5.)
	assert(!g.lit and !g.cigarette.visible and !g.drag_t)
	key(KEY_C,false)
	tap(KEY_X)
	assert(!g.lit)
	s.restore(g,{"drink":"Whiskey","sips":4})
	key(KEY_G)
	tick(.62)
	g.pause_game(true)
	g.pause_game(false)
	tick(3.)
	assert(s.remaining==3)
	key(KEY_G,false)
	var prev=g.buzz.level
	tap(KEY_TAB)
	tap(KEY_8)
	assert(g.actions.active==6)
	tick(.98)
	assert(g.actions.prop.lid.rotation.z>1.8)
	tick(2.51)
	assert(!g.actions.active and s.remaining==3 and g.buzz.level>prev)
	assert(g.bank.balance==20000)
	print("HOLD, TAP, PAUSE AND FLASK PASSED")
	quit()
