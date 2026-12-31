extends "res://dev/level_check.gd"

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	var a=g.actions
	var render=DisplayServer.get_name()!="headless"
	var idx=0
	tap(KEY_TAB)
	assert(a.wheel)
	var initial=g.buzz.level
	g.party.people[2]='Guest'
	var actor=g.party.avatar(2)
	for beat in [-1.,.53,.66,1.3,2.97,3.79,4.36]:
		if beat==.53:
			tap(KEY_G)
			assert(a.active==8)
		while a.active and a.t*4.32<beat:
			a.tick(g,.01)
			var style=g.party.Pose.checked(g.party.Pose.sample(g))
			assert(style[9]==a.active)
			actor.update_pose(g,g.party,2,["foyer",g.walk+Vector3(3,0,0),PI,style],.01)
		print("beer ",beat," ",a.active," ",g.buzz.level)
		if beat<3.05: assert(g.buzz.level==initial)
		if render:
			g.hud.queue_redraw()
			for j in 3: await RenderingServer.frame_post_draw
			var im=root.get_texture().get_image()
			im.resize(640,360)
			im.save_png("res://dev/beer%d.png"%idx)
			idx+=1
	assert(!a.active and is_equal_approx(g.buzz.level,initial+.133))
	print("BEER PASS")
	g.queue_free()
	await process_frame
	await process_frame
	quit()
