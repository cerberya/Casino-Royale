extends SceneTree
func _initialize():
	run.call_deferred()

func step(g,e,v):
	if e.move(g,v): return
	if g.zone=="cinema": g.cinema.floorplan.move(g,v)
	else: g.slide_floor(v)

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	var event=InputEventKey.new()
	event.keycode=KEY_E
	event.pressed=true
	var e=g.club.elevator
	for i in 5:
		var car=e.cars[g.zone]
		var axis=car.global_basis.z
		g.walk=car.to_global(Vector3(0,1.72,2.1))
		g.yaw=car.global_rotation.y
		g.nearest()
		print(g.zone," call ",g.focus," ",g.prompt)
		assert(g.prompt=="Call the elevator")
		g._input(event)
		for j in 60: g._process(.02)
		assert(e.gap==1.)
		for j in 38: step(g,e,-axis*.1)
		print("inside ",car.to_local(g.walk))
		assert(car.to_local(g.walk).z< -1.5)
		var dest=(i+1)%5
		g.cam.position=g.walk
		g.cam.look_at(e.buttons[g.zone][dest].global_position)
		g.pitch=g.cam.rotation.x
		g.yaw=g.cam.rotation.y
		g.nearest()
		assert(g.focus=="cab_button")
		g._input(event)
		assert(e.target==g.club.FLOORS[dest])
		for j in 310:
			g._process(.02)
		assert(g.zone==g.club.FLOORS[dest] and e.gap==1.)
		car=e.cars[g.zone]
		assert(g.cam.global_basis.z.dot(car.global_basis.z)>.6)
		for j in 40: step(g,e,car.global_basis.z*.1)
		print("exit ",car.to_local(g.walk))
		assert(car.to_local(g.walk).z>1.7)
		for j in 280: e.tick(g,.02)
		assert(e.active=="")
	print("LIFT PASS")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
