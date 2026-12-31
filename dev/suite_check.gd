extends SceneTree
var g
func _initialize():
	run.call_deferred()

func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._input(e)
	e.pressed=false
	g._input(e)

func advance(seconds):
	for frame in ceili(seconds*60):
		g._process(1./60.)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.save_path="res://dev/test-cart-%d.json"%OS.get_process_id()
	g.start_mode("gambit")
	g.enter_zone("suite")
	g.walk=g.roots.suite.to_global(Vector3(2.57,1.72,.71))
	g.nearest()
	assert(g.focus=="cart")
	key(KEY_E)
	assert(g.seat=="cart")
	advance(.65)
	key(KEY_1)
	assert(g.seat=="floor" and g.service.carrying() and g.service.index==4)
	advance(.63)
	assert(g.buzz.level==0 and g.service.remaining==4)
	key(KEY_G)
	advance(1.85)
	assert(g.buzz.level>.08 and g.service.remaining==3 and g.buzz.level<.11)
	assert(absf(g.cam.rotation.z)>0 and absf(g.cam.h_offset)>0)
	g.save_game()
	var level=g.buzz.level
	g.front_door()
	assert(g.buzz.level==0.)
	g.start_mode("continue")
	assert(is_equal_approx(g.buzz.level,level) and g.service.remaining==3 and g.service.index==4)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.walk=g.roots.suite.to_global(Vector3(2.57,1.72,.45))
	g.nearest()
	key(KEY_E)
	advance(.6)
	key(KEY_2)
	advance(.62)
	assert(g.service.index==0)
	g.enter_zone("casino")
	g.choose_view("blackjack")
	advance(.62)
	for j in 4:
		key(KEY_G)
		advance(1.8)
	assert(!g.service.carrying() and g.buzz.level>.52 and g.bank.balance==20000)
	g.pause_game(true)
	g.action("effects")
	assert(!g.buzz.enabled and g.cam.h_offset==0 and g.cam.rotation.z==0.)
	g.action("effects")
	g.pause_game(false)
	for i in 10: g.buzz.consume(i%5)
	assert(g.buzz.level==1.)
	for i in 180: g.buzz.tick(g,1.)
	assert(g.buzz.level==0. and g.buzz.visible_level==0. and g.cam.rotation.z==0.)
	print("SUITE PASSED • cart, carry, sips, strength, save, restore, accessibility, cap and recovery")
	quit()
