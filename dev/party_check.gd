extends SceneTree
var g
var net
var host=false
var time=0.
var phase=0
var seen=-1
var first=0
var ours=[]
var start=0
var tour=false

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	run.call_deferred()

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	var high=OS.get_cmdline_user_args().has("high")
	var remote=OS.get_cmdline_user_args().has("remote")
	var web=OS.get_cmdline_user_args().has("online")
	net.internet=web
	if web:
		net.relay.domain=net.relay.DEFAULT_DOMAIN if OS.get_cmdline_user_args().has("remote") else net.relay.LOCAL
		net.public_listing=true
	tour=OS.get_cmdline_user_args().has("tour")
	net.listed=!tour
	net.public_listing=!tour
	g.action("party")
	net.nickname="Paula" if host else "David"
	net.code="CHECK6" if host else ("BADCODE1" if web else "WRONG")
	if tour: net.code=""
	if host: g.action("host")
	start=Time.get_ticks_msec()
	while Time.get_ticks_msec()-start<36000:
		await process_frame
		time+=1
		if web and tour and host and net.online and phase==0:
			var f=FileAccess.open("res://dev/test-invite.txt",FileAccess.WRITE)
			f.store_string(net.code)
			f.close()
		if tour:
			if !host and phase==0 and time>100:
				if !web: assert(net.found.is_empty())
				if web:
					if !FileAccess.file_exists("res://dev/test-invite.txt"): continue
					var invite=FileAccess.get_file_as_string("res://dev/test-invite.txt")
					net.relay.code_box.text_changed.emit(net.relay.domain+" "+invite.to_lower())
					assert(net.code==invite and net.code.length()==8)
					DirAccess.remove_absolute(ProjectSettings.globalize_path("res://dev/test-invite.txt"))
				else: net.address="127.0.0.1"
				g.action("join")
				phase=1
			if net.online and phase<2:
				g.enter_zone("foyer")
				g.walk.x+=2.0 if host else -2.0
				phase=2
			if phase==2 and net.visitors and net.visitors.values()[0].visible:
				print("Saw remote guest on the floor")
				phase=3
			if phase==3 and host:
				await create_timer(.75).timeout
				g.front_door()
				print("PRIVATE HOST PASSED")
				quit()
				return
			if phase==3 and !host and g.screen=="party":
				assert(!net.online and net.visitors.is_empty())
				print("DIRECT JOIN AND HOST LOSS PASSED")
				quit()
				return
			continue
		if !host and phase==0:
			if net.found.is_empty():
				if int(time)%100==0 and !net.relay.ws: net.scan()
				continue
			if remote and !net.found.values().any(func(v):return v[0]=="Paula"):
				net.scan()
				continue
			if !web:
				assert(net.found["127.0.0.1"][2])
				print("Found code-locked casino")
				g.action("pick_127.0.0.1")
			g.action("join")
			phase=1
			continue
		if !host and phase==1:
			if net.status=="Incorrect room code." or net.status.begins_with("Room not found"):
				print("Rejected invalid code")
				net.code="CHECK6"
				if remote:
					for k in net.found:
						if net.found[k][0]=="Paula": net.code=k
				g.action("quick" if web and !remote else "join")
				phase=2
			continue
		if phase<3 and net.online:
			print("Joined as ",net.me)
			g.enter_zone("bar")
			if high: g.bank.balance=5000000
			g.fade=0.
			if host:
				g.walk.x+=2
				g.choose_view("holdem")
				g.action("talk")
				g.action("add")
				assert(-1 in net.owners)
				g.action("drop")
				assert(-1 not in net.owners)
				g.action("talk")
				if high:
					for i in 10: g.action("plus")
					assert(g.bank.stake()==100000)
			else:
				net.command("add")
				g.choose_view("holdem")
			phase=3
		if phase==3 and net.owners.count(0)==6 and net.seated>=0:
			assert(-1 not in net.owners)
			g.action("deal")
			phase=4
		if phase==4:
			var h=g.poker.hand
			if host and net.busy and !net.session.game.waiting: net.session.remaining=minf(.08,net.session.remaining)
			if h.state=="idle": continue
			if h.street==0 and !ours:
				assert(h.cards[h.local]!=[52,52] and h.cards[4-h.local]==[52,52])
				assert(h.deck.is_empty())
				ours=h.cards[h.local]
				print("Private cards verified at seat ",h.local+1)
			if h.turn() and seen!=net.version:
				seen=net.version
				if !first and h.can_raise():
					g.action("place")
					first+=1
				else: g.action("deal")
			if h.state=="settled":
				assert(h.board.size()==5 and h.cards[4-h.local]!=[52,52])
				assert(g.bank.balance==(5000000 if high else 20000)+g.bank.profit)
				if high: assert(h.pot==600000)
				print("Showdown ",h.board," pot ",h.pot," winners ",h.winners," balance ",g.bank.balance)
				phase=5
				g.action("deal")
		if phase==5 and net.busy and g.poker.hand.hand_no==2:
			if host and !net.session.game.waiting: net.session.remaining=minf(.08,net.session.remaining)
			if !host and g.poker.hand.turn():
					phase=6
					g.leave()
					await create_timer(.45).timeout
					g.front_door()
					print("CLIENT PASSED")
					quit()
					return
		if phase==5 and host and net.people.size()==1 and !net.busy:
			assert(g.poker.hand.winners==[0])
			print("Verified fold on departure")
			assert(net.owners.count(0)==7)
			g.action("talk")
			g.action("add")
			g.action("deal")
			assert(net.session.active() and net.session.game.humans==[0])
			g.front_door()
			print("HOST PASSED")
			quit()
			return
	print("Timed out ",phase," ",net.status," screen ",g.screen," names ",net.people," seats ",net.owners," version ",net.version)
	quit(1)
