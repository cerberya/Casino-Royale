extends SceneTree
var g
var net
var host
var status="start"
var seen={}
var start
var result
const Pose=preload("res://scripts/gestures.gd")

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>42500:
		print("FAIL ",status," ",seen," ",net.status," ",g.cheers.sent," ",g.cheers.offered)
		quit(1)
	if net and net.online and net.visitors:
		var actor=net.visitors.values()[0]
		if !actor.visible or !actor.glass: return false
		if actor.cig.visible and actor.glass.visible and actor.pose[Pose.DUAL]: seen.dual=true
		if actor.rest and actor.rest.visible and actor.glass.visible:
			seen.placed=true
			if actor.pose[Pose.SEAT]==6 and actor.rest.global_position.distance_to(g.lounge.pools[0].base.global_position)<2.: seen.pool=true
		if actor.active==6 and actor.props and actor.props.root.visible: seen.flask=true
		if g.cheers.progress>.994:
			var a=g.service.glass.to_global(Vector3.UP*g.service.TOP[g.service.index])
			var b=actor.glass.to_global(Vector3.UP*g.service.TOP[actor.drink])
			var radii=.96*(g.service.RIM[g.service.index]+g.service.RIM[actor.drink])
			if absf(a.distance_to(b)-radii)<.007: seen.contact=true
	return false

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-cheers.json"
	if net.internet:
		net.relay.domain=net.relay.DEFAULT_DOMAIN if OS.get_cmdline_user_args().has("remote") else net.relay.LOCAL
	net.public_listing=false
	net.listed=false
	g.action("party")
	net.nickname="Oscar" if host else "Violet"
	status="connect"
	if host:
		g.action("host")
		while !net.online: await process_frame
		var f=FileAccess.open(path,FileAccess.WRITE)
		f.store_string(net.code if net.internet else "127.0.0.1")
		f.close()
	else:
		while !FileAccess.file_exists(path): await create_timer(.15).timeout
		var invite=FileAccess.get_file_as_string(path)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if net.internet: net.code=invite
		else: net.address=invite
		g.action("join")
	while !net.online or net.people.size()!=2: await process_frame
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(-.757 if host else .757,1.72,1.1))
	g.yaw=-PI/2 if host else PI/2
	status="getting a drink"
	assert(!g.cheers.other(g))
	g.service.restore(g,{"drink":"Champagne" if host else "Whiskey","sips":4})
	await create_timer(.6).timeout
	var peer=net.people.keys().filter(func(i): return i!=net.me)[0]
	while g.cheers.other(g)!=peer: await process_frame
	status="invite"
	if host: key(KEY_Y)
	else:
		while g.cheers.offered!=peer: await process_frame
		key(KEY_Y)
	while !g.cheers.partner: await process_frame
	status="clink"
	while g.cheers.partner: await process_frame
	assert(g.cheers.hits==1 and seen.has("contact") and g.service.remaining==4)
	print("CHEERS PASSED ",net.me," rims meet and sips unchanged")
	status="dual"
	key(KEY_C)
	await create_timer(1.82).timeout
	key(KEY_Z)
	await process_frame
	while !seen.has("dual"): await process_frame
	assert(g.service.dual and !g.bare_hand.visible)
	await create_timer(.6).timeout
	status="placed"
	g.enter_zone("casino")
	g.choose_view("blackjack")
	await create_timer(.95).timeout
	key(KEY_Q)
	await create_timer(.8).timeout
	assert(g.service.down and g.bare_hand.visible and g.service.mat.visible)
	while !seen.has("placed"): await process_frame
	await create_timer(.48).timeout
	key(KEY_Q)
	await create_timer(.77).timeout
	assert(!g.service.down and !g.service.mat.visible)
	key(KEY_X)
	g.leave()
	print("DUAL AND TABLE PASSED ",net.me)
	status="shared pool"
	g.enter_zone("coin")
	g.walk=g.roots.coin.to_global(Vector3(-3.57+(.68 if host else -.68),1.72,2.64))
	g.choose_view("pool0")
	await create_timer(.81).timeout
	key(KEY_Q)
	while !seen.has("pool"): await process_frame
	var pool=g.lounge.current
	if !host: g.lounge.games.play(g,Vector2(4.8,.07))
	while pool.shots<1 or pool.rolling: await process_frame
	assert(pool.pos[0].distance_to(Vector2(-.73,0))>.1)
	print("POOL PASSED ",net.me," ",pool.pos[0])
	await create_timer(.43).timeout
	if host: key(KEY_R)
	while pool.shots>0: await process_frame
	g.leave()
	status="shared darts"
	g.walk=g.roots.coin.to_global(Vector3(-6.92,1.72,-4.01))
	g.choose_view("darts0")
	await create_timer(.89).timeout
	var board=g.lounge.current
	if host: g.lounge.games.play(g,Vector2(0,.272))
	while board.total!=60: await process_frame
	await create_timer(.35).timeout
	if !host: g.lounge.games.play(g,Vector2(0,0))
	while board.total!=110: await process_frame
	print("DARTS PASSED ",net.me," ",board.scores)
	g.leave()
	g.walk.x+=1.45 if host else -1.45
	await create_timer(.73).timeout
	key(KEY_TAB)
	key(KEY_8)
	while !seen.has("flask"): await process_frame
	print("FLASK PASSED ",net.me)
	if host: await create_timer(.5).timeout
	g.front_door()
	quit()
