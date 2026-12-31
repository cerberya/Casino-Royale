extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var v=load("res://art/player/preview.tscn").instantiate()
	root.add_child(v)
	for panel in v.find_children("*","CanvasLayer",true,false): panel.hide()
	v.select_view(4)
	var dye=[0,1,2,0,3,1,1,4]
	for view in 6:
		var image=Image.create_empty(1600,840,false,Image.FORMAT_RGB8)
		for j in 8:
			var hat=j if view==2 else 0
			v.actor.set_appearance([46,50,0,42,0,3,3,hat,4,j,j,dye[j]])
			v.center=Vector3(0,1.741 if hat else 1.722,0)
			v.yaw=[.24,1.27,-.57,1.19,2.74,-.94][view]
			v.zoom=1.23 if hat else .988
			if view==3:
				var whiskers=[1,4,5,7][j%4]
				var cut=[1,2,3,4,5,7,6,2][j]
				hat=0 if j<4 else [1,5,3,6][j%4]
				v.actor.set_appearance([46,50,0,42,0,3,3,hat,4,cut,whiskers,[1,0,2,4,2,3,1,5][j]])
				v.center=Vector3(.054,1.693,.044)
				v.zoom=.566
			if view==5:
				var cut=[2,3,5,7,1,4,6,3][j]
				var beard=[5,4,7,1,5,7,4,5][j]
				v.actor.set_appearance([[18,75,56,38,88,54,24,67][j],50,0,42,0,3,3,0,4,cut,beard,[0,1,2,3,1,6,0,7][j]])
				v.zoom=.86
			v.pitch=.095
			v.aim()
			for i in 3: await RenderingServer.frame_post_draw
			var frame=root.get_texture().get_image()
			var h=frame.get_height()
			var w=roundi(h*400./420.)
			var shot=frame.get_region(Rect2i((frame.get_width()-w)/2,0,w,h))
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(400,420,Image.INTERPOLATE_LANCZOS)
			image.blit_rect(shot,Rect2i(0,0,400,420),Vector2i(j%4*400,j/4*420))
		image.save_png("res://dev/player/hair%d.png"%view)
		print("Hair review ",view)
	quit()
