extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.set_process_input(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.memory.start(g)
	if "--film" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://dev/memory_frames"))
		g.sounds.breath.save_to_wav("res://dev/memory_frames/breath.wav")
		for i in 512:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("res://dev/memory_frames/%04d.jpg"%i,.96)
			g.memory.tick(g,1./24.)
		g.queue_free()
		await process_frame
		await process_frame
		quit()
		return
	for t in [.69,1.42,2.35,3.16,3.62,4.36,6.16,11.18,13.98,14.28,14.975,16.55,19.97]:
		while g.memory.time<t: g.memory.tick(g,minf(.04,t-g.memory.time))
		for i in 5: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://previews/memory_%d.png"%int(t*10))
	g.memory.stop(g)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
