extends SceneTree
func _initialize(): run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.watches.path=""
	g.watches.owned=[0]
	g.watches.worn=0
	g.set_process_input(false)
	g.start_mode("gambit")
	g.enter_zone("chronos")
	g.bank.balance=90000
	g.walk=g.roots.chronos.to_global(Vector3(1.29,1.72,0))
	g.yaw=-PI/2
	g.pitch=.113
	g.intro=0
	g.fade=0
	await g.shot("skeleton_counter",.55)
	g.walk=g.roots.chronos.to_global(Vector3(2.12,1.72,0))
	g.pitch=-.17
	await create_timer(.22).timeout
	g.action("interact")
	g.action("group_4")
	assert(g.watches.selected==56)
	await g.shot("skeleton_steel",.55)
	g.action("piece_71")
	await g.shot("skeleton_minuit",.55)
	g.action("take_watch")
	g.action("take_watch")
	assert(g.watches.worn==71)
	g.action("leave")
	await create_timer(.65).timeout
	g.action("watch")
	await g.shot("skeleton_wrist",1.)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
