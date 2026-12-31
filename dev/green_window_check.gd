extends SceneTree

class Exterior:
	extends "res://scripts/room.gd"
	func batch(_root):
		pass

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.start_mode("gambit")
	g.enter_zone("coin")
	var sky=g.skyline
	# Inspect individual towers before Godot combines them for rendering.
	var exterior=Exterior.new()
	root.add_child(exterior)
	exterior.skyline.build(exterior)
	var buildings=[]
	for node in exterior.skyline.view.find_children("*","MeshInstance3D",true,false):
		if node.mesh is BoxMesh and node.scale.y>5.:
			buildings.append(node.global_transform*node.get_aabb())
	assert(buildings.size()>0)
	var nearest=INF
	var depth=g.Passage.SIDE.x*.52
	for x in range(-9,10):
		for z in range(-8,9):
			g.cam.global_transform=g.roots.coin.global_transform*Transform3D(Basis.IDENTITY,Vector3(x,1.72,z))
			sky.sync(g)
			if !is_equal_approx(sky.camera.position.x,depth):
				push_error("Skyline moved toward the glass at %s" % g.cam.position)
				quit(1)
				return
			for box in buildings:
				if box.end.z<sky.camera.position.z-4 or box.position.z>sky.camera.position.z+4: continue
				if box.end.x<0: continue
				nearest=minf(nearest,box.position.x-sky.camera.position.x)
	print("Green Room skyline clearance across 323 positions: ",nearest)
	quit(0 if nearest>12 and nearest<INF else 1)
