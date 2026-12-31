extends SceneTree
const Cycle=preload("res://scripts/walk_cycle.gd")
func _initialize():
	check.call_deferred()

func check():
	var actor=preload("res://art/player/royale_player.tscn").instantiate()
	root.add_child(actor)
	actor.set_appearance([46,50,0,42,0,3,3,0,4,2,4,1,1,1])
	var sk=actor.skeleton
	var gait=Cycle.new()
	var soles=[[],[]]
	for p in actor.sections.Shoes.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if p.y<.018: soles[int(p.x<0)].append(p)
	for speed in [2.72,4.8]:
		for angle in [0.,PI*.25,PI*.5,-PI*.5,PI*.75,PI]:
			gait.reset()
			var forward=Vector3.BACK.rotated(Vector3.UP,angle)
			for j in 90: gait.advance(forward*speed/90.,1./90.)
			var low=1.
			var high=-1.
			var miss=0.
			var separation=1.
			var up=-1.
			var down=1.
			var last=[]
			var slip=0.
			for frame in 100:
				gait.phase=TAU*frame/100.
				var offset=gait.pose(actor,false)
				down=minf(down,offset.y)
				up=maxf(up,offset.y)
				var feet=[]
				for i in 2:
					var index=sk.find_bone(("Left" if !i else "Right")+"Foot")
					var pose=sk.get_bone_global_pose(index)
					var target=gait.contact(1.-2.*i)[0]
					feet.append(pose.origin+offset)
					miss=maxf(miss,(pose.origin+offset).distance_to(target))
					var delta=pose*sk.get_bone_global_rest(index).affine_inverse()
					var ground=1.
					for p in soles[i]: ground=minf(ground,(delta*p).y+offset.y)
					low=minf(low,ground)
					var u=posmod(frame+i*50,100)
					if u<=floori(lerpf(51.,36.5,gait.run)): high=maxf(high,ground)
					if frame and u>=13 and u<=21:
						slip=maxf(slip,(feet[i]-last[i]+forward*gait.length_m()*.01).length())
				last=feet
				separation=minf(separation,feet[0].distance_to(feet[1]))
			print("%.2f m/s %4d deg   sole %.1f to %.1f mm, reach err %.1f mm, planted slip %.1f mm, ankles %.1f cm, hip %.1f to %.1f cm"%[speed,rad_to_deg(angle),low*1000,high*1000,miss*1000,slip*1000,separation*100,down*100,up*100])
			assert(low>-.001 and high<.001 and slip<.001 and miss<.001)
			assert(separation>.14)
			for frame in 70: gait.advance(Vector3.ZERO,1./90.)
			assert(gait.weight==0.)
			assert(gait.pose(actor,false)==Vector3.ZERO)
	for fps in [30,60,144]:
		gait.reset()
		var steps=0
		for frame in fps:
			if gait.advance(Vector3.BACK*3.2/fps,1./fps): steps+=1
		assert(steps in [3,4])
		for frame in fps/2: gait.advance(Vector3.FORWARD*2.72/fps,1./fps)
		assert(gait.forward_amount()<-.98 and gait.reverse)
	print("Walk, run, sole contact, stop and reversal checks passed")
	quit()
