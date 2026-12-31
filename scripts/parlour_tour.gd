extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("library")
	g.fade=0.
	g.intro=0.
	var lib=g.library
	for wav in lib.deck.tracks: print("Record length and loop ",wav.get_length()," ",wav.loop_end/float(wav.mix_rate))
	var p=lib.games
	for row in [["music_corner",-3.77,2.48,PI,-.21],["library_darts",3.77,1.83,PI,.018],["chess_desk",-4.56,-5.65,0,-.32],["checkers_desk",4.46,-5.65,0,-.32]]:
		while g.transitioning: await g.get_tree().process_frame
		g.walk=g.roots.library.to_global(Vector3(row[1],1.72,row[2]))
		g.yaw=row[3]
		g.pitch=row[4]
		await g.shot(row[0],.4)
		print(row[0]," focus ",g.focus)
		g.action("interact")
		await g.get_tree().create_timer(.61).timeout
		if g.seat=="darts2":
			await g.shot("library_501",.32)
			g.leave()
			await g.get_tree().create_timer(.61).timeout
		elif p.active=="records":
			lib.deck.browse(1)
			await g.shot("flip",.194)
			await g.get_tree().create_timer(.36).timeout
			lib.deck.choose(g,1,1)
			await g.shot("extract",1.13)
			await g.shot("lower",.93)
			await g.shot("needle",.79)
			await g.shot("records",.87)
			p.close(g)
		elif p.active in p.KINDS:
			await g.shot(p.active+"_menu",.25)
			p.start(g,"npc")
			p.select(g,52 if !p.index else 42)
			p.select(g,36 if !p.index else 35)
			await g.shot(p.active+"_lift",.48)
			await g.shot(p.active+"_reply",1.68)
			await g.get_tree().create_timer(.81).timeout
			p.select(g,62 if !p.index else 40)
			await g.shot(p.active,.29)
			p.close(g)
		else: push_error("Missing game at "+row[0])
	var r=lib.reader
	r.open(g,true)
	r.select(g,1)
	r.show_chapter(g,3)
	await g.shot("cover",.091)
	await g.shot("checkout",.58)
	r.action(g,"carry")
	r.advance(g,1)
	await g.shot("turn",.1)
	await g.get_tree().create_timer(.52).timeout
	r.close(g)
	await g.shot("close_book",.26)
	await g.get_tree().create_timer(.55).timeout
	g.enter_zone("foyer")
	r.open(g)
	await g.shot("pocket_library",.38)
	r.close(g)
	g.enter_zone("cinema")
	g.cinema.override_time=6.38
	var s=g.cinema.screening
	s.panel.show_panel(g,s)
	s.panel.listing=true
	await g.shot("cinema_queue",.39)
	s.panel.action(g,s,"exit")
	g.front_door()
	print("Parlour tour complete")
