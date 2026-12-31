extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.set_process_input(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.intro=0
	g.fade=0
	g.hud.get_parent().visible=false
	for shot in [
		["arrival",0,7.2,0,.13],
		["promenade",-3.38,4.98,-.49,.074],
		["casino",-3.18,-4.45,0,.065],
		["boutique",3.67,-.35,-PI/2,.076],
		["concierge",4.21,4.8,-2.12,.041],
		["doors",1.95,-3.49,2.79,.12],
		["water",-.76,3.38,-.21,-.34],
		["ceiling",2.85,2.41,.84,.868],
		["lift",3.77,-4.03,-.91,.084]]:
		g.walk=g.roots.foyer.to_global(Vector3(shot[1],1.72,shot[2]))
		g.yaw=shot[3]
		g.pitch=shot[4]
		await g.shot("rotunda_"+shot[0],.22)
	g.queue_free()
	await process_frame
	await process_frame
	quit()
