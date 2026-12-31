extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-6.48,1.72,6.18))
	g.yaw=PI+.14
	g.pitch=-.22
	await g.shot("frank_foyer",1.)
	print("Frank focus ",g.focus)
	assert(g.focus=="frank")
	g.action("interact")
	await g.shot("frank_greeting",.8)
	assert(g.seat=="frank")
	assert(g.hud.click(Vector2(600,700)))
	assert(g.frank.voice.playing and g.frank.answered)
	await g.shot("frank_reply",.62)
	assert(g.hud.click(Vector2(912,726)))
	assert(g.seat=="floor" and !g.frank.voice.playing)
	await g.get_tree().create_timer(.7).timeout
	g.nearest()
	g.action("interact")
	assert(g.seat=="frank" and !g.frank.answered)
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=KEY_1
	g._input(key)
	assert(g.frank.answered and g.frank.voice.playing)
	await g.get_tree().create_timer(.75).timeout
	g._input(key)
	var motion=g.frank.gesture
	assert(g.frank.given and motion.time>=0.)
	for step in [[.67,"reach"],[1.11,"offer"],[1.97,"raise"],[2.82,"take"],[3.65,"light"],[4.32,"draw"],[5.72,"exhale"],[7.53,"second"]]:
		while motion.time>=0. and motion.time<step[0]: await g.get_tree().process_frame
		assert(motion.cigarette.visible)
		if step[1]=="light": assert(motion.flame.is_visible_in_tree() and motion.coal.visible)
		if step[1]=="exhale": assert(g.smoke.size()>0)
		await g.shot("frank_"+step[1],.01)
	key.keycode=KEY_ESCAPE
	g._input(key)
	assert(g.seat=="floor" and !g.frank.voice.playing)
	while motion.time>=0.: await g.get_tree().process_frame
	assert(!motion.cigarette.visible and !motion.lighter.visible and !motion.offer.visible)
	g.nearest()
	g.action("interact")
	await g.get_tree().create_timer(.65).timeout
	assert(g.hud.click(Vector2(600,700)))
	await g.get_tree().process_frame
	await RenderingServer.frame_post_draw
	assert(g.hud.click(Vector2(600,726)))
	await g.get_tree().create_timer(.35).timeout
	assert(motion.offer.visible)
	g.action("leave")
	assert(motion.time<0. and !motion.offer.visible and !motion.cigarette.visible)
	# Follow the centre line through the arch and onto the cinema stairs.
	var approach=g.roots.cinema.global_basis.z
	g.walk=g.roots.foyer.to_global(Vector3(-8.9,1.72,7.9))+approach*3.
	for i in 32:
		g.slide_floor(-approach*.1)
		if g.zone=="cinema": break
	assert(g.zone=="cinema")
	print("Frank conversation and stair access passed")
