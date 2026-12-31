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
	if Time.get_ticks_msec()-start>75000:
		print("FAIL ",status," ",net.status," ",g.lounge.duels.states)
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	await process_frame
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-duels.json"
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
	g.enter_zone("coin")
	var d=g.lounge.duels
	for i in 2:
		await check_break(i,host==(i==0))
	assert(g.bank.balance==20000)
	for i in [2,0]:
		g.choose_view(d.IDS[i])
		await create_timer(.93).timeout
		status="offer"
		if host: g.action("challenge")
		else:
			while d.states[i].phase!="offer": await process_frame
			assert(g.bank.balance==(20000 if i==2 else 19750))
			g.action("challenge")
		while d.states[i].phase!="play": await process_frame
		assert(g.bank.balance==(19750 if i==2 else (20000 if host else 19500)))
		print("BOTH FUNDED ",i)
		var item=g.lounge.current
		if i==2:
			status="501"
			if host:
				for round_id in 3:
					for j in 3:
						while item.flight or !d.my_turn(g,d.states[i]): await process_frame
						var x=.0
						var y=.274
						if round_id==2 and j==2:
							x=sin(PI/10.)*.362
							y=cos(PI/10.)*.362
						g.lounge.games.play(g,Vector2(x,y))
				while item.flight or !d.my_turn(g,d.states[i]): await process_frame
				g.lounge.games.play(g,Vector2(sin(6.*PI/10.)*.451,cos(6.*PI/10.)*.451))
			else:
				for j in 9:
					while item.flight or !d.my_turn(g,d.states[i]): await process_frame
					var old=d.states[i].version
					g.lounge.games.play(g,Vector2(.52,0))
					while d.states[i].version<old+2: await process_frame
		else:
			status="8-ball"
			g.hud.cursor=Vector2(961,449)
			if host: item.click(g,g.hud.cursor,true)
			await create_timer(.66).timeout
			if !host:
				assert(item.cue.visible and item.bridge.visible and item.rival)
				print("Host cue and bridge visible")
			if host:
				await create_timer(.23).timeout
				item.place_white(Vector2(0.,.58))
				g.lounge.games.play(g,Vector2(0.,1.))
			if !host:
				while !d.states[i].hand: await process_frame
				assert(d.states[i].turn==1 and d.states[i].hand==1 and d.my_turn(g,d.states[i]))
				d.send(g,i,"place",[.32,.35])
			while d.states[i].message!="Cue ball placed": await process_frame
			assert(item.balls[0].visible and item.pos[0].distance_to(Vector2(.32,.35))<.002)
			print("Scratch and guest placement synced")
			if !host:
				g.hud.cursor=Vector2(635,333)
				item.click(g,g.hud.cursor,true)
			await create_timer(.66).timeout
			if host:
				assert(item.cue.visible and item.bridge.visible and item.rival)
				print("Guest cue and bridge visible")
			if host:
				# Force an early eight from a moving ball and verify payout on both peers.
				item.pos[8]=Vector2(0.,.578)
				item.vel[8]=Vector2(0.,1.)
				d.shoot(g,i,Vector2(.3,0),1,0)
		while d.states[i].phase!="done": await process_frame
		print("FINISHED ",d.states[i].message," ",g.bank.balance)
		assert(g.bank.balance==((20250 if host else 19750) if i==2 else (20500 if host else 19500)))
		if g.seat!="floor": g.leave()
		await create_timer(.65).timeout
	if host: await create_timer(.68).timeout
	g.front_door()
	quit()

func mouse_button(at,pressed):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=at
	event.pressed=pressed
	g._input(event)

func check_break(i,opening):
	status="wager break "+str(i)
	var d=g.lounge.duels
	g.choose_view(d.IDS[i])
	await create_timer(.9).timeout
	if !opening:
		while d.states[i].phase!="offer": await process_frame
	g.action("challenge")
	while d.states[i].phase!="play": await process_frame
	var pool=g.lounge.current
	var shooter=d.states[i].players[0]
	assert(d.my_turn(g,d.states[i])==opening and d.escrow[i]==250)
	var target=g.cam.unproject_position(pool.balls[1].global_position)
	if opening:
		# Move the cue after several network samples, then hold through a full stroke.
		g.hud.cursor=target+Vector2(0,95)
		await create_timer(.35).timeout
		mouse_button(target,true)
		await create_timer(1.35).timeout
		print("Local charge ",pool.charge," rival ",pool.rival," bridge ",pool.bridge.visible)
		assert(pool.aiming and pool.charge==1. and !pool.rival and !pool.bridge.visible)
		assert(!net.visitors[d.states[i].players[1]].visible)
		assert(pool.cue.visible and absf(pool.cue.rotation.y)<.01)
		if OS.get_cmdline_user_args().has("pictures"): await g.shot("break_"+d.IDS[i],.04)
		mouse_button(target,false)
	else:
		await create_timer(1.15).timeout
		assert(pool.rival and pool.bridge.visible and pool.shooting_guest==shooter)
		assert(absf(pool.cue.rotation.y)<.01)
		assert(!net.visitors[shooter].visible)
		if OS.get_cmdline_user_args().has("pictures"): await g.shot("opponent_"+d.IDS[i],.04)
	while !pool.rolling: await process_frame
	assert(pool.shots==1 and pool.vel[0].x>5. and absf(pool.vel[0].y)<.01)
	while d.states[i].opening and d.states[i].phase=="play": await process_frame
	assert(pool.shots==1 and !pool.rolling and !d.states[i].opening)
	print("Legal break on ",d.IDS[i]," by ",shooter," • ",d.states[i].message)
	if opening:
		await create_timer(.35).timeout
		g.leave()
		g.leave()
	while d.states[i].phase!="done": await process_frame
	if !opening: g.leave()
	await create_timer(.35).timeout
