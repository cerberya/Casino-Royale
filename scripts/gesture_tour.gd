extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.pitch=.02
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-3.46,1.72,0))
	g.yaw=PI/2
	g.pitch=.041
	await g.shot("west_gallery",.68)
	for j in 2:
		g.choose_view(g.vending.MACHINES[j])
		g.vending.select(g,3 if j else 4)
		await g.shot("cartons" if j else "lighters",.83)
		g.vending.action(g,"buy")
		g.vending.action(g,"buy")
		g.leave()
	g.enter_zone("restroom")
	g.fade=0
	g.intro=0
	await g.shot("restroom",.6)
	g.walk=g.roots.restroom.to_global(Vector3(0,1.72,-2.73))
	g.pitch=-.888
	g.stream.running=true
	await g.shot("washroom_test",.8)
	g.stream.stop()
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(0,1.72,7.2))
	g.yaw=0.
	g.pitch=.02
	g.intro=0
	g.fade=0
	g.actions.menu(g,true)
	g.actions.index=0
	await g.shot("pockets",.53)
	for i in [0,1,2,6]:
		if i==2: g.extinguish()
		g.actions.choose(g,i)
		if i==6:
			await g.shot("coin_arc",1.17)
			await g.shot("coin_catch",.98)
		else: await g.shot(["lighter","packet","shuffle"][i],[1.48,1.34,1.49][i])
		if i==1: await g.shot("extraction",.48)
		while g.actions.active: await g.get_tree().process_frame
		if i==1: await g.shot("unlit",.33)
	g.yaw=0.
	g.pitch=-.185
	var net=g.party
	net.me=1
	net.people={1:"Host",2:"Oscar"}
	var actor=net.avatar(2)
	var pos=g.walk+Vector3(0,0,-1.54)
	var stage=preload("res://scripts/gestures.gd")
	for item in [["worn",2,0,0,0.,-1,0.,0],["check",2,100,0,0.,-1,0.,0],["pocket",6,100,0,0.,-1,0.,0],["smoke",4,0,2,45.,-1,0.,0],["sip",1,0,0,0.,3,50.,0],["cards",5,0,0,0.,-1,0.,3],["flip",3,0,0,0.,-1,0.,4]]:
		var style=stage.checked([item[1],item[2],item[3],1,item[4],0,item[5],60,item[6],item[7],42,0])
		for frame in 18: actor.update_pose(g,net,2,["foyer",pos,PI,style],.016)
		await g.shot("guest_"+item[0],.23)
	for seat in ["holdem","blackjack","roulette","baccarat","toss"]:
		g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
		g.choose_view(seat)
		g.fade=0.
		net.owners=[1,0,0,0,2,0,0,0] if seat=="holdem" else []
		net.seated=0
		if seat=="holdem": g.poker.seating(net.owners,0)
		net.live.rows={2:{}}
		var s=stage.checked([2,100,0,0,0,0,-1,0,0,0,0,stage.SEATS.find(seat)])
		net.positions[2]=[g.zone,g.walk,0,s]
		for frame in 55:
			actor.update_pose(g,net,2,net.positions[2],.016)
			await g.get_tree().process_frame
		await g.shot("guest_"+seat,.33)
		net.live.rows.clear()
		g.leave()
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(0,1.72,5.56))
	g.pitch=-.09
	g.yaw=0.
	g.fade=0.
	g.intro=0.
	var friend=g.roots.suite.to_global(Vector3(-.57,1.72,2.99))
	for frame in 32: actor.update_pose(g,net,2,["suite",friend,PI-.15,stage.checked([2,100,0,0,0,0,1,75,0,0,0,0])],.016)
	await g.shot("shared_suite",.59)
	actor.queue_free()
	g.front_door()
