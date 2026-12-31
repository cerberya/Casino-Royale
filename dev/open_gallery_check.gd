extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.enter_zone("foyer")
	g.walk=Vector3(0,1.72,19)
	for i in 100: g.slide_floor(Vector3.FORWARD*.1)
	print(g.zone,g.walk)
	assert(g.zone=="casino" and g.walk.z<9.1)
	for i in 100: g.slide_floor(Vector3.BACK*.1)
	print(g.zone,g.walk)
	assert(g.zone=="foyer" and g.walk.z>18.9)
	g.walk.x=3.25
	for i in 100: g.slide_floor(Vector3.FORWARD*.1)
	print(g.zone,g.walk)
	assert(g.walk.z>11.6 and g.walk.z<11.7)
	print("PASS")
	quit()
