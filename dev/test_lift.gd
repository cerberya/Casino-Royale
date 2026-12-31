extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	var key=InputEventKey.new()
	key.keycode=KEY_F2
	key.pressed=true
	g._input(key)
	assert(!g.settings.show_hud)
	var lift=g.club.elevator
	assert(lift.jazz.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
	for i in [1,2,3,4,0]:
		g.choose_view("lift")
		lift.tick(g,.7)
		assert(lift.jazz.playing)
		g.hud.queue_redraw()
		await process_frame
		await process_frame
		assert(g.hud.click(Vector2(1030,608-82*i)))
		lift.tick(g,1.7)
		assert(g.zone==g.club.FLOORS[i])
		lift.tick(g,1.)
		assert(!lift.jazz.playing and !lift.doors.visible)
	g._input(key)
	assert(g.settings.show_hud)
	print("LIFT PASS")
	quit()
