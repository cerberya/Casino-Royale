extends SceneTree
const Bank=preload("res://scripts/bank.gd")
var g
var net
var host
var shots
var st
var test="starting"
var last_serial=0

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	shots=DisplayServer.get_name()!="headless"
	st=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-st>43000:
		print("FAILED at ",test," seat ",g.seat," rows ",net.live.rows," phase ",net.live.phase," ",net.status," members ",net.people.size()," peer ",net.me)
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	var remote=OS.get_cmdline_user_args().has("remote")
	var web=OS.get_cmdline_user_args().has("online")
	net.internet=web
	if web:
		net.relay.domain=net.relay.DEFAULT_DOMAIN if OS.get_cmdline_user_args().has("remote") else net.relay.LOCAL
		net.public_listing=!remote
	g.playing_test=true
	g.action("party")
	g.action("nickname")
	var name1="June" if host else "Frank"
	for ch in name1:
		var key=InputEventKey.new()
		key.unicode=ch.unicode_at(0)
		key.keycode=ch.to_upper().unicode_at(0)
		key.pressed=true
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		key=key.duplicate()
		key.pressed=false
		Input.parse_input_event(key)
		Input.flush_buffered_events()
	await process_frame
	print("Name typed ",net.nickname)
	assert(net.nickname==name1)
	if shots: await g.shot("party_names",.22)
	test="join"
	if remote:
		var path="res://dev/session-table-invite.json"
		if host:
			g.action("host")
			while !net.online: await process_frame
			var f=FileAccess.open(path,FileAccess.WRITE)
			f.store_string(net.code)
			f.close()
		else:
			while !FileAccess.file_exists(path): await create_timer(.15).timeout
			net.code=FileAccess.get_file_as_string(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			g.action("join")
	elif host: g.action("host")
	else:
		while !net.found:
			await create_timer(.35).timeout
			if !net.found and !net.relay.ws: net.scan()
		if web:
			g.action("pick_"+net.found.keys()[0])
			assert(net.code.length()==8)
		else: g.action("pick_127.0.0.1")
		g.action("join")
	while !net.online or net.people.size()!=2: await process_frame
	assert("June" in net.people.values() and "Frank" in net.people.values())
	g.enter_zone("casino")
	g.fade=0.
	g.intro=0
	var high=OS.get_cmdline_user_args().has("high")
	if high: g.bank.balance=5000000
	var start_chip=Bank.STAKES.size()-2 if high else 2
	var live=net.live
	for kind in ["roulette","baccarat","toss","blackjack"]:
		test=kind+" seating"
		if kind=="toss": g.enter_zone("casino")
		if kind=="blackjack":
			g.enter_zone("casino")
			if host: net.tables[kind].rng.seed=107
		g.bank.stake_idx=start_chip
		g.choose_view(kind)
		while live.rows.size()!=2: await process_frame
		var other=net.people.find_key("Frank" if host else "June")
		if !host: g.action("plus")
		match kind:
			"roulette":
				g.action("pick0")
				g.action("pick2")
				g.action("undo")
				g.action("pick1")
				while g.transitioning: await process_frame
				assert(g.controls.grab(g,g.cam.unproject_position(g.ROU+g.chip_position(1,-1))))
				g.controls.drop(g,g.cam.unproject_position(g.ROU+g.chip_position(3 if host else 7,-1)))
			"baccarat": g.action("side0" if host else "side1")
			"toss": g.action("face0" if host else "face1")
		test=kind+" bet replication"
		while live.rows[other].amount!=Bank.STAKES[start_chip+int(host)]*(2 if kind=="roulette" else 1): await process_frame
		if kind in ["toss","baccarat"]:
			while live.rows[other].side!=int(host): await process_frame
		if kind=="roulette":
			while live.rows[other].chips[-1][0]!=(7 if host else 3): await process_frame
			assert(live.rows[other].chips[0][0]==0)
		test=kind+" ready"
		var before=g.bank.balance
		var start={"toss":"flip","roulette":"spin"}.get(kind,"deal")
		if host:
			g.action(start)
			assert(live.locked)
			g.action("minus")
			assert(g.bank.stake_idx==start_chip)
			g.action(start)
			assert(!live.locked)
			g.action(start)
		else:
			while !live.rows[other].ready: await process_frame
			await create_timer(.87).timeout
			g.action(start)
		while !live.running(): await process_frame
		print(kind," began at ",g.bank.balance)
		if shots:
			await g.shot("shared_"+kind,.35)
			if kind=="roulette":
				g.action("inspect"+str(other))
				assert(live.inspect==other)
				await g.shot("shared_roulette_bets",.18)
				g.action("inspect0")
		test=kind+" active"
		var moves=0
		var turn=0
		while live.running():
			if kind=="blackjack":
				if live.phase in ["opening","turn","pass","tap"]: assert(g.bank.dealer[1]==52)
				if live.my_turn(net) and turn!=live.serial and g.tap_time<0:
					turn=live.serial
					moves+=1
					g.action(("hit" if host else "double") if moves==1 else "stand")
			await process_frame
		var b=g.bank
		test=kind+" result"
		assert(b.state=="settled" and b.balance==before+b.profit)
		assert(live.rows[other].settled)
		if kind=="roulette": assert(b.history[0]==b.result and b.chips.size()==2)
		if kind=="toss": assert(b.profit==(3*b.wager if b.result==b.toss_side else -b.wager))
		if kind=="blackjack": assert(!b.dealer.has(52))
		print(kind," ",b.outcome," dealer ",b.dealer," hands ",b.player," moves ",moves)
		if shots: await g.shot("shared_"+kind+"_end",.1)
		if kind in ["blackjack","toss"]:
			test=kind+" repeated deal and leave"
			await create_timer(.55).timeout
			g.action("rebet" if kind=="toss" else "deal")
			while !live.running(): await process_frame
			g.leave()
			assert(live.exit_after)
			while g.seat!="floor": await process_frame
			assert(!b.active() and live.kind=="")
			print(kind," left after shared settlement")
			await create_timer(.46).timeout
			continue
		# Acknowledge the results on both machines before moving to a new table.
		if host:
			while live.rows.size()==2: await process_frame
		else: await create_timer(.55).timeout
		g.leave()
		assert(g.seat=="floor")
		await create_timer(.31).timeout
	if host:
		while net.people.size()>1: await process_frame
	g.front_door()
	print("ALL FOUR TABLES PASSED")
	quit()
