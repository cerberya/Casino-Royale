extends SceneTree
var g
var hit
var miss
func _initialize(): run.call_deferred()
func roll(seed_value):
	g.memory.dice.seed=seed_value
	g.playing_test=false

func key(code,pressed):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	var m=g.memory
	var rng=RandomNumberGenerator.new()
	for n in 5000:
		rng.seed=n
		if rng.randi_range(1,100)==1: hit=n
		else: miss=n
		if hit!=null and miss!=null: break
	assert(hit!=null and miss!=null)
	g.walk=g.roots.foyer.to_global(Vector3(-3.25,1.72,-8.))
	g.yaw=0.
	g.pitch=.12
	g.nearest()
	assert(g.focus=="casino")
	var origin=g.walk
	var balance=g.bank.balance
	var owned=g.watches.owned.duplicate()
	g.music_on=true
	roll(hit)
	g.action("interact")
	assert(m.layer and g.passage=="" and g.zone=="foyer")
	assert(m.piano.playing)
	var state=m.dice.state
	g.action("interact")
	for i in 1280:
		g._process(1./60.)
		if i==138:
			var rim=m.room.glass.transform*Vector3(.006,.058,-.05)
			assert(rim.distance_to(m.room.head.transform*Vector3(.016,.042,.093))<.01)
		if i==260:
			var arm=m.room.right
			var pivot=m.room.rig.get_bone_global_pose(arm.fore).origin
			var wrist=m.room.rig.get_bone_global_pose(arm.hand).origin
			var angle=rad_to_deg((arm.shoulder.origin-pivot).angle_to(wrist-pivot))
			print("Resting elbow angle ",angle," elbow ",pivot," wrist ",wrist)
			assert(angle>70. and angle<135.)
			assert(m.room.glass.position.distance_to(m.room.TUMBLER)<.002)
		if i==360: assert(m.caption.text=="The war." and m.voice.playing)
		if i==900: assert(m.room.cigarette.position.x>.61)
	assert(!m.layer and g.walk==origin and g.pitch==.12 and g.yaw==0. and g.zone=="foyer")
	assert(g.bank.balance==balance and g.watches.owned==owned and m.dice.state==state)
	roll(miss)
	g.action("interact")
	assert(g.passage=="casino" and !m.layer)
	g.stage_tick(.3)
	assert(g.zone=="casino")
	g.enter_zone("foyer")
	g.choose_view("lift")
	for i in 50: g._process(1./60.)
	g.music_on=false
	roll(hit)
	g.action("floor2")
	assert(m.layer and g.seat=="floor" and g.club.elevator.target=="")
	assert(!m.piano.playing)
	key(KEY_ESCAPE,true)
	key(KEY_ESCAPE,false)
	assert(!m.layer and g.zone=="foyer" and !g.paused)
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(0,1.72,-2.97))
	g.yaw=0
	g.floor_move(0.)
	origin=g.walk
	roll(hit)
	key(KEY_W,true)
	g._process(.03)
	assert(m.layer and g.walk==origin)
	m.stop(g)
	g._process(.03)
	assert(g.walk==origin and !m.layer)
	key(KEY_W,false)
	g._process(.03)
	assert(!m.wait_release)
	roll(miss)
	key(KEY_W,true)
	g._process(.03)
	key(KEY_W,false)
	assert(g.walk!=origin and !m.layer)
	g.enter_zone("cinema")
	for p in [Vector3(0,1.72,8.1),Vector3(-16,1.72,14.7),Vector3(36,1.72,29.)]:
		g.walk=g.roots.cinema.to_global(p+Vector3.BACK*.03)
		var old=g.roots.cinema.to_global(p-Vector3.BACK*.03)
		assert(m.crossed(g,old) and !m.crossed(g,g.walk))
	g.enter_zone("foyer")
	g.focus="menu"
	g.action("interact")
	assert(g.screen=="confirm")
	roll(hit)
	g.action("home")
	assert(m.layer and g.screen=="play")
	m.stop(g)
	g.playing_test=true
	print("MEMORY PASSED: seeded hit/miss, lines, flick, return, lift, skip, thresholds, held key, exit")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
