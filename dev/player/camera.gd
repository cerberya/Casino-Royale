extends SceneTree
## Render the first-person grips through the actual casino camera and props.
var g
func _initialize():
	run.call_deferred()

func pic(label):
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	assert(im.save_png("res://dev/player/fp_"+label+".png")==OK)
	print(label)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.playing_test=true
	g.save_path="res://dev/player/session.json"
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.intro=0.
	g.fade=0.
	g.walk=g.roots.foyer.to_global(Vector3(6.44,1.72,-2.81))
	g.yaw=-.67
	g.pitch=-.11
	for i in 42: g._process(.02)
	g.set_process(false)
	g.hud.hide()
	for i in 6:
		g.service.restore(g,{"drink":g.service.DRINKS[i],"sips":4})
		g.service.pose(g,.4)
		await pic("drink"+str(i))
		if i in [1,3]:
			g.service.dual=true
			g.cigarette.show()
			g.smoke_tick(.016,g.cam,g.clock,false,g.service)
			await pic("dual"+str(i))
			g.extinguish()
			g.service.dual=false
		g.service.clear()
	for j in [[1,.265,"strike"],[1,.305,"wheel"],[1,.43,"lighter"],[2,.4,"packet"],[2,.46,"case",5],[3,.12,"cards"],[3,.34,"shuffle"],[3,.51,"deal"],[4,.82,"coin"],[6,.27,"flask"],[7,.16,"prize"],[7,.31,"spin"]]:
		var prop=preload("res://scripts/pocket_props.gd").new()
		prop.setup(g,g.cam,j[0],true,j[3] if j.size()>3 else 0)
		prop.first_person(g,j[1])
		await pic(j[2])
		prop.root.free()
	var original_look=g.dressing.saved
	for id in [0,3,55]:
		g.dressing.saved=g.dressing.Look.checked([46,50,0,42,0,3,3,0,4]) if id==3 else original_look
		g.dressing.update_hands(g)
		g.fit_watch(g.cam,id)
		g.toggle_watch(g.cam)
		g.watch_tick(1.,g.cam)
		await pic("watch"+str(id))
		g.lower_arm()
	g.cigarette.show()
	g.smoke_tick(.016,g.cam,g.clock)
	await pic("cigarette")
	g.extinguish()
	g.using_pipe=true
	g.draw_pipe()
	g.smoke_tick(.5,g.cam,g.clock)
	await pic("bowl")
	g.take_drag()
	for i in 25: g.smoke_tick(.025,g.cam,g.clock)
	await pic("match")
	g.extinguish()
	g.using_pipe=false
	g.enter_zone("casino")
	g.choose_view("blackjack")
	g.fade=0.
	g.intro=0.
	for i in 55: g._process(.02)
	g.fit_watch(g.cam,0)
	g.tap_hand.show()
	g.pose_tap(.303)
	await pic("tap")
	g.tap_hand.hide()
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.service.down=true
	for a in [.7,.82,.93,1.]:
		g.service.amount=a
		g.service.pose(g,0.)
		await pic("coaster"+str(roundi(a*100)))
	g.service.clear()
	g.leave()
	g.enter_zone("library")
	var p=g.library.games
	for i in 2:
		var motion=p.motion[i]
		var k=52 if !i else 40
		if !p.pieces[i][k]:
			for l in 64:
				if p.pieces[i][l]:
					k=l
					break
		var man=p.pieces[i][k]
		man.position=Vector3(0,.25,0)
		motion.hand.position=man.position+Vector3.UP*(.095 if !i else .015)
		motion.grip.fit("checker" if i else "chess")
		motion.hand.show()
		var target=p.mounts[i].to_global(man.position)
		g.cam.look_at_from_position(target+Vector3(-.36,.24,.56),target)
		g.cam.fov=31
		await pic("checker" if i else "chess")
		motion.hand.hide()
	var t=g.library.deck
	t.selected=t.focus
	t.changed=t.now()-1.35
	t.pose()
	g.cam.fov=36
	for i in 2:
		var aim=t.hands[i].global_position
		g.cam.look_at_from_position(aim+t.deck.global_basis*Vector3(.18 if !i else -.19,.13,.67),aim)
		await pic("jacket" if i else "vinyl")
	t.changed=t.now()-2.81
	t.pose()
	var target=t.hands[1].global_position
	g.cam.look_at_from_position(target+t.deck.global_basis*Vector3(-.36,.32,.64),target)
	await pic("stylus")
	g.queue_free()
	await process_frame
	await process_frame
	print("First person prop tour passed")
	quit()
