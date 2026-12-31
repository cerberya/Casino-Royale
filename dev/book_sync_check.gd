extends SceneTree
const Tote=preload("res://scripts/shared_book.gd")
const Book=preload("res://scripts/sportsbook.gd")

func _initialize(): run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("sports")
	g.choose_view("tickets")
	var net=g.party
	net.set_process(false)
	net.me=1
	net.online=true
	net.server=true
	net.people={1:"Host"}
	for id in range(2,9): net.people[id]="Guest %d"%id
	var t=g.club.network.tote
	t.reset(g)
	for page in [0,2,4]:
		var r=t.state.round
		for id in net.people:
			var bet=[2,r,page,0,id%(10 if page==2 else 2),250,20000]
			assert(t.request(g,id,"ticket",bet))
			assert(!t.request(g,id,"ticket",bet))
		assert(t.state.bets.size()==8)
		t.tick(g,15.1)
		t.tick(g,4.2)
		assert(t.state.phase=="live")
		assert(!t.request(g,9,"ticket",[2,r,page,0,0,250,20000]))
		var late=Tote.new()
		late.state=late.blank(1)
		late.book=Book.new()
		late.book.boards=t.book.boards
		late.book.banner=t.book.banner
		var board=t.book.snapshot()
		board.event=t.state
		board.markets=t.book.markets
		var packet=net.relay.restore(JSON.parse_string(JSON.stringify(["club","board",board])))
		assert(net.relay.valid("table",packet))
		net.me=9
		var funds=g.bank.balance
		late.receive(g,"board",packet[2])
		assert(late.state.phase=="live" and late.state.bets.size()==8 and late.game().ids==t.game().ids)
		net.me=1
		t.tick(g,6.)
		net.me=9
		late.receive(g,"race",t.state.duplicate(true))
		assert(late.state.phase=="final" and late.state.winner==t.state.winner)
		assert(is_equal_approx(g.bank.balance,funds+t.payout(t.state.bets[1])))
		net.me=1
		t.tick(g,7.)
		assert(t.state.round==r+1)
		assert(!t.request(g,1,"ticket",[2,r,page,0,0,250,20000]))
	net.online=false
	net.server=false
	g.front_door()
	print("FULL BOOK PASSED • eight tickets, late spectator, shared finish, duplicate and stale rejection")
	quit()
