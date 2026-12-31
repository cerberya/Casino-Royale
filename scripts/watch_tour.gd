extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.bank.balance=200000.
	g.walk=g.roots.foyer.to_global(Vector3(6.65,1.72,0))
	g.yaw=-PI/2
	g.pitch=.066
	g.fade=0
	g.intro=0.
	await g.shot("chronos",.39)
	g.walk.x=g.roots.foyer.position.x+9.38
	await g.shot("glass_open",.58)
	g.action("interact")
	g.intro=0.
	await g.shot("showroom",1.12)
	g.walk=g.roots.chronos.to_global(Vector3(2.09,1.72,0))
	g.pitch=-.17
	await g.shot("jeweller",.54)
	g.action("interact")
	await g.shot("catalogue",.66)
	for i in [8,10,24,30,33,40,55]:
		g.action("piece_"+str(i))
		await g.shot("watch_preview"+str(i),.63)
		g.action("take_watch")
		g.action("take_watch")
	g.action("leave")
	await g.get_tree().create_timer(.6).timeout
	g.action("watch")
	await g.shot("pocket_draw",.43)
	await g.shot("pocket",.65)
	g.action("watch")
	await g.get_tree().create_timer(.94).timeout
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(3.27,1.72,4.635))
	g.yaw=-PI/2
	g.pitch=-.167
	g.intro=0
	await g.shot("watch_dresser",.6)
	g.action("interact")
	await g.shot("collection",.76)
	g.action("piece_30")
	g.action("take_watch")
	g.action("leave")
	await g.get_tree().create_timer(.61).timeout
	g.action("watch")
	await g.shot("leather",.6)
	g.lower_arm()
	g.enter_zone("casino")
	g.choose_view("roulette")
	for i in 12: g.action("plus")
	g.action("pick0")
	await g.shot("big_chip",.7)
	g.front_door()
