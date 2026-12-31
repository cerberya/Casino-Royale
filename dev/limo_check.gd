extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = load("res://scripts/room.gd").new()
	root.add_child(g)
	var container = g.group(g,Vector3(120,10,80))
	var cam = Camera3D.new()
	g.add_child(cam)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("34182a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffe2e7")
	env.ambient_light_energy=.3
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.15
	env.tonemap_white=4.0
	env.glow_enabled=true
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_intensity=.58
	env.glow_bloom=.018
	env.glow_hdr_threshold=1.15
	env.ssao_enabled=true
	env.ssao_radius=.66
	env.ssao_intensity=2.4
	env.ssao_power=1.6
	env.fog_enabled=true
	env.fog_density=.012
	env.fog_light_color=Color("b9897f")
	env.fog_light_energy=.42
	env.fog_sky_affect=.35
	env.fog_aerial_perspective=.1
	env.volumetric_fog_enabled=true
	env.volumetric_fog_density=.012
	env.volumetric_fog_length=20
	env.volumetric_fog_albedo=Color("c7abb1")
	env.volumetric_fog_anisotropy=.35
	env.volumetric_fog_ambient_inject=.08
	cam.environment=env
	var limo = preload("res://scripts/limo.gd").new()
	limo.build(g,container)
	limo.pose(cam,13.8,false)
	var idle = cam.global_transform
	limo.pose(cam,0,true)
	assert(cam.global_transform.is_equal_approx(idle))
	assert(limo.door.rotation.y == 0.0)
	var last = cam.global_position
	for i in range(385):
		limo.pose(cam, i/60.0,true)
		assert(last.distance_to(cam.global_position)<.048)
		last = cam.global_position
		assert(cam.global_position.is_finite())
		assert(cam.global_basis.is_conformal())
		var p = container.to_local(cam.global_position)
		if p.z < -.6:
			assert(limo.door.rotation.y>1.31)
		if p.z < limo.ENTRANCE_Z:
			for gate in limo.gates:
				assert(abs(gate.rotation.y)>1.51)
	assert(container.to_local(last).z<limo.ENTRANCE_Z-.6)
	limo.pose(cam,0,false)
	assert(limo.door.rotation.y == 0.0)
	for gate in limo.gates: assert(gate.rotation.y == 0.0)
	print("Arrival animation OK")
	if DisplayServer.get_name() != "headless":
		var times = OS.get_cmdline_user_args()
		if times.is_empty(): times = PackedStringArray(["0","0.8","1.4","2.4","4","5.4","6"])
		for s in times:
			limo.pose(cam,float(s),float(s)>0)
			for k in 4: await RenderingServer.frame_post_draw
			var img = root.get_texture().get_image()
			img.save_png("res://dev/limo_"+s+".png")
	quit()

