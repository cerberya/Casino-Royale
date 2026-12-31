extends SceneTree

# Load the same packed scenes as the game and exercise their rigid pivots.
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("casino")
	assert(g.head.name=="ReneHead" and g.v_head.name=="VivienneHead")
	assert(g.head.position.is_equal_approx(Vector3.UP*1.904))
	assert(g.v_head.position.is_equal_approx(Vector3.UP*1.917))
	g.wave_time=.245
	g.animate_dealer(.02,0.,g.cam.position)
	assert(g.eyes.scale.y<.2 and g.wrists[1].rotation.x<-.3)
	g.animate_dealer(.6,.6,g.cam.position)
	assert(g.eyes.scale.y==1. and is_zero_approx(g.wrists[1].rotation.x))
	# Check at the lowest point of the idle gesture, in blackjack table space.
	g.animate_dealer(1.5*PI/1.42,.016,g.cam.position)
	var left=g.wrists[0]
	var to_table=g.b_table.global_transform.affine_inverse()*left.global_transform
	for p in left.mesh.get_faces():
		var v=to_table*p
		if absf(v.z+.638)<.04 and absf(v.x+.35)<.271:
			assert(v.y>1.152)
	for i in 2:
		g.v_reach=.215
		g.v_side=i
		g.animate_vivienne(3.11,0.,g.cam.position)
		assert(g.v_eyes.scale.y<.2 and g.v_wrists[i].rotation.x<-.3)
		g.animate_vivienne(3.51,.4,g.cam.position)
		assert(g.v_eyes.scale.y==1. and is_zero_approx(g.v_wrists[i].rotation.y))
	print("Blackjack and baccarat blink, reach and recovery passed")
	g.enter_zone("bar")
	var p=g.poker
	assert(p.face.name=="IslaHead" and p.lips.get_parent()==p.face)
	g.clock=PI/42.
	p.voice.stream=p.sounds["welcome"]
	p.voice.volume_db=-80
	p.voice.play()
	p.tick(g,.016)
	assert(p.lips.scale.y>2.)
	p.voice.stop()
	p.tick(g,.016)
	assert(p.lips.scale.y==1.)
	print("Isla speech and rest passed")
	for mixer in [g.hospitality,g.lounge.mixer,g.rooftop.mixer]:
		assert(mixer.arms.size()==2)
		for i in 216:
			mixer.mix(i*.01)
			assert(mixer.stream.visible==(i>=145 and i<190))
			for arm in mixer.arms:
				var socket=arm.sleeve.get_parent().to_global(arm.shoulder)
				assert(arm.sleeve.to_global(Vector3.DOWN*.5).distance_to(socket)<.0001)
				assert(arm.sleeve.to_global(Vector3.UP*.5).distance_to(arm.elbow.global_position)<.0001)
				assert(arm.forearm.to_global(Vector3.DOWN*.5).distance_to(arm.elbow.global_position)<.0001)
				assert(arm.forearm.to_global(Vector3.UP*.5).distance_to(arm.grip.global_position)<.0001)
		print(mixer.shaker.name," passed 216 poses")
	if DisplayServer.get_name()!="headless":
		await portraits(g)
	quit()

func portraits(g):
	g.hud.get_parent().visible=false
	var camera=Camera3D.new()
	g.add_child(camera)
	camera.current=true
	camera.fov=35
	for entry in [["casino",g.head],["casino",g.v_head],["bar",g.poker.face],
			["bar",g.hospitality.shaker],["coin",g.lounge.mixer.shaker],["roof",g.rooftop.mixer.shaker]]:
		g.enter_zone(entry[0])
		var part=entry[1]
		var station=part.get_parent()
		camera.global_position=station.to_global(Vector3(.25,1.79,2.35))
		camera.look_at(station.to_global(Vector3(0,1.61,0)))
		await g.shot("staff_"+part.name,.24)
