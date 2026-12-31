extends SceneTree
var g
var host
var phase=""
var start
var net
var p
var s
const FIRST="AAAAA111111"
const NEXT="BBBBB222222"

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>27000:
		print("TIMEOUT ",phase," ",p.owners," ",p.versions," ",s.video," ",s.programme.data())
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	p=g.library.games
	s=g.cinema.screening
	net.loopback_test=true
	net.internet=false
	net.listed=false
	g.action("party")
	net.nickname="Ivory" if host else "Onyx"
	phase="connect"
	var file="res://dev/parlour-ready.txt"
	if host:
		g.action("host")
		while !net.online: await process_frame
		var f=FileAccess.open(file,FileAccess.WRITE)
		f.store_string("ready")
		f.close()
	else:
		while !FileAccess.file_exists(file): await create_timer(.09).timeout
		DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
		net.address="127.0.0.1"
		g.action("join")
	while !net.online or net.people.size()!=2: await process_frame
	s.suspended=true
	g.enter_zone("cinema")
	phase="projection room"
	if host: g.cinema.cue(g,"moon")
	while !s.revision: await process_frame
	await create_timer(.1).timeout
	assert(g.cinema.palace.headline=="Moon Cheese")
	if !host: g.cinema.cue(g,"prix")
	assert(s.revision==1)
	print("Shared house reel, marquee and host-only changes passed")
	var q=s.programme
	phase="guest queue"
	await create_timer(.55).timeout
	if !host: q.request(g,s,"add",FIRST)
	while s.video!=FIRST: await process_frame
	if host: q.request(g,s,"add",NEXT)
	while !q.items: await process_frame
	assert(q.current=="Onyx" and q.items[0]==[NEXT,"Ivory",1] and q.needed==2)
	assert(net.relay.valid("table",net.relay.restore(JSON.parse_string(JSON.stringify(q.data())))))
	phase="skip"
	if !host:
		q.request(g,s,"remove",NEXT)
		q.request(g,s,"vote")
		q.request(g,s,"vote")
	else:
		while q.votes.size()!=1: await process_frame
		await create_timer(.36).timeout
		assert(q.votes.size()==1 and q.items.size()==1)
		q.request(g,s,"vote")
	while s.video!=NEXT: await process_frame
	assert(!q.items and !q.votes)
	print("Guest queued, host queued, duplicate vote ignored and majority advanced")
	if host:
		await create_timer(.35).timeout
		s.duration=2.
		s.at=2.
		s.waiting=false
	while s.video: await process_frame
	phase="record"
	g.enter_zone("library")
	var d=g.library.deck
	g.walk=g.roots.library.to_global(Vector3(-3.8,1.72,2.72))
	await create_timer(.46).timeout
	if !host: net.command("table",["library","record",2])
	while d.selected!=2 or d.playing!=2: await process_frame
	assert(net.relay.valid("table",net.relay.restore(JSON.parse_string(JSON.stringify(d.packet())))))
	print("Shared library record playing")
	phase="suite record"
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(g.suite_deck.at+Vector3(0,1.72,-1.7))
	await create_timer(.5).timeout
	p.open(g,"records")
	if !host:
		p.ui.action(g,p,"next")
		p.ui.action(g,p,"play")
	while g.suite_deck.playing!=1: await process_frame
	assert(d.playing==-1 and d.selected==2 and g.suite_deck.selected==1)
	assert(net.relay.valid("table",net.relay.restore(JSON.parse_string(JSON.stringify(g.suite_deck.packet())))))
	p.close(g)
	g.enter_zone("library")
	assert(d.playing==2 and g.suite_deck.playing==-1)
	print("Independent shared suite and library records passed")
	for i in 2:
		phase=p.KINDS[i]
		g.walk=g.roots.library.to_global(p.DESKS[i]+Vector3(0,.70,1.61))
		await create_timer(.47).timeout
		p.open(g,phase)
		if !host:
			while !p.owners[i]: await process_frame
		p.start(g,"party")
		while p.owners[i].size()!=2: await process_frame
		if host:
			if i: p.move(g,[42,35,0])
			else: p.move(g,[52,36,0])
		else:
			while p.game.side!= -1: await process_frame
			assert(p.motion[i].started>=0.)
			while !p.can_move(g): await process_frame
			if i: p.move(g,[17,26,0])
			else: p.move(g,[12,28,0])
		while p.game.log.size()<2: await process_frame
		assert(net.relay.valid("table",net.relay.restore(JSON.parse_string(JSON.stringify(p.packet(i))))))
		await create_timer(.47).timeout
		assert(p.motion[i].hand.visible and p.motion[i].moving.position.y>.10)
		while p.motion[i].started>=0: await process_frame
		print(phase," animation synced ",p.game.log)
		await create_timer(.3 if host else .53).timeout
		p.close(g)
	phase="darts"
	g.walk=g.roots.library.to_global(Vector3(3.78,1.72,1.76))
	g.choose_view("darts2")
	await create_timer(.81).timeout
	var duel=g.lounge.duels
	duel.level=0
	if !host:
		while duel.states[4].phase!="offer": await process_frame
	g.action("challenge")
	while duel.states[4].phase!="play": await process_frame
	if host: g.lounge.games.play(g,Vector2.ZERO)
	while g.lounge.boards[2].scores!=[50]: await process_frame
	print("Library 501 match, shared bullseye")
	await create_timer(.37 if host else .54).timeout
	g.leave()
	g.leave()
	g.enter_zone("gallery")
	assert(d.playing==-1 and !d.speaker.playing)
	print("No library audio on Level II")
	await create_timer(.56 if host else .18).timeout
	g.front_door()
	quit()
