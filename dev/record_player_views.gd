extends "res://dev/record_player_check.gd"

func snap(id):
	g.hud.queue_redraw()
	for n in 3: await RenderingServer.frame_post_draw
	var result=root.get_texture().get_image().save_png("res://dev/record_player/"+id+".png")
	assert(result==OK)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	for room in ["suite","library"]:
		g.enter_zone(room)
		var d=g.record_player()
		g.walk=g.roots[room].to_global(Vector3(d.at.x+.97,1.72,d.at.z-2.97))
		g.yaw=PI-.32
		g.pitch=-.115
		tick(.35)
		g.fade=0
		g.intro=0
		await snap("Hotel" if room=="suite" else "music_corner")
		g.library.games.open(g,"records")
		for k in 2000: d.camera(g)
		g.toast_time=0
		d.pose()
		if room=="suite":
			await snap("Idle")
			if OS.get_cmdline_user_args().has("--film"): await film(d)
		for i in 3:
			d.set_track(g,i,1.06)
			if room=="suite" and i==0:
				seek(d,-2.05)
				await snap("Lifting")
				seek(d,-.44)
				await snap("Cueing")
				seek(d,1.06)
			if room=="library" and i==1:
				d.browse(1)
				d.browse_time=d.now()-.205
				d.pose()
				await snap("flip")
				d.set_track(g,i,1.06)
				for frame in [["extract",1.3],["lower",2.08],["needle",2.89],["records",4.4]]:
					seek(d,frame[1]-d.PLAY_DELAY)
					await snap(frame[0])
			if room=="suite" or i==0: await snap(room+str(i))
		g.library.games.close(g)
	g.queue_free()
	await process_frame
	quit()

func film(d):
	var path="res://dev/record_player/frames"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	d.set_track(g,2,-d.PLAY_DELAY)
	for k in 240:
		var seconds=k/24.0
		if k==192: d.set_track(g,-1,-d.RETURN_TIME,2)
		if k<192: seek(d,seconds-d.PLAY_DELAY-.32)
		else: seek(d,seconds-8.-d.RETURN_TIME)
		g.hud.queue_redraw()
		await RenderingServer.frame_post_draw
		var result=root.get_texture().get_image().save_jpg(path+"/%04d.jpg"%k,.96)
		assert(result==OK)
