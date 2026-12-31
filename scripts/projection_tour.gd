extends RefCounted
# --preview --projection captures only the house reel and projector controls.
# --test-youtube also verifies motion on a muted spoken clip, in memory.
func key(g,code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._input(e)

func run(g):
	g.start_mode("gambit")
	g.enter_zone("cinema")
	g.fade=0.
	g.intro=0.
	g.cinema.override_time=6.38
	var s=g.cinema.screening
	await g.shot("picture_palace",.4)
	key(g,KEY_U)
	await g.shot("projector",.45)
	if !OS.get_cmdline_user_args().has("--test-youtube"): return true
	s.muted=true
	s.panel.field.text="https://youtu.be/jNQXAC9IVRw"
	key(g,KEY_ENTER)
	var start=s.now()
	while s.now()-start<34 and !s.player.failed and (s.player.status.get("state",-1)!=1 or s.player.status.get("at",0.)<1.):
		await g.get_tree().process_frame
	print("Cinema stream ",s.player.message," • ",s.player.frames," frames  ",s.player.status)
	if !s.player.texture or s.player.status.get("state",-1)!=1 or g.cinema.film.albedo_texture!=s.player.texture: return false
	print("Live marquee • ",g.cinema.palace.headline)
	if !s.player.status.get("title","") or g.cinema.palace.headline!=s.player.status.title: return false
	var first=s.player.texture.get_image()
	var count=s.player.frames
	g.walk=g.cinema.seats[20]+g.roots.cinema.basis*Vector3(0,1.72,.76)
	g.choose_view("film")
	await g.get_tree().create_timer(1.35).timeout
	var second=s.player.texture.get_image()
	var changed=0
	for x in range(180,780,15):
		for y in range(100,440,15):
			if absf(first.get_pixel(x,y).get_luminance()-second.get_pixel(x,y).get_luminance())>.035: changed+=1
	print("Motion samples ",changed," / 920 • frames in 1.35s ",s.player.frames-count)
	if changed<20 or g.seat!="film" or !s.playing: return false
	key(g,KEY_U)
	s.panel.action(g,s,"toggle")
	await g.get_tree().create_timer(1.1).timeout
	print("Paused ",s.player.status)
	if s.player.status.state!=2 or s.playing: return false
	s.panel.action(g,s,"forward")
	s.panel.action(g,s,"toggle")
	key(g,KEY_ESCAPE)
	g.leave()
	await g.get_tree().create_timer(2.25).timeout
	print("Seek and resume ",s.player.status)
	if s.player.status.state!=1 or s.player.status.at<10 or g.seat!="floor": return false
	g.enter_zone("foyer")
	if s.player.pid!=-1 or !s.playing: return false
	g.enter_zone("cinema")
	await g.get_tree().create_timer(.25).timeout
	print("Re-entry ",s.player.pid," ",s.player.message)
	if s.player.pid<0: return false
	s.change(g,"",0.,false)
	await g.get_tree().create_timer(.25).timeout
	print("Cinema returned to house reels")
	return g.cinema.film.albedo_texture==g.cinema.projector.get_texture()
