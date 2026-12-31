extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.process_mode=Node.PROCESS_MODE_DISABLED
	g.hud.hide()
	for info in [["gallery",-.7,0.,0.],["booth",-9.6,1.66,-4.3],["pool",-36.4,.48,-1.2],["cues",-43.,0.,-2.75],["mid",-6.,0.,0.],["opening",13.6,0.,0.],["floor",8.5,0.,0.],["windows",-7.,1.65,-7.7],["city",-26.5,.77,-7.8],["green",-34.8,0.,0.],["through",-29.,0.,0.],["aisle",-11.8,0.,0.],["rear",-25.8,0.,0.],["lounge",-34.8,PI,0.],["back",-28.,PI,0.]]:
		g.enter_zone("foyer" if info[1]>11 else ("coin" if info[1]< -32 else "casino"))
		g.walk=Vector3(info[3],1.72,info[1])
		g.cam.position=g.walk
		g.cam.rotation=Vector3(-.076 if info[0] in ["floor","green","pool","booth"] else .05,info[2],0)
		for i in (22 if info[0]=="opening" else 110):
			g.front.tick(g,.016)
			g.rear.tick(g,.016)
		for i in 7: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://dev/view_"+info[0]+".png")
	quit()
