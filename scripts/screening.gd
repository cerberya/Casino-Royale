extends RefCounted
# Programme time uses a monotonic clock. The host keeps time even outside
# the theatre, so nobody has to occupy a seat to keep a show running.
var player=preload("res://scripts/projection.gd").new()
var panel=preload("res://scripts/projector_panel.gd").new()
var programme=preload("res://scripts/film_queue.gd").new()
var video=""
var at=0.
var stamp=0.
var duration=0.
var playing=false
var waiting=false
var revision=0
var reel_shift=0.
var next_update=0.
var next_send=0.
var ignore_until=0.
var local_volume=30
var muted=false
var audible=0
var cutoff=20000
var suspended=false
var last_report={}
var native_until=0.
var aligning=false

static func parse_id(value):
	if !(value is String) or value.length()>2048: return ""
	var url=value.strip_edges()
	var id=url
	if url.length()!=11:
		var parts=url.trim_prefix("https://").trim_prefix("http://").split("/",true,1)
		if parts.size()!=2: return ""
		var path=parts[1].get_slice("#",0)
		match parts[0].to_lower():
			"youtu.be","www.youtu.be": id=path.get_slice("?",0)
			"youtube.com","www.youtube.com","m.youtube.com","music.youtube.com","www.youtube-nocookie.com","youtube-nocookie.com":
				if path.begins_with("watch?"):
					id=""
					for pair in path.substr(6).split("&"):
						if pair.begins_with("v="): id=pair.substr(2)
				elif path.get_slice("/",0) in ["shorts","embed","live","v"]:
					id=path.get_slice("/",1).get_slice("?",0)
				else: return ""
			_: return ""
	if id.length()!=11: return ""
	for c in id:
		if c not in "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_-": return ""
	return id

static func valid_source(id):
	return id=="" or preload("res://scripts/film_archive.gd").index(id)>=0 or (id.length()==11 and parse_id(id)==id)

func master(g):
	return !g.party.online or g.party.server

func now():
	return Time.get_ticks_msec()*.001

func position():
	var t=at+(maxf(0.,now()-stamp) if playing and !waiting else 0.)
	return clampf(t,0.,duration if duration>0 else 604800.)

func reset():
	programme=preload("res://scripts/film_queue.gd").new()
	player.stop()
	panel.close_panel()
	suspended=false
	video=""
	at=0.
	duration=0.
	playing=false
	waiting=false
	revision=0
	reel_shift=0.
	next_update=0.
	next_send=0.
	last_report={}
	native_until=0.
	ignore_until=0.
	aligning=false

func leave_room():
	panel.close_panel()
	player.stop()
	last_report={}
	if waiting:
		stamp=now()
		waiting=false

func payload():
	return ["screening",revision,video,position(),duration,playing,waiting,reel_shift]

func valid(d):
	if !(d is Array) or d.size() not in [7,8] or d[0]!="screening": return false
	if d.size()==8 and (typeof(d[7]) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(d[7]) or d[7]<0. or d[7]>=preload("res://scripts/reel.gd").LENGTH): return false
	if !(d[1] is int) or d[1]<0 or !(d[2] is String) or !valid_source(d[2]): return false
	for i in [3,4]:
		if typeof(d[i]) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(d[i]) or d[i]<0 or d[i]>604800: return false
	return d[5] is bool and d[6] is bool

func receive(g,d):
	if master(g) or !valid(d) or d[1]<revision: return
	var changed=d[1]!=revision
	if d[2]!=video:
		player.stop()
		last_report={}
		panel.notice=""
	revision=d[1]
	reel_shift=float(d[7]) if d.size()==8 else 0.
	video=d[2]
	at=float(d[3])
	duration=float(d[4])
	playing=d[5]
	waiting=d[6]
	stamp=now()
	if changed: command_player(true)

func publish(g):
	next_send=now()+2.
	if !g.party.online or !g.party.server: return
	for peer in g.party.people:
		if peer!=1: g.party.send(peer,"table",payload())

func step(g):
	programme.tick(g,self)
	if video=="" or !master(g): return
	if duration>0. and playing and position()>=duration and !waiting:
		programme.advance(g,self)
	elif g.party.online and now()>=next_send: publish(g)

func change(g,id,seconds,run):
	if !master(g) or !valid_source(id): return
	var fresh=video!=id
	if fresh:
		player.stop()
		duration=0.
		last_report={}
		aligning=false
	video=id
	playing=run and video!=""
	waiting=playing and fresh and g.zone=="cinema" and !suspended
	stamp=now()
	at=clampf(seconds,0.,maxf(0.,duration-.25) if duration else 604800.)
	revision+=1
	native_until=0.
	ignore_until=stamp+.85
	if !fresh: command_player(true)
	publish(g)

func listen(gain,hz):
	var volume=0 if muted else roundi(local_volume*gain)
	if audible==volume and cutoff==hz: return
	audible=volume
	cutoff=hz
	if player.pid>=0: player.send("V %d %d"%[audible,cutoff])

func command_player(force=false):
	if video=="" or player.pid<0 or player.nonce!="": return
	player.sync(video,position(),playing,0 if muted else audible,force,cutoff)
	next_update=now()+1.

func report(g):
	var info=player.status
	if info.is_empty() or info==last_report or info.id!=video: return
	last_report=info
	var state=int(info.state)
	if aligning and state==1:
		aligning=false
		# Loading a fresh browser can take a few seconds. Rejoin a running
		# clock without pulling the other viewers back to our entry time.
		if playing and !waiting and absf(info.at-position())>.7:
			command_player(true)
			ignore_until=now()+1.
			return
	if !master(g): return
	var t=now()
	var actual=clampf(info.at,0.,604800.)
	if info.length>0: duration=clampf(info.length,0.,604800.)
	if state==0 and t>ignore_until and duration>0 and actual>=duration-1.:
		programme.advance(g,self)
		return
	if state==1 and waiting:
		waiting=false
		at=actual
		stamp=t
		publish(g)
	elif t>ignore_until and state in [1,2]:
		# Respect clicks on YouTube's own pause button and timeline.
		if t<native_until and (playing!=(state==1) or absf(actual-position())>.9):
			playing=state==1
			at=actual
			stamp=t
			revision+=1
			publish(g)
		elif playing and state==1 and absf(actual-position())>.45:
			at=actual
			stamp=t
			publish(g)

func tick(g):
	if video=="" or suspended: return false
	if player.failed:
		if waiting and master(g):
			waiting=false
			stamp=now()
			publish(g)
		return false
	if player.pid<0:
		aligning=playing and !waiting
		player.start(video)
		next_update=0.
		last_report={}
	player.poll()
	report(g)
	if video=="": return false
	if now()>=next_update and now()>=native_until: command_player()
	return player.texture!=null

func handle(g,event):
	if panel.open:
		panel.input(g,self,event)
		return true
	if event is InputEventKey and event.pressed and !event.echo and event.keycode==KEY_U:
		if g.zone=="cinema" and g.seat in ["floor","film"] and !g.actions.wheel and !g.actions.active and !g.watch_up and !g.transitioning and !g.cheers.partner:
			panel.show_panel(g,self)
			g.get_viewport().set_input_as_handled()
			return true
	return false
