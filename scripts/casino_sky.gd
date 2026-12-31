extends RefCounted

# Render the exterior once for all panes. Separate space keeps neighboring
# hotel interiors out of the view without flattening the skyline onto the wall.
var view:SubViewport
var camera:Camera3D
var vista=ShaderMaterial.new()
var glass=StandardMaterial3D.new()

func build(g):
	view=SubViewport.new()
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(view)
	camera=Camera3D.new()
	camera.far=125
	view.add_child(camera)
	vista.shader=Shader.new()
	vista.shader.code="""
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform sampler2D city : source_color, filter_linear;
void fragment(){ ALBEDO=texture(city,SCREEN_UV).rgb*1.15; }
"""
	vista.set_shader_parameter("city",view.get_texture())
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color(.35,.49,.66,.085)
	glass.roughness=.12
	glass.metallic_specular=.65
	var city=g.group(view,Vector3.ZERO,"Las Vegas")
	var hotel=preload("res://scripts/hospitality.gd").new()
	var sky=preload("res://art/hotel_night.png")
	var windows=preload("res://art/hotel_windows.png")
	g.orb(city,Vector3.ZERO,Vector3.ONE*70,hotel._sky_mat(0,sky))
	g.sheet(city,Vector3.DOWN*16,44,44,hotel._sky_mat(2,sky))
	var facades=[]
	for tint in [Vector3(1.3,.76,.55),Vector3(.61,.95,1.38),Vector3(.98,.56,.91)]:
		facades.append(hotel._sky_mat(1,windows,tint))
	var rng=RandomNumberGenerator.new()
	rng.seed=196608
	for i in range(-4,5):
		for j in range(-4,5):
			if abs(i)<2 and abs(j)<3: continue
			if abs(i)+abs(j)>6: continue
			var top=rng.randf_range(-6.,4.6)
			if j==-3 and abs(i)<=1: top=minf(top,-3.6)
			# The Green Room now extends east from the middle of the casino.
			# Its window reaches x=14.9 in skyline space, past the old first row.
			var east_view=i>=2 and abs(j)<=2
			if east_view and i==2: top=minf(top,-3.6)
			var height=16.+top
			var w=rng.randf_range(2.8,4.6)
			var d=rng.randf_range(2.4,4.5)
			var p=Vector3(i*6.+(10. if east_view else 0.),top,j*6.)
			var trim=[g.ruby,g.neon,g.teal][rng.randi_range(0,2)]
			g.box(city,p-Vector3.UP*height*.5,Vector3(w,height,d),facades[rng.randi_range(0,2)])
			g.box(city,p,Vector3(w+.04,.09,d+.04),trim)
			g.box(city,p+Vector3.UP*.21,Vector3(.65*w,.38,.62*d),g.ebony)
			if rng.randf()>.5:
				g.cyl(city,p+Vector3.UP*.78,.041,1.5,g.bronze,.2)
				g.orb(city,p+Vector3.UP*1.54,Vector3.ONE*.062,g.ruby)
	g.batch(city)

func glaze(g,window):
	g.sheet(window,Vector3(0,2.82,-.23),7.46,3.27,vista,true)
	for s in [-1,1]:
		g.box(window,Vector3(0,2.82+s*1.63,-.06),Vector3(7.49,.085,.41),g.bronze)
		g.box(window,Vector3(s*3.7,2.82,-.06),Vector3(.085,3.26,.41),g.bronze)
	for x in [-2.37,0.,2.37]:
		g.sheet(window,Vector3(x,2.82,.012),2.06 if x==0 else 2.67,3.2,glass,true)

func sync(g):
	if (!g.room.is_visible_in_tree() and g.zone!="bar") or g.screen!="play":
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var size=g.get_viewport().get_visible_rect().size
	view.size=Vector2i(size*minf(1.,1152./size.x))
	camera.fov=g.cam.fov
	camera.global_transform=g.cam.global_transform
	if g.zone=="bar":
		camera.position=(g.roots.bar.to_local(camera.position)-Vector3(0,0,2.7))*Vector3(.62,1.,.6)
		return
	# Anchor depth at the Green Room doorway. Keep lateral parallax and
	# camera rotation without pushing the skyline closer as we walk in.
	camera.position.x=minf(camera.position.x,g.Passage.SIDE.x)
	camera.position=(camera.position+Vector3(0,0,10.5))*Vector3(.52,1.,.39)
	if camera.position.z< -10.: camera.position.z=-10.+(camera.position.z+10.)*.32
