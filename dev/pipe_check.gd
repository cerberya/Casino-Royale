extends SceneTree
const P=preload("res://scripts/gestures.gd")
var g
func _initialize(): run.call_deferred()
func step(n):
	for j in n: g._process(1./60.)
func tap(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	e.pressed=false
	g._input(e)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	var v=g.vending
	v.path="res://dev/test-briar.json"
	var net=g.party
	net.people={2:"Guest"}
	var actor=net.avatar(2)
	g.choose_view("cartons")
	step(37)
	tap(KEY_9)
	assert(v.index==8 and !v.preview.is_case())
	var before=g.bank.balance
	tap(KEY_ENTER)
	assert(v.confirm and g.bank.balance==before)
	tap(KEY_ENTER)
	assert(g.using_pipe and g.bank.balance==before-4000)
	var copy=load("res://scripts/vending.gd").new()
	copy.path=v.path
	copy.restore()
	assert(copy.equipped[1]==8 and 8 in copy.owned[1])
	tap(KEY_E)
	step(37)
	tap(KEY_TAB)
	tap(KEY_2)
	step(39)
	assert(g.cigarette.visible and !g.bare_hand.visible and !g.lit)
	assert(P.checked(P.sample(g))[P.CIG]==3)
	tap(KEY_C)
	step(36)
	assert(g.lit and g.briar.coals.visible and g.pipe_light.fire.visible)
	step(32)
	assert(!g.pipe_light.fire.visible and g.pipe_light.charred.visible)
	step(36)
	assert(!g.pipe_light.root.visible)
	for j in 5:
		tap(KEY_C)
		step(40)
		var style=P.checked(P.sample(g))
		assert(style[P.CIG]==4 and style[P.USED]==j+1)
		actor.update_pose(g,net,2,["foyer",g.walk+Vector3.FORWARD*1.7,PI,style],.15)
		assert(actor.briar.root.visible and !actor.cig.visible and actor.briar.coals.visible)
		step(60)
	assert(!g.briar.coals.visible)
	tap(KEY_C)
	assert(g.drag_t==0.)
	tap(KEY_X)
	assert(!g.cigarette.visible and g.using_pipe)
	g.take_drag()
	for j in 510: g.smoke_tick(1./60.,g.cam,g.clock,false,null,true)
	assert(g.drags_used==5 and !g.drag_t)
	g.choose_view("cartons")
	step(37)
	tap(KEY_1)
	tap(KEY_ENTER)
	assert(!g.using_pipe and !g.cigarette.visible and g.cigarette.get_node("Cigarette axis").visible)
	tap(KEY_9)
	tap(KEY_ENTER)
	assert(g.using_pipe and g.bank.balance==before-4000)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(v.path))
	print("PIPE PASSED • purchase, persistence, pocket, light, Party, tap, hold, empty and re-equip")
	quit()
