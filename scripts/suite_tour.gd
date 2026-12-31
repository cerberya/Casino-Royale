extends RefCounted
func run(g):
	g.start_mode("gambit")
	if OS.get_cmdline_user_args().has("--small"):
		g.enter_zone("casino")
		g.fade=0
		for seat in ["blackjack","roulette","baccarat","toss","slots","holdem"]:
			g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
			g.choose_view(seat)
			await g.shot("small_"+seat,.74)
			var before=g.bank.stake_idx
			for entry in g.hud.buttons:
				if entry[1]=="plus":
					g.hud.click(entry[0].get_center())
					break
			print(seat," at ",g.get_window().size," scale ",g.hud.interface_scale," chip test ",g.bank.stake_idx==before+1)
			g.leave()
			g.bank.stake_idx=before
		g.front_door()
		return
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(2.57,1.72,.65))
	g.pitch=-.205
	g.intro=0.
	g.fade=0.
	await g.shot("cart",.59)
	g.action("interact")
	await g.shot("room_service",.77)
	g.action("champagne")
	g.yaw=.65
	g.pitch=-.07
	await g.shot("champagne",.8)
	g.action("sip")
	await g.shot("champagne_sip",.81)
	await g.get_tree().create_timer(.96).timeout
	g.yaw=0
	g.pitch=-.2
	await g.get_tree().create_timer(.25).timeout
	g.action("interact")
	await g.get_tree().create_timer(.67).timeout
	g.action("whiskey")
	await g.shot("room_whiskey",.72)
	for j in 4:
		g.action("sip")
		while g.service.stage=="sip": await g.get_tree().process_frame
	g.enter_zone("casino")
	g.choose_view("blackjack")
	await g.shot("tipsy",.85)
	g.buzz.level=.98
	g.buzz.visible_level=.98
	await g.shot("drunk",.6)
	g.pause_game(true)
	await g.shot("drink_options",.2)
	g.pause_game(false)
	g.buzz.reset(g)
	g.leave()
	for seat in ["baccarat","blackjack","roulette","toss","slots","holdem"]:
		g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
		g.choose_view(seat)
		await g.shot("compact_"+seat,.62)
		if seat=="holdem":
			g.action("deal")
			await g.shot("compact_hand",.73)
		if seat=="roulette":
			g.hud.cursor=Vector2(500,350)
			g.action("pick0")
			g.action("pick3")
			await g.shot("multi_bet",.31)
			var hit=false
			for entry in g.hud.buttons:
				if entry[1]=="pick1":
					hit=g.hud.click(entry[0].get_center())
					break
			print("Scaled roulette buttons ",hit," stake ",g.bank.on_felt()," scale ",g.hud.interface_scale)
		g.leave()
	g.front_door()
