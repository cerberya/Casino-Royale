extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("coin")
	g.intro=0
	g.fade=0
	await g.shot("green_room",.52)
	g.walk=g.roots.coin.to_global(Vector3(-4.15,1.59,5.51))
	g.yaw=PI+g.roots.coin.rotation.y
	g.pitch=-.04
	await g.shot("reef",.16)
	g.walk=g.roots.coin.to_global(Vector3(-5.6,1.72,1.98))
	g.yaw=1.+g.roots.coin.rotation.y
	g.pitch=-.17
	await g.shot("bottles",.18)
	g.choose_view("sofa")
	await g.shot("sofa",.64)
	g.leave()
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.choose_view("pool0")
	await g.get_tree().create_timer(.68).timeout
	g.action("glass")
	g.hud.cursor=Vector2(936,408)
	await g.shot("billiards",.63)
	g.leave()
	g.choose_view("darts0")
	g.hud.cursor=Vector2(721,415)
	await g.shot("darts",.64)
	g.leave()
	g.service.clear()
	g.enter_zone("casino")
	g.intro=0
	await g.shot("new_floor",.37)
	g.choose_view("toss")
	await g.shot("oracle_floor",.71)
	g.leave()
	await g.get_tree().create_timer(.53).timeout
	g.actions.menu(g,true)
	g.actions.index=7
	await g.shot("new_pockets",.22)
	g.actions.choose(g,7)
	await g.shot("flask",.921)
	await g.shot("swig",.685)
	g.actions.reset()
	g.choose_view("roulette")
	await g.get_tree().create_timer(.61).timeout
	g.action("pick0")
	g.action("pick0")
	g.controls.grab(g,g.cam.unproject_position(g.r_table.global_position+g.chip_position(0,-1)))
	g.hud.cursor=g.cam.unproject_position(g.r_table.global_position+g.chip_position(9,17))
	g.controls.motion(g.hud.cursor)
	await g.shot("move_bet",.24)
	g.leave()
	g.enter_zone("bar")
	g.intro=0
	await g.shot("vesper_room",.45)
	g.enter_zone("casino")
	g.walk=g.Passage.SIDE+Vector3(-6,1.72,0)
	g.yaw=-PI/2
	g.pitch=.093
	g.intro=0
	await g.shot("green_door",.39)
