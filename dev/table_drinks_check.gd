extends SceneTree
var g
func _initialize():
	run.call_deferred()

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)

func animate(seconds):
	for i in ceili(seconds*60.): g._process(1./60.)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.start_mode("gambit")
	var s=g.service
	for seat in s.Rest.TABLES:
		g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
		g.choose_view(seat)
		animate(.65)
		for type in s.DRINKS:
			s.restore(g,{"drink":type,"sips":4})
			animate(.33)
			key(KEY_Q)
			animate(.58)
			assert(s.mat.visible and s.down and s.amount==1.)
			var offset=s.glass.global_position-s.mat.global_position
			assert(offset.distance_to(Vector3.UP*.009)<.002)
			assert(s.glass.global_basis.y.normalized().dot(Vector3.UP)>.999)
			assert(g.cam.is_position_in_frustum(s.mat.global_position))
			key(KEY_Q)
			animate(.57)
			assert(s.in_hand() and !s.mat.visible and is_equal_approx(s.filled,1.))
		key(KEY_Q)
		animate(.55)
		key(KEY_G)
		animate(1.8)
		assert(s.remaining==3 and s.in_hand() and is_equal_approx(s.filled,.75))
		key(KEY_Q)
		animate(.58)
		g.leave()
		animate(.68)
		assert(s.in_hand() and !s.mat.visible and s.remaining==3)
		print("GLASS PASSED ",seat)
	# Toggle while smoking, then check that lowering a glass leaves a normal grip.
	g.enter_zone("casino")
	g.choose_view("blackjack")
	animate(.65)
	key(KEY_C)
	animate(1.8)
	key(KEY_Z)
	animate(.15)
	assert(!g.bare_hand.visible and s.dual)
	key(KEY_C)
	animate(1.89)
	assert(g.drags_used==1 and !g.bare_hand.visible)
	key(KEY_Q)
	animate(.51)
	assert(g.bare_hand.visible and s.down)
	key(KEY_Q)
	animate(.54)
	key(KEY_Z)
	animate(.08)
	assert(!s.dual and g.bare_hand.visible and s.in_hand())
	assert(g.bank.balance==20000)
	print("TABLE DRINKS PASSED • 35 placements, pickups, sips, returns, grip toggles")
	quit()
