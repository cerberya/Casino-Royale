extends "res://dev/level_check.gd"

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("suite")
	face(-3.08,-.94,PI/2,"case_drawer")
	var v=g.vending
	assert(v.opened and v.drawer and v.row==1)
	var funds=g.bank.balance
	tap(KEY_6)
	tap(KEY_ENTER)
	assert(v.equipped[1]==0 and g.bank.balance==funds)
	v.owned[1].append(5)
	tap(KEY_ENTER)
	assert(v.equipped[1]==5)
	tap(KEY_TAB)
	assert(v.row==0)
	v.owned[0].append(1)
	tap(KEY_2)
	tap(KEY_ENTER)
	assert(v.equipped==[1,5] and g.bank.balance==funds)
	tap(KEY_E)
	tick(.74)
	assert(!v.opened and g.seat=="floor")
	g.actions.choose(g,6)
	assert(g.actions.prop.coin.get_child_count()==g.oracle.coin.get_child_count())
	g.actions.reset()
	print("Bedside case, free swaps, locks and matching sovereign passed")
	tap(KEY_ESCAPE)
	assert(g.paused)
	g.action("options")
	g.action("audio")
	g.action("step_less")
	assert(g.step_volume==70)
	tap(KEY_ESCAPE)
	assert(g.settings.page=="options" and g.paused)
	g.action("controls")
	g.action("fast")
	g.action("invert")
	assert(g.settings.sensitivity==110 and g.settings.invert)
	g.action("back")
	g.action("display")
	g.action("effects")
	assert(!g.buzz.enabled)
	for i in 3: tap(KEY_ESCAPE)
	assert(!g.paused)
	for floor_type in ["stone","rug"]:
		for i in 4:
			var s=g.sounds[floor_type+"_step"+str(i)]
			assert(s and s.get_length()>.3)
	print("Pause submenus, controls, effects, eight audio assets passed")
	g.enter_zone("roof")
	var r=g.rooftop
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	for i in 6:
		var c=r.chairs[i]
		var at=c.position
		var angle=atan2(-at.x,-1.1-at.z)
		if c.name.begins_with("Velvet"): angle-=.87
		var pt=at+Vector3(sin(angle),0,cos(angle))*1.76
		face(pt.x,pt.z,angle,"sofa")
		tap(KEY_Q)
		tick(.6)
		assert(g.service.down and g.service.fire_slot==3*i)
		assert(g.service.glass.global_position.distance_to(r.coaster(g,3*i)+Vector3.UP*.009)<.002)
		tap(KEY_Q)
		tick(.51)
		assert(g.service.in_hand())
		tap(KEY_E)
		tick(.67)
	g.walk=g.roots.roof.to_global(Vector3(-2.48,1.72,.06))
	tick(.2)
	tap(KEY_Q)
	tick(.51)
	assert(g.service.down)
	g.walk+=Vector3(2.72,0,1.92)
	tick(.68)
	assert(g.service.in_hand())
	print("Six fireside tables, floor placement, pickup and walking away passed")
	g.service.clear()
	g.enter_zone("coin")
	g.choose_view("pool0")
	tick(.7)
	g.action("challenge")
	var d=g.lounge.duels
	var b=g.lounge.current
	d.states[0].turn=1
	tick(.85)
	assert(b.cue.visible and b.bridge.visible and b.rival)
	var old=b.balls[0].basis
	tick(.69)
	assert(b.rolling and !old.is_equal_approx(b.balls[0].basis))
	print("NPC stance, cue follow through and rolling rotation passed")
	quit()
