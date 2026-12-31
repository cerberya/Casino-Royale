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
	v.path="res://dev/test-cases.json"
	var net=g.party
	net.people={2:"Guest"}
	var actor=net.avatar(2)
	for j in [5,6,7]:
		g.choose_view("cartons")
		step(37)
		tap(KEY_1+j)
		assert(v.index==j and v.preview.is_case())
		var cost=v.STOCK[1][j][6]
		var old=g.bank.balance
		tap(KEY_ENTER)
		assert(v.confirm and old==g.bank.balance)
		tap(KEY_ENTER)
		assert(v.equipped[1]==j and g.bank.balance==old-cost)
		tap(KEY_E)
		step(36)
		tap(KEY_TAB)
		tap(KEY_2)
		var prop=g.actions.prop
		assert(prop.is_case() and prop.skin==j)
		step(78)
		assert(prop.lid.rotation.y< -2.85 and prop.loose.visible and prop.loose.position.y>.03)
		var style=P.checked(P.sample(g))
		assert(style[P.SKIN]==j)
		actor.update_pose(g,net,2,["foyer",g.walk+Vector3.FORWARD*1.7,PI,style],.15)
		assert(actor.props.skin==j and actor.props.lid.rotation.y< -2.85)
		step(44)
		assert(!prop.loose.visible and g.actions.pickup and g.cigarette.visible)
		step(63)
		assert(!g.actions.active and !g.lit and g.cigarette.visible and is_zero_approx(prop.lid.rotation.y))
		tap(KEY_C)
		step(102)
		assert(g.lit and !g.drags_used)
		tap(KEY_X)
	var copy=load("res://scripts/vending.gd").new()
	copy.path=v.path
	copy.restore()
	copy.owned[1].sort()
	assert(copy.equipped==[0,7] and copy.owned[1]==[0,5,6,7])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(v.path))
	tap(KEY_TAB)
	tap(KEY_2)
	step(94)
	tap(KEY_ESCAPE)
	assert(!g.cigarette.visible and !g.actions.active)
	print("CASES PASSED • purchases, opening, extraction, Party poses, lighting, saving and cancel")
	quit()
