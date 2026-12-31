extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.process_mode=Node.PROCESS_MODE_DISABLED
	g.hud.hide()
	for info in [["entry_marble",18.2,0.,0.],["entry_close",15.9,0.,.6]]:
		g.enter_zone("foyer" if info[1]>11 else ("coin" if info[1]< -32 else "casino"))
		g.walk=Vector3(info[3],1.72,info[1])
		g.cam.position=g.walk
		g.cam.rotation=Vector3(-.26 if info[0]=="entry_marble" else -.65,info[2],0)
		for i in (22 if info[0]=="opening" else 110):
			g.front.tick(g,.016)
		for i in 7: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://dev/view_"+info[0]+".png")
	quit()

