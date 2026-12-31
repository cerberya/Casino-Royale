extends SceneTree
func _initialize():
	run.call_deferred()

func timeout():
	print("FAIL timeout")
	quit(1)

func run():
	create_timer(23.).timeout.connect(timeout)
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var host=OS.get_cmdline_user_args().has("host")
	var net=g.party
	net.loopback_test=true
	net.internet=false
	net.listed=false
	g.action("party")
	net.nickname="Front" if host else "Rear"
	if host: g.action("host")
	else:
		net.address="127.0.0.1"
		g.action("join")
	while !net.online or net.people.size()!=2: await process_frame
	g.enter_zone("casino")
	g.walk=g.TOSS+Vector3(0,1.72,2.21)+(Vector3.ZERO if host else g.SECOND)
	g.choose_view("toss")
	while !net.live.rows or g.transitioning: await process_frame
	await create_timer(.5).timeout
	assert(net.live.rows.size()==1 and net.live.rows.has(net.me))
	if host:
		assert(net.tables.toss.members.size()==1 and net.tables.toss_rear.members.size()==1)
	print("Independent Party seat ",net.live.address)
	g.action("flip")
	while net.live.round_id==0: await process_frame
	print("Round started ",net.live.address)
	await create_timer(3.0 if host else 2.6).timeout
	g.front_door()
	quit()
