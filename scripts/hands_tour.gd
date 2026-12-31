extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.fade=0.
	for item in [["foyer",Vector3(5.62,1.72,-4.62),-PI/4,.094],["gallery",Vector3(6.52,1.72,1.21),-1.24,.029],["suite",Vector3(0,1.72,3.69),PI,-.055]]:
		g.enter_zone(item[0])
		g.intro=0.
		g.walk=g.roots[item[0]].to_global(item[1])
		g.yaw=item[2]
		g.pitch=item[3]
		await g.shot("lift_"+item[0],.46)
		if item[0]=="foyer":
			g.walk=g.roots.foyer.to_global(Vector3(7.44,1.72,-6.44))
			g.pitch=-.09
			await g.shot("lift_call",.31)
	g.enter_zone("foyer")
	g.intro=0.
	g.fit_watch(g.cam,0)
	g.toggle_watch(g.cam)
	await g.shot("wrist_bones",.56)
	g.lower_arm()
	g.fit_watch(g.cam,55)
	g.toggle_watch(g.cam)
	await g.shot("pocket_bones",.86)
	g.lower_arm()
	for i in [0,2,6,7]:
		g.actions.choose(g,i)
		await g.shot("hand_action_"+str(i),.89 if i!=6 else .69)
		g.actions.reset()
	await preload("res://scripts/pipe_tour.gd").new().run(g)
