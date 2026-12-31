extends SceneTree
var g
var room
var preview=false
var samples={}

func _initialize(): run.call_deferred()

func click(x,y,pressed=true):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	event.position=Vector2(x,y)
	g._input(event)

func turn():
	click(410,375)
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(550,375)
	motion.relative=Vector2(140,0)
	g._input(motion)
	click(550,375,false)
	assert(room.panel.drag==-1 and absf(room.panel.angle)>1.)
	g.action("straight")
	assert(room.panel.angle==0.)

func step():
	g._process(.016)
	await process_frame
	if preview:
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw

func sample(id,view,angle):
	g.action(view)
	room.panel.angle=angle
	g.hud.cursor=Vector2(-1,-1)
	await step()
	if !preview: return
	var img=room.view.get_texture().get_image()
	var side=384
	if !samples.has(view): samples[view]=Image.create(side*4,side*2,false,img.get_format())
	img.resize(side,side,Image.INTERPOLATE_LANCZOS)
	samples[view].blit_rect(img,Rect2i(0,0,side,side),Vector2i(id%4*side,floori(id/4.)*side))

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process(false)
	g.set_process_input(false)
	await process_frame
	room=g.dressing
	room.path=""
	room.saved=room.Look.DEFAULT.duplicate()
	preview=DisplayServer.get_name()!="headless"
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.suite.to_global(Vector3(-8.83,1.72,4.93))
	g.yaw=PI/2
	g.pitch=-.15
	g.floor_move(0.)
	g.action("interact")
	await step()
	assert(room.opened)
	if preview:
		click(1144,164)
		click(1144,164,false)
	else: g.action("clothes")
	await step()
	assert(room.panel.wardrobe)
	turn()
	var avatar=room.player.avatar
	for j in 8:
		var choices=[j,(j*3)%8,j,(j+4)%8,j,j]
		for row in 6:
			var want=room.draft.duplicate()
			want[room.Look.ROWS[row]]=choices[row]
			if row==5: want[room.Look.WORN]=int(j!=0)
			if preview:
				click(934+60*choices[row],250+row*72)
				click(934+60*choices[row],250+row*72,false)
			else: g.action("wear_%d_%d"%[row,choices[row]])
			assert(room.draft==want)
		await sample(j,"torso",-.32)
		await sample(j,"face",.67)
		await sample(j,"body",2.89)
		assert(avatar.appearance==room.draft)
		for item in [avatar.outfit.jacket,avatar.outfit.shirtfront,avatar.outfit.tie,avatar.outfit.hat,avatar.outfit.shades]:
			assert(item.layers==room.BODY_LAYER)
			if item.visible:
				assert(item.mesh.get_surface_count()>0 and item.get_aabb().size.is_finite())
		assert(avatar.outfit.hat.visible==(j!=0))
		assert(avatar.outfit.shades.visible==(j!=0))
		assert(avatar.outfit.jacket.visible==(j!=0))
		assert(avatar.outfit.shirtfront.visible==(j!=0))
		assert(avatar.sections.Shirt.visible==(j==0))
		assert(avatar.sections.SuitSleeves.visible==(j!=0) and avatar.sections.Cuffs.visible)
		assert(avatar.outfit.linen.get_shader_parameter("poplin")==room.Look.shirt(room.draft))
		assert(avatar.outfit.linen.get_shader_parameter("bengal")==(choices[1]==5))
		assert(avatar.outfit.tie.visible==(choices[3]!=0))
		assert(room.saved==room.Look.DEFAULT and room.Pose.sample(g).slice(room.Pose.LOOK)==room.saved)
	for view in samples: samples[view].save_png("res://dev/previous/fitting_"+view+".png")
	g.action("reset_look")
	await step()
	assert(room.draft==room.saved and !avatar.outfit.hat.visible and !avatar.outfit.jacket.visible and !avatar.outfit.tie.visible)
	assert(avatar.sections.Shirt.visible and !avatar.outfit.shirtfront.visible and !avatar.sections.SuitSleeves.visible)
	for row in 5: g.action("wear_%d_%d"%[row,row+2])
	g.action("apply_look")
	await step()
	assert(room.saved.slice(4,9)==[3,2,4,6,5] and !room.opened)
	assert(avatar.appearance==room.saved and avatar.outfit.hat.visible and avatar.outfit.jacket.visible)
	assert(g.sleeve_material.albedo_color.is_equal_approx(Color(room.Look.SUITS[2])))
	assert(g.player_linen().albedo_color.is_equal_approx(Color("eee6dd")*room.Look.shirt(room.saved)))
	g.action("interact")
	g.action("clothes")
	g.action("reset_look")
	g.action("discard")
	await step()
	assert(room.saved.slice(4,9)==[3,2,4,6,5])
	assert(room.Look.checked([10,10,0,0,0,8,0,0,0])==room.Look.DEFAULT)
	g.enter_zone("foyer")
	g.queue_free()
	await process_frame
	await process_frame
	print("WARDROBE PASSED • all 48 options, separate slots, turn, preview, reset, apply, discard and saved party style")
	quit()
