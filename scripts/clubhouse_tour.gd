extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("roof")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.roof.to_global(Vector3(-2.24,1.72,-1.1))
	g.yaw=PI/2
	g.service.restore(g,{"drink":"Martini","sips":4})
	g.choose_view("sofa")
	await g.get_tree().create_timer(.76).timeout
	g.lounge.look(g,Vector2(0,.3))
	g.action("glass")
	await g.shot("fireside_glass",.85)
	g.leave()
	g.service.clear()
	g.pause_game(true)
	await g.shot("royale_pause",.31)
	g.action("options")
	g.action("audio")
	await g.shot("royale_audio",.31)
	g.pause_game(false)
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(-2.94,1.72,-.94))
	g.yaw=PI/2
	g.pitch=-.36
	g.intro=0.
	await g.shot("nightstand",.66)
	g.choose_view("case_drawer")
	await g.shot("private_case",.77)
	g.leave()
	await g.get_tree().create_timer(.74).timeout
	g.actions.choose(g,6)
	await g.shot("sovereign",.52)
	g.actions.reset()
	g.enter_zone("coin")
	g.choose_view("pool0")
	await g.get_tree().create_timer(.76).timeout
	g.action("challenge")
	var d=g.lounge.duels
	d.states[0].turn=1
	d.think=1.42
	await g.shot("jules_lines_up",1.19)
	await g.shot("break_roll",.54)
	g.leave()
	g.leave()
	await g.poker_preview()
	g.enter_zone("roof")
	var net=g.party
	net.set_process(false)
	net.online=true
	net.me=1
	net.server=true
	net.people={1:"Oscar",2:"Violet"}
	g.club.network.reset(g)
	g.choose_view("putt")
	var m=g.club.network.duel.states[2]
	m.phase="live"
	m.ids=[1,2]
	m.names=["Oscar","Violet"]
	m.stake=500
	m.card=[[2,3,1],[2,4,1]]
	m.totals=[6,7]
	m.hole=2
	m.lies=[[-2.75,1.04],[-1.28,.59]]
	m.time=38.
	g.club.network.duel.Green.sync(g,m)
	await g.get_tree().create_timer(.8).timeout
	var p=g.rooftop.putt
	p.aim=Vector2(3.05,-1.52).normalized()
	p.charging=true
	await g.shot("green_duel",.62)
	net.online=false
	net.server=false
