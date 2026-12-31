extends SceneTree
# Start two copies with -- host and -- guest to check local Party playback.
var host=false
var g
var s
var start
var phase=""
var ID="jNQXAC9IVRw"

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	if OS.get_cmdline_user_args().has("archive"): ID="print:01"
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>37000:
		print("TIMEOUT ",phase," ",s.player.message," ",s.player.status," ",s.payload())
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var net=g.party
	s=g.cinema.screening
	net.loopback_test=true
	net.internet=false
	net.listed=false
	g.action("party")
	net.nickname="Booth" if host else "Balcony"
	var path="res://dev/cinema-ready.txt"
	phase="setup"
	if host:
		g.action("host")
		while !net.online: await process_frame
		g.enter_zone("cinema")
		s.muted=true
		if ID=="print:01":
			g.cinema.archive.cycle(g,1)
			g.cinema.archive.cycle(g,3)
			g.cinema.auditorium.interior.turn(g)
			assert(net.relay.valid("table",["dimmer",1]) and !net.relay.valid("table",["dimmer",6]))
			assert(net.relay.valid("table",["billboards",g.cinema.archive.order]))
		s.change(g,ID,0.,true)
		while s.waiting or s.position()<1.: await process_frame
		s.change(g,ID,3.,false)
		await create_timer(.75).timeout
		assert(net.relay.valid("table",net.relay.restore(JSON.parse_string(JSON.stringify(s.payload())))))
		var file=FileAccess.open(path,FileAccess.WRITE)
		file.store_string("ready")
		file.close()
		phase="await guest"
		while net.positions.size()!=2: await process_frame
		var other=net.people.keys().filter(func(i): return i!=1)[0]
		while net.positions.get(other,[""])[0]!="cinema": await process_frame
		while net.positions[other][3][net.Pose.SEAT]!=net.Pose.SEATS.find("film"): await process_frame
		if ID=="print:01":
			assert(g.cinema.archive.order[1]==0 and g.cinema.archive.order[3]==5)
			assert(g.cinema.auditorium.interior.remote_until>0.)
			print("Guest changed the middle poster and opened the house doors on both peers")
		s.change(g,ID,6.,true)
		print("Host advancing after guest took seat")
		await create_timer(3.8).timeout
		print("Host ",s.player.status," vs ",s.position())
		assert(s.player.status.state==1 and absf(s.player.status.at-s.position())<1.25)
		g.enter_zone("foyer")
		assert(s.player.pid==-1)
		await create_timer(2.).timeout
		s.change(g,"",0.,false)
		await create_timer(1.).timeout
	else:
		while !FileAccess.file_exists(path): await create_timer(.1).timeout
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		net.address="127.0.0.1"
		g.action("join")
		phase="late arrival"
		while !net.online or !s.video: await process_frame
		assert(s.video==ID and !s.playing and absf(s.position()-3.)<.1)
		assert(s.player.pid==-1)
		s.change(g,"",0.,false)
		assert(s.video==ID)
		print("Late join received paused clock, guest cannot replace programme")
		g.enter_zone("cinema")
		s.muted=true
		phase="cue"
		while int(s.player.status.get("state",-1)) not in [2,5]: await process_frame
		if ID=="print:01":
			var rack=g.cinema.archive
			assert(rack.order[3]==4 and rack.order[1]==11 and g.cinema.auditorium.interior.setting==1)
			phase="poster request"
			g.walk=g.roots.cinema.to_global(Vector3(rack.DISPLAY[1],1.72,16.9))
			await create_timer(.5).timeout
			rack.use(g,"poster_1")
			while rack.order[1]!=0: await process_frame
			phase="new poster request"
			g.walk=g.roots.cinema.to_global(Vector3(rack.DISPLAY[3],1.72,16.9))
			await create_timer(.5).timeout
			rack.use(g,"poster_3")
			while rack.order[3]!=5: await process_frame
			phase="door request"
			g.walk=g.roots.cinema.to_global(Vector3(0,1.72,9.51))
			await create_timer(.5).timeout
			rack.use(g,"stalls_door")
			while g.cinema.auditorium.interior.remote_until==0.: await process_frame
			await create_timer(.75).timeout
			assert(g.cinema.floorplan.door_gap>1.3)
		print("Cued ",s.player.status)
		g.walk=g.cinema.seats[20]+g.roots.cinema.basis*Vector3(0,1.72,.76)
		g.choose_view("film")
		phase="sync"
		while !s.playing or s.player.status.get("state",-1)!=1: await process_frame
		await create_timer(1.7).timeout
		print("Guest ",s.player.status," vs ",s.position())
		assert(absf(s.player.status.at-s.position())<1.25)
		g.leave()
		while net.positions[1][0]!="foyer": await process_frame
		assert(s.player.texture and s.playing and s.position()>9.)
		print("Host left room, guest still watching from aisle")
		while s.video: await process_frame
		assert(s.player.pid==-1)
	print("Party cinema passed ",net.me)
	g.front_door()
	quit()
