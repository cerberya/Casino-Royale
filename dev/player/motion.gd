extends SceneTree
## Save actual joint transforms for a surface test in Blender, without changing player saves.
var g
var file
var deck
var samples=0
func _initialize(): run.call_deferred()
func sample(hand,kind,u):
	var sk=hand.skeleton
	var transforms=[]
	for i in hand.joints:
		var frame=hand.transform
		if kind=="set_down": frame=hand.get_parent().transform*frame
		var t=frame*sk.get_bone_global_pose(i)*sk.get_bone_global_rest(i).affine_inverse()
		assert(t.is_finite() and absf(absf(t.basis.determinant())-1.)<.0001)
		for v in [t.basis.x,t.basis.y,t.basis.z,t.origin*1000.]:
			transforms.append_array([v.x,v.y,v.z])
	file.store_line(JSON.stringify([kind,hand.profile,u,transforms]))
	samples+=1

func run():
	file=FileAccess.open("res://dev/player/poses.dat",FileAccess.WRITE)
	deck=FileAccess.open("res://dev/player/deck.dat",FileAccess.WRITE)
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.playing_test=true
	g.save_path="res://dev/player/session.json"
	g.start_mode("gambit")
	g.enter_zone("foyer")
	for i in [1,2,3,4,6,7,8]:
		var prop=preload("res://scripts/pocket_props.gd").new()
		prop.setup(g,g.cam,2 if i==8 else i,true,5 if i==8 else 0)
		var steps=400 if i==3 else (160 if i==1 else 40)
		for j in steps+1:
			var u=float(j)/steps
			if i==3 and j%4 and (u<.15 or u>.22): continue
			prop.first_person(g,u)
			if i!=3:
				sample(prop.fingers[0],"pocket",u)
				continue
			for side in 2:
				var hand=prop.fingers[side]
				var grip=hand.get_parent().global_transform.affine_inverse()
				var cards=[]
				for card in prop.cards:
					var pose=grip*card.global_transform
					for v in [pose.basis.x,pose.basis.y,pose.basis.z,pose.origin*1000.]:
						cards.append_array([v.x,v.y,v.z])
				deck.store_line(JSON.stringify(cards))
				sample(hand,"shuffle"+str(side),u)
		if i==3: deck.close()
		prop.root.free()
	for k in [0,1,2,3,4,5]:
		var s=g.service
		s.restore(g,{"drink":s.DRINKS[k],"sips":4})
		s.pose(g,.4)
		for dual in [false,true]:
			s.dual=dual
			g.cigarette.visible=dual
			s.stage="sip"
			for j in 12:
				s.t=j/8.
				s.pose(g,.02)
				sample(s.fingers[k],"sip",s.t)
		s.stage="held"
		s.dual=false
		s.down=true
		for j in 31:
			s.amount=.7+.01*j
			g.seat="blackjack"
			s.pose(g,0)
			sample(s.fingers[k],"set_down",s.amount)
		g.seat="floor"
		s.clear()
	g.cigarette.show()
	g.lit=true
	g.take_drag()
	for i in 20:
		g.smoke_tick(g.DRAG_SECONDS/20.,g.cam,g.clock)
		sample(g.smoking_hand,"draw",i)
	g.put_out()
	for i in 18:
		g.smoke_tick(.05,g.cam,g.clock)
		sample(g.smoking_hand,"release",i)
	g.extinguish()
	g.using_pipe=true
	g.take_drag()
	for i in 24:
		g.smoke_tick(g.DRAG_SECONDS/24.,g.cam,g.clock)
		sample(g.briar.fingers,"pipe",i)
		sample(g.pipe_light.fingers,"light",i)
	g.extinguish()
	for id in [0,55]:
		g.fit_watch(g.cam,id)
		g.toggle_watch(g.cam)
		for i in 18:
			g.watch_tick(.02 if id==0 else .05,g.cam)
			sample(g.relaxed if id==0 else g.pocket_grip,"raise",i)
		g.lower_arm()
	for j in 35:
		g.pose_tap(j/35.)
		sample(g.tapping,"blackjack",j)
	for name in ["chess","rook","checker","jacket","stylus","vinyl"]:
		var hand=g.rig_hand(g.cam,name)
		for j in 11:
			hand.grasp(-.29*j/10.,-.34*j/10.)
			sample(hand,"move",j)
		hand.free()
	file.close()
	print(samples," frames recorded")
	quit()
