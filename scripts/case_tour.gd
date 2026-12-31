extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-8.89,1.72,3.27))
	g.yaw=PI/2
	g.pitch=0.
	await g.shot("cases_machine",.5)
	g.choose_view("cartons")
	for j in [5,6,7]:
		g.vending.select(g,j)
		await g.shot("case_"+str(j),.75)
		if j==5: await g.shot("case_preview",1.86)
	g.vending.action(g,"buy")
	g.vending.action(g,"buy")
	g.leave()
	g.enter_zone("cinema")
	g.walk=g.roots.cinema.to_global(Vector3(0,1.72,5.61))
	g.intro=0
	g.fade=0
	g.yaw=g.roots.cinema.rotation.y+1.06
	g.pitch=-.2
	g.actions.menu(g,true)
	g.actions.index=1
	await g.shot("case_wheel",.31)
	g.actions.choose(g,1)
	await g.shot("case_lid",.61)
	await g.shot("case_open",.67)
	await g.shot("case_pull",.54)
	await g.shot("case_drawn",.37)
	await g.shot("case_out",1.22)
	g.front_door()
