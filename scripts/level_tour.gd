extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-1.14,1.72,6.32))
	g.yaw=.64
	g.pitch=.182
	await g.shot("west_foyer",.64)
	g.walk=g.roots.foyer.to_global(Vector3(4.79,1.72,3.62))
	g.yaw=-2.36
	g.pitch=-.076
	await g.shot("wall_desk",.5)
	g.enter_zone("gallery")
	g.walk=g.roots.gallery.to_global(Vector3(0,1.72,4.87))
	g.yaw=0.
	g.intro=0.
	await g.shot("level_two",.49)
	g.enter_zone("lanes")
	g.intro=0.
	await g.shot("starlite",.46)
	g.choose_view("bowl")
	await g.shot("bowling",.73)
	g.club.bowl.charge=.8
	g.club.bowl.aim=-.08
	g.club.bowl.launch(g)
	while g.club.bowl.ball_pos.y<15.8: await g.get_tree().process_frame
	await g.shot("rack",.03)
	g.leave()
	g.enter_zone("arcade")
	g.intro=0.
	await g.shot("range",.48)
	g.choose_view("gallery_game")
	await g.shot("golden_six",.76)
	g.action("go")
	await g.shot("range_targets",.4)
	g.leave()
	g.club.midway.won=true
	g.actions.menu(g,true)
	g.actions.index=8
	await g.shot("revolver_wheel",.63)
	g.actions.choose(g,8)
	await g.shot("revolver",.73)
	g.actions.reset()
	g.enter_zone("sports")
	g.intro=0.
	await g.shot("sportsbook",.55)
	g.choose_view("tickets")
	g.action("page0")
	g.action("pick3")
	await g.shot("sports_bets",.75)
	g.action("page4")
	g.action("pick0")
	await g.shot("cup",.25)
	g.action("page2")
	g.action("pick4")
	g.action("go")
	await g.shot("racing",3.81)
	g.leave()
	g.front_door()
