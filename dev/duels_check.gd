extends SceneTree
const Rules=preload("res://scripts/match_rules.gd")
var g
var d
func _initialize():
	run.call_deferred()
func tick(seconds):
	for frame in ceili(seconds*60.): g._process(1./60.)
func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("coin")
	d=g.lounge.duels
	d.rng.seed=56
	g.choose_view("darts0")
	tick(.6)
	g.action("challenge")
	var m=d.states[2]
	assert(m.phase=="play" and m.stake==250 and g.bank.balance==19750)
	var board=g.lounge.current
	for j in 3:
		d.send(g,2,"play",[0.,.274,0,-1])
		tick(.42)
	assert(m.turn==1 and m.left[0]==321)
	tick(5.4)
	assert(m.turn==0 and m.left[1]<501)
	m.visit=62
	m.left[0]=62
	for p in [.352,.274]:
		d.send(g,2,"play",[0.,p,0,-1])
		tick(.41)
	assert(m.turn==1 and m.left[0]==62)
	tick(5.2)
	assert(m.turn==0)
	m.left[0]=20
	m.visit=20
	d.send(g,2,"play",[0.,.35,0,-1])
	tick(.43)
	assert(m.turn==1 and m.left[0]==20)
	tick(5.3)
	m.left[0]=50
	m.visit=50
	d.send(g,2,"play",[0.,0.,0,-1])
	tick(.5)
	assert(m.phase=="done" and m.winner==0 and g.bank.balance==20250)
	d.apply_local(g,2)
	assert(g.bank.balance==20250)
	g.action("rebet")
	assert(d.states[2].phase=="free")
	g.action("challenge")
	g.leave()
	assert(g.seat=="darts0")
	g.leave()
	assert(g.seat=="floor" and g.bank.balance==20000)
	print("501 • visits, NPC, busts, bull, one payout, forfeit passed")
	g.choose_view("pool0")
	tick(.6)
	g.action("challenge")
	m=d.states[0]
	var p=g.lounge.current
	g.lounge.games.play(g,Vector2(5.89,0))
	tick(6.)
	assert(!m.opening)
	print("Break ",m.message," ",m.turn)
	var opening=Rules.blank()
	opening.phase="play"
	p.potted={8:0}
	Rules.rack(opening,p)
	assert(opening.winner==1 and opening.phase=="done")
	opening=Rules.blank()
	opening.phase="play"
	p.potted={0:2}
	p.cushions={}
	Rules.rack(opening,p)
	assert(opening.hand==1 and opening.turn==1 and !opening.opening)
	opening.called=14
	opening.pocket=2
	p.first_hit=14
	p.potted={14:2}
	Rules.rack(opening,p)
	assert(opening.groups==[1,2] and opening.turn==1)
	opening.target=2
	p.potted={15:3,8:0}
	Rules.rack(opening,p)
	assert(opening.winner==0)
	print("Break scratch, early 8 on break, stripes and last-ball combination passed")
	for test in 3:
		p.reset()
		var x=Rules.blank()
		x.phase="play"
		x.opening=false
		x.names=["A","B"]
		x.players=[1,-1]
		x.called=2
		x.pocket=3
		p.potted={2:3}
		p.first_hit=1
		Rules.rack(x,p)
		assert(x.groups==[1,2] and !x.turn)
		x.target=1
		p.first_hit=9
		p.potted={}
		Rules.rack(x,p)
		assert(x.hand==1 and x.turn==1)
		x.hand=0
		p.potted={8:2}
		x.called=8
		x.target=1 if test==0 else 8
		x.pocket=3 if test==1 else 2
		p.first_hit=8
		Rules.rack(x,p)
		assert(x.winner==(1 if test!=0 else 0))
	print("Eight-ball • groups, wrong contact, early eight, any legal pocket on eight passed")
	p.reset()
	m.turn=0
	m.opening=false
	m.groups=[1,2]
	m.hand=1
	for j in range(1,8): p.balls[j].hide()
	p.pos[8]=Vector2(0,.38)
	p.balls[8].position=p.xyz(p.pos[8])
	p.balls[0].hide()
	d.send(g,0,"place",[0.,.38])
	assert(m.hand and !p.balls[0].visible)
	d.send(g,0,"place",[0.,-.16])
	assert(!m.hand)
	var spot=g.cam.unproject_position(p.base.to_global(p.xyz(p.pockets[4],1.046)))
	assert(!d.click(g,p,spot,true) and d.can_aim(g))
	var aim=g.cam.unproject_position(p.balls[8].global_position)
	g.hud.cursor=aim
	p.click(g,aim,true)
	tick(.18)
	p.click(g,aim,false)
	tick(4.)
	print("Eight result ",m.message," ",p.potted)
	assert(m.phase=="done" and m.winner==0 and g.bank.balance==20250)
	g.action("challenge")
	m=d.states[0]
	var shots=0
	while m.phase=="play" and shots<110:
		if p.rolling:
			p.tick(g,.025)
			if !p.rolling: d.resolve(g,0,p)
			continue
		if m.hand:
			for j in 100:
				var v=Vector2(d.rng.randf_range(-1.18,-.71 if m.hand==2 else 1.18),d.rng.randf_range(-.53,.53))
				if p.clear_at(v,m.hand==2,0):
					p.place_white(v)
					m.hand=0
					break
		var plan=Rules.plan(m,p,d.rng)
		assert(plan)
		d.shoot(g,0,plan[0],plan[1],plan[2])
		shots+=1
	print("NPC rack ",shots," shots ",m.message)
	assert(m.phase=="done")
	g.leave()
	g.bank.limited=true
	g.bank.balance=250
	g.choose_view("pool1")
	tick(.6)
	g.action("challenge")
	tick(.2)
	assert(g.screen=="play" and g.bank.balance==0)
	g.leave()
	g.leave()
	assert(g.screen=="finish")
	print("SURVIVE escrow passed")
	quit()
