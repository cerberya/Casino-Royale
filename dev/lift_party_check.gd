extends SceneTree

var stage="starting"
func _initialize():
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()>24000:
		print("TIMEOUT ",stage)
		quit(1)
	return false

func run():
	var role=OS.get_cmdline_user_args()[0]
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var net=g.party
	net.loopback_test=true
	net.internet=false
	net.listed=false
	g.action("party")
	net.nickname=role
	net.address="127.0.0.1"
	if role!="host": await create_timer(1.8).timeout
	g.action("host" if role=="host" else "join")
	stage="connect"
	for j in 15:
		if net.online and net.people.size()==3: break
		print(role," ",net.status," ",net.online," ",net.people)
		await create_timer(.5).timeout
	if net.people.size()!=3:
		quit(1)
		return
	g.enter_zone("foyer")
	var lift=g.club.elevator
	var car=lift.cars.foyer
	g.walk=car.to_global(Vector3(0,1.72,2.1))
	g.yaw=car.global_rotation.y
	await create_timer(.65).timeout
	stage="open"
	if role=="host": g.use_target()
	while lift.gap<1.: await process_frame
	print(role," shared doors open")
	if role=="outside":
		await create_timer(6.6).timeout
		assert(g.zone=="foyer" and lift.active=="")
	else:
		var x=.6 if role=="guest" else -.6
		g.walk=car.to_global(Vector3(x,1.72,-1.58))
		stage="button"
		await create_timer(.55).timeout
		if role=="guest":
			g.cam.look_at(lift.buttons.foyer[2].global_position)
			g.yaw=g.cam.rotation.y
			g.pitch=g.cam.rotation.x
			g.nearest()
			assert(g.focus=="cab_button")
			g.use_target()
		while !lift.moving: await process_frame
		stage="ride"
		await create_timer(.45).timeout
		var count=0
		for v in net.visitors.values():
			if v.visible and v.global_position.y>90.: count+=1
		print(role," visible passengers ",count)
		assert(count==1)
		while g.zone!="suite": await process_frame
		assert(absf(lift.cars.suite.to_local(g.walk).x-x)<.02)
		print(role," arrived ",g.zone)
		await create_timer(3. if role=="host" else 2.7).timeout
	print(role," PASS ",g.zone)
	net.stop()
	quit()
