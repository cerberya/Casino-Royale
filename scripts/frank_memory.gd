extends RefCounted

const Scene=preload("res://scripts/memory_room.gd")
const VOICE=preload("res://art/frank_memory.wav")
const START=5.4
const END=21.3
var dice=RandomNumberGenerator.new()
var layer:CanvasLayer
var caption:Label
var frame:TextureRect
var voice:AudioStreamPlayer
var piano:AudioStreamPlayer
var ambience:AudioStreamPlayer
var room
var time=0.
var hushed=[]
var wait_release=false

func attempt(g):
	if layer or g.playing_test or dice.randi_range(1,100)!=1: return false
	start(g)
	return true

# Test actual crossings, not opening a sliding door or standing in its sensor.
func crossed(g,old):
	var r=g.roots[g.zone]
	var a=r.to_local(old)
	var b=r.to_local(g.walk)
	if g.zone=="suite":
		return (absf(b.x)<3.8 and (a.z< -3.)!=(b.z< -3.)) or (absf(b.z-5.23)<1.24 and (a.x< -6.1)!=(b.x< -6.1))
	if g.zone!="cinema" or b.y>2.: return false
	var plan=g.cinema.floorplan
	if absf(b.x)<1.51:
		var z=plan.Interior.DOOR_Z
		return (a.z<z)!=(b.z<z)
	if absf(b.x)>plan.COURT:
		return (a.z<plan.NORTH)!=(b.z<plan.NORTH) or (a.z<plan.LIP)!=(b.z<plan.LIP)
	return false

func start(g):
	if layer: return
	if g.seat=="lift": g.choose_view("floor")
	g.controls.clear()
	g.stream.stop()
	g.hud.buttons.clear()
	time=0.
	for kind in ["AudioStreamPlayer","AudioStreamPlayer3D"]:
		for player in g.find_children("*",kind,true,false):
			if player.playing and !player.stream_paused:
				hushed.append(player)
				player.stream_paused=true
	layer=CanvasLayer.new()
	layer.layer=90
	g.add_child(layer)
	var view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(1440,810)
	view.msaa_3d=Viewport.MSAA_4X
	layer.add_child(view)
	room=Scene.new()
	room.build(g,view)
	frame=TextureRect.new()
	frame.size=Vector2(1440,810)
	frame.texture=view.get_texture()
	frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame.material=ShaderMaterial.new()
	frame.material.shader=preload("res://scripts/memory_film.gdshader")
	layer.add_child(frame)
	caption=Label.new()
	caption.position=Vector2(0,732)
	caption.size=Vector2(1440,68)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font",g.serif)
	caption.add_theme_font_size_override("font_size",29)
	caption.modulate=Color("f2e5cf")
	layer.add_child(caption)
	voice=AudioStreamPlayer.new()
	voice.stream=VOICE
	layer.add_child(voice)
	piano=AudioStreamPlayer.new()
	piano.stream=preload("res://art/frank_piano.wav")
	layer.add_child(piano)
	ambience=AudioStreamPlayer.new()
	ambience.stream=preload("res://art/frank_room.wav")
	layer.add_child(ambience)
	ambience.play()
	if g.music_on: piano.play()
	tick(g,0.)

func tick(g,dt):
	var before=time
	time+=dt
	if time>=END:
		stop(g)
		return
	if before<START and time>=START: voice.play(time-START)
	if before<3.9 and time>=3.9 and g.draw_sound_on: g.sfx("breath",-15,.8)
	room.pose(time,dt)
	frame.material.set_shader_parameter("age",time)
	frame.material.set_shader_parameter("fade",1.-smoothstep(.16,1.32,time)+smoothstep(20.57,21.23,time))
	var t=time-START
	var line=""
	if t>=.32 and t<2.: line="The war."
	elif t>=2.51 and t<4.94: line="It changed everything."
	elif t>=5.14 and t<8.56: line="It changed…" if t<7.28 else "It changed… me."
	elif t>=10.06 and t<13.55: line="The world wasn’t always like this."
	caption.text=line

func stop(g):
	if !layer: return
	voice.stop()
	piano.stop()
	ambience.stop()
	layer.hide()
	layer.queue_free()
	layer=null
	room=null
	for player in hushed:
		if is_instance_valid(player): player.stream_paused=false
	hushed.clear()
	wait_release=true
	g.sync_mouse()
