extends RefCounted

const HOST=preload("res://art/frank.glb")
const REPLY=preload("res://art/frank.wav")
const SPOT=Vector3(-6.17,0,8.29)
const QUESTION="How are you today, Frank?"
const ANSWER="All's well, sir. Mind if I bum a cigarette?"
var host: Node3D
var head: Node3D
var voice: AudioStreamPlayer
var answered=false
var gesture=preload("res://scripts/frank_smoke.gd").new()
var given=false
var patrol=preload("res://scripts/frank_walk.gd").new()

func build(g,foyer):
	host=HOST.instantiate()
	host.name="Frank"
	foyer.add_child(host)
	host.position=SPOT
	host.rotation.y=PI-.32
	head=host.find_child("Optics",true,false)
	gesture.setup(g,host)
	voice=AudioStreamPlayer.new()
	voice.stream=REPLY
	voice.volume_db=1.
	host.add_child(voice)
	g.zone_obstacle(foyer,Vector2(SPOT.x,SPOT.z),Vector2(.54,.5))
	g.zone_spot(foyer,"frank",SPOT+Vector3.UP*1.6,"Talk to Frank",2.62)
	patrol.setup(g,gesture.skeleton)
	patrol.head_joint=gesture.skeleton.find_bone("Head")

func view(g):
	patrol.stop()
	head.position=patrol.head_position()
	answered=false
	given=gesture.time>=0.
	g.aim_pos=host.to_global(Vector3(.015,1.754,1.41))
	g.aim_rot=Vector3(-.083,host.rotation.y,0)
	g.aim_fov=42

func tick(g,dt):
	if g.seat!="frank" and gesture.time<0.:
		patrol.tick(g,self,dt)
		head.position=patrol.head_position()
		if patrol.drinking: return
	if gesture.time>=0.:
		gesture.tick(g,host,head,dt)
		return
	var t=g.clock
	var pitch=.012*sin(t*1.63)
	var tilt=.024*sin(t*1.2)
	var turn=-.14+.1*sin(t*.65)
	if g.seat=="frank":
		turn=-.14
		pitch+=.116
		if answered and !given: tilt-=.13
		if voice.playing:
			var beat=voice.get_playback_position()
			pitch+=.095*sin(beat*10.)*sin(PI*beat/voice.stream.get_length())
	head.rotation=Vector3(pitch,turn,tilt)

func input(g,event):
	if event is InputEventMouseMotion: g.hud.cursor=event.position
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		g.hud.click(event.position)
	if event is InputEventKey and event.pressed and !event.echo:
		if event.keycode in [KEY_ESCAPE,KEY_E,KEY_2]: action(g,"leave")
		elif event.keycode in [KEY_1,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			action(g,"frank_give" if answered else "frank_ask")

func action(g,id):
	if id=="leave":
		if gesture.time>=0. and gesture.time<gesture.CATCH: gesture.reset()
		g.choose_view("floor")
	elif given: return
	elif id=="frank_give" and answered:
		given=true
		gesture.start(g)
		g.hud.buttons.clear()
		g.hud.queue_redraw()
	elif id=="frank_ask" and !answered:
		answered=true
		voice.play()
		g.hud.queue_redraw()

func draw(h):
	if given:
		h.button(1190,733,190,44,"E    Leave","leave",false,true,h.PANEL,17)
		return
	h.plate(321,606,798,159)
	h.star(585,640,7,h.HONEY)
	h.star(855,640,7,h.HONEY)
	h.type_at(590,640,260,"F R A N K    /    H O S T",16,h.HONEY,h.bold)
	if answered:
		h.type_at(340,680,760,ANSWER,29,h.IVORY,h.serif)
		h.button(382,709,449,42,"1    Hand Frank a cigarette","frank_give",true,true,h.PANEL,18)
		h.button(847,709,211,42,"2    No, sorry","leave",false,true,h.PANEL,18)
	else:
		h.button(352,674,528,58,"1     "+QUESTION,"frank_ask",true,true,h.PANEL,21)
		h.button(895,674,193,58,"E    Leave","leave")
