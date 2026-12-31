extends "res://dev/level_check.gd"

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("gallery")
	face(-7.73,0,PI*.5,"library")
	assert(g.zone=="library")
	tick(.68)
	var lib=g.library
	var r=lib.reader
	assert(lib.hour.get_child_count()==1 and lib.minute.get_child_count()==1)
	assert(is_equal_approx(g.walk.y,5.32))
	walk(1.24)
	assert(g.walk.z>=5.48)
	for side in [-1,1]:
		g.walk=g.roots.library.to_global(Vector3(side*6.84,5.32,6.36))
		g.yaw=0
		walk(1.52)
		assert(g.walk.y>3.1 and g.walk.y<4.51)
		var last=g.walk.y
		g.yaw=side*PI*.5
		walk(.8)
		assert(is_equal_approx(g.walk.y,last))
		g.yaw=0
		walk(2.03)
		assert(is_equal_approx(g.walk.y,1.72))
		g.yaw=PI
		walk(3.41)
		assert(is_equal_approx(g.walk.y,5.32))
	print("Upper entry, balcony rail, both stairways and return climb passed")
	face(0,6.73,PI,"gallery")
	assert(g.zone=="gallery")
	g.enter_zone("library")
	face(3.86,6.67,PI,"stacks")
	assert(r.screen=="shelf")
	tap(KEY_ESCAPE)
	face(7.19,-6.73,0.,"stacks")
	assert(r.screen=="shelf")
	tap(KEY_1)
	assert(r.loaded==0 and r.screen=="read")
	tap(KEY_I)
	assert(r.results.size()==1191)
	r.query="John 3"
	r.filter()
	tap(KEY_ENTER)
	assert(r.entries[r.chapter][0]=="John 3")
	tap(KEY_F)
	r.query="so loved the world"
	tap(KEY_ENTER)
	assert(r.match_pos>=0 and r.page>0)
	var text_index=r.match_pos
	tap(KEY_EQUAL)
	assert(r.size==2 and r.starts[r.page]<=text_index)
	tap(KEY_END)
	assert(r.chapter==1190 and r.config.get_value("web","read")==100)
	tap(KEY_HOME)
	assert(r.page==0 and r.chapter==0)
	tap(KEY_ESCAPE)
	for c in lib.seats:
		var at=c.to_global(Vector3(0,0,1.44))
		face(at.x-g.roots.library.position.x,at.z,c.rotation.y,"sofa")
		assert(g.seat=="sofa" and g.cam.position.distance_to(c.global_position)<1.4)
		tap(KEY_B)
		assert(r.screen=="shelf")
		tap(KEY_ESCAPE)
		tap(KEY_E)
		tick(.74)
	print("Both shelf levels, all reading chairs, Bible search and navigation passed")
	g.enter_zone("foyer")
	tap(KEY_TAB)
	tap(KEY_B)
	assert(r.screen=="shelf" and !g.actions.wheel)
	r.path="res://dev/test-library.cfg"
	tap(KEY_8)
	assert(r.loaded==7 and r.entries.size()==119)
	r.action(g,"chapter42")
	tap(KEY_RIGHT)
	assert(r.chapter==42 and r.page==2)
	var offset=r.starts[2]
	var copy=lib.Reader.new()
	copy.config.load(r.path)
	copy.size=r.size
	copy.select(g,7)
	assert(copy.chapter==42 and copy.starts[copy.page]==offset)
	tap(KEY_ESCAPE)
	assert(!r.screen)
	print("Radial reader in foyer and per-volume bookmark reload passed")
	quit()
