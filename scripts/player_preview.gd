extends Node3D
## Standalone fitting room. Open art/player/preview.tscn in Godot and press F6.

const SIDES := ["Left", "Right"]
const MODES := ["Standing", "Left hand", "Right hand", "Full reach", "Face", "Body", "Suit", "Hair", "Walk"]
const Look = preload("res://scripts/appearance.gd")
const FINGER_KEYS := [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_T]
@onready var actor := $Player
@onready var sk: Skeleton3D = actor.skeleton
var camera := Camera3D.new()
var options := HBoxContainer.new()
var grip := HSlider.new()
var mode := 0
var hint := Label.new()
var gait=preload("res://scripts/walk_cycle.gd").new()
var shades=0
var pace=0
var style := [2,4,0]
var pitch := 0.
var yaw := 0.
var zoom := 1.
var center := Vector3.ZERO
var bent := [false, false, false, false, false]

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("15212e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("dee9ff")
	env.ambient_light_energy = .42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = .86
	env.ssao_enabled = true
	env.ssao_radius = .062
	env.ssao_intensity = 1.7
	world.environment = env
	add_child(world)
	for spec in [[Vector3(3, 5, 4), Color("ffead0"), 1.13], [Vector3(-3, 1, 2), Color("c4dbff"), .52],
				[Vector3(-1, 2, -4), Color("ffdfaa"), 1.25]]:
		var light := DirectionalLight3D.new()
		light.light_color = spec[1]
		light.light_energy = spec[2]
		light.shadow_enabled = true
		light.shadow_opacity = .45
		light.directional_shadow_max_distance = 5.
		light.shadow_bias = .045
		light.shadow_normal_bias = 1.45
		add_child(light)
		light.look_at_from_position(spec[0], Vector3.ZERO)
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# Preserve the sub-millimetre separation of the iris, pupil and catchlight.
	camera.near = .25
	camera.far = 6.
	camera.current = true
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := CenterContainer.new()
	ui.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -92
	bar.add_child(options)
	options.add_theme_constant_override("separation", 12)
	for i in MODES.size():
		var button := Button.new()
		button.text = "  " + MODES[i] + "  "
		button.toggle_mode = true
		button.pressed.connect(select_view.bind(i))
		button.focus_mode = Control.FOCUS_NONE
		options.add_child(button)
	var label := Label.new()
	label.text = "   Grip"
	options.add_child(label)
	grip.max_value = 1.
	grip.step = .01
	grip.custom_minimum_size.x = 164
	grip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grip.value_changed.connect(update_grip)
	options.add_child(grip)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.modulate = Color("efd9b2")
	ui.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hint.offset_top = 22
	select_view(0)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	get_viewport().size_changed.connect(aim)
	if "--player-captures" in OS.get_cmdline_user_args():
		capture.call_deferred()

func turn(bone: String, rotation: Quaternion) -> void:
	var i := sk.find_bone(bone)
	sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion() * rotation)

func select_view(i: int) -> void:
	mode = i
	for j in MODES.size():
		options.get_child(j).set_pressed_no_signal(i == j)
	sk.reset_bone_poses()
	var outfit := Look.DEFAULT.duplicate()
	if i in [6,7,8]:
		outfit[Look.JACKET] = 3
		outfit[Look.PANTS] = 3
		outfit[Look.TIE] = 4
	hint.text = "Drag to rotate     ·     Scroll to zoom     ·     Q W E R for fingers     ·     T for thumb"
	actor.position=Vector3.ZERO
	gait.reset()
	if i in [7,8]:
		set_style(outfit)
	actor.set_appearance(outfit)
	actor.set_layers(i!=5,i!=5,i!=5)
	zoom = 1.
	center = Vector3(0, .91, 0)
	pitch = .052
	yaw = .31
	if i in [0,4,5,6,7,8]:
		for side in SIDES:
			var s := 1 if side == "Left" else -1
			turn(side + "UpperArm", Quaternion(Vector3.LEFT, 1.414) * Quaternion(Vector3.UP, s*.18))
			turn(side + "Forearm", Quaternion(Vector3.FORWARD, .23*s))
	elif i in [1, 2]:
		var side: String = SIDES[i-1]
		var palm := sk.get_bone_global_rest(sk.find_bone(side + "Palm")).origin
		var middle := sk.get_bone_global_rest(sk.find_bone(side + "MiddleProximal")).origin
		center = sk.to_global(palm.lerp(middle, .6)) + Vector3.BACK*.012
		pitch = 1.235
		yaw = .09 if i == 1 else -.09
	else:
		yaw = 0.
	if i==8: yaw=.95
	if i in [4,7]:
		center=Vector3(0.,1.72 if i==7 else 1.702,.014)
		yaw=.23
		pitch=.012
	grip.set_value_no_signal(.28 if i in [0,4,5,6,7,8] else 0.)
	update_grip(grip.value)
	aim()

func update_grip(amount: float) -> void:
	bent.fill(amount >= .5)
	for side in SIDES:
		actor.set_grip(side, amount)

func aim() -> void:
	var size := get_viewport().get_visible_rect().size
	var aspect := size.x / maxf(1., size.y)
	var frame := maxf(2.34, 2.1/aspect)
	if mode in [1, 2]:
		frame = maxf(.225, .34/aspect)
	if mode==4: frame=maxf(.362,.28/aspect)
	if mode==7: frame=maxf(.414,.33/aspect)
	camera.size = frame * zoom
	var offset := Vector3(sin(yaw)*cos(pitch), sin(pitch), cos(yaw)*cos(pitch))
	camera.look_at_from_position(center + offset * 3., center, Vector3.UP)
	camera.v_offset = -camera.size*.022

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		yaw -= event.relative.x*.009
		pitch = clampf(pitch + event.relative.y*.009, -1.565, 1.565)
		aim()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
			zoom = clampf(zoom*(1.1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else .91), .35, 2.5)
			aim()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in FINGER_KEYS:
			var i := FINGER_KEYS.find(event.keycode)
			bent[i] = not bent[i]
			for side in SIDES:
				actor.flex(side, actor.FINGERS[i], actor.GRIP_RADIANS[i] if bent[i] else 0.)
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			select_view(event.keycode - KEY_1)
		if mode in [7,8] and event.keycode in [KEY_K,KEY_SPACE]:
			if event.keycode==KEY_K: shades=wrapi(shades+1,0,Look.SUN_NAMES.size())
			elif mode==8: pace=wrapi(pace+1,0,4)
			var appearance=actor.appearance.duplicate()
			set_style(appearance)
			actor.set_appearance(appearance)
		if mode==7 and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_C]:
			var row=2 if event.keycode==KEY_C else (0 if event.keycode in [KEY_LEFT,KEY_RIGHT] else 1)
			var step=-1 if event.keycode in [KEY_LEFT,KEY_UP] else 1
			style[row]=wrapi(style[row]+step,0,Look.MAXIMUM[Look.GROOM[row]]+1)
			var look=actor.appearance.duplicate()
			set_style(look)
			actor.set_appearance(look)

func set_style(look: Array) -> void:
	for j in Look.GROOM.size(): look[Look.GROOM[j]]=style[j]
	hint.text = "← →   %s       ↑ ↓   %s       C   %s" % [Look.CUTS[style[0]], Look.BEARDS[style[1]], Look.DYE_NAMES[style[2]]]
	look[Look.SHADES]=shades
	look[Look.WORN]=int(shades!=0)
	if mode==8: hint.text="Space   %s" % ["Walk","Run","Backstep","Sidestep"][pace]
	hint.text+="       K   "+Look.SUN_NAMES[shades]

func _process(dt:float):
	if mode!=8: return
	gait.advance([Vector3.BACK*1.58,Vector3.BACK*4.8,Vector3.FORWARD*1.58,Vector3.RIGHT*1.58][pace]*dt,dt)
	walk_pose()

func walk_pose():
	actor.position=gait.pose(actor,false)
	actor.turn("Head",Basis.IDENTITY)
	for i in 2:
		var s=1.-2.*i
		actor.reach(SIDES[i],gait.hand(s),gait.relaxed_direction(s),Vector3(s,.03,.10),Vector3(.22*s,-1.,-.69),grip.value)

func capture() -> void:
	for i in MODES.size():
		select_view(i)
		if i == 2:
			grip.value = 1.
			pitch = -1.14
			aim()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://dev/player/view%d.png" % i)
	await get_tree().process_frame
	get_tree().quit()
