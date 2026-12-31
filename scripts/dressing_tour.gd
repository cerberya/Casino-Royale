extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.intro=0.
	g.fade=0.
	g.yaw=PI/2
	g.pitch=.02
	g.walk=g.roots.suite.to_global(Vector3(-3.18,1.72,5.23))
	await g.shot("dressing_entrance",.45)
	g.walk=g.roots.suite.to_global(Vector3(-7.65,1.72,4.93))
	g.pitch=-.09
	await g.shot("dressing_room",.45)
	g.walk.x-=1.35
	g.pitch=-.19
	await g.shot("mirror",.35)
	g.action("interact")
	if !g.dressing.opened:
		push_error("Mirror was not reachable")
		return
	g.dressing.draft=[58,44,5,55,1,0,0,0,0,2,4,0,0,0]
	await g.shot("appearance",.45)
	g.action("clothes")
	g.dressing.draft=[58,44,5,55,0,6,1,1,1,2,4,0,1,1]
	g.dressing.panel.angle=-.23
	await g.shot("wardrobe",.45)
	g.action("face")
	await g.shot("aviators",.35)
	g.action("walk_preview")
	await g.shot("walking",.91)
	g.action("torso")
	await g.shot("dinner_jacket",.35)
	g.dressing.draft=[58,44,5,55,1,7,2,2,4,3,1,0,6,1]
	g.action("body")
	g.dressing.panel.angle=.28
	await g.shot("summer_suit",.35)
	g.dressing.draft=[58,44,5,55,0,3,3,4,6,4,1,0,0,0]
	g.dressing.panel.angle=-.12
	await g.shot("pinstripe",.35)
	g.dressing.draft=[58,44,5,55,0,6,1,1,1,2,4,0,1,1]
	g.action("apply_look")
	if g.seat!="floor" or g.dressing.saved!=[58,44,5,55,0,6,1,1,1,2,4,0,1,1]:
		push_error("Could not apply appearance")
		return
	await g.shot("put_on_glasses",.744)
	await g.shot("mirror_after",1.0)
	g.dressing.toggle_shades(g)
	await g.shot("take_off_glasses",.78)
	await g.get_tree().create_timer(.91).timeout
	if g.dressing.motion.active or g.dressing.close_hand.root.visible or g.dressing.saved[g.dressing.Look.WORN]:
		push_error("Sunglasses removal incomplete")
		return
	print("Dressing room tour passed")
