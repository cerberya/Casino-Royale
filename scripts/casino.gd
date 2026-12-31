extends "res://scripts/resort.gd"

func _ready():
	if OS.get_cmdline_user_args().has("--player-viewer"):
		process_mode=Node.PROCESS_MODE_DISABLED
		party.free() # This scene leaves before the pre-created Party node is parented.
		get_tree().change_scene_to_file.call_deferred("res://art/player/preview.tscn")
		return
	playing_test=OS.get_cmdline_user_args().has("--preview") or DisplayServer.get_name()=="headless"
	furnish()
	var first_obstacle=obstacles.size()
	build_tables()
	install_games()
	add_second_tables(first_obstacle,{"blackjack":b_table,"roulette":r_table,"baccarat":bac_table})
	setup_audio()
	build_resort()
	party.name="Party"
	add_child(party)
	cam=Camera3D.new()
	cam.near=.018
	cam.far=85
	RenderingServer.frame_pre_draw.connect(sync_windows)
	add_child(cam)
	cam.position=walk
	cam.rotation.x=pitch
	cam.fov=60
	make_smoke(cam)
	flick.install(self)
	var layer=CanvasLayer.new()
	add_child(layer)
	var film=ColorRect.new()
	film.size=Vector2(1440,810)
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var fx=ShaderMaterial.new()
	fx.shader=preload("res://scripts/film.gdshader")
	film.material=fx
	dressing.film=fx
	layer.add_child(film)
	hud=preload("res://scripts/hud.gd").new()
	layer.add_child(hud)
	club.elevator.install(self)
	buzz.install(layer)
	watches.install(self)
	dressing.install(self)
	settings.restore(self)
	if playing_test: save_path="res://dev/test-save.json"
	front_door()
	chatter.volume_db=-48
	if !playing_test:
		DisplayServer.window_set_min_size(Vector2i(800,450))
	mouse_ready=true
	if OS.get_cmdline_user_args().has("--preview"): capture.call_deferred()

func sync_windows():
	if is_instance_valid(cam): skyline.sync(self)

func _exit_tree():
	cinema.screening.player.stop()
	super()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mouse_ready and screen=="play" and !playing_test and !paused:
		pause_game(true)

var settings=preload("res://scripts/pause.gd").new()

func pause_game(on):
	if seat=="frank": frank.voice.stream_paused=on
	dressing.panel.drag=-1
	settings.page="pause"
	controls.clear()
	lounge.cancel()
	if on:
		club.bowl.charging=false
		rooftop.putt.cancel()
	if on: stream.stop()
	if on and actions.wheel: actions.wheel=false
	paused=on
	if on and zone=="cinema": cinema.screening.panel.close_panel()
	if seat=="holdem" and !party.online: poker.voice.stream_paused=on
	lever_held=false
	sync_mouse()
	if hud:
		hud.cursor=Vector2(-1,-1)
		hud.queue_redraw()

func nearest():
	focus=""
	if club.elevator.aim(self): return
	var direction=Vector2(-sin(yaw),-cos(yaw))
	var best=find_door(direction)
	if zone!="casino": return
	for item in [["blackjack",BJ,2.84],["roulette",ROU,2.84],["atm",ATM,2.61],["baccarat",BAC,3.4],["toss",TOSS,3.25]]:
		for offset in ([Vector3.ZERO] if item[0]=="atm" else [Vector3.ZERO,SECOND]):
			var v=Vector2(item[1].x-walk.x,item[1].z+offset.z-walk.z)
			var score=direction.dot(v.normalized())-.071*v.length()
			if v.length()<item[2] and score>best:
				prompt="Play Coin Toss" if item[0]=="toss" else ""
				focus=item[0]
				best=score

	for i in cabinets.size():
		var center=cabinets[i].to_global(Vector3(0,1.49,.565))
		var v=Vector2(center.x-walk.x,center.z-walk.z)
		var score=direction.dot(v.normalized())-.075*v.length()
		if v.length()<2.27 and score>best:
			prompt=""
			focus="slots"
			nearby_machine=i
			best=score

func floor_move(dt):
	var k=Input.is_physical_key_pressed
	var side=float(k.call(KEY_D) or k.call(KEY_RIGHT))-float(k.call(KEY_A) or k.call(KEY_LEFT))
	var forward=float(k.call(KEY_S) or k.call(KEY_DOWN))-float(k.call(KEY_W) or k.call(KEY_UP))
	var dir=Vector3(side,0,forward).normalized().rotated(Vector3.UP,yaw)
	if memory.wait_release:
		memory.wait_release=dir!=Vector3.ZERO
		dir=Vector3.ZERO
	var speed=4.8 if k.call(KEY_SHIFT) else 2.72
	var old=walk
	var v=dir*speed*dt
	if club.elevator.move(self,v): pass
	elif zone=="cinema": cinema.floorplan.move(self,v)
	else: slide_floor(v)
	if v!=Vector3.ZERO and memory.crossed(self,old) and memory.attempt(self):
		walk=old
		return
	if gait.advance((walk-old).rotated(Vector3.UP,-yaw-PI),dt):
		var carpet=zone in ["library","casino","bar","coin","cinema","suite","sports","lanes","arcade"]
		var floor_pos=roots[zone].to_local(walk)
		if zone=="cinema":
			var plan=cinema.floorplan
			carpet=absf(floor_pos.x)<3. or (absf(floor_pos.x)<plan.COURT and floor_pos.z<plan.NORTH)
		if zone=="suite" and floor_pos.z< -3.: carpet=false
		if zone=="bar" and floor_pos.z<2.17 and (absf(floor_pos.x)>3.4 or floor_pos.z< -2.36): carpet=false
		footstep(carpet,speed>3.)
	# Footfalls drive the avatar and audio only. Keep the view level.
	cam.position=walk
	cam.rotation=Vector3(pitch,yaw,0.)
	nearest()

func slide_floor(v):
	var old=walk
	# Axis separation keeps the player sliding smoothly along table rails and columns.
	var c0=roots[zone].global_position
	var bounds=limits[zone]
	var west=dressing.Closet.WEST if zone=="suite" else -bounds.x
	var east=bounds.x
	if zone=="foyer" and walk.z<c0.z-9.45:
		west=-6.2
		east=6.2
	var opening=front.clearance()
	var gap=billiards_door.clearance()
	var aligned=gap>0. and absf(walk.z-Passage.SIDE.z)<=gap
	if zone=="casino" and aligned: east=Passage.SIDE.x+.5
	if zone=="coin":
		west=Passage.SIDE.x+(-.5 if aligned else 1.56)-c0.x
		east=bounds.y
	if zone in ["foyer","casino"] and absf(walk.z-front.z)<1.55:
		west=-opening
		east=opening
	walk.x=clampf(walk.x+v.x,c0.x+west,c0.x+east)
	for item in obstacles:
		var c=item[0]
		var r=item[1]
		if abs(walk.x-c.x)<r.x and abs(walk.z-c.y)<r.y-.0001:
			walk.x=c.x+sign(old.x-c.x)*r.x
	var north=c0.z-bounds.y
	var south=c0.z+bounds.y
	if zone=="foyer" and absf(walk.x-c0.x)<=6.2:
		north=front.z+1.56
	elif zone=="casino":
		north=Passage.BACK_WALL+1.56
		south=front.z-1.56
	elif zone=="coin":
		north=c0.z-bounds.x
		south=c0.z+bounds.x
	if zone in ["casino","coin"] and absf(walk.x-Passage.SIDE.x)<1.55:
		north=Passage.SIDE.z-gap
		south=Passage.SIDE.z+gap
	if opening>0. and absf(walk.x)<=opening:
		if zone=="foyer": north=front.z-.5
		elif zone=="casino": south=front.z+.5
	walk.z=clampf(walk.z+v.z,north,south)
	for item in obstacles:
		var c=item[0]
		var r=item[1]
		if abs(walk.x-c.x)<r.x-.0001 and abs(walk.z-c.y)<r.y:
			walk.z=c.y+sign(old.z-c.y)*r.y
	if zone=="library": library.walk(self,old)
	if (zone=="foyer" and walk.z<front.z) or (zone=="coin" and walk.x<Passage.SIDE.x):
		show_zone("casino")
		intro=4
	elif zone=="casino" and (walk.z>front.z or walk.x>Passage.SIDE.x):
		show_zone("foyer" if walk.z>front.z else "coin")
		intro=0.
	elif zone=="foyer": cinema.floorplan.from_foyer(self)

func choose_view(id):
	if seat=="frank": frank.voice.stop()
	dressing.stop_gesture()
	if dressing.opened: dressing.stop()
	if flick.tray or id in flick.trays: flick.cancel(self)
	controls.clear()
	lounge.cancel()
	cheers.cancel()
	service.reset_table()
	stream.stop()
	vending.close(self)
	actions.reset()
	lower_arm()
	watches.close()
	select_table(id)
	seat=id
	browse=false
	lever_held=false
	lockout=0
	if seat=="slots": current_machine=nearby_machine
	if seat=="toss": oracle.show_pick(self)
	if seat=="baccarat": place_baccarat()
	if seat=="roulette": mark_bet()
	else: marker.hide()
	transitioning=.5
	toast_time=0.0
	hud.cursor=Vector2(-1,-1)
	match seat:
		"mirror","wardrobe": dressing.open(self,seat=="wardrobe")
		"bowl","gallery_game","tickets","putt": club.view(self)
		"concessions": snacks.view(self)
		"concierge","journal": missions.view(self)
		"frank": frank.view(self)
		"film": cinema.sit(self)
		"sofa","pool0","pool1","darts0","darts1","darts2": lounge.view(self)
		"case_drawer":
			vending.open(self,seat)
			aim_pos=roots.suite.to_global(Vector3(-3.55,1.57,-.94))
			aim_rot=Vector3(-.47,PI*.5,0)
			aim_fov=51
		"lighters","cartons":
			vending.open(self,seat)
			aim_pos=roots.foyer.to_global(Vector3(-7.88,1.57,vending.Z[vending.row]))
			aim_rot=Vector3(-.12,PI*.5,0)
			aim_fov=53
		"watch_shop","watch_box":
			var suite=seat=="watch_box"
			aim_pos=roots.suite.to_global(Vector3(4.17,1.73,4.635)) if suite else roots.chronos.to_global(Vector3(2.06,1.662,0))
			aim_rot=Vector3(-.428 if suite else .04,-PI/2,0)
			aim_fov=52
			watches.open(self,suite)
		"toss":
			aim_pos=oracle.root.to_global(Vector3(0,2.62,1.84))
			aim_rot=Vector3(-.555,0,0)
			aim_fov=52
		"holdem":
			aim_pos=roots.bar.to_global(Vector3(0,2.06,6.81))
			aim_rot=Vector3(-.312,0,0)
			aim_fov=58
			poker.sit()
			if party.online: party.sit()
		"cart":
			aim_pos=roots.suite.to_global(cart.AT+Vector3(0,1.86,1.34))
			aim_rot=Vector3(-.378,0,0)
			aim_fov=51.
		"order":
			var counter=service.counter(self)
			aim_pos=counter.to_global(Vector3(0,1.62,-1.54))
			aim_rot=Vector3(-.135,counter.global_rotation.y,0)
			aim_fov=47
		"blackjack":
			aim_pos=b_table.global_position+Vector3(0,1.75,1.726)
			aim_rot=Vector3(-.216,0,0)
			aim_fov=54
		"roulette":
			aim_pos=r_table.global_position+Vector3(0,2.53,1.66)
			aim_rot=Vector3(-.81,0,0)
			aim_fov=53
			if party.online:
				aim_pos.x-=.216
				aim_fov=57
		"baccarat":
			aim_pos=bac_table.to_global(Vector3(0,2.92,2.48))
			aim_rot=Vector3(-.58,PI,0)
			aim_fov=57
		"slots":
			var g=cabinets[current_machine]
			aim_pos=g.to_global(Vector3(.015,1.48,1.986))
			aim_rot=Vector3(0,g.global_rotation.y,0)
			aim_fov=47
		"atm":
			aim_pos=atms[zone].to_global(Vector3(0,1.637,1.96))
			aim_rot=Vector3(-.133,atms[zone].global_rotation.y,0)
			aim_fov=53
		"floor":
			aim_pos=walk
			aim_rot=Vector3(pitch,yaw,0)
			aim_fov=60
			focus=""
	sync_mouse()
	if party.online and seat in party.House.GAMES: party.live.sit(self)
	if seat!="floor": intro=0.0
	hud.queue_redraw()

func finish_hit():
	if party.online and seat=="blackjack": return
	bank.hit()
	dealer_t=.76
	show_hand(true,false,0)
	sfx("card")

func tap_tick(dt):
	if tap_time<0: return
	tap_time+=dt
	pose_tap(tap_time)
	if tap_count==0 and tap_time>=.303:
		tap_count=1
		sfx("tap",-1,1.05)
	elif tap_count==1 and tap_time>=.574:
		tap_count=2
		sfx("tap",0,.95)
	if tap_count==2 and tap_time>=.678:
		tap_count=3
		finish_hit()
	if tap_time>=.97:
		tap_time=-1
		tap_hand.hide()

func leave():
	if seat in club.VIEWS and !club.leave(self): return
	if !lounge.duels.leave(self): return
	if party.online and seat in party.House.GAMES and !party.live.leave(self,party.closing): return
	if seat=="holdem" and party.online:
		party.stand()
		bank.reset()
		choose_view("floor")
		return
	if seat=="order": service.leave_bar(self)
	if tap_time>=0:
		if tap_count<3: finish_hit()
		tap_time=-1
		tap_hand.hide()
	var msg=""
	if seat=="holdem":
		var playing=bank.active()
		poker.leave()
		if playing: msg=bank.outcome
	if bank.active():
		if bank.state=="toss":
			oracle.tick(self,2)
		elif bank.state=="spin":
			animate_wheel(5.0)
		elif bank.state=="reels":
			roll_tick(5)
		elif bank.state=="baccarat":
			bank.settle_baccarat()
		else:
			bank.stand()
			while bank.state=="dealer": bank.dealer_step()
		msg=bank.outcome
	bank.reset()
	clear_baccarat()
	show_hand(false)
	choose_view("floor")
	if msg!="": notify("Final result    •    "+msg)
	check_run()

func notify(s):
	toast=s
	toast_time=2.5

func _process(delta):
	if memory.layer:
		memory.tick(self,delta)
		return
	if !party.online: cinema.screening.step(self)
	if paused:
		if party.online and club.elevator.active!="": club.elevator.tick(self,minf(.05,delta))
		# Keep the booth running without updating player movement or interactions.
		if zone=="cinema": cinema.project(self,minf(.05,delta))
		if party.online and seat=="holdem": poker.tick(self,minf(.05,delta))
		return
	var dt=minf(.05,delta)
	clock+=dt
	dressing.shade_view(self,dt,screen=="play")
	if stage_tick(dt): return
	front.tick(self,dt)
	billiards_door.tick(self,dt)
	if room.visible: gallery_details.tick(self)
	missions.tick(self,dt)
	if zone in ["foyer","casino","chronos"]: frank.tick(self,dt)
	club.tick(self,dt)
	toast_time=maxf(0,toast_time-dt)
	intro=maxf(0,intro-dt)
	lockout=maxf(0,lockout-dt)
	if transitioning>0:
		gait.reset()
		transitioning=maxf(0,transitioning-dt)
		var t=1-exp(-dt*10) if transitioning>0 else 1.0
		cam.position=cam.position.lerp(aim_pos,t)
		cam.rotation=Vector3(lerp_angle(cam.rotation.x,aim_rot.x,t),lerp_angle(cam.rotation.y,aim_rot.y,t),0)
		cam.fov=lerpf(cam.fov,aim_fov,t)
	elif seat=="floor" and !library.games.active and !cinema.screening.panel.open and !library.reader.screen and !actions.wheel and !cheers.partner:
		floor_move(dt)
		if memory.layer: return
	if zone=="casino":
		animate_dealer(clock,dt,cam.position)
		animate_vivienne(clock,dt,cam.position)
	if zone=="bar": poker.tick(self,dt)
	if zone=="library": library.tick(self)
	elif zone=="suite":
		suite_deck.update(self)
		if library.games.active=="records": suite_deck.camera(self)
	library.reader.hinge=maxf(0.,library.reader.hinge-dt)
	library.reader.turn=maxf(0.,library.reader.turn-dt)
	if zone in ["coin","library"]: lounge.tick(self,dt)
	if zone=="cinema": cinema.tick(self,dt)
	if snacks.active>=0: snacks.tick(self,dt)
	controls.tick(self)
	cheers.tick(self,dt)
	service.tick(self,dt)
	buzz.tick(self,dt)
	watch_tick(dt,cam)
	watches.tick(dt)
	watches.doors(self,dt)
	smoke_tick(dt,cam,clock,service.in_hand() or actions.active!=0 or seat in club.VIEWS or seat=="frank",service,controls.held=="smoke")
	actions.tick(self,dt)
	if zone=="suite": dressing.tick(self,dt)
	vending.tick(self,dt)
	stream.tick(self,self,walk,yaw,pitch,dt,true)
	tap_tick(dt)
	for item in plumes:
		item[0].position=item[1]+Vector3(sin(clock*.19+item[1].z)*.83,cos(clock*.34+item[1].x)*.14,0)
	if bank.state=="toss":
		oracle.tick(self,dt)
	elif bank.state=="dealer" and !party.online:
		dealer_t-=dt
		if dealer_t<=0:
			bank.dealer_step()
			dealer_t=.68
			show_hand(true,false,1)
			sfx("card" if bank.state=="dealer" else "chip")
	elif bank.state=="baccarat":
		if baccarat_tick(dt):
			sfx("card" if bank.state=="baccarat" else "chip")
	elif bank.state=="reels":
		var previous=stops
		roll_tick(dt)
		tick_t-=dt
		if stops!=previous:
			sfx("chip",1,.59)
			if stops==3 and bank.profit>0: sfx("till",2,1.15)
		elif tick_t<=0:
			tick_t=.045+.018*stops
			sfx("tick",-11,decor_rng.randf_range(.5,.76))
	elif bank.state=="spin":
		animate_wheel(dt)
		tick_t-=dt
		if tick_t<=0:
			tick_t=.038+.21*pow(spin_t/4.2,3)
			sfx("tick",-10,decor_rng.randf_range(.78,1.25))
		if bank.state=="settled": sfx("chip",0,.74)
	check_run()
	hud.queue_redraw()

func over_handle(p):
	var m=machines[current_machine]
	var a=cam.unproject_position(m.knob.global_position)
	var b=cam.unproject_position(m.lever.global_position)
	return p.distance_to(a)<53 or p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<26

func _input(event):
	if memory.layer:
		if event is InputEventKey and event.pressed and !event.echo and event.keycode==KEY_ESCAPE:
			memory.stop(self)
		return
	controls.release(event)
	if controls.start:
		if event is InputEventMouseMotion: controls.motion(event.position)
		elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and !event.pressed:
			controls.drop(self,event.position)
			return
		elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
			controls.clear()
	if event is InputEventKey and event.keycode==KEY_P and !event.pressed:
		stream.stop()
		return
	if !mouse_ready: return
	if screen!="play":
		front_input(event)
		return
	if passage!="": return
	if event is InputEventKey and event.keycode==KEY_F2 and event.pressed and !event.echo:
		settings.action(self,"toggle_hud")
		return
	if !paused and dressing.opened:
		dressing.panel.input(self,event)
		hud.queue_redraw()
		return
	if !paused and library.reader.screen:
		library.reader.input(self,event)
		hud.queue_redraw()
		return
	if !paused and library.games.active:
		library.games.ui.input(self,library.games,event)
		hud.queue_redraw()
		return
	if !paused and cinema.screening.handle(self,event): return
	if !paused and seat in club.VIEWS and club.input(self,event): return
	if !paused and seat=="frank":
		frank.input(self,event)
		return
	if !paused and seat in ["concierge","journal"]:
		if event is InputEventMouseMotion: hud.cursor=event.position
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: hud.click(event.position)
		if event is InputEventKey and event.pressed and !event.echo: missions.key(self,event.keycode)
		return
	if !paused and snacks.active>=0 and event is InputEventKey and event.pressed and event.keycode in [KEY_G,KEY_C,KEY_T,KEY_TAB]:
		return
	if !paused and cheers.partner:
		if event is InputEventKey and event.keycode==KEY_ESCAPE and event.pressed:
			cheers.cancel()
			pause_game(true)
		return
	if !paused and vending.opened and event is InputEventKey and event.pressed and !event.echo and event.keycode not in [KEY_F11,KEY_M,KEY_V,KEY_N]:
		vending.key(self,event.keycode)
		return
	if !paused and actions.handle(self,event):
		lounge.cancel()
		stream.stop()
		get_viewport().set_input_as_handled()
		return
	if !paused and watches.opened:
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			watches.turn(self,1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			watches.drag=event.pressed and Rect2(733,195,473,365).has_point(event.position)
		if event is InputEventMouseMotion and watches.drag:
			watches.angle+=event.relative.x*.011
		if event is InputEventKey and event.pressed and !event.echo and watches.keyboard(self,event.keycode): return
	# Keep looking while raising, reading and lowering the watch. Seated
	# inspection uses a temporary angle so the walking direction is preserved.
	if !paused and event is InputEventMouseMotion and !transitioning:
		var motion=event.screen_relative*.0023*settings.sensitivity*.01
		if settings.invert: motion.y=-motion.y
		if seat in ["sofa","film"]:
			lounge.look(self,motion)
			return
		if seat=="floor":
			yaw=wrapf(yaw-motion.x,-PI,PI)
			pitch=clampf(pitch-motion.y,-1.37,1.34)
			return
		if watch_up:
			cam.rotation=Vector3(clampf(cam.rotation.x-motion.y,-1.37,1.34),wrapf(cam.rotation.y-motion.x,-PI,PI),0)
			return
	if !paused and (watch_up or wrist_phase>0):
		if event is InputEventKey and event.pressed and !event.echo:
			if event.keycode==KEY_T: action("watch")
			elif event.keycode==KEY_ESCAPE: pause_game(true)
		if watch_up and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: action("watch")
		return
	if !paused and lit and !using_pipe and seat in flick.trays and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var center=flick.trays[seat].global_position+Vector3.UP*.034
		var hit=Plane(Vector3.UP,center.y).intersects_ray(cam.project_ray_origin(event.position),cam.project_ray_normal(event.position))
		if hit!=null and hit.distance_to(center)<.11:
			tap_ash()
			return
	if !paused and lounge.uses(seat) and lounge.input(self,event): return
	if event is InputEventMouseMotion:
		if lever_held and event.position.y-grab_y>16:
			lever_held=false
			action("pull")
		if paused or seat!="floor": hud.cursor=event.position
		hud.queue_redraw()
	elif event is InputEventMouseButton and !event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT and lever_held:
			lever_held=false
			action("pull")
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if paused or seat!="floor":
				if !hud.click(event.position) and !paused:
					if seat=="holdem" and party.online and !party.busy and Rect2(611,135,218,263).has_point(event.position): action("talk")
					if seat=="roulette" and !controls.grab(self,event.position): felt_click(event.position)
					if seat=="toss" and !transitioning and !bank.active(): oracle.click(self,event.position)
					if seat=="baccarat" and !transitioning and !bank.active():
						var side=four.side_at(self,event.position)
						if side>=0: action("side"+str(side))
					if seat=="slots" and !transitioning and bank.can_bet() and over_handle(event.position):
						lever_held=true
						grab_y=event.position.y
			elif focus!="": action("interact")
		elif !paused and event.button_index==MOUSE_BUTTON_RIGHT and seat=="roulette":
			felt_click(event.position,true)
		elif !paused and seat in ["roulette","blackjack","baccarat","slots","toss","holdem"]:
			if event.button_index==MOUSE_BUTTON_WHEEL_UP: action("plus")
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: action("minus")
	elif event is InputEventKey and event.pressed and !event.echo:
		var key=event.keycode
		if key==KEY_ESCAPE:
			if paused and settings.page!="pause": action("back")
			else: pause_game(!paused)
			return
		if key==KEY_F11: action("full")
		if key==KEY_M: action("music")
		if key==KEY_V: action("chatter")
		if key==KEY_N: action("draw_sound")
		if paused: return
		match key:
			KEY_K: dressing.toggle_shades(self)
			KEY_Y: action("cheers")
			KEY_J:
				if seat=="floor" and !transitioning and missions.current>=0: choose_view("journal")
			KEY_Q: action("glass")
			KEY_Z: action("grip")
			KEY_P:
				if seat=="floor" and !transitioning: stream.running=true
			KEY_E: action("interact" if seat=="floor" else "leave")
			KEY_T: action("watch")
			KEY_G: controls.press(self,"sip",KEY_G)
			KEY_C: controls.press(self,"smoke",KEY_C)
			KEY_X: action("out")
			KEY_A:
				if seat in flick.trays: action("ash")
			KEY_MINUS,KEY_KP_SUBTRACT: action("minus")
			KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: action("plus")
			KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:
				if seat in ["floor","order"]: controls.press(self,"sip",key)
				else: action({"roulette":"spin","slots":"pull","toss":"flip"}.get(seat,"deal"))
			KEY_BACKSPACE: action("undo")
			KEY_DELETE: action("clear")
			KEY_R: action("rebet")
			KEY_B:
				if seat in ["floor","sofa"] and !transitioning: library.reader.open(self)
				else: action("place")
			KEY_F: action("fold")
			KEY_H: action("hit")
			KEY_S: action("stand")
			KEY_D: action("double")
			KEY_1,KEY_2,KEY_3,KEY_4:
				if seat=="concessions" and key<=KEY_3: action("snack"+str(key-KEY_1))
				elif zone=="cinema" and seat in ["floor","film"] and key in [KEY_1,KEY_3]: snacks.eat(self,key-KEY_1)
				elif seat=="cart" and key<=KEY_2: action("champagne" if key==KEY_1 else "whiskey")
				elif seat=="order": action("drink"+str(key-KEY_1))
				elif seat=="toss" and key<=KEY_2: action("face"+str(key-KEY_1))
				elif seat=="atm": action("cash"+str(key-KEY_1))
				elif seat=="baccarat" and key<=KEY_3: action("side"+str(key-KEY_1))
			KEY_LEFT,KEY_RIGHT:
				if seat=="roulette" and !bank.active(): action("browse"+str(posmod(bank.pick+(1 if key==KEY_RIGHT else -1),Bank.CHOICES.size())))
			KEY_UP,KEY_DOWN:
				if seat=="roulette" and bank.pick==9: action("next" if key==KEY_UP else "prev")
	hud.queue_redraw()

func action(id):
	if memory.layer: return
	if paused and settings.action(self,id): return
	if !paused and library.reader.screen and id not in ["sip","smoke","out"]:
		library.reader.action(self,id)
		return
	if !paused: check_run()
	if screen!="play" and id not in ["full","music"]:
		mode_action(id)
		return
	if dressing.opened and !paused and id not in ["full","music","chatter","draw_sound","menu","quit"]:
		dressing.panel.action(self,id)
		return
	if seat in club.VIEWS and !paused and id not in ["full","music","chatter","draw_sound","menu","quit"]:
		club.action(self,id)
		return
	if seat=="frank" and !paused and id in ["frank_ask","frank_give","leave"]:
		frank.action(self,id)
		return
	if seat in ["concierge","journal"] and !paused and id not in ["full","music","chatter","draw_sound","menu","quit"]:
		missions.action(self,id)
		return
	if vending.opened and !paused and id not in ["full","music","chatter","draw_sound","menu","quit"]:
		vending.action(self,id)
		return
	if watches.opened and !paused and id not in ["full","music","chatter","draw_sound","menu","quit"]:
		watches.action(self,id)
		return
	if !paused and lounge.uses(seat) and id in ["plus","minus","challenge","withdraw","safe","rebet"]:
		lounge.duels.action(self,id)
		return
	if !paused and id=="cheers":
		if seat=="film": snacks.share.press(self)
		else: cheers.offer(self)
		return
	if !paused and id=="glass":
		service.place(self)
		return
	if !paused and id=="grip":
		service.grip_mode(self)
		return
	if party.online and seat in party.House.GAMES and !paused and party.live.control(self,id): return
	if seat=="holdem" and party.online and !paused and id in ["deal","fold","place","isla","talk","add","drop","plus","minus"]:
		party.control(id)
		return
	if seat=="holdem" and !paused and id in ["deal","fold","place","isla"]:
		poker.play(self,id)
		return
	match id:
		"invite":
			if party.online and party.internet:
				DisplayServer.clipboard_set(party.relay.domain+" "+party.code)
				party.relay.copied=2.
				hud.queue_redraw()
		"confirm":
			paused=false
			screen="confirm"
			sync_mouse()
		"home": front_door()
		"watch":
			if !watch:
				notify("Your watches are in the suite watch box.")
				return
			if service.stage!="sip" and !lever_held and tap_time<0:
				lounge.cancel()
				toggle_watch(cam)
				if seat!="floor" and !watch_up: transitioning=.35
				sync_mouse()
		"flip":
			if seat=="toss" and bank.can_bet(): oracle.flip(self)
		"face0","face1":
			if seat=="toss" and !bank.active():
				bank.toss_side=int(id.right(1))
				oracle.show_pick(self)
				bank.reset()
				sfx("chip")
		"sip":
			if drag_t<=0: service.sip(self)
		"snack0","snack1","snack2":
			if !paused and seat=="concessions": snacks.buy(self,int(id.right(1)))
		"champagne","whiskey":
			if seat=="cart":
				service.restore(self,{"drink":"Champagne" if id=="champagne" else "Whiskey","sips":service.SIPS})
				leave()
				sfx("chip",-16,1.32)
				notify("G    Sip "+id+"     •     Four sips per glass")
		"effects": buzz.toggle(self)
		"drink0","drink1","drink2","drink3":
			if seat=="order": service.order(self,int(id.right(1)))
		"menu": pause_game(true)
		"resume": pause_game(false)
		"quit": get_tree().quit()
		"music":
			music_on=!music_on
			music.stream_paused=!music_on
			record_player().update(self)
			if club.elevator.target!="": club.elevator.sync_audio(self)
			if not paused: notify("Music on" if music_on else "Music off")
		"chatter":
			chatter_on=!chatter_on
			chatter.stream_paused=!chatter_on
			if !paused: notify("Chatter on" if chatter_on else "Chatter off")
		"atm_sound":
			atm_sound_on=!atm_sound_on
			if !atm_sound_on: atm_sound.stop()
		"draw_sound":
			draw_sound_on=!draw_sound_on
			if !draw_sound_on: draw_sound.stop()
			if !paused: notify("Drag sound on" if draw_sound_on else "Drag sound off")
		"full":
			var fullscreen=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"interact": use_target()
		"leave":
			if seat!="floor" and transitioning<=0: leave()
		"smoke":
			if service.stage!="sip": take_drag()
		"out": put_out()
		"ash": tap_ash()
		"plus","minus":
			if !bank.active() and seat in ["blackjack","roulette","slots","baccarat","toss","holdem"]:
				bank.stake_idx=clampi(bank.stake_idx+(1 if id=="plus" else -1),0,Bank.STAKES.size()-1)
				sfx("chip")
		"pull":
			if seat=="slots" and bank.can_bet():
				pull_handle()
				sfx("fire",-1,.62)
				tick_t=.18
		"deal":
			if seat=="baccarat" and bank.can_bet(): deal_baccarat()
			if seat=="blackjack" and bank.can_bet() and lockout==0:
				bank.start_hand()
				lockout=.62
				show_hand(true,true)
				sfx("card")
		"stand","hit","double":
			if seat=="blackjack" and bank.state=="play" and tap_time<0:
				if id=="hit":
					tap_count=0
					tap_time=0
					lockout=1.0
					tap_hand.show()
					pose_tap(0)
					return
				if id=="stand": bank.stand()
				else: bank.hit(id=="double")
				dealer_t=.76
				lockout=.31
				show_hand(true,false,0)
				sfx("card")
		"spin":
			if seat=="roulette" and bank.can_spin():
				start_spin()
				tick_t=0
		"undo","clear","rebet","place":
			if seat=="toss" and id=="rebet" and !bank.active():
				if bank.can_repeat_toss():
					bank.stake_idx=bank.last_toss_stake
					bank.toss_side=bank.last_toss_side
					oracle.show_pick(self)
					oracle.flip(self)
				elif bank.last_toss_stake<0: notify("Flip the coin first to set your bet.")
				else: notify("Your last bet exceeds your balance.")
			elif seat=="roulette" and !bank.active():
				match id:
					"undo": bank.remove_chip()
					"clear": bank.reset()
					"rebet":
						if bank.state=="idle" and !bank.chips.is_empty(): notify("Clear the current chips before rebetting.")
						elif !bank.rebet(): notify("No previous bet available at this balance.")
					"place":
						if !bank.add_chip(bank.pick,bank.number): notify("Not enough in the bank for that chip.")
				mark_bet()
				sfx("chip")
		"next","prev":
			if !bank.active() and seat=="roulette":
				bank.pick=9
				browse=true
				bank.number=posmod(bank.number+(1 if id=="next" else -1),37)
				mark_bet()
				sfx("chip")
		_:
			if id.begins_with("side") and seat=="baccarat" and !bank.active():
				bank.baccarat_side=int(id.substr(4))
				bank.reset()
				if !party.online: clear_baccarat()
				place_baccarat()
				sfx("chip")
			if id.begins_with("browse") and seat=="roulette" and !bank.active():
				browse=true
				bank.pick=int(id.substr(6))
			if id.begins_with("pick") and seat=="roulette" and !bank.active():
				browse=false
				bank.pick=int(id.substr(4))
				action("place")
			if id.begins_with("cash") and seat=="atm" and !bank.limited:
				var amount=Bank.WITHDRAWALS[int(id.substr(4))]
				bank.withdraw(amount)
				notify(Bank.money(amount)+" added to your bank")
				dispense_sound()
	if id in ["effects","full","music","chatter","draw_sound","atm_sound"]: settings.store_settings(self)
	if party.online and seat in party.House.GAMES: party.live.changed(self,id)
	hud.queue_redraw()

func felt_spot(point):
	var origin=cam.project_ray_origin(point)
	var ray=cam.project_ray_normal(point)
	var target=Plane(Vector3.UP,1.03).intersects_ray(origin,ray)
	if target==null: return
	var q=target-r_table.global_position
	var x=((q.x-.604)/1.594+.5)*1400
	var y=(q.z/1.012+.5)*620
	if x<18 or x>=1376 or y<28 or y>=578: return
	if x>=1296:
		if y<364: return [10+int((y-28)/112),-1]
	elif y<364:
		return [9,0 if x<108 else 3*int((x-108)/99)+3-int((y-28)/112)]
	elif x>=108:
		if y<469: return [6+int((x-108)/396),-1]
		return [[4,2,0,1,3,5][int((x-108)/198)],-1]

func felt_click(point,remove=false):
	if party.online and (party.live.locked or party.live.running() or party.live.inspect): return
	if bank.active() or transitioning>0: return
	var spot=felt_spot(point)
	if spot==null: return
	if remove:
		bank.remove_chip(spot[0],spot[1])
		mark_bet()
		if party.online: party.live.edit(self,"undo")
	else:
		if spot[0]==9: bank.number=spot[1]
		action("pick"+str(spot[0]))

func inspect_drinks():
	start_mode("gambit")
	enter_zone("bar")
	fade=0
	for i in 4:
		choose_view("order")
		service.order(self,i)
		service.tick(self,2.16)
		leave()
		intro=0
		await shot("held_"+str(i),.61)
		action("sip")
		await shot("sip_"+str(i),.81)
		await shot("after_sip_"+str(i),1.15)
		while service.stage=="sip": await get_tree().process_frame
	get_tree().quit()

func poker_preview():
	enter_zone("bar")
	fade=0
	intro=0
	await shot("poker_room",.46)
	choose_view("holdem")
	await shot("poker_entry",.78)
	poker.hand.rng.seed=21
	action("deal")
	for k in 150:
		var h=poker.hand
		if h.state=="settled": break
		if h.turn():
			if h.street==2: await shot("poker",.23)
			action("deal")
		else:
			h.step()
			poker.refresh(self)
	await shot("showdown",.35)
	leave()

func party_preview():
	party.loopback_test=true
	party.internet=false
	action("party")
	await shot("party",.48)
	action("cancel")
	start_mode("gambit")
	enter_zone("bar")
	fade=0.
	walk=roots.bar.to_global(Vector3(2.82,1.72,8.1))
	yaw=PI
	await shot("poker_atm",.3)
	choose_view("atm")
	await shot("poker_cash",.64)
	leave()
	front_door()
	action("party")
	party.nickname="Host"
	party.code="PREVIEW"
	action("host")
	if party.online:
		enter_zone("bar")
		fade=0.
		choose_view("holdem")
		action("talk")
		action("add")
		action("add")
		await shot("isla",.9)
		action("talk")
		action("deal")
		await shot("ready",.4)
		front_door()

func capture():
	if OS.get_cmdline_user_args().has("--frank"):
		await preload("res://scripts/frank_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--dressing"):
		await preload("res://scripts/dressing_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--mall"):
		await preload("res://scripts/galleria_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--cinema"):
		await preload("res://scripts/cinema_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--ashtray"):
		await preload("res://scripts/ashtray_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--flick"):
		await preload("res://scripts/flick_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--parlour"):
		await preload("res://scripts/parlour_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--projection"):
		var passed=await preload("res://scripts/projection_tour.gd").new().run(self)
		get_tree().quit(0 if passed else 1)
		return
	if OS.get_cmdline_user_args().has("--library"):
		await preload("res://scripts/library_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--clubhouse"):
		await preload("res://scripts/clubhouse_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--roof"):
		await preload("res://scripts/roof_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--hands"):
		await preload("res://scripts/hands_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--pipe"):
		await preload("res://scripts/pipe_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--club"):
		await preload("res://scripts/club_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--level"):
		await preload("res://scripts/level_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--concierge"):
		await preload("res://scripts/concierge_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--cases"):
		await preload("res://scripts/case_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--snacks"):
		await preload("res://scripts/snack_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--premiere"):
		await preload("res://scripts/premiere_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--lounge"):
		await preload("res://scripts/lounge_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--cheers"):
		await preload("res://scripts/cheers_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--suite-tour"):
		await preload("res://scripts/suite_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--gestures"):
		await preload("res://scripts/gesture_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--watches"):
		await preload("res://scripts/watch_tour.gd").new().run(self)
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--online"):
		party.loopback_test=true
		party.relay.domain=party.relay.DEFAULT_DOMAIN
		action("party")
		await shot("online",1.8)
		action("host")
		for i in 100:
			if party.online: break
			await get_tree().create_timer(.1).timeout
		if !party.online:
			push_error(party.status)
			get_tree().quit(1)
			return
		enter_zone("foyer")
		fade=0.
		await shot("online_floor",.65)
		pause_game(true)
		await shot("invite",.24)
		front_door()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--party"):
		await party_preview()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--poker"):
		start_mode("gambit")
		await poker_preview()
		get_tree().quit()
		return
	if OS.get_cmdline_user_args().has("--drinks"):
		await inspect_drinks()
		return
	elapsed=2
	await shot("menu",.45)
	start_mode("gambit")
	elapsed=2.28
	await shot("arrival",.16)
	elapsed=5.32
	await shot("entrance",.12)
	elapsed=6.35
	await shot("foyer",.84)
	intro=0
	await shot("grand_hall",.08)
	action("watch")
	await shot("watch",.52)
	action("watch")
	await get_tree().create_timer(.45).timeout
	enter_zone("coin")
	await shot("oracle",.28)
	choose_view("atm")
	await shot("coin_atm",.76)
	leave()
	enter_zone("casino")
	choose_view("toss")
	await shot("coin",.72)
	action("flip")
	await shot("flip",.84)
	await shot("toss",1.1)
	leave()
	await poker_preview()
	enter_zone("bar")
	await shot("bar",.4)
	choose_view("order")
	await shot("order",.72)
	action("drink3")
	await shot("pour",1.65)
	await shot("martini",.72)
	leave()
	enter_zone("foyer")
	intro=0
	await shot("carry",.52)
	enter_zone("casino")
	choose_view("toss")
	await shot("carry_table",.72)
	action("rebet")
	await shot("repeat_toss",.68)
	leave()
	enter_zone("casino")
	choose_view("roulette")
	await shot("carry_roulette",.73)
	leave()
	enter_zone("foyer")
	intro=0
	action("sip")
	await shot("sip",.84)
	await get_tree().create_timer(.84).timeout
	enter_zone("suite")
	await shot("suite",.5)
	walk=roots.suite.to_global(Vector3(-3.5,1.72,4.523))
	yaw=.73
	pitch=-.36
	await shot("phone",.22)
	intro=0
	yaw=0
	walk=roots.suite.to_global(Vector3(0,1.72,-5.95))
	pitch=-.22
	await shot("patio",.39)
	service.clear()
	enter_zone("casino")
	if OS.get_cmdline_user_args().has("--quick"):
		get_tree().quit()
		return
	await shot("lobby")
	var start=walk
	walk=Vector3(-4.16,1.755,2.51)
	yaw=-.697
	pitch=-.125
	await shot("floor",.45)
	walk=Vector3(4.34,1.755,.21)
	yaw=-PI/2
	pitch=.135
	await shot("temple",.58)
	walk=start
	yaw=0
	pitch=-.082
	cam.position=walk
	choose_view("blackjack")
	bank.rng.seed=46
	bank.start_hand()
	show_hand(false)
	await shot("blackjack")
	take_drag()
	await shot("grip",2.34)
	action("hit")
	await shot("tap",.30)
	await shot("after_hit",.85)
	take_drag()
	await shot("drag",.82)
	await shot("smoke",1.02)
	for i in range(2,MAX_DRAGS+1):
		take_drag()
		await shot("drag_"+str(i),1.81)
	extinguish()
	leave()
	choose_view("roulette")
	action("pick0")
	action("pick3")
	await shot("roulette")
	start_spin()
	animate_wheel(4.3)
	await shot("result")
	leave()
	choose_view("slots")
	await shot("slots")
	action("pull")
	await shot("lever",.28)
	await shot("slots_end",2.72)
	leave()
	choose_view("baccarat")
	action("side1")
	action("deal")
	await shot("baccarat",3.73)
	leave()
	choose_view("atm")
	await shot("cash")
	leave()
	pause_game(true)
	await shot("pause",.1)
	get_tree().quit()

func shot(id,wait=.87):
	await get_tree().create_timer(wait).timeout
	await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path("res://previews/"+id+".png")
	if !OS.has_feature("editor"):
		path=OS.get_executable_path().get_base_dir().path_join("previews/"+id+".png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var status=get_viewport().get_texture().get_image().save_png(path)
	if status!=OK: push_error("Could not write preview "+id)
