extends SceneTree
var g
var m
func _initialize(): run.call_deferred()
func tick(s):
	for i in ceili(s*60): g._process(1./60.)
func tap(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)
func visit(zone,pos,yaw,expected):
	g.enter_zone(zone)
	g.walk=g.roots[zone].to_global(pos)
	g.yaw=g.roots[zone].rotation.y+yaw
	tick(.1)
	assert(g.focus==expected,g.focus+" instead of "+expected)
	tap(KEY_E)
	tick(.6)
func desk():
	visit("foyer",Vector3(6.6,1.72,5.6),-PI*.75,"concierge")
	assert(g.seat=="concierge")
func take(i):
	desk()
	tap(KEY_1+i)
	tick(1.)
	assert(m.host.letter.visible and m.phase=="handoff" and m.current==-1)
	tick(1.18)
	assert(m.phase=="letter" and m.selected==i)
	tap(KEY_ENTER)
	tick(.62)
	assert(m.current==i and g.seat=="floor")
	tap(KEY_J)
	assert(g.seat=="journal" and m.selected==i)
	tick(.64)
	tap(KEY_E)
	tick(.63)
func turn_in(i):
	assert(m.ready())
	desk()
	var money=g.bank.balance
	tap(KEY_ENTER)
	g.action("claim")
	assert(g.bank.balance==money+m.FEES[i] and m.done&(1<<i) and m.current==-1)
	tap(KEY_ENTER)
	tap(KEY_1+i)
	assert(m.phase=="list")
	tap(KEY_E)
	tick(.7)
	print("Turned in ",m.TITLES[i]," once for ",m.FEES[i])
func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	m=g.missions
	take(0)
	visit("coin",Vector3(-6.21,1.72,6.19),PI,"reel")
	assert(m.progress==1 and !m.host.reel.visible)
	g.enter_zone("suite")
	g.save_game()
	g.front_door()
	g.start_mode("continue")
	assert(m.current==0 and m.progress==1)
	visit("cinema",Vector3(-3.27,1.72,6.16),PI,"return_reel")
	turn_in(0)
	take(1)
	g.service.restore(g,{"drink":"Martini","sips":3})
	visit("chronos",Vector3(-1.26,1.72,-.5),0,"martini")
	assert(!m.ready())
	g.enter_zone("bar")
	g.choose_view("order")
	tick(.61)
	g.action("drink3")
	tick(2.45)
	g.leave()
	tick(.64)
	visit("chronos",Vector3(-1.26,1.72,-.5),0,"martini")
	assert(!g.service.carrying() and m.host.drink.visible)
	turn_in(1)
	take(2)
	g.enter_zone("casino")
	g.choose_view("blackjack")
	tick(.61)
	g.bank.wager=50
	g.bank.resolve("Push",50)
	assert(!m.progress)
	g.bank.player=[9,12]
	g.bank.dealer=[9,8]
	g.bank.state="dealer"
	g.bank.dealer_step()
	assert(m.progress==1)
	g.leave()
	g.choose_view("toss")
	g.bank.start_toss()
	g.bank.result=g.bank.toss_side
	g.bank.settle_toss()
	g.leave()
	turn_in(2)
	g.enter_zone("suite")
	g.save_game()
	g.front_door()
	g.start_mode("continue")
	assert(m.done==7 and m.current==-1)
	print("MISSIONS PASSED • all letters, errands, payouts and saving")
	quit()
