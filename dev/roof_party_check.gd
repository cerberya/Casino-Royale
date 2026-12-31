extends SceneTree
var g
var net
var host
var status="init"
var start
func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>72000:
		print("FAIL ",status," ",net.status," ",g.club.network.duel.states[2])
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-roof.json"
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
	status="lift"
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(7.4,1.72,-6.39))
	g.yaw=-PI/4.
	g.nearest()
	g.use_target()
	assert(g.seat=="lift")
	g.action("floor3")
	while g.zone!="roof": await process_frame
	await create_timer(.58).timeout
	var chairs=g.rooftop.chairs
	var index=1 if host else 4
	var chair=chairs[index]
	g.walk=chair.to_global(Vector3(0,1.72,1.36))
	g.yaw=chair.rotation.y
	g.nearest()
	assert(g.focus=="sofa")
	g.use_target()
	assert(g.seat=="sofa")
	status="sitting"
	g.service.restore(g,{"drink":"Martini","sips":4})
	await create_timer(.68).timeout
	g.action("glass")
	assert(g.service.down)
	while !net.visitors or !net.visitors.values()[0].visible or !net.visitors.values()[0].seated: await process_frame
	var guest=net.visitors.values()[0]
	assert(guest.position.distance_to(chairs[5-index].global_position)<.6)
	print(net.nickname," sees the other player seated across the hearth")
	while !guest.rest or !guest.rest.visible: await process_frame
	assert(guest.rest.global_position.distance_to(g.rooftop.coaster(g,(5-index)*3))<.01)
	await create_timer(.73).timeout
	assert(g.service.glass.global_position.distance_to(g.rooftop.coaster(g,index*3)+Vector3.UP*.009)<.01)
	g.leave()
	await create_timer(.6).timeout
	status="putting"
	g.walk=g.roots.roof.to_global(Vector3(8.91,1.72,6.06))
	g.yaw=0.
	g.nearest()
	g.use_target()
	assert(g.seat=="putt")
	await create_timer(.61).timeout
	var p=g.rooftop.putt
	var d=g.club.network.duel
	var before=g.bank.balance
	if host: g.action("challenge")
	else:
		while d.states[2].phase!="offer": await process_frame
		g.action("challenge")
	while !d.playing(2): await process_frame
	var stake=d.states[2].stake
	assert(g.bank.balance==before-stake)
	var path2=[Vector2(-.7,-1.75),p.HOLES[1]]
	var routes=[[p.HOLES[0]],path2,[Vector2(-2.75,1.04),Vector2(.3,-.48),Vector2(2.85,-.6),p.HOLES[2]]]
	if !host: routes[0].push_front(Vector2(-1.,0))
	while d.playing(2):
		await process_frame
		var m=d.states[2]
		if !d.can_roll(g,m): continue
		var j=m.card[m.turn][m.hole]
		status="stroke %s/%s"%[m.hole,j]
		var to=routes[m.hole][j]
		var e=InputEventMouseButton.new()
		e.position=p.pixel(g,to)
		e.button_index=MOUSE_BUTTON_LEFT
		e.pressed=true
		g._input(e)
		assert(p.charging)
		p.charge=(sqrt(2.*p.DRAG*(p.pos.distance_to(to)+(.24 if to==p.HOLES[m.hole] else 0.)))-.49)/6.12
		e.pressed=false
		g._input(e)
	var final=d.states[2]
	print(final.card," payout ",g.bank.balance-before)
	assert(final.winner==0 and final.totals==[7,8])
	assert(g.bank.balance==before+(stake if host else -stake))
	var settled=g.bank.balance
	for attempt in 2:
		status="rematch "+str(attempt)
		if host:
			await create_timer(.25).timeout
			g.action("challenge")
		else:
			while d.states[2].phase!="offer": await process_frame
			g.action("challenge")
		while !d.playing(2): await process_frame
		assert(g.bank.balance==settled-stake)
		if attempt==0 and host:
			await create_timer(.48).timeout
			var m=d.states[2]
			# Finish a tied last hole without playing a second full round.
			m.hole=2
			m.card=[[2,3,3],[2,3,3]]
			m.totals=[8,8]
			m.done=[false,true]
			assert(!d.request(g,m.ids[1],"putt",[2,m.v,1.,0.,.8]))
			assert(!d.request(g,m.ids[0],"putt",[2,m.v,1.,0.,1.1]))
			d.Green.land(g,d,m,[p.HOLES[2],true])
		elif attempt==1 and !host:
			g.leave()
			assert(g.seat=="putt")
			g.leave()
			assert(g.seat=="floor")
		while d.playing(2): await process_frame
		if attempt==0:
			assert(d.states[2].winner==-1 and g.bank.balance==settled)
		else:
			assert(d.states[2].winner==0 and g.bank.balance==settled+(stake if host else -stake))
	print("Tie, invalid putts, rematch and forfeit passed")
	if host: g.leave()
	print("ROOFTOP PARTY PASSED ",net.me)
	if host: await create_timer(.84).timeout
	g.front_door()
	quit()
