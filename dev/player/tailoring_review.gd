extends SceneTree
## Render the actual live player in three different layer configurations.
func _initialize():
	run.call_deferred()

func run():
	var studio=load("res://art/player/preview.tscn").instantiate()
	root.add_child(studio)
	for panel in studio.find_children("*","CanvasLayer",true,false):
		panel.hide()
	var sheet=Image.create_empty(1440,720,false,Image.FORMAT_RGB8)
	for j in 3:
		studio.select_view([5,0,6][j])
		studio.center=Vector3(0,1.342,0)
		studio.yaw=-.186
		studio.pitch=.017
		studio.zoom=.469
		studio.aim()
		for f in 4: await RenderingServer.frame_post_draw
		var shot=root.get_texture().get_image()
		var h=shot.get_height()
		var w=roundi(h*2./3.)
		var crop=shot.get_region(Rect2i((shot.get_width()-w)/2,0,w,h))
		crop.convert(Image.FORMAT_RGB8)
		crop.resize(480,720,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(crop,Rect2i(0,0,480,720),Vector2i(480*j,0))
	assert(sheet.save_png("res://dev/player/layers.png")==OK)
	quit()
