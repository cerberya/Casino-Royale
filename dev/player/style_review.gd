extends SceneTree
## Run with a 1200x750 viewport for a frame fitting sheet.
func _initialize(): run.call_deferred()

func capture(sheet,j,w,h):
	for i in 3: await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var height=frame.get_height()
	var width=roundi(height*float(w)/h)
	var shot=frame.get_region(Rect2i((frame.get_width()-width)/2,0,width,height))
	shot.convert(Image.FORMAT_RGB8)
	shot.resize(w,h,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(shot,Rect2i(0,0,w,h),Vector2i(j%4*w,j/4*h))

func run():
	var v=load("res://art/player/preview.tscn").instantiate()
	root.add_child(v)
	for panel in v.find_children("*","CanvasLayer",true,false): panel.hide()
	if "--loop" in OS.get_cmdline_user_args():
		await loop(v)
		quit()
		return
	if "--walk-only" in OS.get_cmdline_user_args():
		await walks(v)
		quit()
		return
	v.select_view(4)
	var sheet=Image.create_empty(1440,800,false,Image.FORMAT_RGB8)
	for j in 8:
		var style=[1,2,3,4,5,6,7,1][j]
		v.actor.set_appearance([[36,55,20,73,49,85,63,41][j],50,0,42,0,3,3,0,4,[2,3,5,7,4,1,3,2][j],[4,1,3,5,0,4,2,5][j],[0,1,4,1,2,0,1,0][j],style,1])
		v.center=Vector3(0,1.709,.032)
		v.yaw=[.14,-.55,.39,.91,-.16,.61,-.39,1.37][j]
		v.zoom=.828
		v.pitch=.04
		v.aim()
		await capture(sheet,j,360,400)
	sheet.save_png("res://dev/player/sunglasses.png")
	print("Sunglasses sheet complete")
	await walks(v)
	quit()

func walks(v):
	v.shades=1
	v.select_view(8)
	v.set_process(false)
	v.zoom=.91
	v.pitch=.043
	for row in 2:
		var sheet=Image.create_empty(1200,960,false,Image.FORMAT_RGB8)
		for j in 8:
			v.gait.reset()
			var dir=[Vector3.BACK,Vector3.RIGHT,Vector3.FORWARD][0 if !row else (1 if j<4 else 2)]
			var velocity=dir*(4.8 if !row and j>=4 else 1.58)
			for frame in 60: v.gait.advance(velocity/60.,1./60.)
			v.gait.phase=TAU*[.0,.125,.25,.395][j%4]
			v.walk_pose()
			v.yaw=1.22 if !row else (.09 if j<4 else 1.25)
			v.aim()
			await capture(sheet,j,300,480)
		sheet.save_png("res://dev/player/"+("walk" if !row else "steps")+".png")
		print("Walk sheet ",row)

func loop(v):
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://dev/player/build"))
	v.select_view(8)
	v.set_process(false)
	v.zoom=.91
	v.pitch=.079
	v.center.y=.85
	v.grip.value=.34
	var shadow=MeshInstance3D.new()
	shadow.mesh=PlaneMesh.new()
	shadow.mesh.size=Vector2(.98,1.33)
	shadow.material_override=ShaderMaterial.new()
	shadow.material_override.shader=load("res://scripts/foot_shadow.gdshader")
	v.add_child(shadow)
	for frame in 60: v.gait.advance(Vector3.BACK*1.6/60.,1./60.)
	for j in 25:
		var canvas=Image.create_empty(720,544,false,Image.FORMAT_RGB8)
		for side in 2:
			v.yaw=1.36 if side else -.25
			v.actor.set_appearance([45,50,0,42,0,3,3,0,4,2,4,0,1,1] if side else [56,48,1,40,0,2,1,0,1,3,1,1,5,1])
			v.gait.phase=TAU*j/25.
			v.walk_pose()
			v.aim()
			await capture(canvas,side,360,544)
		canvas.save_png("res://dev/player/build/stride%02d.png"%j)
	print("Loop captured")
