extends SceneTree
var g

func _initialize():
	run.call_deferred()

func step(dir,count):
	for i in count:
		g.front.tick(g,.016)
		g.rear.tick(g,.016)
		g.slide_floor(Vector3(0,0,dir*.0768))
	print(g.zone," ",g.walk," doors ",g.front.amount," ",g.rear.amount)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.enter_zone("foyer")
	g.walk=Vector3(0,1.72,16.)
	step(-1,68)
	step(0,120)
	assert(g.front.amount==1.)
	step(-1,605)
	step(0,120)
	assert(g.zone=="coin" and g.front.amount==0. and g.rear.amount==0.)
	step(1,676)
	step(0,120)
	assert(g.zone=="foyer" and g.front.amount==0. and g.rear.amount==0.)
	g.enter_zone("casino")
	for c in g.gallery_details.booths:
		g.walk=c.to_global(Vector3(.32,1.72,2.48))
		g.yaw=c.global_rotation.y
		g.nearest()
		assert(g.focus=="sofa")
		g.use_target()
		assert(g.seat=="sofa" and g.aim_pos.distance_to(c.global_position)<1.4)
		g.transitioning=0
		g.leave()
		g.transitioning=0
		assert(g.seat=="floor")
	print("All four gallery booths passed")
	for offset in [g.SECOND,Vector3.ZERO]:
		for item in [["blackjack",g.BJ],["roulette",g.ROU],["toss",g.TOSS],["baccarat",g.BAC]]:
			var p=item[1]+offset
			g.walk=p+Vector3(0,1.72,2.23)
			g.yaw=0.
			g.nearest()
			print(g.focus," ",p)
			assert(g.focus==item[0])
			g.use_target()
			assert(g.seat==item[0] and g.games[g.seat].position.is_equal_approx(p))
			assert(g.aim_pos.distance_to(p)<4.5)
			g.transitioning=0
			match g.seat:
				"roulette":
					g.bank.add_chip(0,-1)
					g.action("spin")
				"toss": g.action("flip")
				_: g.action("deal")
			assert(g.bank.state!="idle")
			g.leave()
			g.transitioning=0
	print("Round trip and eight tables passed")
	quit()
