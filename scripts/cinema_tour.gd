extends RefCounted

func view(g,pt,angle,pitch,id):
	g.walk=g.roots.cinema.to_global(pt)
	g.yaw=g.roots.cinema.rotation.y+angle
	g.pitch=pitch
	await g.shot(id,.47)

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(-4.62,1.72,3.62))
	g.yaw=PI*.75
	g.pitch=.213
	await g.shot("cinema_door",.6)
	g.enter_zone("cinema")
	g.cinema.override_time=6.38
	g.intro=0.
	await g.shot("cinema_arrival",.63)
	await view(g,Vector3(0,-1.0,34.44),0,.386,"cinema_ascent")
	await view(g,Vector3(0,1.72,26.3),0,.15,"cinema_marquee")
	g.hud.hide()
	await view(g,Vector3(-7.15,1.72,18.83),0.,0.,"cinema_west_posters")
	g.cam.fov=86
	await view(g,Vector3(0,1.72,14.66),0.,-.026,"cinema_lobby_wide")
	g.cam.fov=60
	g.hud.show()
	await view(g,Vector3(-4.69,1.72,11.77),0,-.014,"cinema_box_office")
	g.action("interact")
	await g.shot("cinema_ticket",.77)
	g.toast_time=0.
	g.hud.hide()
	await view(g,Vector3(7.15,1.72,18.83),0.,0.,"cinema_posters")
	g.hud.show()
	await view(g,Vector3(0,1.72,13.3),0.,-.048,"cinema_lobby")
	g.walk=g.roots.cinema.to_global(Vector3(0,1.72,9.58))
	g.cinema.auditorium.interior.open=true
	await g.get_tree().create_timer(.75).timeout
	await view(g,Vector3(0,1.72,8.82),0.,.034,"cinema_corridor")
	await view(g,Vector3(0,1.72,1.97),0.,.43,"cinema_organ")
	await view(g,Vector3(3.03,1.72,13.41),-1.46,.21,"cinema_steps")
	await view(g,Vector3(9.03,2.67,10.9),0,.318,"cinema_staircase")
	await view(g,Vector3(0,1.72,5.9),0,.124,"cinema")
	await view(g,Vector3(.05,1.72,-5.89),PI,.187,"cinema_upper")
	g.cinema.override_time=27.8
	await view(g,Vector3(0,5.32,6.94),0,-.187,"cinema_balcony")
	g.hud.hide()
	g.cam.fov=75
	await view(g,Vector3(0,5.32,7.54),0,.025,"cinema_palace")
	g.cam.fov=60
	g.hud.show()
	await view(g,Vector3(-8.14,5.32,4.47),-.83,-.14,"cinema_side")
	g.hud.hide()
	g.cam.fov=78
	await view(g,Vector3(0,5.32,10.06),PI,-.051,"cinema_archive")
	g.cam.fov=60
	g.hud.show()
	await view(g,Vector3(.4,5.32,11.68),PI,-.159,"cinema_tins")
	g.hud.hide()
	await view(g,Vector3(2.69,5.32,10.55),-.12,-.21,"cinema_dimmer")
	g.hud.show()
	g.cinema.archive.use(g,"print_2")
	g.toast_time=0.
	await view(g,Vector3(-2.32,5.32,10.91),.28,-.06,"cinema_carry")
	g.cinema.archive.use(g,"print_2")
	g.toast_time=0.
	g.hud.hide()
	await view(g,Vector3(-1.36,5.32,10.11),1.03,-.011,"cinema_machine")
	g.hud.show()
	await view(g,Vector3(.4,5.32,12.31),.26,-.065,"cinema_booth")
	await view(g,Vector3(0,5.32,10.78),0,-.259,"cinema_controls")
	await view(g,Vector3(1.64,5.32,6.31),0,-.166,"cinema_sit")
	g.choose_view("film")
	g.cinema.entered=-10.
	await g.shot("cinema_view",.72)
	g.leave()
	await g.get_tree().create_timer(.55).timeout
	await view(g,Vector3(-3.,1.72,21.04),-1.55,.133,"cinema_gallery")
	await view(g,Vector3(-16.,1.72,22.47),0,.159,"cinema_bays")
	await view(g,Vector3(0,1.72,21.82),PI,.099,"cinema_exit")
	await view(g,Vector3(6.8,1.72,26.8),PI,.038,"cinema_lift")
	g.action("interact")
	await g.shot("cinema_floors",.65)

