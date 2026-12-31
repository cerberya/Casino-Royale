extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("casino")
	g.fade=0.
	g.intro=0.
	g.using_pipe=false
	await g.get_tree().create_timer(.62).timeout
	g.set_process(false)
	g.take_drag()
	for i in 101: g._process(1./60.)
	g.take_drag()
	for i in 101: g._process(1./60.)
	for i in 34:
		if i==7: g.action("out")
		g._process(.04)
		if OS.get_cmdline_user_args().has("--frames"):
			await g.shot("flick_frames/%02d"%i,.018)
		if i==18: await g.shot("flick",.12)
