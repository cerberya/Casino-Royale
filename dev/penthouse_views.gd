extends SceneTree

# Consistent eye-level views for checking the suite in the actual game renderer.
func _initialize():
	run.call_deferred()

func run():
	var game=load("res://casino.tscn").instantiate()
	root.add_child(game)
	game.playing_test=true
	game.set_process(false)
	game.start_mode("gambit")
	game.enter_zone("suite")
	game.hud.get_parent().visible=false
	var camera=Camera3D.new()
	game.add_child(camera)
	camera.current=true
	camera.fov=62
	var suite=game.roots.suite
	var prefix="penthouse_"
	for view in [
		["arrival",Vector3(0,1.72,5.6),Vector3(0,1.37,-3)],
		["bed",Vector3(.37,1.72,2.42),Vector3(-5.2,1.42,1.05)],
		["salon",Vector3(-.91,1.72,3.04),Vector3(5.09,1.48,1.0)],
		["terrace",Vector3(1.89,1.72,-5.86),Vector3(-.54,1.48,2.55)],
		["telephone",Vector3(-2.99,1.72,3.13),Vector3(-4.754,1.1,3.07)],
		["cart",Vector3(2.57,1.72,.65),Vector3(2.57,1.21,-1.45)],
		["chaise",Vector3(2.41,1.72,-5.72),Vector3(4.72,.66,-4.935)],
		["patio",Vector3(-.45,1.72,-2.82),Vector3(-1.1,1.15,-7)],
		["lounge",Vector3(2.53,1.72,4.76),Vector3(-3.25,1.57,-.52)]]:
		camera.global_position=suite.to_global(view[1])
		camera.look_at(suite.to_global(view[2]))
		await game.shot(prefix+view[0],.32)
	game.queue_free()
	await process_frame
	await process_frame
	quit()
