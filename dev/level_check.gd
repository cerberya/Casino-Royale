extends SceneTree
var g
var club

func _initialize(): run.call_deferred()
func tick(t):
	for i in ceili(t*60): g._process(1./60.)

func key(code,on):
	var event=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=on
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code):
	key(code,true)
	key(code,false)

func click(at):
	var e=InputEventMouseButton.new()
	e.position=at
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)

func walk(t):
	key(KEY_W,true)
	tick(t)
	key(KEY_W,false)
	tick(.04)

func face(x,z,angle,expected):
	g.walk=g.roots[g.zone].to_global(Vector3(x,1.72,z))
	g.yaw=angle
	tick(.06)
	assert(g.focus==expected,"Expected "+expected+" got "+g.focus)
	tap(KEY_E)
	tick(.76)

func travel():
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(-5.21,1.72,5.5))
	g.yaw=0.
	walk(3.1)
	assert(g.walk.z< -2.6 and absf(g.walk.y-1.72)<.01)
	for spot in g.spots.foyer: assert(spot[0]!="gallery")
	for spot in g.spots.gallery: assert(spot[0]!="foyer")
	face(7.4,-6.39,-PI/4,"suite")
	assert(g.seat=="lift")
	tap(KEY_2)
	tick(.9)
	assert(g.zone=="gallery")
	face(7.94,0,-PI/2,"lift")
	tap(KEY_3)
	tick(.9)
	assert(g.zone=="suite")
	face(0,5.88,PI,"foyer")
	tap(KEY_2)
	tick(.9)
	assert(g.zone=="gallery")
	for i in 3:
		face((i-1)*6.41,-4.69,0.,club.ROOMS[i])
		assert(g.zone==club.ROOMS[i])
		face(0,11.1 if !i else 6.19,PI,"gallery")
		assert(g.zone=="gallery")
	face(7.94,0,-PI/2,"lift")
	tap(KEY_1)
	tick(.9)
	assert(g.zone=="foyer")
	print("West aisle clear, elevator-only travel from each floor and doors passed")

func bowling():
	var b=club.bowl
	g.enter_zone("lanes")
	face(0,7.72,0,"bowl")
	assert(g.seat=="bowl" and b.lane==2)
	for n in 12: b.record_roll(10)
	assert(b.finished and b.total()==300)
	b.reset()
	for n in 21: b.record_roll(5)
	assert(b.finished and b.total()==150)
	b.reset()
	for n in 9:
		b.record_roll(3)
		b.record_roll(6)
	b.record_roll(10)
	b.record_roll(6)
	assert(!b.fresh and !b.finished)
	b.record_roll(4)
	assert(b.finished and b.total()==101)
	b.reset()
	b.aim=1.
	tap(KEY_SPACE)
	tick(5)
	assert(b.frames==[[0]])
	var outcomes=[]
	for target in [-.76,-.58,-.4,-.22,-.15,-.10,-.08,0.,.04,.08,.15,.22,.4,.58,.76]:
		b.reset()
		b.aim=target
		key(KEY_SPACE,true)
		tick(1.12)
		key(KEY_SPACE,false)
		tick(4.8)
		assert(!b.rolling)
		outcomes.append(b.frames[0][0])
	print("Pinfall by aim ",outcomes)
	assert(outcomes.max()>=9 and outcomes.min()<=7)
	g.leave()
	tick(.6)
	print("Bowling scoring, bonus rolls, gutters, contact passed")

func range_test():
	g.enter_zone("arcade")
	face(0,3.8,0,"gallery_game")
	var a=club.midway
	tap(KEY_SPACE)
	tick(21.)
	assert(a.state=="result" and !a.won)
	tap(KEY_SPACE)
	for i in 12:
		tick(.27)
		var pos=g.cam.unproject_position(a.targets[a.current].to_global(Vector3(0,.69,.063)))
		assert(Rect2(0,0,1440,810).has_point(pos))
		click(pos if i>=4 else Vector2(200,500))
	assert(a.won and a.hits==8 and a.state=="result")
	tap(KEY_E)
	tick(.8)
	tap(KEY_TAB)
	tap(KEY_9)
	tick(1.3)
	assert(g.actions.active==7 and g.actions.prop.prize.rotation.z<-.1)
	assert(g.party.Pose.checked(g.party.Pose.sample(g))[9]==7)
	tick(2.4)
	assert(!g.actions.active)
	print("Range timeout, moving targets, reward, spin and Party pose passed")

func sports():
	g.enter_zone("sports")
	face(0,-2,0,"tickets")
	assert(g.seat=="tickets")
	var b=club.book
	for i in 2:
		var all=[]
		for game in b.markets[i]: all.append_array(game.ids)
		all.sort()
		assert(all==range(10))
	assert(b.markets[2][0].ids.size()==10)
	var before=g.bank.balance
	g.bank.stake_idx=10
	g.action("pick1")
	g.action("go")
	assert(!b.busy and g.bank.balance==before)
	g.bank.stake_idx=0
	for page in 5:
		g.action("page"+str(page))
		for game in (7 if page>=3 else 10):
			var pick=game%2 if page>=3 else game
			g.action("pick"+str(pick))
			before=g.bank.balance
			var old=b.markets.duplicate(true)
			g.action("go")
			g.action("go")
			assert(b.busy and g.bank.balance==before-50)
			tick(7.5)
			assert(!b.busy and b.result and old!=b.markets)
			var paid=g.bank.balance
			assert(is_equal_approx(paid,before-50+b.gross))
			if page!=2: assert(b.timeline.score[0]!=b.timeline.score[1])
			b.settle(g)
			assert(g.bank.balance==paid)
			g.action("go")
		if page>=3: assert(b.cups[page-3].size()==15)
	var data=b.snapshot()
	b.reset(JSON.parse_string(JSON.stringify(data)))
	assert(b.snapshot()==data)
	g.action("pick0")
	g.action("go")
	tap(KEY_E)
	assert(!b.busy and !b.result and g.seat=="floor" and data!=b.snapshot())
	data=b.snapshot()
	g.enter_zone("suite")
	g.save_path="res://dev/session-level-%d.json"%OS.get_process_id()
	g.save_game()
	g.front_door()
	g.start_mode("continue")
	assert(g.zone=="suite" and b.snapshot()==data)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.front_door()
	g.start_mode("survive")
	g.enter_zone("sports")
	face(0,-2,0,"tickets")
	g.bank.stake_idx=7
	g.action("pick0")
	g.action("go")
	tick(1.)
	assert(b.busy and g.bank.balance==0 and g.screen=="play")
	tick(6.)
	assert(!b.busy and (g.bank.balance>0 or g.screen=="finish"))
	print("All wagers, balance, repeat protection, both cups, suite saving, Survive and early exit passed")

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	club=g.club
	travel()
	bowling()
	range_test()
	sports()
	print("Level checks finished")
	quit()
