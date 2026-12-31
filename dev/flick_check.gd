extends "res://dev/level_check.gd"
const Pose=preload("res://scripts/gestures.gd")

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("casino")
	g.using_pipe=false
	var f=g.flick
	tap(KEY_C)
	tick(1.8)
	tap(KEY_C)
	tick(.7)
	var length=g.burn_end.position.y
	assert(length<g.FILTER_END+g.PAPER_LENGTH and g.drag_t>0.)
	tap(KEY_X)
	assert(f.pivot and !g.lit and !g.cigarette.visible and !g.drag_t)
	assert(is_equal_approx(length,f.butt.get_node("Ember and ash").position.y))
	assert(is_equal_approx(g.paper.scale.y,g.PAPER_LENGTH))
	tick(.28)
	assert(!f.butt.top_level and g.bare_hand.is_visible_in_tree())
	tap(KEY_X)
	tick(.16)
	assert(f.butt.top_level and f.ember!=g.coal)
	var world=f.butt.global_transform
	g.cam.rotate_y(.6)
	assert(f.butt.global_transform.is_equal_approx(world))
	var sample=Pose.checked(Pose.sample(g))
	assert(sample[Pose.TIME]>=43 and sample[Pose.USED]==1 and !sample[Pose.CIG])
	tick(.15)
	assert(f.butt.global_position.distance_to(world.origin)>.11 and f.ember.emission_energy_multiplier==0.)
	tick(.5)
	assert(!f.pivot and g.bare_hand.get_parent()==g.cigarette)
	assert(!Pose.sample(g)[Pose.TIME])
	# Hold to the end, then check the auto-discard uses the shortest paper.
	key(KEY_C,true)
	for frame in 600:
		tick(1./60.)
		if f.pivot: break
	key(KEY_C,false)
	assert(f.pivot and f.used==5 and !g.cigarette.visible)
	assert(is_equal_approx(f.butt.get_node("Ember and ash").position.y,g.FILTER_END+g.STUB_LENGTH))
	tap(KEY_C)
	assert(!f.pivot and g.cigarette.visible)
	g.service.restore(g,{"drink":"Whiskey","sips":4})
	g.service.dual=true
	tick(2.1)
	assert(!g.bare_hand.visible)
	g.action("out")
	tick(.31)
	assert(!g.service.holder.visible and f.pivot and g.bare_hand.is_visible_in_tree())
	tick(.85)
	assert(g.service.holder.visible and g.service.remaining==4 and !f.pivot)
	g.cigarette.show()
	g.put_out()
	assert(f.pivot and !f.butt.get_node("Ember and ash").visible)
	g.enter_zone("foyer")
	assert(!f.pivot)
	g.using_pipe=true
	tap(KEY_C)
	tick(2.)
	tap(KEY_X)
	assert(!f.pivot and !g.cigarette.visible)
	print("FLICK PASSED • mid-draw length, camera, gesture, held finish, relight, glass, unlit, travel and pipe")
	quit()
