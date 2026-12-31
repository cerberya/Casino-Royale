extends "res://dev/level_check.gd"
const Pose=preload("res://scripts/gestures.gd")

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.using_pipe=false
	var f=g.flick
	var rest=g.smoking_sleeve.transform
	for seat in g.service.Rest.TABLES:
		g.enter_zone("bar" if seat=="holdem" else ("coin" if seat.begins_with("pool") else "casino"))
		g.choose_view(seat)
		tick(.63)
		var dish=f.trays[seat]
		var center=dish.global_position+Vector3.UP*.034
		assert(dish.is_visible_in_tree() and g.cam.is_position_in_frustum(center))
		assert(center.distance_to(g.service.Rest.point(g,seat))>.2)
		tap(KEY_C)
		tick(1.78)
		tap(KEY_C)
		tick(1.8)
		var paper=g.paper.scale.y
		var ash=g.ash.scale.y
		var stake=g.bank.chips.duplicate(true)
		click(g.cam.unproject_position(center))
		tick(.59)
		assert(g.bank.chips==stake and f.tapping and f.tray==dish and dish.flakes[0].visible)
		if seat.begins_with("pool"): assert(!g.lounge.current.aiming)
		var sample=Pose.checked(Pose.sample(g))
		assert(sample[Pose.CIG]==2 and sample[Pose.TIME]>35)
		tick(.84)
		assert(g.lit and g.drags_used==1 and is_equal_approx(g.paper.scale.y,paper))
		assert(!f.pivot and g.ash.scale.y<ash and !dish.spent.visible)
		assert(g.smoking_sleeve.transform.is_equal_approx(rest))
		tap(KEY_A)
		tick(.51)
		assert(f.tapping and dish.flakes[1].visible)
		if seat=="blackjack":
			tap(KEY_X)
			assert(!f.tapping and f.elapsed>.5)
		else:
			tick(.95)
			for i in 4:
				tap(KEY_C)
				tick(1.82)
			assert(g.drags_used==5)
			tap(KEY_X)
		assert(!g.lit and f.tray==dish)
		tick(1.15-f.elapsed)
		var tip=f.butt.to_global(Vector3.UP*(f.end_y+.004))
		assert(tip.distance_to(dish.to_global(dish.tip))<.003)
		assert(f.ember.emission_energy_multiplier<.2 and !f.butt.top_level)
		tick(.36)
		assert(dish.spent.visible and !f.butt.visible)
		for x in [0.,.048]:
			var end=dish.spent.transform*(Vector3.RIGHT*x)
			assert(Vector2(end.x,end.z).length()<.076 and end.y>dish.BED)
		tick(.61)
		assert(!f.pivot and g.smoking_sleeve.transform.is_equal_approx(rest))
		assert(g.bare_hand.get_parent()==g.cigarette and g.bank.balance==20000)
		print("ASHTRAY PASSED ",seat)
		g.leave()
		tick(.71)
	g.enter_zone("casino")
	g.choose_view("blackjack")
	tick(.7)
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.service.dual=true
	key(KEY_C,true)
	for i in 620:
		tick(1./60.)
		if f.tray: break
	key(KEY_C,false)
	assert(f.used==5 and f.tray and !f.tapping)
	tick(.7)
	assert(!g.service.holder.visible)
	tick(1.6)
	assert(g.service.holder.visible and g.service.remaining==4)
	tap(KEY_C)
	tick(1.9)
	tap(KEY_A)
	tick(.5)
	g.leave()
	tick(.7)
	assert(!f.tray and g.lit and g.cigarette.get_node("Cigarette axis").visible)
	tap(KEY_X)
	tick(.53)
	assert(f.butt.top_level and !f.tray)
	print("Held finish, combined grip, interruption and return to floor passed")
	quit()
