extends SceneTree
var g
var s
var start

func _initialize():
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>115000:
		print("TIMEOUT ",s.player.message," ",s.player.status)
		quit(1)
	return false

func check_room(label,point,audible,full):
	g.walk=g.roots.cinema.to_global(point)
	await create_timer(1.3).timeout
	var d=s.player.status
	var peak=d.get("peak",0.)
	for i in 12:
		if !audible or peak>.00001: break
		await create_timer(.5).timeout
		d=s.player.status
		peak=d.get("peak",0.)
	print(label,"  volume ",d.volume," filter ",d.get("cutoff")," peak ",peak," @ ",d.at)
	assert(d.get("filtered",false) and !d.audioError and !d.dialogueError,str(d))
	assert((peak>.00001)==audible,str(d))
	if full: assert(d.volume==.3 and d.cutoff>18000.)
	elif audible: assert(d.volume>0. and d.volume<.09 and d.cutoff<1200.)
	else: assert(!d.volume and AudioServer.is_bus_mute(g.cinema.sound.bus))

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.start_mode("gambit")
	g.enter_zone("cinema")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.cinema.to_global(Vector3(0,5.32,11.))
	s=g.cinema.screening
	var id="print:"+OS.get_cmdline_user_args()[0]
	s.change(g,id,182.,true)
	while s.waiting or s.player.frames<5 or s.player.status.get("at",0)<181.:
		if s.player.failed:
			print("FAILED ",s.player.message)
			quit(1)
			return
		await process_frame
	await check_room("Projection",Vector3(0,5.32,11.),true,true)
	await check_room("Stalls",Vector3(0,1.72,3.),true,true)
	await check_room("Counter",Vector3(-4.69,1.72,10.83),true,false)
	await check_room("Street",Vector3(0,1.72,15.3),false,false)
	await check_room("Mall",Vector3(16,1.72,22),false,false)
	await check_room("Return",Vector3(0,1.72,5.),true,true)
	g.enter_zone("foyer")
	assert(s.player.pid==-1 and AudioServer.is_bus_mute(g.cinema.sound.bus))
	print("AUDIO PASSED ",id)
	quit()
