extends SceneTree
# End-to-end test. Pass the two digit archive number after -- to choose a print.
var g
var screen
var start
var hall
var title
var num

func _initialize():
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>85000:
		print("TIMEOUT ",title," ",screen.player.message," ",screen.player.status)
		quit(1)
	return false

func place(x,z,angle,tilt=0.):
	g.walk=hall.to_global(Vector3(x,5.32,z))
	g.yaw=hall.rotation.y+angle
	g.pitch=tilt
	for i in 5: await process_frame

func tap(key):
	var e=InputEventKey.new()
	e.keycode=key
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)

func still(file):
	if DisplayServer.get_name()=="headless": return
	g.hud.hide()
	for i in 4: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://previews/cinema_"+file+".png")
	g.hud.show()

func run():
	num=int(OS.get_cmdline_user_args()[0])-1
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.start_mode("gambit")
	g.enter_zone("cinema")
	g.fade=0.
	g.intro=0.
	hall=g.roots.cinema
	screen=g.cinema.screening
	var archive=g.cinema.archive
	title=archive.TITLES[num]
	await place((5.5-num)*.622,11.86,PI,-.25)
	assert(g.focus=="print_"+str(num))
	tap(KEY_E)
	await create_timer(.57).timeout
	assert(archive.carrying==num and !archive.tins[num].visible)
	await place(-2.11,10.86,.4,-.065)
	assert(g.focus=="arc_lamp",g.focus)
	tap(KEY_E)
	assert(archive.loaded==num and !archive.held.visible)
	while screen.waiting or screen.player.frames<5:
		if screen.player.failed:
			print(screen.player.message)
			quit(1)
			return
		await process_frame
	assert(g.cinema.film.albedo_texture==screen.player.texture)
	assert(g.cinema.palace.headline==title)
	await place(0,5.29,0,.06)
	g.cam.fov=68
	var scenes=OS.get_cmdline_user_args().has("scenes")
	if scenes:
		assert(num==1)
		tap(KEY_U)
		for i in 5: await process_frame
		assert(screen.panel.open and screen.panel.next_scene(screen)==1284.)
		if DisplayServer.get_name()!="headless":
			root.get_texture().get_image().save_png("res://previews/cinema_sound_scenes.png")
		var click=InputEventMouseButton.new()
		click.position=Vector2(1120,620)
		click.button_index=MOUSE_BUTTON_LEFT
		click.pressed=true
		screen.panel.input(g,screen,click)
		assert(absf(screen.position()-1282.)<.5)
		while screen.player.status.at<1284.25 or !screen.player.status.sound or screen.player.status.peak<=.000001: await process_frame
		assert(screen.panel.next_scene(screen)==3376.)
		print("Skipped to first sound scene at ",screen.player.status.at)
	else:
		screen.change(g,screen.video,186.,true)
		while screen.player.status.at<186.25: await process_frame
	if num==5 or OS.get_cmdline_user_args().has("sound"):
		await create_timer(.7).timeout
		assert(screen.player.status.get("sound",false),str(screen.player.status))
		assert(is_equal_approx(screen.player.status.volume,screen.local_volume*.01))
		print("Sound decoded, volume ",screen.player.status.volume)
	if !scenes:
		await still("projection")
		tap(KEY_U)
	await process_frame
	assert(screen.panel.open)
	screen.panel.action(g,screen,"toggle")
	while screen.player.status.state!=2: await process_frame
	if screen.player.status.get("hasCaptions",false):
		screen.panel.action(g,screen,"captions")
		while screen.player.status.showCaptions: await process_frame
		screen.panel.action(g,screen,"captions")
		while !screen.player.status.showCaptions: await process_frame
		print("Captions toggled")
	screen.panel.action(g,screen,"toggle")
	while screen.player.status.state!=1: await process_frame
	screen.panel.action(g,screen,"exit")
	g.cam.fov=60
	await place(1.64,6.31,0,-.166)
	tap(KEY_E)
	await create_timer(.76).timeout
	assert(g.seat=="film" and screen.playing)
	var old_pid=screen.player.pid
	var old_frames=screen.player.frames
	var old_time=screen.player.status.at
	tap(KEY_ESCAPE)
	assert(g.paused)
	await create_timer(2.).timeout
	assert(screen.player.pid==old_pid and screen.player.frames>old_frames+5)
	assert(screen.player.status.at>old_time+1. and screen.playing)
	assert(absf(screen.player.status.audioTime-screen.player.status.at)<.25)
	tap(KEY_ESCAPE)
	await process_frame
	assert(!g.paused and g.seat=="film" and screen.player.pid==old_pid)
	print("Game menu kept player, frames and clock running")
	print(title," in seat, frames ",screen.player.frames," at ",screen.position()," of ",screen.duration)
	tap(KEY_E)
	await create_timer(.68).timeout
	await place(-2.11,10.86,.4,-.065)
	tap(KEY_E)
	await process_frame
	assert(screen.video=="" and archive.loaded==-1 and archive.tins[num].visible)
	assert(g.cinema.film.albedo_texture==g.cinema.projector.get_texture())
	print("PRINT PASSED ",title," • pickup, load, title, seek, pause, resume, seat, unload")
	quit()
