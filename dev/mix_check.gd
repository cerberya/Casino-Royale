extends SceneTree

func _initialize():
	var scene=load("res://casino.tscn").instantiate()
	root.add_child.call_deferred(scene)
	await process_frame
	scene.enter_zone("casino")
	scene.stage_tick(2.0)
	var audio=scene.sounds.breath
	var samples=audio.data
	var scale=db_to_linear(scene.draw_sound.volume_db)
	var top=0.
	var squares=0.
	for i in range(0,samples.size(),2):
		var p=samples.decode_s16(i)*scale/32768.0
		top=maxf(top,absf(p))
		squares+=p*p
	print("Drag levels (dBFS), peak ",linear_to_db(top)," rms ",linear_to_db(sqrt(2*squares/samples.size())))
	print("Chatter seconds ",scene.chatter.stream.get_length(),", loop boundary ",scene.chatter.stream.loop_end," level dB ",scene.chatter.volume_db)
	if OS.get_cmdline_user_args().has("--write"):
		audio.save_to_wav(ProjectSettings.globalize_path("res://dev/draw-test.wav"))
	print("Check music and chatter players ",scene.music.stream!=scene.chatter.stream)
	var atm=measure(scene.atm_sound.stream,scene.atm_sound.volume_db)
	var old=measure(scene.sounds.till,1.0)
	print("ATM peak and RMS (dBFS) ",atm," vs original ",old)
	if OS.get_cmdline_user_args().has("--write"):
		scene.atm_sound.stream.save_to_wav(ProjectSettings.globalize_path("res://dev/atm-test.wav"))
	var quiet=atm.x<-35 and atm.y<old.y-15 and atm.y>-65
	quit(1 if top>.018 or top<.00001 or !quiet else 0)

func measure(audio,db):
	var data=audio.data
	var peak=0.
	var sum=0.
	for i in range(0,data.size(),2):
		var value=data.decode_s16(i)/32768.0
		peak=maxf(peak,absf(value))
		sum+=value*value
	return Vector2(linear_to_db(peak)+db,linear_to_db(sqrt(2*sum/data.size()))+db)
