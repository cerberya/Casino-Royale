extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-5.16,1.72,3.56))
	g.yaw=2.427
	g.pitch=.135
	await g.shot("cinema_door",.52)
	g.enter_zone("cinema")
	g.cinema.override_time=6.38
	g.walk=g.roots.cinema.to_global(Vector3(0,1.72,5.9))
	g.yaw=g.roots.cinema.rotation.y
	g.intro=0
	await g.shot("cinema",.47)
	g.walk=g.roots.cinema.to_global(Vector3(-1.6,1.72,1.46))
	g.choose_view("film")
	g.cinema.entered=-10.
	await g.shot("grand_prix",.88)
	for k in [["race_title",1.41],["whiskey",22.1],["toon_title",27.8],["pip",34.8],["moon",41.],["sierra",52.]]:
		g.cinema.override_time=k[1]
		await g.shot(k[0],.34)
	g.leave()
	g.walk=g.roots.cinema.to_global(Vector3(1.83,1.72,13.51))
	g.yaw=g.roots.cinema.rotation.y-.52
	g.pitch=-.051
	await g.shot("snack_stand",.62)
	g.choose_view("concessions")
	await g.shot("concessions",.73)
	for j in 3: g.action("snack"+str(j))
	await g.shot("snacks",.54)
	g.leave()
	g.walk=g.roots.cinema.to_global(Vector3(1.6,1.72,1.46))
	g.choose_view("film")
	g.cinema.override_time=9.
	await g.shot("movie_snacks",.68)
	g.snacks.eat(g,0)
	await g.shot("popcorn",.385)
	await g.shot("after_snack",.81)
	g.leave()
	g.service.clear()
	g.enter_zone("coin")
	g.choose_view("pool0")
	g.hud.cursor=Vector2(915,381)
	await g.shot("rack_bet",.72)
	g.action("challenge")
	await g.shot("challenge",.39)
	g.lounge.games.play(g,Vector2(5.89,0.))
	await g.shot("break",.62)
	while g.lounge.current.rolling: await g.get_tree().process_frame
	await g.shot("call",.18)
	g.leave()
	g.leave()
	g.choose_view("darts0")
	g.hud.cursor=Vector2(720,256)
	await g.shot("darts_bet",.72)
	g.action("challenge")
	g.lounge.games.play(g,Vector2(0,.273))
	await g.shot("501",.86)
	g.leave()
	g.leave()
	g.front_door()
