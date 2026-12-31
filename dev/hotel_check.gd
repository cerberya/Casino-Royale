extends SceneTree

class Stage extends "res://scripts/tables.gd":
	var spots = {}
	var limits = {}
	var blocks = {}
	func zone_bounds(zone,limit):
		limits[zone]=limit
		blocks[zone]=[]
	func zone_obstacle(zone,center,half):
		blocks[zone].append(Rect2(center-half,2.0*half))
	func zone_spot(zone,id,pos,_prompt,_distance):
		spots[id] = zone.to_global(pos)
	func clear_path(zone,a,b):
		for i in 101:
			var p=a.lerp(b,i/100.0)
			assert(abs(p.x)<=limits[zone].x and abs(p.y)<=limits[zone].y)
			for block in blocks[zone]:
				assert(!block.has_point(p))

func _initialize():
	check.call_deferred()

func check():
	var g=Stage.new()
	root.add_child(g)
	var rooms=preload("res://scripts/hospitality.gd").new()
	var bar=g.group(g,Vector3(80,0,0),"Bar")
	rooms.build_bar(g,bar)
	var poker=preload("res://scripts/poker.gd").new()
	poker.build(g,bar)
	assert(g.spots.order.is_equal_approx(Vector3(80,1.5,-3.1)))
	for side in [-1,1]:
		var aisle=3.26*side
		g.clear_path(bar,Vector2(0,9.38),Vector2(aisle,7.3))
		g.clear_path(bar,Vector2(aisle,7.3),Vector2(aisle,-.85))
		g.clear_path(bar,Vector2(aisle,-.85),Vector2(0,-.85))
	rooms.mix()
	await process_frame
	for i in 216:
		rooms.mix(i/100.0)
		assert(rooms.shaker.transform.is_finite())
		assert(rooms.stream.visible==(i>=145 and i<190))
		if rooms.stream.visible:
			var nozzle=rooms.shaker.to_global(Vector3.UP*.146)
			var top=rooms.stream.to_global(Vector3.DOWN*.5)
			var bottom=rooms.stream.to_global(Vector3.UP*.5)
			assert(top.distance_to(nozzle)<.0001 and bottom.distance_to(bar.to_global(Vector3(0,1.194,-2.95)))<.0001)
		for arm in rooms.arms:
			assert(arm.sleeve.transform.is_finite() and arm.forearm.transform.is_finite())
			assert(arm.sleeve.to_global(Vector3.UP*.5).distance_to(arm.elbow.global_position)<.0001)
			assert(arm.forearm.to_global(Vector3.UP*.5).distance_to(arm.grip.global_position)<.0001)
	assert(!rooms.stream.visible)
	var suite=g.group(g,Vector3(140,0,0),"Suite")
	rooms.build_suite(g,suite)
	assert(g.spots.mirror.is_equal_approx(rooms.suite_mirror.global_position))
	assert(g.spots.save.is_equal_approx(Vector3(135.35,1.05,3.1)))
	g.clear_path(suite,Vector2(0,5.6),Vector2(0,-6.41))
	g.clear_path(suite,Vector2(0,5.6),Vector2(-3.71,3.1))
	print("Hospitality checks passed for 216 shaker poses and routes to the bar, patio and telephone.")
	quit()
