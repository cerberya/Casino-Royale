extends RefCounted
const MONITOR=Rect2(166,160,768,432)
const BAR=Rect2(168,608,766,22)
var open=false
var listing=false
var field:LineEdit
var notice=""
var last_move=0

func close_panel():
	open=false
	listing=false
	notice=""
	if field: field.hide()

func show_panel(g,s):
	open=true
	g.controls.clear()
	g.sync_mouse()
	if !field:
		field=LineEdit.new()
		field.position=Vector2(166,662)
		field.size=Vector2(634,51)
		field.max_length=2048
		field.placeholder_text="Paste a YouTube link or video ID"
		field.select_all_on_focus=true
		field.clear_button_enabled=true
		field.add_theme_font_override("font",g.hud.sans)
		field.add_theme_font_size_override("font_size",20)
		field.add_theme_color_override("font_color",g.hud.IVORY)
		field.add_theme_color_override("caret_color",g.hud.HONEY)
		field.add_theme_color_override("selection_color",Color("396f68"))
		for style in ["normal","focus"]:
			var box=StyleBoxFlat.new()
			box.bg_color=Color("0b0a12")
			box.set_corner_radius_all(6)
			box.set_border_width_all(1)
			box.border_color=g.hud.HONEY if style=="focus" else g.hud.EDGE
			box.content_margin_left=15
			field.add_theme_stylebox_override(style,box)
		g.hud.add_child(field)
	field.text=""
	field.show()
	field.grab_focus()
	field.select_all()

func input(g,s,e):
	var h=g.hud
	if e is InputEventMouseMotion:
		h.cursor=e.position
		if !listing and MONITOR.has_point(e.position) and s.player.texture and Time.get_ticks_msec()>last_move+70:
			last_move=Time.get_ticks_msec()
			pointer(s,e.position,"M")
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode==KEY_ESCAPE or (e.keycode==KEY_U and (!field or !field.has_focus())):
			action(g,s,"exit")
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			action(g,s,"load")
		else: return
		g.get_viewport().set_input_as_handled()
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if field and field.visible and field.get_rect().has_point(e.position): return
		if field: field.release_focus()
		if !listing and MONITOR.has_point(e.position) and s.player.texture:
			if s.master(g): s.native_until=s.now()+1.2
			pointer(s,e.position,"C")
		elif BAR.has_point(e.position) and s.duration and s.master(g):
			s.change(g,s.video,(e.position.x-BAR.position.x)/BAR.size.x*s.duration,s.playing)
		else:
			for b in h.buttons:
				if b[0].has_point(e.position):
					action(g,s,b[1])
					break
	h.queue_redraw()

func pointer(s,p,cmd):
	var scaled=(p-MONITOR.position)*1.25
	s.player.send("%s %d %d"%[cmd,int(scaled.x),int(scaled.y)])

func action(g,s,id):
	notice=""
	if id.begins_with("drop"):
		s.programme.request(g,s,"remove",id.substr(4))
		return
	match id:
		"captions": s.player.send("T")
		"list": listing=!listing
		"qprev": s.programme.page-=1
		"qnext": s.programme.page+=1
		"vote": s.programme.request(g,s,"vote")
		"paste":
			field.text=DisplayServer.clipboard_get().strip_edges().left(2048)
			field.grab_focus()
			field.select_all()
		"load":
			var code=s.parse_id(field.text)
			if code=="":
				notice="Enter a YouTube video link or an 11-character ID."
				return
			var active=s.video!=""
			s.suspended=false
			s.programme.request(g,s,"add",code)
			field.text=""
			if !active: action(g,s,"exit")
			else: listing=true
			return
		"exit":
			close_panel()
			g.sync_mouse()
			return
		"down","up":
			s.local_volume=clampi(s.local_volume+(-10 if id=="down" else 10),0,100)
			s.muted=false
		"mute": s.muted=!s.muted
		"retry","off":
			s.suspended=id=="off"
			s.leave_room()
			g.sync_mouse()
			return
		_:
			if !s.master(g): return
			match id:
				"stop":
					s.programme.request(g,s,"clear")
					field.text=""
				"scene":
					var target=next_scene(s)
					if target>=0: s.change(g,s.video,maxf(0.,target-2.),s.playing)
				"toggle": s.change(g,s.video,s.position(),!s.playing)
				"back","forward": s.change(g,s.video,s.position()+(-10 if id=="back" else 10),s.playing)
			return
	s.listen(g.cinema.sound.gain,g.cinema.sound.cutoff)
	s.command_player()

func next_scene(s):
	if s.player.status.get("id")!=s.video or !s.player.status.get("dialogue",false): return -1.
	for item in s.player.status.get("ranges",[]):
		if item[0]>s.position()+.25: return item[0]
	return -1.

func clock(t):
	var secs=int(t)
	return ("%d:"%int(secs/3600) if secs>=3600 else "")+"%02d:%02d"%[int(secs/60)%60,secs%60]

func hint(h,s):
	var text=s.player.message
	if s.video=="" or s.suspended: text=""
	elif s.programme.votes and !text: text="Skip vote   %d / %d    •    Open projector"%[s.programme.votes.size(),s.programme.needed]
	if text=="" and h.game.seat=="film" and h.game.clock-h.game.cinema.entered>4.: return
	var w=570 if text else 212
	h.plate(28,178 if h.game.party.online else 110,w,39)
	h.type_at(28,197 if h.game.party.online else 129,w,"U    Cinema controls" if !text else "U    •    "+text,16,h.HONEY,h.bold)

func draw(h,s):
	var g=h.game
	var host=s.master(g)
	var active=s.video!=""
	var local=s.suspended or s.player.failed
	var screen=s.player.texture if s.player.texture else g.cinema.projector.get_texture()
	h.draw_rect(Rect2(0,0,1440,810),Color("08060cd6"))
	h.plate(132,55,1176,700,Color("181119"),h.EDGE,15)
	h.star(185,107,20,h.HONEY)
	h.type_at(224,108,430,"Royale Picture Palace",36,h.IVORY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.button(606,84,197,46,"View screen" if listing else "Queue   ·   %d"%s.programme.items.size(),"list",listing,true,h.PANEL,17)
	var voted=g.party.me in s.programme.votes
	var skip="Skip video" if !g.party.online else (("Voted" if voted else "Vote to skip")+"   %d / %d"%[s.programme.votes.size(),s.programme.needed])
	h.button(815,84,248,46,skip,"vote",false,active and !voted,h.PANEL,17)
	h.button(1080,84,194,46,"Esc    Back to room","exit",false,true,h.PANEL,17)
	h.plate(163,157,774,438,h.INK,h.EDGE,3)
	if listing: s.programme.draw(h,s)
	else: h.draw_texture_rect(screen,MONITOR,false)
	h.draw_rect(Rect2(168,617,766,4),Color("563d35"))
	if active and s.duration:
		if s.player.status.get("id")==s.video:
			for item in s.player.status.get("ranges",[]):
				h.draw_rect(Rect2(168+766*item[0]/s.duration,606,maxf(2.,766*(item[1]-item[0])/s.duration),5),h.MINT)
		var x=766*s.position()/s.duration
		h.draw_rect(Rect2(168,617,x,4),h.HONEY)
		h.draw_circle(Vector2(168+x,619),6,h.HONEY)
	h.type_at(963,178,311,"N O W    S H O W I N G",14,h.HONEY,h.bold)
	var reel=g.cinema.archive.index(s.video)
	var title=g.cinema.archive.TITLES[reel] if reel>=0 else ("YouTube" if active else "House reels")
	h.type_at(963,218,311,title,minf(32.,495./title.length()),h.IVORY,h.serif)
	var state="Intermission programme"
	if active: state=clock(s.position())+"   /   "+(clock(s.duration) if s.duration else "—")+"     ·     "+("Playing" if s.playing else "Paused")
	h.type_at(963,257,311,state,17,h.MINT,h.bold)
	h.banner(973,292,292)
	if host:
		h.button(964,317,88,47,"−10 s","back",false,active,h.PANEL,16)
		h.button(1060,317,118,47,"Pause" if s.playing else "Resume","toggle",false,active,h.PANEL,17)
		h.button(1186,317,88,47,"+10 s","forward",false,active,h.PANEL,16)
		h.button(964,375,310,45,"Stop and clear queue","stop",false,active,h.PANEL,17)
	else:
		h.type_at(964,346,310,"The host runs the projector.",18,h.IVORY,h.bold)
		h.type_at(964,384,310,"Your volume is private.",17,h.FAINT)
	if reel>=0 and s.player.status.get("hasCaptions",false):
		h.button(964,432,310,40,"English captions   •   "+("On" if s.player.status.get("showCaptions",true) else "Off"),"captions",false,true,h.PANEL,16)
	else: h.type_at(964,458,310,"Y O U R    S O U N D",14,h.HONEY,h.bold)
	h.button(964,485,56,44,"−","down")
	h.button(1029,485,180,44,"Unmute" if s.muted else "Mute   ·   %d%%"%s.local_volume,"mute",false,true,h.PANEL,17)
	h.button(1218,485,56,44,"+","up")
	h.button(964,545,310,47,"Rejoin screening" if local else "Switch off for me","retry" if local else "off",false,active,h.PANEL,17)
	var upcoming=next_scene(s)
	if host and !local and upcoming>=0.:
		h.button(964,601,310,37,"Next sound scene   "+clock(upcoming),"scene",false,true,h.PANEL,16)
	h.button(812,662,122,51,"Paste","paste")
	h.button(964,662,310,51,"Add to queue" if active else "Start screening","load",true)
	var note=notice if notice else s.player.message
	if !note and reel>=0:
		if s.player.status.get("dialogueError",false): note="Dialogue temporarily unavailable. Captions remain available."
		elif s.player.status.get("dialogue",false): note="Mint marks show the scenes with original audio. Other sections are silent."
		elif s.player.status.get("audioError",false): note="Could not read the separate audio file in Films."
		elif s.player.status.get("sound",false): note="Sound print   •   Volume is private. The movie keeps playing in the game menu."
		elif reel in [2,4,7,10,11]: note="Silent film   •   Use the caption switch when available."
		else: note="Picture only   •   Add a matching sound print or audio track named %02d in Films."%(reel+1)
	if !note: note="YouTube streams directly to each viewer. Ads and loading times may differ."
	h.type_at(166,641,1108,note,15,h.HONEY if notice or s.player.failed else h.FAINT,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
