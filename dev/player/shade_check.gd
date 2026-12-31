extends SceneTree
## The game camera and mirror use independent arm rigs. Sample them at the
## same time and compare the skinned grip in the coordinate space of the hinge.
const Look=preload("res://scripts/appearance.gd")
const SAMPLE=[.104,.235,.303,.393,.48,.56,.607,.725,.89]
var g
var room
var guest
var motion
var view
var camera
var style
var animated=false
var max_bend=0.
var near_error=0.
var max_error=0.

func _initialize():
	run.call_deferred()

func compare():
	var sk=guest.avatar.skeleton
	var side="Left" if motion.left else "Right"
	var hand=view.hand
	var in_frame=view.glasses.transform.affine_inverse()*view.arm.transform*view.hand.transform
	var expected=motion.carried.transform*in_frame
	for name in ["Wrist","IndexProximal","IndexMiddle","IndexDistal","ThumbProximal","ThumbDistal","LittleDistal"]:
		var actual=sk.get_bone_global_pose(guest.avatar.limbs[side+name])
		var tip=hand.skeleton.get_bone_global_pose(hand.skeleton.find_bone(name))
		var error=(expected*tip.origin).distance_to(actual.origin)
		if error>max_error: max_error=error
	var target=guest.shades.world_frame(guest.avatar).origin
	var pivot=Vector3(.073 if motion.left else -.073,1.716 if style<=4 else 1.719,.092)
	near_error=maxf(near_error,(motion.carried.transform*pivot).distance_to(target))

func sample(t):
	motion.t=t
	guest.animate_guest(g,.016)
	view.draw(g,motion)
	var sk=guest.avatar.skeleton
	var side="Left" if motion.left else "Right"
	var elbow=sk.get_bone_global_pose(guest.avatar.limbs[side+"Forearm"])
	var wrist=sk.get_bone_global_pose(guest.avatar.limbs[side+"Wrist"])
	max_bend=maxf(max_bend,rad_to_deg(wrist.basis.y.angle_to(elbow.basis.y)))
	if t>=.197 and t<=.63: compare()
	var aim=Vector3(0,1.474,.093)
	var from=Vector3(-.7,1.67,1.234)
	if animated:
		aim=Vector3(0,1.49,.105)
		from=Vector3(-.52,1.704,1.372)
	camera.look_at_from_position(guest.to_global(from),guest.to_global(aim))
	camera.set_perspective(37.,.03,4.)
	var style_amount=smoothstep(.52,.616,t)
	var tint=Color(Look.LENSES[style])
	room.film.set_shader_parameter("transmission",Vector3.ONE.lerp(Vector3(tint.r,tint.g,tint.b),style_amount*.19))

func resize_shot(image,w,h):
	var y=image.get_height()
	var x=mini(image.get_width(),roundi(y*float(w)/h))
	var piece=image.get_region(Rect2i((image.get_width()-x)/2,0,x,y))
	piece.convert(Image.FORMAT_RGB8)
	piece.resize(w,h,Image.INTERPOLATE_LANCZOS)
	return piece

func configure(id,left):
	style=id
	var look=[41,50,0,42,0,3,3,0,4,2,4,0,id,1]
	room.saved=look
	room.update_hands(g)
	guest.avatar.set_appearance(look)
	motion.active=false
	view.hide()
	motion.begin(id,true,left)

func capture():
	var sheet=Image.create_empty(1440,810,false,Image.FORMAT_RGB8)
	var other=Image.create_empty(1050,1050,false,Image.FORMAT_RGB8)
	for j in SAMPLE.size():
		sample(SAMPLE[j])
		for n in 3: await RenderingServer.frame_post_draw
		var a=resize_shot(root.get_texture().get_image(),480,270)
		var b=resize_shot(room.view.get_texture().get_image(),350,350)
		sheet.blit_rect(a,Rect2i(0,0,480,270),Vector2i(j%3*480,j/3*270))
		other.blit_rect(b,Rect2i(0,0,350,350),Vector2i(j%3*350,j/3*350))
	sheet.save_png("res://dev/player/put_on_%d.png"%style)
	other.save_png("res://dev/player/guest_shades_%d.png"%style)

func record():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://dev/player/build"))
	for j in 39:
		motion.progress=j/38.
		motion.active=true
		motion.advance(0.)
		sample(motion.t)
		for n in 2: await RenderingServer.frame_post_draw
		var canvas=Image.create_empty(900,324,false,Image.FORMAT_RGB8)
		var a=resize_shot(root.get_texture().get_image(),576,324)
		var b=resize_shot(room.view.get_texture().get_image(),324,324)
		canvas.blit_rect(a,Rect2i(0,0,576,324),Vector2i.ZERO)
		canvas.blit_rect(b,Rect2i(0,0,324,324),Vector2i(576,0))
		canvas.save_png("res://dev/player/build/shade%02d.png"%j)

func export_frame():
	var points=PackedVector3Array()
	var indices=PackedInt32Array()
	var mesh=view.glasses.mesh
	var frame=motion.mesh_offset()
	for i in mesh.get_surface_count():
		var batch=mesh.surface_get_arrays(i)
		var n=points.size()
		for v in batch[Mesh.ARRAY_VERTEX]: points.append((frame*v)*1000.)
		for j in batch[Mesh.ARRAY_INDEX]: indices.append(n+j)
	var data=FileAccess.open("res://dev/player/temple%d.dat"%style,FileAccess.WRITE)
	data.store_32(points.size())
	data.store_buffer(points.to_byte_array())
	data.store_buffer(indices.to_byte_array())
	data.close()

func run():
	g=preload("res://casino.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.playing_test=true
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.fade=0.
	g.intro=0.
	g.hud.hide()
	g.walk=g.roots.suite.to_global(Vector3(-3.9,1.72,5.2))
	g.yaw=PI/2
	g.pitch=-.065
	g.floor_move(.016)
	room=g.dressing
	room.path=""
	room.open(g,true)
	guest=room.player
	motion=room.motion
	view=room.close_hand
	camera=room.lens
	for obj in guest.find_children("*","VisualInstance3D",true,false): obj.layers=room.BODY_LAYER
	var gpu=DisplayServer.get_name()!="headless"
	animated=gpu and "--loop" in OS.get_cmdline_user_args()
	for id in ([1] if animated else ([1,5] if gpu else range(1,8))):
		for left in ([id==5] if gpu else [false,true]):
			configure(id,left)
			if animated: await record()
			elif gpu: await capture()
			else:
				for i in 101: sample(i*.01)
				if id in [1,5] and !left: export_frame()
				for i in 55:
					guest.gait.advance(Vector3.BACK*.045,.016)
					sample(.2+i*.0075)
				guest.gait.reset()
				guest.seated=true
				for i in 30: sample(.01+i*.034)
				guest.seated=false
			print("Style ",id," left ",left,"  maximum joint error ",max_error*1000," mm, hinge ",near_error*1000," mm")
	print("Peak wrist angle ",max_bend)
	assert(max_error<.00001 and near_error<.00001 and max_bend<60.)
	guest.shades.active=false
	guest.animate_guest(g,.016)
	assert(!guest.shades.carried.visible and guest.avatar.outfit.shades.visible)
	g.queue_free()
	await process_frame
	await create_timer(.18).timeout
	print("Gesture check complete")
	quit()
