extends RefCounted
const P=preload("res://scripts/gestures.gd")
func run(g):
	g.start_mode("gambit")
	g.enter_zone("cinema")
	g.fade=0.
	g.intro=0.
	g.cinema.override_time=27.8
	g.choose_view("concessions")
	await g.shot("concessions",.69)
	g.action("snack0")
	g.action("snack1")
	g.leave()
	g.walk=g.roots.cinema.to_global(Vector3(1.84,1.72,5.77))
	g.yaw=g.roots.cinema.rotation.y
	g.pitch=-.27
	g.toast_time=0.
	await g.shot("brown_soda",.86)
	g.walk=g.cinema.seats[20]+g.roots.cinema.basis*Vector3(0,1.72,.78)
	g.choose_view("film")
	await g.get_tree().create_timer(.67).timeout
	var net=g.party
	net.set_process(false)
	net.me=1
	net.online=true
	net.people={1:"Oscar",2:"Violet"}
	var actor=net.avatar(2)
	var p=P.sample(g)
	net.positions={1:["cinema",g.walk,0.,P.sample(g)],2:["cinema",g.cinema.seats[21]+g.roots.cinema.basis*Vector3(0,1.72,.78),0.,p]}
	g.cam.rotation=Vector3(-.32,g.roots.cinema.rotation.y-1.331,0)
	g.cinema.entered=-10.
	for i in 20: actor.update_pose(g,net,2,net.positions[2],.016)
	await g.shot("snack_neighbour",.22)
	for test in [["popcorn_guest",1,53],["candy_guest",2,49],["popcorn_offer",3,91],["popcorn_taken",5,48]]:
		p[P.FOOD]=test[1]
		p[P.BITE]=test[2]
		if test[1]==3: g.snacks.share.receive(g,["share","offer",1,2,1])
		if test[1]==5: g.snacks.share.clear()
		for i in 15: actor.update_pose(g,net,2,net.positions[2],.016)
		await g.shot(test[0],.245)
	g.cam.rotation=Vector3(-.24,g.roots.cinema.rotation.y-1.78,0.)
	g.cam.position+=g.roots.cinema.basis*Vector3(0,0,-.81)
	p[P.FOOD]=1
	p[P.BITE]=52
	for i in 15: actor.update_pose(g,net,2,net.positions[2],.016)
	await g.shot("guest_snack",.25)
	actor.queue_free()
	net.online=false
	net.set_process(true)
	g.front_door()
