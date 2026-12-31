extends RefCounted

func run(g):
	g.set_process(false)
	g.set_process_input(false)
	g.start_mode("gambit")
	g.using_pipe=false
	for seat in g.service.Rest.TABLES:
		g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
		g.choose_view(seat)
		g.intro=0.
		g.fade=0.
		g.take_drag()
		for i in 52: g._process(.04)
		g.take_drag()
		for i in 49: g._process(.04)
		if seat=="blackjack":
			g.action("ash")
			for i in 35:
				g._process(.04)
				if i in [4,12,19,25]: await g.shot("tap_"+str(i),.08)
		if seat in ["holdem","toss","roulette"]:
			for drag in 4:
				g.take_drag()
				for i in 45: g._process(.04)
		g.action("out")
		for i in 51:
			g._process(.04)
			if seat=="blackjack" and OS.get_cmdline_user_args().has("--frames"):
				await g.shot("tray_frames/%02d"%i,.02)
			if i==13: await g.shot("ash_"+seat,.103)
			if i==28: await g.shot("press_"+seat,.102)
			if i==50 and seat=="blackjack": await g.shot("stub",.108)
		g.leave()
