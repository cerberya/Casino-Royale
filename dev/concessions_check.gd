extends SceneTree
const P=preload("res://scripts/gestures.gd")
var g
func _initialize(): run.call_deferred()
func tick(seconds):
	for j in ceili(seconds*60): g._process(1./60.)
func key(k,down=true):
	var e=InputEventKey.new()
	e.pressed=down
	e.keycode=k
	g._input(e)
func tap(k):
	key(k)
	key(k,false)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("cinema")
	var s=g.service
	var n=g.snacks
	g.walk=g.roots.cinema.to_global(n.AT+Vector3(0,1.72,1.73))
	g.yaw=g.roots.cinema.rotation.y
	tick(.65)
	assert(g.focus=="concessions")
	tap(KEY_E)
	tick(.62)
	assert(g.seat=="concessions")
	g.bank.balance=80
	tap(KEY_1)
	assert(!n.left[0] and g.bank.balance==80)
	g.bank.balance=20000
	s.restore(g,{"drink":"Whiskey","sips":2})
	tap(KEY_2)
	assert(g.bank.balance==20000 and s.index==0)
	s.clear()
	for k in [KEY_1,KEY_2,KEY_3]: 
		tap(k)
		tap(k)
	assert(g.bank.balance==19500 and n.left==[6,0,5] and s.index==5)
	tap(KEY_E)
	tick(.57)
	g.walk=g.roots.cinema.to_global(Vector3(1.64,1.72,5.12))
	g.yaw=g.roots.cinema.rotation.y
	tick(.1)
	tap(KEY_E)
	tick(.6)
	assert(g.seat=="film")
	for k in [KEY_1,KEY_3]:
		tap(k)
		tick(.42)
		assert(n.packet.visible and n.piece.visible)
		tick(.68)
		assert(!n.packet and n.active==-1)
	assert(n.left==[5,0,4])
	key(KEY_G)
	tick(.92)
	var fill=s.filled
	var tilt=s.holder.rotation.x
	for i in 265:
		tick(.016)
		assert(s.filled<fill and s.holder.rotation.x>=tilt-.0001)
		var pose=P.checked(P.sample(g))
		assert(pose[P.GLASS]==5 and pose[P.SIP] in [52,53])
		fill=s.filled
		tilt=s.holder.rotation.x
	tick(1.4)
	assert(!s.carrying() and !g.buzz.level)
	key(KEY_G,false)
	print("Concessions, duplicate and insufficient funds protection, eating, continuous soda and shared pose passed")
	tap(KEY_E)
	tick(.6)
	g.enter_zone("suite")
	s.restore(g,{"drink":"Martini","sips":4})
	key(KEY_G)
	tick(2.18)
	key(KEY_G,false)
	tick(1.4)
	assert(s.remaining==2 and s.filled==.5 and s.stage=="held" and g.buzz.level>.23 and g.buzz.level<.28)
	g.save_game()
	g.front_door()
	assert(n.left==[0,0,0])
	g.start_mode("continue")
	assert(n.left==[5,0,4] and s.remaining==2)
	s.clear()
	key(KEY_C)
	tick(1.02)
	var length=g.paper.scale.y
	for i in 342:
		tick(.016)
		assert(g.paper.scale.y<length and !g.breath)
		length=g.paper.scale.y
		assert(P.sample(g)[P.DRAW]==50)
	tick(1.98)
	assert(!g.lit and !g.cigarette.visible)
	key(KEY_C,false)
	tap(KEY_C)
	tick(1.72)
	assert(g.lit and !g.drags_used)
	key(KEY_C)
	tick(2.17)
	key(KEY_C,false)
	tick(1.08)
	assert(g.drags_used==2 and !g.drag_t)
	print("Save / restore, early release, intoxication, single continuous light and draw passed")
	quit()
