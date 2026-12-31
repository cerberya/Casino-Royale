extends "res://dev/level_check.gd"

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	for sprint in [false,true]:
		g.walk=g.roots.foyer.to_global(Vector3(-3.25,1.72,4))
		g.yaw=0.
		g.pitch=.12
		var start=g.walk
		key(KEY_SHIFT,sprint)
		key(KEY_W,true)
		for i in 90:
			g._process(1./60.)
			assert(g.cam.position.is_equal_approx(g.walk))
			assert(is_zero_approx(g.cam.rotation.z))
			assert(is_equal_approx(g.cam.rotation.x,g.pitch))
			assert(is_equal_approx(g.cam.position.y,start.y))
		print("Travel ",start.z-g.walk.z)
		assert(start.z-g.walk.z>(6.9 if sprint else 3.9))
		key(KEY_W,false)
		key(KEY_SHIFT,false)
		tick(.4)
		assert(g.cam.position.is_equal_approx(g.walk))
	print("Steady camera PASS")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
