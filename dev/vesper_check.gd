extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.playing_test=true
	g.enter_zone("bar")
	var room=g.roots.bar
	var booths=g.hospitality.vesper.seats
	assert(booths.size()==8)
	for seat in booths:
		g.walk=seat.to_global(Vector3(.14,1.72,2.65))
		g.yaw=seat.global_rotation.y
		g.slide_floor(Vector3.ZERO)
		g.nearest()
		assert(g.focus=="sofa")
		g.use_target()
		for i in 36: g._process(1./60.)
		assert(g.seat=="sofa" and g.cam.global_position.distance_to(seat.global_position)<1.35)
		g.leave()
		for i in 36: g._process(1./60.)
		assert(g.seat=="floor")
	print("Vesper eight booths passed")
	for spec in [["holdem",7.4,0.],["order",-.91,0.],["atm",8.08,PI],["foyer",9.15,PI]]:
		g.walk=room.to_global(Vector3(2.82 if spec[0]=="atm" else 0.,1.72,spec[1]))
		g.yaw=spec[2]
		g.nearest()
		print("Target ",g.focus)
		assert(g.focus==spec[0])
		if spec[0]=="order":
			g.use_target()
			for i in 36: g._process(1./60.)
			g.action("drink3")
			for i in 162: g._process(1./60.)
			assert(g.service.stage=="served")
			g.leave()
			for i in 36: g._process(1./60.)
	print("Vesper targets and martini passed")
	quit()
