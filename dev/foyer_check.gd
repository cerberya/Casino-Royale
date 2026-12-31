extends SceneTree

class TestRig extends "res://scripts/room.gd":
	var anchors={}
	var bounds
	func zone_bounds(_node,half):bounds=half
	func zone_spot(_node,id,pos,_title,_radius):anchors[id]=Vector2(pos.x,pos.z)
	func zone_obstacle(_node,c,r):obstacles.append([c,r])
	func verify():
		var grid=AStarGrid2D.new()
		var half=Vector2i(bounds*10.)
		grid.region=Rect2i(-half,2*half+Vector2i.ONE)
		grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
		grid.update()
		for o in obstacles:
			var lo=Vector2i(((o[0]-o[1])*10.).floor())
			var hi=Vector2i(((o[0]+o[1])*10.).ceil())
			grid.fill_solid_region(Rect2i(lo,hi-lo+Vector2i.ONE))
		for id in anchors:
			var spot=anchors[id]
			var respawn=spot-spot.normalized()*2.22
			var path=grid.get_id_path(Vector2i(0,72),Vector2i((respawn*10).round()))
			var approach=grid.get_id_path(Vector2i(0,72),Vector2i(((spot-spot.normalized())*10.).round()))
			assert(!path.is_empty() and !approach.is_empty())
			print(id,"  ",spot," reachable in ",approach.size()-1," steps. Spawn clear at ",respawn)

func _initialize():
	launch.call_deferred()

func launch():
	var rig=TestRig.new()
	root.add_child(rig)
	rig.furnish()
	rig.obstacles.clear()
	var stage=rig.group(rig,Vector3(0,0,-85),"Foyer")
	stage.hide()
	var script=load("res://scripts/foyer.gd")
	script.new().build(rig,stage)
	var monument=stage.get_node("Artemis")
	var statue=monument.find_children("*","MeshInstance3D",true,false).filter(func(n):return n.mesh==script.ARTEMIS)
	assert(statue.size()==1)
	var bounds=statue[0].transform*statue[0].get_aabb()
	assert(abs(bounds.position.y-1.182)<.005 and bounds.end.y<4.6)
	assert(monument.find_children("*","Label3D",true,false).filter(func(n):return n.text.replace(" ","")=="ARTEMIS").size()==2)
	rig.verify()
	if DisplayServer.get_name()=="headless":
		print("foyer scene ready")
		quit()
		return
	var camera=Camera3D.new()
	camera.fov=60
	camera.near=.018
	camera.far=55
	stage.add_child(camera)
	for i in 10: await RenderingServer.frame_post_draw
	stage.show()
	var layer=CanvasLayer.new()
	rig.add_child(layer)
	var film=ColorRect.new()
	film.size=Vector2(1440,810)
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var fx=ShaderMaterial.new()
	fx.shader=preload("res://scripts/film.gdshader")
	film.material=fx
	layer.add_child(film)
	for view in [[-.05,3.73,1.25,.048,.032,"face"],[0.,1.72,7.2,0.,.13,"entry"],
			[-.56,2.12,4.38,-.079,.023,"artemis"],[-2.,1.72,3.,-.55,.27,"detail"],
			[3.25,1.72,-3.8,0.,.12,"coin"],[0,1.72,-4.,PI,.086,"exit"],
			[-2.,1.72,3.,-.5,.91,"ceiling"],[1.3,1.72,-3.2,-.95,.05,"lift"],
			[0.,1.72,7.2,0.,-.213,"floor"]]:
		camera.position=Vector3(view[0],view[1],view[2])
		camera.rotation=Vector3(view[4],view[3],0)
		for i in 8: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://dev/foyer_"+view[5]+".png")
		print("Saved ",view[5])
	stage.hide()
	for i in 10: await RenderingServer.frame_post_draw
	quit()

