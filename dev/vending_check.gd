extends SceneTree
var g
func _initialize():
	run.call_deferred()

func press(k,on=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=on
	g._input(e)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.start_mode("gambit")
	g.enter_zone("foyer")
	var v=g.vending
	v.path="res://dev/test-finishes.json"
	for j in 2:
		g.walk=g.roots.foyer.to_global(Vector3(-8.97,1.72,v.Z[j]))
		g.yaw=PI/2
		g.nearest()
		assert(g.focus==v.MACHINES[j])
		press(KEY_E)
		assert(v.opened)
		press(KEY_3)
		var before=g.bank.balance
		press(KEY_ENTER)
		assert(v.confirm and g.bank.balance==before)
		press(KEY_ESCAPE)
		assert(!v.confirm and g.bank.balance==before)
		press(KEY_ENTER)
		press(KEY_ENTER)
		assert(v.equipped[j]==2 and g.bank.balance==before-v.STOCK[j][2][6])
		press(KEY_1)
		press(KEY_ENTER)
		assert(v.equipped[j]==0)
		press(KEY_3)
		press(KEY_ENTER)
		assert(v.equipped[j]==2 and g.bank.balance==before-v.STOCK[j][2][6])
		press(KEY_E)
		g.transitioning=0.
		assert(!v.opened)
		press(KEY_TAB)
		press(KEY_1+j)
		assert(g.actions.prop.skin==2)
		press(KEY_ESCAPE)
	var copy=load("res://scripts/vending.gd").new()
	copy.path=v.path
	copy.restore()
	assert(copy.equipped==[2,2] and copy.owned==[[0,2],[0,2]])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(v.path))
	g.walk=g.roots.foyer.to_global(Vector3(-8.892,1.72,0))
	g.nearest()
	assert(g.focus=="restroom")
	press(KEY_E)
	assert(g.passage=="restroom")
	g.stage_tick(.51)
	assert(g.zone=="restroom")
	g.pitch=-.888
	g.walk=g.roots.restroom.to_global(Vector3(0,1.72,-2.73))
	press(KEY_P)
	for frame in 32: g._process(.02)
	assert(g.stream.running and g.stream.root.visible)
	print("Impact ",g.stream.impact-g.roots.restroom.global_position)
	assert(absf(g.stream.impact.y-.688)<.001)
	press(KEY_P,false)
	assert(!g.stream.running and !g.stream.root.visible)
	g.walk=g.roots.restroom.to_global(Vector3(0,1.72,2.38))
	g.yaw=PI
	g.nearest()
	assert(g.focus=="foyer")
	press(KEY_E)
	g.stage_tick(.51)
	assert(g.zone=="foyer")
	press(KEY_P)
	g._process(.02)
	assert(g.stream.running)
	g.pause_game(true)
	assert(!g.stream.running)
	print("VENDING AND RESTROOM PASSED")
	quit()
