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
	if Time.get_ticks_msec()-start>130000:
		print("FAIL ",status," ",net.status," ",g.club.network.duel.states, g.club.network.tote.state)
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-club.json"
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
	var d=g.club.network.duel
	var b=g.club.bowl
	var a=g.club.midway
	var t=g.club.network.tote
	for i in [0,1]:
		g.enter_zone("arcade" if i else "lanes")
		g.choose_view(d.SEATS[i])
		await create_timer(.99).timeout
		status="offer"
		if host: g.action("challenge")
		else:
			while d.states[i].phase!="offer": await process_frame
			g.action("challenge")
		while !d.playing(i): await process_frame
		assert(g.bank.balance==(19750 if !i else (20000 if host else 19500)))
		print("Funded ",i)
		if i==0:
			status="bowling"
			while d.playing(0):
				var m=d.states[0]
				if d.can_roll(g,m) and !g.transitioning:
					b.aim=-.08 if host else .91
					b.charge=.888
					d.roll(g)
				if host and m.roll and m.time>1.: m.time=.43
				await process_frame
			assert(d.states[0].totals==[300,0])
			print("Bowling ",d.states[0].totals," balance ",g.bank.balance)
		else:
			status="range"
			while d.playing(1):
				var m=d.states[1]
				if !d.waiting and m.time<=19.7 and a.current>=0 and a.flash==0.:
					var event=InputEventMouseButton.new()
					event.button_index=MOUSE_BUTTON_LEFT
					event.pressed=true
					event.position=Vector2(400,662) if host else g.cam.unproject_position(a.targets[a.current].to_global(Vector3(0,.69,.063)))
					g._input(event)
					await create_timer(.32).timeout
				await process_frame
			print("Target hits ",d.states[1].totals," balance ",g.bank.balance)
			assert(d.states[1].totals==[0,12] and a.won==!host)
		g.leave()
		await create_timer(.56).timeout
	assert(g.bank.balance==20000)
	g.enter_zone("sports")
	g.choose_view("tickets")
	await create_timer(1.).timeout
	for p in [0,1,2,3,4]:
		status="sports "+str(p)
		var before=g.bank.balance
		if host:
			g.action("page"+str(p))
			g.action("pick0")
			g.action("go")
		else:
			while t.state.phase!="open": await process_frame
			assert(t.state.page==p)
			g.action("side1")
			g.action("go")
		while t.state.bets.size()!=2: await process_frame
		assert(g.bank.balance==before-250)
		if host: t.state.left=.82
		while t.state.phase!="live": await process_frame
		g.action("go")
		assert(g.bank.balance==before-250)
		if p==2 and !host: g.leave()
		if host and p!=2: t.state.left=1.
		while t.state.phase!="final": await process_frame
		print("Shared final ",p," ",t.game().ids," ",t.state.score," winner ",t.state.winner," balance ",g.bank.balance)
		var payout=t.payout(t.state.bets[net.me])
		assert(is_equal_approx(g.bank.balance,before-250+payout))
		t.apply(g)
		assert(is_equal_approx(g.bank.balance,before-250+payout))
		if p==2 and !host: g.choose_view("tickets")
		if host: t.state.left=1.
		while t.state.phase!="board": await process_frame
		await create_timer(.38).timeout
	assert(g.club.book.cups[0].size()==9 and g.club.book.cups[1].size()==9)
	g.leave()
	status="forfeit"
	g.enter_zone("lanes")
	g.choose_view("bowl")
	await create_timer(1.).timeout
	var balance=g.bank.balance
	if !host: g.action("challenge")
	else:
		while d.states[0].phase!="offer": await process_frame
		g.action("challenge")
	while !d.playing(0): await process_frame
	if !host:
		g.leave()
		assert(g.seat=="bowl")
		g.leave()
	while d.playing(0): await process_frame
	assert(is_equal_approx(g.bank.balance,balance+(250 if host else -250)))
	status="tie"
	if host: g.leave()
	g.enter_zone("arcade")
	g.choose_view("gallery_game")
	await create_timer(1.).timeout
	balance=g.bank.balance
	if host: g.action("challenge")
	else:
		while d.states[1].phase!="offer": await process_frame
		g.action("challenge")
	while !d.playing(1): await process_frame
	if host: d.states[1].time=.84
	while d.playing(1): await process_frame
	assert(d.states[1].winner==-1 and is_equal_approx(g.bank.balance,balance))
	status="disconnect"
	if host: g.action("challenge")
	else:
		while d.states[1].phase!="offer": await process_frame
		g.action("challenge")
	while !d.playing(1): await process_frame
	if host:
		while d.playing(1): await process_frame
		assert(d.states[1].winner==0 and is_equal_approx(g.bank.balance,balance+250))
		print("Tie refund and opponent disconnect paid once")
	print("CLUB PARTY PASSED ",net.me)
	g.front_door()
	quit()
