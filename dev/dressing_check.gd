extends SceneTree
var g
var room

func _initialize():
	run.call_deferred()

func key(k):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=k
	g._input(event)
	event.pressed=false
	g._input(event)

func slide(y,x):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=Vector2(907,y)
	event.pressed=true
	g._input(event)
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(x,y)
	g._input(motion)
	event.position=motion.position
	event.pressed=false
	g._input(event)

func scene(x,z,tilt=-.14):
	g.walk=g.roots.suite.to_global(Vector3(x,1.72,z))
	g.yaw=PI/2
	g.pitch=tilt
	g.floor_move(0.)
	g._process(.016)

func shot(id):
	g.hud.cursor=Vector2(-1,-1)
	g._process(.016)
	if DisplayServer.get_name()=="headless": return
	for f in 6: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://dev/previous/dress_"+id+".png")

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.set_process_input(false)
	g.set_process_unhandled_input(false)
	await process_frame
	room=g.dressing
	room.saved=room.Look.DEFAULT.duplicate()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://dev/previous"))
	room.path="res://dev/previous/look_test.json"
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.intro=0.
	g.fade=0.
	var suite=g.roots.suite
	assert(is_instance_valid(room.glass))
	for i in 31: g.slide_floor(Vector3(-.1,0,0))
	g.yaw=PI/2
	g.pitch=.02
	await shot("door")
	for i in 43: g.slide_floor(Vector3(-.1,0,0))
	print("Entrance ",suite.to_local(g.walk)," glass ",suite.to_local(room.glass.global_position))
	assert(suite.to_local(g.walk).x< -7.3)
	await shot("side")
	scene(-7.42,4.93,-.09)
	await shot("closet")
	scene(-8.96,4.93,-.2)
	await shot("mirror")
	assert(g.focus=="mirror")
	key(KEY_E)
	await shot("face")
	assert(room.opened and room.close_up and room.panel.drag==-1)
	slide(259,1263)
	slide(465,1302)
	slide(568,1253)
	await shot("change")
	assert(room.draft==[75,50,5,73,0,0,0,0,0,0,0,0,0,0] and room.saved==room.Look.DEFAULT)
	key(KEY_TAB)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	await shot("outfit")
	assert(!room.close_up and room.draft.slice(4,9)==[1,1,1,1,1])
	key(KEY_DOWN)
	key(KEY_RIGHT)
	await shot("shades")
	assert(room.close_up and room.player.avatar.outfit.shades.visible)
	key(KEY_K)
	for i in 50: g._process(.016)
	assert(room.motion.active and room.motion.carried.visible)
	assert(!room.player.avatar.outfit.shades.visible and room.draft[12]==1)
	key(KEY_LEFT)
	key(KEY_TAB)
	assert(room.panel.grooming and room.close_up)
	g.action("groom_0_2")
	g.action("groom_1_3")
	g.action("groom_2_1")
	await shot("hair")
	assert(!room.player.avatar.outfit.hat.visible and room.draft[7]==1)
	assert(room.draft.slice(9,12)==[2,3,1] and room.saved==room.Look.DEFAULT)
	g.action("hat_preview")
	g._process(.016)
	assert(room.player.avatar.outfit.hat.visible)
	g.action("reset_look")
	assert(room.draft.slice(9,12)==[0,0,0] and room.draft[7]==1)
	key(KEY_UP)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	key(KEY_E)
	assert(!room.opened and g.seat=="floor")
	assert(room.read_profile()==[75,50,5,73,1,1,1,1,1,1,1,1,0,0])
	assert(room.Look.checked([75,50,5,73,1])==[75,50,5,73,1,0,0,0,0,0,0,0,0,0])
	assert(g.sleeve_material.albedo_color.is_equal_approx(Color(room.Look.SUITS[1])))
	assert(g.hand_material.get_shader_parameter("complexion").is_equal_approx(room.Look.complexion(room.saved)))
	var packet=room.Pose.sample(g)
	assert(room.Pose.checked(packet)==packet and room.Pose.checked(packet.slice(0,24)).slice(24)==room.Look.DEFAULT)
	assert(room.Pose.checked(packet.slice(0,29)).slice(24)==[75,50,5,73,1,0,0,0,0,0,0,0,0,0])
	assert(room.Pose.checked(packet.slice(0,33)).slice(24)==[75,50,5,73,1,1,1,1,1,0,0,0,0,0])
	assert(room.Pose.checked(packet.slice(0,36))==packet)
	assert(room.Look.checked(room.saved.slice(0,12))==room.saved)
	assert(room.Look.checked([0,0,7,0,4])==room.Look.DEFAULT)
	await shot("applied")
	g.yaw=0.
	g.nearest()
	assert(g.focus=="wardrobe")
	key(KEY_E)
	assert(room.opened and room.panel.wardrobe)
	key(KEY_RIGHT)
	key(KEY_ESCAPE)
	assert(!room.opened and room.saved[4]==1)
	assert(room.read_profile()==room.saved)
	key(KEY_E)
	g.action("reset_look")
	g.action("wear_1_3")
	g.action("features")
	slide(259,907)
	key(KEY_DOWN)
	key(KEY_RIGHT)
	assert(room.draft==[0,51,5,73,3,0,0,0,0,1,1,1,0,0])
	g.action("body")
	g.action("apply_look")
	assert(room.saved==room.read_profile() and room.saved[4]==3)
	assert(g.player_linen().albedo_color.is_equal_approx(Color("eee6dd")*room.Look.shirt(room.saved)))
	scene(-9.,5.55,-.21)
	await shot("offset")
	key(KEY_E)
	g.action("clothes")
	g.action("wear_5_3")
	g.action("walk_preview")
	for i in 30: g._process(.016)
	await shot("walk")
	assert(room.player.moving>.9 and room.player.avatar.outfit.shades.visible)
	key(KEY_E)
	assert(room.motion.active and room.motion.putting_on)
	for i in 100: g._process(.016)
	key(KEY_K)
	for i in 50: g._process(.016)
	assert(room.close_hand.root.visible and room.motion.carried.visible)
	assert(room.read_profile().slice(12)==[3,0] and !room.player.avatar.outfit.shades.visible)
	key(KEY_K)
	for i in 55: g._process(.016)
	assert(!room.motion.active and !room.close_hand.root.visible)
	assert(room.read_profile().slice(12)==[3,1] and room.player.avatar.outfit.shades.visible)
	assert(room.Pose.sample(g).slice(36)==[3,1])
	for i in 35: g.slide_floor(Vector3(-.1,0,-.1))
	assert(is_equal_approx(suite.to_local(g.walk).x,room.Closet.WEST) and suite.to_local(g.walk).z>3.81)
	scene(-5.,2.)
	for i in 43: g.slide_floor(Vector3(-.1,0,0))
	assert(suite.to_local(g.walk).x> -5.63)
	scene(-9.,4.92)
	for i in 65: g.slide_floor(Vector3(.1,0,0))
	assert(suite.to_local(g.walk).x> -2.6)
	g.enter_zone("foyer")
	assert(!room.player.visible and room.view.render_target_update_mode==SubViewport.UPDATE_DISABLED)
	g.queue_free()
	await process_frame
	await create_timer(.18).timeout
	print("DRESSING PASSED • doorway, mirror, sliders, wardrobe, profile, party pose, apply, cancel, collisions and exit")
	quit()
