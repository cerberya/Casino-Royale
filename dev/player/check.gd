extends SceneTree
## Run with Godot --headless --path . --script dev/player/check.gd
const Player = preload("res://scripts/royale_player.gd")
const HANDS_ONLY = "res://dev/player/hands.glb"

func _initialize():
	check.call_deferred()

func check():
	var player: Player
	var hands_only = "--hands" in OS.get_cmdline_user_args()
	if hands_only:
		player = Player.new()
		var gltf = GLTFDocument.new()
		var state = GLTFState.new()
		assert(gltf.append_from_file(HANDS_ONLY, state) == OK)
		player.add_child(gltf.generate_scene(state))
	else:
		player = load("res://art/player/royale_player.tscn").instantiate()
	root.add_child(player)
	await process_frame
	var sk = player.skeleton
	assert(sk)
	var total = 0
	for part in player.find_children("*", "MeshInstance3D", true, false):
		print(part.name)
		assert(part.get_node(part.skeleton) == sk and part.skin != null)
		for b in part.skin.get_bind_count():
			var label=part.skin.get_bind_name(b)
			if label!=&"": assert(sk.find_bone(label)>=0,str(part.name," missing ",label))
		for i in part.mesh.get_surface_count():
			var arrays = part.mesh.surface_get_arrays(i)
			total += arrays[Mesh.ARRAY_INDEX].size()/3
			var weights = arrays[Mesh.ARRAY_WEIGHTS]
			assert(weights.size() == 4*arrays[Mesh.ARRAY_VERTEX].size())
			for j in range(0,weights.size(),4):
				assert(absf(weights[j]+weights[j+1]+weights[j+2]+weights[j+3]-1.) < .001)
	for side in ["Left", "Right"]:
		var wrist = sk.get_bone_global_rest(sk.find_bone(side+"Wrist")).origin
		assert(player.slots.has(side+"Grip") and player.slots.has(side+"Watch"))
		var tips = {}
		for digit in Player.FINGERS:
			var id = sk.find_bone(side+String(digit)+"Distal")
			assert(id >= 0)
			tips[digit] = sk.get_bone_global_pose(id)
		for digit in Player.FINGERS:
			player.flex(side, digit, 1.25)
			for other in Player.FINGERS:
				var joint = sk.find_bone(side+String(other)+"Distal")
				var moved = tips[other].origin.distance_to(sk.get_bone_global_pose(joint).origin)
				assert(moved > .009 if digit == other else moved < .00001)
			player.flex(side, digit, 0.)
		var reach = tips[&"Middle"].origin.distance_to(wrist)
		assert(reach > .155 and reach < .19)
		player.set_grip(side, 1.)
		player.set_grip(side, 0.)
		for digit in Player.FINGERS:
			assert(tips[digit].is_equal_approx(sk.get_bone_global_pose(sk.find_bone(side + String(digit) + "Distal"))))
	if not hands_only:
		for mask in 8:
			var top=bool(mask&1)
			var bottom=bool(mask&2)
			var shoes=bool(mask&4)
			player.set_layers(top,bottom,shoes)
			assert(player.sections.Body.visible!=top and player.sections.Shirt.visible==top)
			assert(player.sections.Cuffs.visible==top and player.sections.CollarInsert.visible==top)
			assert(player.sections.Legs.visible!=bottom and player.sections.Trousers.visible==bottom)
			assert(player.sections.Shorts.visible==!bottom)
			assert(player.sections.Feet.visible!=shoes and player.sections.Shoes.visible==shoes)
			for piece in ["Face","RightHand","LeftHand"]: assert(player.sections[piece].visible)
		print("Eight clothing combinations passed")
		for slot in ["Hat", "Hair", "FacialHair"]:
			assert(player.slots.has(slot))
		var head = sk.find_bone("Head")
		var hat = player.slots["Hat"]
		var beard = player.slots["FacialHair"]
		var origin = sk.get_bone_global_pose(head).origin
		var before = beard.global_position
		assert(hat.global_position.y > 1.78 and hat.global_position.y < 1.9)
		assert(before.z > .04)
		var rot = Quaternion(Vector3.UP, .51)
		var pose = sk.get_bone_global_pose(head)
		pose.basis = Basis(rot) * pose.basis
		sk.set_bone_global_pose(head, pose)
		await process_frame
		await process_frame
		assert(beard.global_position.distance_to(origin+rot*(before-origin)) < .0005)
		sk.reset_bone_poses()
		for layer in ["Shirt", "Trousers", "Shoes", "LeftHand", "RightHand"]:
			var piece = player.find_child(layer, true, false)
			assert(piece != null)
			piece.hide()
			assert(not piece.visible)
			piece.show()
	if not hands_only:
		var studio = load("res://art/player/preview.tscn").instantiate()
		player.hide()
		root.add_child(studio)
		await process_frame
		studio.select_view(5)
		assert(studio.actor.sections.Body.visible and studio.actor.sections.Feet.visible)
		studio.select_view(6)
		var parts=studio.actor.sections
		assert(!parts.Shirt.visible and studio.actor.outfit.shirtfront.visible and parts.SuitSleeves.visible and studio.actor.outfit.jacket.visible)
		var cuff=parts.Cuffs.mesh
		studio.actor.outfit.watch_fit(true)
		assert(parts.Cuffs.mesh!=cuff and parts.WristSkin.visible)
		assert(absf(cuff.get_aabb().end.x-parts.Cuffs.mesh.get_aabb().end.x-.04)<.001)
		assert(is_equal_approx(cuff.get_aabb().position.x,parts.Cuffs.mesh.get_aabb().position.x))
		studio.actor.outfit.watch_fit(false)
		assert(parts.Cuffs.mesh==cuff)
		studio.select_view(5)
		assert(!studio.actor.outfit.shirtfront.visible)
		assert(!parts.Shirt.visible and !parts.SuitSleeves.visible and !studio.actor.outfit.jacket.visible)
		studio.select_view(4)
		assert(!studio.actor.outfit.shirtfront.visible)
		assert(studio.actor.sections.Shirt.visible and !studio.actor.sections.Body.visible)
		assert(!parts.SuitSleeves.visible and !studio.actor.outfit.jacket.visible)
		var eyes=0
		for i in parts.Face.mesh.get_surface_count():
			var material=parts.Face.get_active_material(i)
			if material.resource_name not in ["Sclera","Iris"]: continue
			assert(material.vertex_color_use_as_albedo)
			var tones=parts.Face.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
			var low=1.
			var high=0.
			for shade in tones:
				low=minf(low,shade.r)
				high=maxf(high,shade.r)
			assert(high-low>.25)
			eyes+=1
		assert(eyes==2)
		print("Layered suit, watch cuff and shaded eyes passed")
		studio.select_view(7)
		var look=studio.actor.appearance.duplicate()
		var wardrobe=studio.actor.outfit
		for style in 8:
			look[studio.Look.HAIR]=style
			look[studio.Look.BEARD]=(style+1)%8
			look[studio.Look.HAIR_COLOR]=style
			for hat in 8:
				look[studio.Look.HAT]=hat
				studio.actor.set_appearance(look)
				assert(wardrobe.hair.visible==(style!=0))
				assert(wardrobe.beard.visible==(style!=7))
				if style:
					assert(wardrobe.hair.mesh==wardrobe.styles["Cut%d"%style+("Hat" if hat else "")])
					assert(wardrobe.hair.material_override.get_shader_parameter("tint")==Color(studio.Look.DYES[style]))
				if style!=7: assert(wardrobe.beard.mesh==wardrobe.styles["Beard%d"%(style+1)])
		# Only continuous beard styles should blend across the two mounts.
		for style in 8:
			look[studio.Look.HAIR]=style
			for facial in 8:
				look[studio.Look.BEARD]=facial
				studio.actor.set_appearance(look)
				var blend=style>0 and facial in [1,4,5,7]
				for part in [wardrobe.hair,wardrobe.beard]:
					if !part.visible: continue
					var material=part.material_override
					assert(material.get_shader_parameter("connected")==blend)
					assert(material.get_shader_parameter("facial")==(part==wardrobe.beard))
					assert(material.get_shader_parameter("stubble")==(facial==1))
					assert(material.get_shader_parameter("skin")==studio.Look.complexion(look))
		studio.actor.set_appearance(look.slice(0,9))
		assert(!wardrobe.beard.visible and !wardrobe.hair.visible and wardrobe.hat.visible)
		print("Hairstyles, beards, dyes, hat variants and profile migration passed")
		for view in [1, 2]:
			studio.select_view(view)
			for i in studio.FINGER_KEYS.size():
				var key = InputEventKey.new()
				key.pressed = true
				key.keycode = studio.FINGER_KEYS[i]
				var joint = studio.sk.find_bone(studio.SIDES[view-1]+String(Player.FINGERS[i])+"Distal")
				var initial = studio.sk.get_bone_global_pose(joint)
				studio._unhandled_input(key)
				assert(not initial.is_equal_approx(studio.sk.get_bone_global_pose(joint)))
				studio._unhandled_input(key)
				assert(initial.is_equal_approx(studio.sk.get_bone_global_pose(joint)))
		print("Preview passed • both hand views, five finger keys")
	print("Player passed • ", total, " triangles, ", sk.get_bone_count(), " bones • normalized weights, independent fingers, grip reset and anchors")
	quit()
