extends SceneTree
const HANDS=["match","cigarette","prize","bowl","lighter","packet","case","flask","cards","packet_half","pocket","rocks","tall","shot","stem","dual_rocks","dual_tall","dual_shot","dual_stem","coin","watch","tap","chess","checker","rook","vinyl","stylus","jacket"]

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	for id in HANDS:
		var hand=g.rig_hand(g.cam,id)
		assert(hand.profile==id)
		var sk=hand.skeleton
		var mesh=hand.find_children("*","MeshInstance3D",true,false)[0]
		assert(mesh.get_node(mesh.skeleton)==sk and sk.get_bone_count()==21)
		assert(mesh.mesh.get_surface_count()==2 and mesh.material_override==g.hand_material)
		for i in 5:
			assert(hand.pad(i).distance_to(hand.vec(hand.poses[id].pads[i]))<.00001)
		assert(mesh.skin.get_bind_count()==21)
		var arrays=mesh.mesh.surface_get_arrays(0)
		assert(arrays[Mesh.ARRAY_BONES].size()==4*arrays[Mesh.ARRAY_VERTEX].size())
		var weights=arrays[Mesh.ARRAY_WEIGHTS]
		for j in range(0,weights.size(),4):
			assert(absf(weights[j]+weights[j+1]+weights[j+2]+weights[j+3]-1.)<.001)
		var finger=sk.find_bone("IndexDistal")
		var pinky=sk.find_bone("LittleDistal")
		var fixed=sk.get_bone_global_pose(pinky)
		var before=sk.get_bone_global_pose(finger)
		hand.finger(0,.35,.061)
		assert(before.origin.distance_to(sk.get_bone_global_pose(finger).origin)>.002)
		assert(fixed.is_equal_approx(sk.get_bone_global_pose(pinky)))
		hand.grasp(0.,0.)
		assert(before.is_equal_approx(sk.get_bone_global_pose(finger)))
		hand.free()
	print(HANDS.size()," player hand poses passed • skin binding, weights, independent index flexion and rest alignment")
	for i in [0,1,2,6,7,8]:
		g.club.midway.won=true
		g.actions.choose(g,i)
		var prop=g.actions.prop
		for hand in prop.fingers:
			var sk=hand.skeleton
			var index=sk.find_bone("ThumbDistal")
			var lo=sk.get_bone_global_pose(index)
			var moving=false
			for j in 41:
				prop.first_person(g,j/40.)
				if i==8:
					var actual=prop.grips[0].transform*hand.pad(0)
					assert(actual.distance_to(prop.prize.transform*Vector3(-.004,.014,0))<.0001)
				var pose=sk.get_bone_global_pose(index)
				assert(pose.is_finite())
				if lo.origin.distance_to(pose.origin)>.001: moving=true
			assert(moving,hand.profile+" thumb did not move")
		g.actions.reset()
	g.pose_tap(.303)
	var tap_sk=g.tapping.skeleton
	var tip=tap_sk.find_bone("IndexDistal")
	var hit=tap_sk.get_bone_global_pose(tip)
	g.pose_tap(.441)
	assert(tap_sk.get_bone_global_pose(tip).origin.y>hit.origin.y+.004)
	g.pose_tap(.574)
	assert(tap_sk.get_bone_global_pose(tip).is_equal_approx(hit))
	for zone in ["foyer","gallery","suite","roof","cinema"]:
		assert(g.roots[zone].find_child("Landing indicator",true,false))
	print("POSES PASSED • thumb motion for all pocket props, finger rebound, five elevator landings")
	quit()
