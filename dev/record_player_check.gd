extends "res://dev/level_check.gd"

func seek(d,seconds):
	d.since=d.now()-seconds
	d.changed=d.since-d.delay
	d.update(g)

func tip(d):
	return d.arm.transform*d.pickup.transform*Vector3(-.11302,-.02407,.16429)-d.platter.position

func radius(d):
	var p=tip(d)
	return Vector2(p.x,p.z).length()

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.music.play()
	g.start_mode("gambit")
	var p=g.library.games
	for room in ["library","suite"]:
		g.enter_zone(room)
		var d=g.record_player()
		face(d.at.x,d.at.z-1.7,PI,"records")
		assert(p.active=="records" and !d.disc.visible)
		assert(d.zone_id==room and absf(d.arm.rotation.y-d.PARK)<.001)
		for i in 3:
			if i: tap(KEY_RIGHT)
			assert(d.focus==i)
			tap(KEY_ENTER)
			assert(d.selected==i and d.busy() and d.playing==-1)
			if i:
				assert(d.records[i-1].is_visible_in_tree())
				seek(d,-d.delay+.39)
				assert(d.lift>.11 and d.arm.rotation.y>.36)
			seek(d,-2.)
			assert(d.records[i].is_visible_in_tree() and d.hands[0].visible)
			seek(d,-.55)
			assert(d.lift>.12 and d.arm.rotation.y<.48 and d.arm.rotation.y>.20)
			seek(d,.4)
			assert(d.playing==i and d.speaker.playing and g.music.stream_paused)
			assert(d.disc.position.is_equal_approx(d.rest))
			assert(absf(tip(d).y-.01783)<.0002 and radius(d)>.14)
			assert(d.records[i].basis.orthonormalized().is_equal_approx(d.platter.basis))
			var start=d.platter.rotation.y
			seek(d,.85)
			assert(absf(angle_difference(start,d.platter.rotation.y)+PI/2)<.03)
			var length=d.tracks[i].get_length()
			seek(d,length-.95)
			assert(radius(d)<.067 and radius(d)>.058 and d.lift<.001)
			seek(d,length-.42)
			assert(d.lift>.12)
			seek(d,length-.04)
			start=d.platter.rotation.y
			seek(d,length+.04)
			assert(absf(angle_difference(start,d.platter.rotation.y)+.08*d.RPM)<.03)
			assert(radius(d)>.14 and d.lift<.001)
			assert(g.party.relay.valid("table",d.packet()))
		tap(KEY_M)
		assert(d.playing==-1)
		tap(KEY_M)
		assert(d.playing==2)
		tap(KEY_ESCAPE)
		tick(.42)
		assert(d.playing==2 and g.cam.fov==60.)
		if room=="suite":
			assert(g.library.deck.playing==-1 and g.library.deck.selected==2)
			face(d.at.x,d.at.z-1.7,PI,"records")
			p.ui.action(g,p,"stop")
			assert(d.busy() and d.playing==-1)
			seek(d,-.6)
			assert(absf(d.arm.rotation.y-d.PARK)<.001)
			seek(d,.01)
			assert(!d.disc.visible and !g.music.stream_paused)
			tap(KEY_ESCAPE)
		print(room," passed all three pressings, pickup travel, spin, repeat, mute and exit")
	g.enter_zone("library")
	assert(g.library.deck.playing==2 and g.suite_deck.selected==-1)
	g.enter_zone("foyer")
	assert(g.library.deck.playing==-1 and !g.music.stream_paused)
	print("Room playback isolation and hotel stop passed")
	g.front_door()
	g.music.stop()
	await create_timer(.45).timeout
	quit()
