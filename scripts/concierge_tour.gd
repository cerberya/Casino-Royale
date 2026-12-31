extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(1.5,1.72,1.5))
	g.yaw=-2.27
	g.pitch=.027
	await g.shot("foyer_desk",.46)
	g.walk=g.roots.foyer.to_global(Vector3(6.6,1.72,5.6))
	g.yaw=-PI*.75
	g.pitch=-.199
	await g.shot("concierge",.37)
	g.choose_view("concierge")
	await g.shot("missions",.71)
	g.action("job0")
	while g.missions.time<.915: await g.get_tree().process_frame
	await g.shot("envelope",.038)
	await g.shot("letter",1.64)
	g.action("accept")
	g.enter_zone("coin")
	g.walk=g.roots.coin.to_global(Vector3(-5.53,1.72,5.84))
	g.pitch=-.162
	g.yaw=2.919+g.roots.coin.rotation.y
	g.intro=0
	await g.shot("reel",.62)
	g.enter_zone("chronos")
	g.walk=g.roots.chronos.to_global(Vector3(-2.75,1.72,.18))
	g.yaw=-.56
	g.pitch=-.206
	g.intro=0
	await g.shot("ruby",.52)
	g.enter_zone("casino")
	g.choose_view("baccarat")
	g.bank.stake_idx=3
	g.action("side1")
	g.action("deal")
	while g.bank.active(): await g.get_tree().process_frame
	await g.shot("baccarat_four",.58)
	await baccarat_party(g)

func baccarat_party(g):
	var net=g.party
	net.set_process(false)
	net.me=1
	net.online=true
	net.people={1:"Oscar",2:"Violet",3:"June",4:"Frank"}
	var live=net.live
	live.kind="baccarat"
	var style=net.Pose.sample(g)
	for i in 4:
		var side=[1,0,2,1][i]
		live.rows[i+1]={"name":net.people[i+1],"amount":[500,250,100,1250][i],"side":side,"color":i,"ready":false,"settled":true,"action":"Push"}
		var row=live.rows[i+1]
		var a=g.Bank.points(g.bank.player)
		var b=g.Bank.points(g.bank.dealer)
		var won=2 if a==b else 0 if a>b else 1
		if side==won: row.action="+"+g.Bank.money(row.amount*[1.,.95,8.][side])
		elif won!=2: row.action="−"+g.Bank.money(row.amount)
		if i:
			var actor=net.avatar(i+1)
			net.visitors[i+1]=actor
			for j in 22: actor.update_pose(g,net,i+1,["casino",g.BAC,0.,style],.016)
	g.bank.baccarat_side=1
	g.bank.stake_idx=3
	live.draw_chips(g)
	await g.shot("baccarat_party",.54)
	net.online=false
	live.kind=""
	net.set_process(true)
	g.front_door()
