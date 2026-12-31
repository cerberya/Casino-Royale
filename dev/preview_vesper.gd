extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.process_mode=Node.PROCESS_MODE_DISABLED
	g.hud.hide()
	g.enter_zone("bar")
	for info in [["entry",0.,9.55,0.,-.035],["angle",-4.65,7.3,-.9,-.05],["bar",0.,1.87,0.,.06],["window",3.82,4.34,-1.57,.04],["exit",0.,.4,PI,0.],["seat",0.,6.81,0.,-.312]]:
		g.walk=g.roots.bar.to_global(Vector3(info[1],2.06 if info[0]=="seat" else 1.72,info[2]))
		g.cam.position=g.walk
		g.cam.rotation=Vector3(info[4],info[3],0)
		if info[0]=="seat":
			g.cam.fov=58
			g.choose_view("holdem")
			g.transitioning=0
			g.action("deal")
			g.poker.refresh(g)
		for i in 6: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://dev/vesper_"+info[0]+".png")
	g.poker.leave()
	g.queue_free()
	await process_frame
	await process_frame
	quit()
