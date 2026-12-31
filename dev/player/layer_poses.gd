extends SceneTree
## Compare the same suit in a range of upper-body poses and camera angles.
func _initialize(): run.call_deferred()

func run():
	var studio=load("res://art/player/preview.tscn").instantiate()
	root.add_child(studio)
	for panel in studio.find_children("*","CanvasLayer",true,false):
		panel.hide()
	var sheet=Image.create_empty(1620,990,false,Image.FORMAT_RGB8)
	var params=[
		[.035,.06,1.46,.397,1,0,0],
		[.88,.19,1.47,.4,1,0,7],
		[2.64,.16,1.46,.419,1,0,0],
		[-.26,.19,1.322,.782,1,0,4],
		[1.22,.08,1.305,.816,2,6,1],
		[-.58,.08,1.344,.742,3,5,4]]
	for j in params.size():
		var p=params[j]
		studio.select_view(6)
		studio.actor.set_appearance([46,50,0,42,p[5],p[4],p[4],0,p[6]])
		studio.actor.outfit.watch_fit(j==3)
		if j>=3:
			var left=[Vector3(-.05,1.376,.402),Vector3(.208,1.321,.425),Vector3(.21,1.325,.516)][j-3]
			var right=[Vector3(-.294,.893,.048),Vector3(-.208,1.321,.425),Vector3(-.084,1.552,.22)][j-3]
			studio.actor.reach("Left",left,Vector3(-.96,.14,.22) if j==3 else Vector3.FORWARD*-1.,Vector3.UP,Vector3(.58,-1,-.69),.34)
			studio.actor.reach("Right",right,Vector3.DOWN if j==3 else Vector3(.26,.14,.75),Vector3.RIGHT,Vector3(-.58,-1,-.69),.43)
		studio.center=Vector3(0,p[2],0)
		studio.yaw=p[0]
		studio.pitch=p[1]
		studio.zoom=p[3]/2.34
		studio.aim()
		for i in 3: await RenderingServer.frame_post_draw
		var image=root.get_texture().get_image()
		var h=image.get_height()
		var w=roundi(h*540./495.)
		var crop=image.get_region(Rect2i((image.get_width()-w)/2,0,w,h))
		crop.convert(Image.FORMAT_RGB8)
		crop.resize(540,495,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(crop,Rect2i(0,0,540,495),Vector2i(540*(j%3),495*(j/3)))
	assert(sheet.save_png("res://dev/player/layer_poses.png")==OK)
	print("Suit review rendered")
	quit()
