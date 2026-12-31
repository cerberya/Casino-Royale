extends SceneTree
var g
var w

func _initialize():
	run.call_deferred()

func visit(zone,local_pos,expected):
	g.enter_zone(zone)
	g.walk=g.roots[zone].to_global(local_pos)
	g.yaw=-PI/2
	g.nearest()
	assert(g.focus==expected)
	g.action("interact")
	assert(g.seat==expected and w.opened)

func run():
	g=load("res://casino.tscn").instantiate()
	g.playing_test=true
	root.add_child(g)
	await process_frame
	w=g.watches
	w.path="res://dev/test-watches-%d.json"%OS.get_process_id()
	assert(w.owned==[0] and g.watch.index==0)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(9.53,1.72,0))
	g.yaw=-PI/2
	g.nearest()
	assert(g.focus=="chronos")
	w.doors(g,1.)
	assert(w.panels[1].position.x>2.)
	g.action("interact")
	g.stage_tick(.44)
	assert(g.zone=="chronos")
	for j in 6:
		var side=-1 if j<3 else 1
		g.walk=g.roots.chronos.to_global(Vector3((j%3-1)*3.44,1.72,side*3.1))
		g.yaw=0 if side<0 else PI
		g.nearest()
		assert(g.focus=="watch_shop")
		g.action("interact")
		assert(w.opened and w.selected==8+j*8)
		g.leave()
		g.transitioning=0
	visit("chronos",Vector3(2.2,1.72,0),"watch_shop")
	assert(w.Stock.size()==72)
	w.keyboard(g,KEY_5)
	assert(w.choice_list==range(56,72) and w.selected==56)
	w.turn(g,1)
	assert(w.selected==64 and w.page==1)
	var pose=preload("res://scripts/gestures.gd")
	var packet=pose.DEFAULT.duplicate()
	packet[pose.WATCH]=71
	assert(pose.checked(packet)[pose.WATCH]==71)
	packet[pose.WATCH]=72
	assert(pose.checked(packet)==pose.DEFAULT)
	for i in range(1,4):
		w.filter_list(g,i)
		assert(w.choice_list.size()==[0,27,27,18][i])
		w.turn(g,1)
		assert(w.page==1 and w.Model.family(w.selected)==i-1)
	w.filter_list(g,0)
	var bank=g.bank
	bank.balance=300
	g.action("piece_7")
	g.action("take_watch")
	assert(bank.balance==300 and !w.confirmation and w.owned==[0])
	bank.balance=3000000
	var balance=bank.balance
	for i in range(1,w.Stock.size()):
		g.action("piece_"+str(i))
		g.action("take_watch")
		assert(w.confirmation and bank.balance==balance)
		g.action("cancel_buy")
		assert(!w.confirmation and w.worn!=i)
		g.action("take_watch")
		g.action("take_watch")
		balance-=w.Stock[i][3]
		assert((g.watch.cover!=null)==w.Model.pocket(i))
		assert(bank.balance==balance and i in w.owned and w.worn==i and g.watch.index==i)
		g.action("take_watch")
		assert(bank.balance==balance and w.owned.size()==i+1)
		var fresh=preload("res://scripts/collection.gd").new()
		fresh.path=w.path
		fresh.restore()
		assert(fresh.worn==i and fresh.owned==w.owned)
		if i>=56:
			assert(!g.watch.cover and g.watch.date.visible and w.Model.family(i)==int(i>=64))
	g.action("piece_55")
	g.action("take_watch")
	g.action("leave")
	assert(g.seat=="floor" and !w.opened)
	g.transitioning=0
	g.action("watch")
	assert(g.pocket_arm.visible and !g.tap_hand.visible)
	g.watch_tick(.24,g.cam)
	assert(g.watch.cover.rotation.y==0)
	g.watch_tick(.63,g.cam)
	assert(g.watch.cover.rotation.y>2.8 and g.watch.clock_parts.hour==Time.get_datetime_dict_from_system().hour)
	g.action("watch")
	g.watch_tick(1.,g.cam)
	assert(!g.pocket_arm.visible and !g.watch_up)
	visit("suite",Vector3(3.35,1.72,4.635),"watch_box")
	assert(w.choice_list.size()==72 and w.page==6 and !w.storage[7].visible)
	g.action("group_4")
	assert(w.choice_list==range(56,72))
	g.action("piece_71")
	g.action("take_watch")
	assert(w.page==1 and !w.storage[7].visible and g.watch.index==71 and bank.balance==balance)
	g.action("take_watch")
	assert(!g.watch and w.worn==-1 and w.storage.all(func(item): return item.visible))
	g.action("leave")
	g.action("watch")
	assert(!g.watch_up)
	visit("suite",Vector3(3.35,1.72,4.635),"watch_box")
	g.action("piece_3")
	g.action("take_watch")
	assert(bank.balance==balance and g.watch.index==3 and !w.storage[3].visible)
	g.action("leave")
	assert(3 not in w.stored_ids)
	g.transitioning=0
	g.action("watch")
	g.watch_tick(.5,g.cam)
	assert(g.relaxed.visible and g.tap_hand.visible and !g.pocket_arm.visible)
	g.lower_arm()
	g.front_door()
	g.start_mode("gambit")
	assert(g.watch.index==3 and w.owned.size()==72)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(w.path))
	print("WATCHES PASSED • purchases, denial, cancellation, persistence, stowing, switching and both animations")
	g.enter_zone("casino")
	g.bank.withdraw(100000)
	g.choose_view("roulette")
	for i in 14: g.action("plus")
	assert(g.bank.stake()==100000)
	g.action("pick0")
	assert(g.bank.on_felt()==100000)
	g.action("pick2")
	assert(g.bank.on_felt()==100000)
	g.leave()
	g.choose_view("slots")
	assert(g.bank.can_bet())
	g.action("pull")
	assert(g.bank.wager==100000 and g.bank.balance==20000)
	g.leave()
	for amount in [25000,50000,100000,200000,400000,600000,800000]:
		for word in g.poker.expand(["usd"+str(amount)]): assert(g.poker.sounds.has(word))
	print("HIGH STAKES PASSED • $100,000 chips, table limit, bankroll check, slots and dealer audio coverage")
	quit()
