extends SceneTree

# Use the walk camera so the live off-axis mirror and the fitting lens are both exercised.
func _initialize(): run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.set_process_input(false)
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.intro=0.
	g.fade=0.
	g.hud.get_parent().visible=false
	var suite=g.roots.suite
	for view in [
		["door",-3.02,5.23,PI/2,.018],
		["gallery",-6.46,4.93,PI/2,-.044],
		["mirror",-7.86,4.93,PI/2,-.095],
		["tailoring",-8.735,5.811,.106,-.093],
		["linen",-8.925,4.11,PI-.386,-.116],
		["reverse",-10.41,4.93,-PI/2,-.062],
		["detail",-7.674,4.958,.927,-.152]]:
		g.walk=suite.to_global(Vector3(view[1],1.72,view[2]))
		g.yaw=view[3]
		g.pitch=view[4]
		g.floor_move(0.)
		for j in 5: g._process(.016)
		await g.shot("closet_"+view[0],.27)
	g.hud.get_parent().visible=true
	g.walk=suite.to_global(Vector3(-8.96,1.72,4.93))
	g.yaw=PI/2
	g.pitch=-.18
	g.floor_move(0.)
	g._process(.016)
	assert(g.focus=="mirror")
	g.action("interact")
	g.action("clothes")
	g.dressing.draft=[58,44,5,55,0,6,1,1,1,2,4,0,0,0]
	g.dressing.panel.angle=-.13
	for j in 6: g._process(.016)
	await g.shot("closet_fitting",.33)
	g.action("discard")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
