extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.intro=0
	g.fade=0
	g.walk=g.roots.suite.to_global(Vector3(0,1.72,1.54))
	g.pitch=-.14
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.take_drag()
	await g.get_tree().create_timer(1.89).timeout
	g.action("grip")
	g.toast_time=0
	await g.shot("dual",.59)
	g.service.restore(g,{"drink":"Champagne","sips":4})
	await g.shot("dual_flute",.43)
	g.extinguish()
	g.toast_time=0
	var net=g.party
	net.set_process(false)
	net.me=1
	net.code="DEMO"
	net.online=true
	net.people={1:"Oscar",2:"Vivian"}
	var actor=net.avatar(2)
	var stage=preload("res://scripts/gestures.gd")
	var style=stage.sample(g)
	style[stage.GLASS]=0
	style[stage.WATCH]=8
	net.positions={1:["suite",g.walk,0.,stage.sample(g)],2:["suite",g.walk-Vector3.BACK*1.52,PI,style]}
	for frame in 20: actor.update_pose(g,net,2,net.positions[2],.016)
	await g.shot("cheers_prompt",.32)
	g.cheers.begin(g,1,2)
	while g.cheers.partner and g.cheers.elapsed<.87:
		actor.update_pose(g,net,2,net.positions[2],.016)
		await g.get_tree().process_frame
	await g.shot("cheers",.025)
	g.cheers.reset()
	actor.queue_free()
	net.online=false
	net.set_process(true)
	g.service.clear()
	g.enter_zone("casino")
	g.choose_view("blackjack")
	await g.shot("new_blackjack",.73)
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.action("deal")
	await g.shot("blackjack_deal",.89)
	for id in ["blackjack","roulette","baccarat","toss","holdem"]:
		if id!="blackjack":
			g.enter_zone("bar" if id=="holdem" else ("coin" if id.begins_with("pool") else "casino"))
			g.choose_view(id)
			await g.get_tree().create_timer(.62).timeout
			g.service.restore(g,{"drink":"Champagne","sips":4})
		g.action("glass")
		await g.shot("coaster_"+id,.73)
		g.leave()
	g.front_door()
