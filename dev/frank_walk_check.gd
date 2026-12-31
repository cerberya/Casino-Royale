extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(0,1.72,8))
	var f=g.frank
	var patrol=f.patrol
	assert(f.head.position.distance_to(patrol.head_position())<.001,str(f.head.position,patrol.head_position()))
	g.show_zone("suite")
	assert(!f.host.is_visible_in_tree())
	g.show_zone("foyer")
	var seen={}
	for frame in 3200:
		g.front.tick(g,.05)
		g.watches.doors(g,.05)
		f.tick(g,.05)
		assert(f.head.global_position.distance_to(patrol.rig.to_global(patrol.rig.get_bone_global_pose(patrol.head_joint).origin))<.001)
		if patrol.speed>1.11:
			for chain in patrol.legs:
				var wrist=patrol.rig.get_bone_global_pose(chain[5]).origin
				assert(wrist.y<1.11 and absf(wrist.x)<.43,str(wrist))
		if patrol.room!=g.zone: g.show_zone(patrol.room)
		if !seen.has(patrol.index):
			print("waypoint ",patrol.index," ",patrol.room)
			seen[patrol.index]=true
		assert(g.spots[patrol.room].has(patrol.spot))
		for item in g.obstacles:
			if is_same(item,patrol.obstacle): continue
			var gap=(item[0]-patrol.obstacle[0]).abs()-item[1]
			assert(maxf(gap.x,gap.y)>=0.,str(item,patrol.obstacle))
		if patrol.index==1 and !seen.has("talk"):
			var pos=f.host.global_position
			g.choose_view("frank")
			f.tick(g,.05)
			assert(f.host.global_position==pos and g.seat=="frank")
			f.action(g,"leave")
			seen.talk=true
		if f.gesture.time>=0.: seen.smoke=true
		if patrol.glass and patrol.glass.visible: seen.sip=true
		if seen.has(16) and patrol.index==0: break
	print("Frank loop ",seen)
	g.enter_zone("casino")
	g.walk=Vector3(0,1.72,g.Passage.SIDE.z)
	for direction in [1,-1]:
		for step in 177:
			g.billiards_door.tick(g,.04)
			g.slide_floor(Vector3.RIGHT*direction*.09)
		assert(g.zone==("coin" if direction==1 else "casino"),str(g.walk))
	g.walk=Vector3(0,1.72,-29)
	for step in 30: g.slide_floor(Vector3.FORWARD*.1)
	assert(g.zone=="casino" and g.walk.z> -31.)
	print("Side entrance and end wall passed")
	quit(0 if seen.size()==20 else 1)
