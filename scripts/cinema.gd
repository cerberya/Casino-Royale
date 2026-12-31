extends RefCounted
var seats=[]
var archive=preload("res://scripts/film_archive.gd").new()
var screening=preload("res://scripts/screening.gd").new()
var film
var projector
var reel
var wash=[]
var last=-1
var override_time=-1.
var entered=0.
var sound=preload("res://scripts/cinema_sound.gd").new()
var engine
var base_db=-3.5

const CENTER=Vector3(0,3.643,-7.53)
var floorplan=preload("res://scripts/cinema_floor.gd").new()
var palace=preload("res://scripts/picture_palace.gd").new()
var auditorium=preload("res://scripts/auditorium.gd").new()
var dim
var local_right

func build(g,root):
	g.zone_bounds(root,Vector2(floorplan.HALF_WIDTH,floorplan.FOOT))
	local_right=root.basis.x
	palace.build(g,root)
	auditorium.build(g,root,self)
	archive.build(g,root)
	dim=g.get_world_3d().environment.duplicate()
	projector=SubViewport.new()
	projector.size=Vector2i(960,540)
	projector.disable_3d=true
	projector.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(projector)
	reel=preload("res://scripts/reel.gd").new()
	projector.add_child(reel)
	film=StandardMaterial3D.new()
	film.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	film.albedo_texture=projector.get_texture()
	film.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	film.disable_fog=true
	g.sheet(root,CENTER,10.64,5.985,film,true)
	base_db=g.music.volume_db
	engine=AudioStreamPlayer.new()
	var wav=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_end=22050
	var buf=PackedByteArray()
	buf.resize(44100)
	for j in 22050:
		var a=j*TAU/22050.
		var pulse=sin(a*103.+.44*sin(a*11.))
		buf.encode_s16(j*2,int(9000*(pulse+.31*sin(a*206.)+.18*sin(a*410.)+.11*sin(a*67.))))
	wav.data=buf
	engine.stream=wav
	engine.volume_db=-40
	g.add_child(engine)
	sound.setup(engine)

func showing(g,on):
	if !projector: return
	palace.shops.wings.visible=on
	if g.cam:
		g.cam.environment=dim if on else null
		g.cam.far=104. if on else 66.
	engine.stream_paused=false
	g.music.volume_db=base_db-(9 if on else 0)
	if !on:
		sound.quiet()
		archive.carrying=-1
		archive.update(g)
		auditorium.interior.open=false
		auditorium.interior.remote_until=0.
		auditorium.interior.tick(g,Vector3.ZERO,1.)
		screening.leave_room()
		film.albedo_texture=projector.get_texture()
		projector.render_target_update_mode=SubViewport.UPDATE_DISABLED
		engine.stop()
	last=-1

func nearest(pos):
	# Compare feet, so a guest underneath the balcony cannot sit upstairs.
	pos-=Vector3.UP*floorplan.EYE
	var best=seats[0]
	var distance=INF
	for p in seats:
		if absf(p.y-pos.y)>1.1: continue
		var d=Vector2(p.x-pos.x,p.z-pos.z).length_squared()
		if d<distance:
			distance=d
			best=p
	return best

func sit(g):
	var p=nearest(g.walk)
	g.aim_pos=p+g.roots.cinema.basis*Vector3(0,1.522,-.047)
	var offset=g.roots.cinema.to_global(CENTER)-g.aim_pos
	g.aim_rot=Vector3(asin(offset.normalized().y),atan2(-offset.x,-offset.z),0)
	var camera=Basis.from_euler(g.aim_rot).inverse()
	var half=.31
	for x in [-5.32,5.32]:
		for y in [-3.,3.]:
			var corner=camera*(offset+g.roots.cinema.basis*Vector3(x,y,0))
			half=maxf(half,maxf(absf(corner.y),absf(corner.x)*.5625)/-corner.z)
	g.aim_fov=rad_to_deg(2.*atan(half*1.11))
	g.lounge.recline=Vector2.ZERO
	entered=g.clock

func draw(h):
	var g=h.game
	g.snacks.share.prompt(h)
	if g.clock-entered<4.:
		g.snacks.hint(h)
		h.plate(459,741,522,44)
		h.type_at(459,763,522,"Mouse   Look around      •      E   Stand up",17,h.IVORY,h.bold)
	if g.toast_time>0:
		h.plate(451,25,538,45)
		h.type_at(451,47,538,g.toast,18,h.MINT,h.bold)

func cue(g,id):
	if !screening.master(g):
		g.notify("Only the host can change the house reel.")
		return
	if screening.video:
		g.notify("Stop the current screening in U first.")
		return
	var index=0 if id=="prix" else 2
	screening.reel_shift=fposmod(reel.STARTS[index]-Time.get_unix_time_from_system(),reel.LENGTH)
	screening.change(g,"",0.,false)
	override_time=-1.
	last=-1
	engine.stop()
	g.sfx("tap",-8)
	g.notify("Now showing   •   "+reel.TITLES[index])

func tick(g,dt):
	var p=g.roots.cinema.to_local(g.walk)
	auditorium.interior.tick(g,p,dt)
	archive.update(g)
	var house=(1.-smoothstep(7.55,9.23,p.z) if p.y<3. else 1.-smoothstep(7.,12.,p.z))*(1.-smoothstep(7.2,10.8,absf(p.x)))
	dim.ambient_light_energy=lerpf(.30,.082,house)
	dim.fog_light_energy=lerpf(.42,.091,house)
	var mall=1.-smoothstep(floorplan.LIP,floorplan.FOOT,p.z) if absf(p.x)<floorplan.COURT else 1.
	dim.fog_density=lerpf(.012,.004,mall)
	dim.volumetric_fog_density=lerpf(.012,.004,mall)
	palace.tick(g)
	project(g,dt)

func project(g,dt):
	sound.listen(g.roots.cinema.to_local(g.walk),floorplan.door_gap)
	screening.listen(sound.gain,sound.cutoff)
	auditorium.interior.dim_lights(g,dt)
	if !screening.video or (screening.playing and !screening.player.failed):
		for wheel in auditorium.wheels: wheel.rotation.x-=dt*1.4
	var show=screening.tick(g)
	g.music.volume_db=lerpf(base_db-9.,-70.,smoothstep(0.,.21,sound.gain)) if show else base_db-9.
	if show:
		var info=screening.player.status
		var name=info.get("title","") if info.get("id","")==screening.video else ""
		name=name.replace("\n"," ").replace("\r"," ").strip_edges()
		if name.is_empty(): name=screening.video
		if name.length()>52: name=name.left(51)+"…"
		var print_id=archive.index(screening.video)
		var source="YOUTUBE"
		if print_id>=0:
			name=archive.TITLES[print_id]
			source="35 mm    •    "+str(archive.YEARS[print_id])
		palace.programme(("NOW PLAYING" if screening.playing else "PAUSED")+"     •     "+source,name)
		if film.albedo_texture!=screening.player.texture:
			film.albedo_texture=screening.player.texture
			engine.stop()
			last=-1
			for lamp in wash:
				lamp.light_color=Color("c5d5ff")
				lamp.light_energy=.86
		return
	if film.albedo_texture!=projector.get_texture():
		film.albedo_texture=projector.get_texture()
		g.music.volume_db=base_db-9
		last=-1
	var seconds=override_time if override_time>=0 else fposmod(Time.get_unix_time_from_system()+screening.reel_shift,reel.LENGTH)
	var frame=floori(seconds*24.)
	if last==frame: return
	if last>=0 and !g.playing_test and override_time<0:
		for cue in [[2.1,"fire",.85],[14.4,"tap",.72],[20.5,"clink",.93],[29.2,"tap",1.32],[33.7,"fire",1.11],[36.3,"chip",.76],[39.8,"tap",.74],[44.1,"bell",.83],[50.3,"clink",.85]]:
			if last<cue[0]*24 and frame>=cue[0]*24: g.sfx(cue[1],-14,cue[2],sound.BUS)
		if seconds>=2. and seconds<17.:
			if !engine.playing: engine.play()
			engine.pitch_scale=1.07+.75*fmod(seconds*.57,1.)+.16*sin(seconds*2.)
			engine.volume_db=-25.+4.*sin(seconds*2.2)
		else: engine.stop()
	last=frame
	reel.time=frame/24.
	var segment=reel.segment()
	palace.programme("NOW PLAYING     •     "+reel.KINDS[segment],reel.TITLES[segment])
	reel.queue_redraw()
	projector.render_target_update_mode=SubViewport.UPDATE_ONCE
	for lamp in wash:
		lamp.light_color=Color("aaceff" if segment in [0,2] else "ffac5b")
		lamp.light_energy=1.05+.16*sin(seconds*2.6)
