extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.choose_view("cartons")
	g.vending.key(g,KEY_9)
	await g.shot("briar_shop",.94)
	for j in 2: g.vending.key(g,KEY_ENTER)
	g.leave()
	g.enter_zone("coin")
	g.walk=g.roots.coin.to_global(Vector3(2.81,1.72,5.41))
	g.yaw=-1.33+g.roots.coin.rotation.y
	g.pitch=-.033
	g.intro=0.
	await g.get_tree().create_timer(.75).timeout
	g.set_process(false)
	g.yaw=-1.33+g.roots.coin.rotation.y
	g.pitch=-.033
	g.take_drag()
	for i in 25: g._process(.025)
	await g.shot("briar_light",.25)
	for i in 15: g._process(.025)
	await g.shot("match_shake",.2)
	for i in 18: g._process(.025)
	await g.shot("match_flick",.2)
	for i in 43: g._process(.025)
	await g.shot("briar",.24)
	g.take_drag()
	for i in 31: g._process(.025)
	await g.shot("briar_puff",.22)
	g.extinguish()
	for i in 77: g._process(.025)
	g.club.midway.won=true
	g.actions.choose(g,8)
	for f in [.16,.32,.54,.825]:
		g.actions.prop.first_person(g,f)
		g.hud.queue_redraw()
		await g.shot("six_"+str(roundi(f*1000)),.24)
	g.actions.reset()
	g.set_process(true)
	g.choose_view("pool0")
	await g.get_tree().create_timer(.75).timeout
	g.action("challenge")
	var m=g.lounge.duels.states[0]
	g.lounge.current.strike(g,Vector2(5.7,.03))
	for i in 450: g.lounge.current.tick(g,1./60.)
	m.opening=false
	m.groups=[1,2]
	m.message="Solids vs stripes   •   Clear your group before the 8"
	await g.shot("pool_groups",.27)
	m.hand=1
	g.lounge.current.balls[0].hide()
	g.hud.cursor=Vector2(600,400)
	m.message="Scratch   •   Ball in hand"
	await g.shot("pool_place",.24)
	g.leave()
	g.leave()
	g.using_pipe=false
	g.enter_zone("casino")
	g.choose_view("blackjack")
	g.bank.rng.seed=46
	g.bank.start_hand()
	g.show_hand(false)
	await g.get_tree().create_timer(.85).timeout
	g.take_drag()
	await g.shot("grip",2.)
	g.action("hit")
	await g.shot("tap",.33)
	g.extinguish()
	await g.get_tree().create_timer(.85).timeout
	g.leave()
	g.enter_zone("coin")
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	await g.shot("new_glass",1.3)
