extends SceneTree
const ID="jNQXAC9IVRw"

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("cinema")
	var s=g.cinema.screening
	for url in [ID,"https://youtu.be/"+ID+"?si=123","youtube.com/watch?v="+ID+"&t=3","m.youtube.com/watch?list=2&v="+ID,"www.youtube.com/shorts/"+ID,"https://www.youtube-nocookie.com/embed/"+ID]:
		assert(s.parse_id(url)==ID)
	for url in ["","wrong","javascript:bad","https://other.example/?v="+ID,"https://youtube.com.bad/watch?v="+ID,"https://youtube.com/watch?v="+ID+";","https://youtube.com/embed/abcdefghij!"]:
		assert(s.parse_id(url)=="")
	for invalid in [null,{},[],["screening",1,"other",0,0,true,false],["screening",1,ID,-2,0,true,false],["screening",1,ID,100,NAN,true,false],["screening",1,ID,0,0,"yes",false]]:
		assert(!s.valid(invalid))
	var e=InputEventKey.new()
	e.keycode=KEY_U
	e.pressed=true
	g._input(e)
	assert(s.panel.open and s.panel.field.visible)
	s.panel.field.text="https://invalid/"
	s.panel.action(g,s,"load")
	assert(s.panel.notice!="" and s.video=="")
	s.panel.field.text=ID
	s.panel.action(g,s,"load")
	assert(!s.panel.open and !s.panel.field.visible and s.playing and s.video==ID)
	assert(s.valid(s.payload()))
	s.panel.action(g,s,"down")
	assert(s.local_volume==20)
	s.panel.action(g,s,"mute")
	assert(s.muted)
	s.change(g,ID,11.,true)
	g.pause_game(true)
	await process_frame
	g.pause_game(false)
	assert(s.position()>=11. and s.position()<11.2)
	s.duration=12.
	s.change(g,ID,11.,true)
	s.stamp-=2.
	s.step(g)
	assert(s.video=="" and !s.playing)
	g.front_door()
	assert(!s.player.socket and !s.panel.open)
	print("Screening links, input, private audio, network validation, pause and auto-return passed")
	quit()
