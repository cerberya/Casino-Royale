extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-.5,1.72,6.31))
	g.yaw=.59
	g.pitch=.116
	await g.shot("west_foyer",.56)
	g.enter_zone("coin")
	g.walk=g.roots.coin.to_global(Vector3(2.81,1.72,5.41))
	g.yaw=-1.33+g.roots.coin.rotation.y
	g.pitch=-.033
	g.intro=0.
	await g.shot("break_bar",.72)
	g.choose_view("order")
	await g.shot("lou",.68)
	g.action("drink3")
	await g.shot("break_pour",1.64)
	g.leave()
	g.service.clear()
	g.enter_zone("arcade")
	g.club.midway.won=true
	g.actions.choose(g,8)
	await g.shot("golden_draw",.43)
	await g.shot("quick_spin",.69)
	await g.shot("golden_catch",1.87)
	g.actions.reset()
	var net=g.party
	net.set_process(false)
	net.online=true
	net.me=1
	net.server=true
	net.people={1:"Oscar",2:"Violet"}
	var club=g.club
	var d=club.network.duel
	var t=club.network.tote
	club.network.reset(g)
	g.enter_zone("lanes")
	g.choose_view("bowl")
	d.request(g,2,"offer",[0,0,500,20000])
	await g.shot("bowling_offer",.7)
	net.positions[2]=["lanes",g.walk,0.,net.Pose.sample(g)]
	d.request(g,1,"accept",[0,1,500,20000])
	var m=d.states[0]
	m.frames=[[[10],[5,5],[4,3]],[[7,1],[10],[]]]
	m.turn=1
	m.totals=[41,8]
	m.line="Violet   •   3 down"
	d.apply(g,m)
	await g.shot("bowling_party",.46)
	d.depart(g,2)
	g.leave()
	g.enter_zone("arcade")
	g.choose_view("gallery_game")
	d.request(g,1,"offer",[1,0,250,20000])
	d.request(g,2,"accept",[1,1,250,20000])
	m=d.states[1]
	m.time=11.1
	m.sequence[4]=7
	m.shots=[5,6]
	m.totals=[4,3]
	for k in 18: d.pose_range(g,.02)
	await g.shot("range_party",.76)
	m.sequence[5]=1
	m.shots[0]+=1
	m.totals[0]+=1
	d.pose_range(g,.101)
	await g.shot("knockdown",.19)
	d.depart(g,2)
	g.leave()
	g.enter_zone("sports")
	g.choose_view("tickets")
	var b=club.book
	t.request(g,1,"ticket",[2,1,0,1,0,250,20000])
	await g.shot("shared_lines",.81)
	t.request(g,2,"ticket",[2,1,0,1,1,1000,20000])
	t.tick(g,16.)
	t.tick(g,4.21)
	await g.shot("live_basketball",.26)
	t.tick(g,7.)
	t.tick(g,7.)
	t.request(g,2,"ticket",[2,2,2,0,4,250,20000])
	b.pick=6
	await g.shot("horse_tickets",.27)
	t.request(g,1,"ticket",[2,2,2,0,6,500,20000])
	t.tick(g,16.)
	t.tick(g,5.19)
	await g.shot("party_derby",.38)
	net.online=false
	net.server=false
	g.front_door()
