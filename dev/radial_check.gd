extends SceneTree
const Look=preload("res://scripts/appearance.gd")
var g
var wheel
var room

func _initialize():
	run.call_deferred()

func key(code):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=code
	g._input(event)
	event.pressed=false
	g._input(event)

func aim(slot,click=false):
	var point=Vector2(720,405)+Vector2.UP.rotated(slot*TAU/10.)*197.
	var move=InputEventMouseMotion.new()
	move.position=point
	g._input(move)
	assert(wheel.index==slot)
	if click:
		var button=InputEventMouseButton.new()
		button.position=point
		button.button_index=MOUSE_BUTTON_LEFT
		button.pressed=true
		g._input(button)
		button.pressed=false
		g._input(button)

func shot(label):
	if DisplayServer.get_name()=="headless": return
	for i in 4: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://dev/player/radial_"+label+".png")

func complete(on):
	assert(!wheel.wheel and !wheel.active)
	assert(room.motion.active and room.motion.putting_on==on)
	assert(room.saved[Look.WORN]==int(on))
	assert(room.Pose.sample(g).slice(room.Pose.LOOK)==room.saved)
	for i in 47: g._process(.016)
	assert(room.close_hand.root.visible)
	for i in 62: g._process(.016)
	assert(!room.motion.active and !room.close_hand.root.visible)

func run():
	g=preload("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.set_process_input(false)
	await process_frame
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	room=g.dressing
	room.path=""
	room.saved=Look.DEFAULT.duplicate()
	wheel=g.actions
	g._process(.016)
	key(KEY_TAB)
	assert(wheel.wheel)
	for i in 10: aim(i)
	assert(wheel.hint(g,9).contains("wardrobe"))
	await shot("empty")
	aim(9,true)
	assert(!wheel.wheel and !wheel.active and !room.motion.active and g.toast.contains("wardrobe"))
	room.saved[Look.SHADES]=1
	key(KEY_TAB)
	aim(9)
	await shot("on")
	aim(9,true)
	complete(true)
	key(KEY_TAB)
	key(KEY_RIGHT)
	key(KEY_LEFT)
	assert(wheel.index==9)
	await shot("off")
	key(KEY_ENTER)
	complete(false)
	room.saved[Look.SHADES]=5
	key(KEY_TAB)
	key(KEY_0)
	complete(true)
	key(KEY_TAB)
	aim(9)
	await shot("classic")
	key(KEY_ESCAPE)
	assert(!wheel.wheel and room.saved[Look.WORN]==1)
	key(KEY_TAB)
	key(KEY_K)
	complete(false)
	key(KEY_TAB)
	key(KEY_KP_0)
	complete(true)
	key(KEY_TAB)
	key(KEY_1)
	assert(wheel.active==1)
	key(KEY_ESCAPE)
	assert(!wheel.active)
	g.queue_free()
	await process_frame
	await create_timer(.18).timeout
	print("RADIAL PASSED: 10 targets, wardrobe hint, both gestures, mouse, arrows, 0, keypad, K and cancel")
	quit()
