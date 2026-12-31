extends SceneTree
var g
var net
var host
var status="start"
var seen={}
var start
var result
const Pose=preload("res://scripts/gestures.gd")

func _initialize():
	host=OS.get_cmdline_user_args().has("host")
	start=Time.get_ticks_msec()
	run.call_deferred()

func _process(_dt):
	if Time.get_ticks_msec()-start>60000:
		print("FAIL ",status," ",seen," ",net.status)
		quit(1)
	if net and net.online and net.visitors:
		var other=net.visitors.values()[0]
		if !other.visible: return false
		if other.stream.running and other.stream.root.visible: seen.flow=true
		if other.active in [1,2] and other.props and other.props.skin==3: seen["finish"+str(other.active)]=true
		if other.worn==32: seen.leather=true
		if other.worn==55 and other.checking>.85 and other.watch.cover.rotation.y>1.7: seen.pocket=true
		if other.briar and other.briar.root.visible and other.briar.coals.visible:
			seen.briar=true
			if other.matchstick and other.matchstick.fire.is_visible_in_tree(): seen.strike=true
		if other.cig.visible and other.draw>.8 and other.pose[Pose.USED]>0: seen.smoke=true
		if other.cig.visible and other.flick_time>.47 and other.cig.position.z>.64: seen.flick=true
		if other.dish and other.dish.visible and other.seated:
			if other.cig.visible and other.last_tap and other.dish.flakes[0].visible: seen.ash=true
			if other.dish.spent.visible and !other.cig.visible: seen.stub=true
		if other.pose[Pose.BUZZ]>0: seen.buzz=true
		if other.drink==4 and other.sip>.83 and other.glass and other.glass.visible: seen.glass=true
		if other.active and other.props and other.props.root.visible:
			seen[other.active]=true
			if other.active in [4,5]: result=other.active
		if other.seated and other.checking>.75: seen.seated=true
	return false

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	if k==KEY_P: return
	e.pressed=false
	g._input(e)

func wheel(n):
	key(KEY_TAB)
	assert(g.actions.wheel)
	key(KEY_0 if n==0 else KEY_1+n-1)
	assert(!g.actions.wheel)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-gestures.json"
	if net.internet:
		net.relay.domain=net.relay.DEFAULT_DOMAIN if OS.get_cmdline_user_args().has("remote") else net.relay.LOCAL
	net.public_listing=false
	net.listed=false
	g.action("party")
	net.nickname="Oscar" if host else "Violet"
	status="connect"
	if host:
		g.action("host")
		while !net.online: await process_frame
		var f=FileAccess.open(path,FileAccess.WRITE)
		f.store_string(net.code if net.internet else "127.0.0.1")
		f.close()
	else:
		while !FileAccess.file_exists(path): await create_timer(.15).timeout
		var invite=FileAccess.get_file_as_string(path)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if net.internet: net.code=invite
		else: net.address=invite
		g.action("join")
	while !net.online or net.people.size()!=2: await process_frame
	g.enter_zone("foyer")
	status="suite"
	var peer=net.people.keys().filter(func(i): return i!=net.me)[0]
	# Take the lift through its actual interaction prompt.
	g.walk=g.roots.foyer.to_global(Vector3(7.4,1.72,-6.39))
	g.yaw=-PI/4
	g.nearest()
	assert(g.focus=="suite")
	key(KEY_E)
	assert(g.seat=="lift")
	key(KEY_3)
	while g.zone!="suite" or !net.visitors.has(peer) or !net.visitors[peer].visible: await process_frame
	var visitor=net.visitors[peer]
	assert(visitor.position.distance_to(Vector3(g.walk.x,0,g.walk.z))>1.)
	var origin=g.walk
	g.walk=g.roots.suite.to_global(Vector3(-8.93,1.72,4.42 if host else 5.48))
	g.yaw=PI/2
	g.nearest()
	assert(g.focus=="mirror")
	key(KEY_E)
	assert(g.dressing.opened)
	var a=[71,60,5,64,3,7,2,1,4,2,3,2,1,1]
	var b=[19,33,3,35,2,2,6,3,1,5,5,1,6,1]
	g.dressing.draft=a if host else b
	key(KEY_E)
	while visitor.avatar.appearance!=(b if host else a) or !visitor.visible: await process_frame
	assert(g.dressing.saved==(a if host else b))
	assert(visitor.avatar.complexion!=g.dressing.player.avatar.complexion)
	assert(visitor.avatar.outfit.jacket.mesh!=g.dressing.player.avatar.outfit.jacket.mesh)
	assert(visitor.avatar.outfit.hat.mesh!=g.dressing.player.avatar.outfit.hat.mesh)
	assert(visitor.avatar.outfit.hair.mesh!=g.dressing.player.avatar.outfit.hair.mesh)
	assert(visitor.avatar.outfit.beard.mesh!=g.dressing.player.avatar.outfit.beard.mesh)
	assert(visitor.avatar.outfit.beard.material_override!=g.dressing.player.avatar.outfit.beard.material_override)
	while visitor.shades.active or g.dressing.motion.active: await process_frame
	assert(visitor.avatar.outfit.shades.visible and visitor.avatar.outfit.shades.mesh!=g.dressing.player.avatar.outfit.shades.mesh)
	wheel(0)
	while !visitor.shades.carried.visible: await process_frame
	assert(visitor.shades.active and !visitor.shades.putting_on and !visitor.avatar.outfit.shades.visible)
	while visitor.shades.active or g.dressing.motion.active: await process_frame
	assert(!visitor.avatar.outfit.shades.visible and !visitor.shades.carried.visible)
	wheel(0)
	while !visitor.shades.carried.visible: await process_frame
	assert(visitor.shades.putting_on and !visitor.avatar.outfit.shades.visible)
	while visitor.shades.active or g.dressing.motion.active: await process_frame
	assert(visitor.avatar.outfit.shades.visible and !visitor.shades.carried.visible)
	print("PARTY DRESSING PASSED ",net.me)
	g.walk=origin
	await create_timer(.45).timeout
	status="patio"
	g.walk=g.roots.suite.to_global(Vector3(1. if host else -1.,1.72,-5.8))
	while visitor.position.z> -5.4 or !visitor.visible: await process_frame
	await create_timer(.55).timeout
	if host:
		g.enter_zone("foyer")
		await create_timer(1.06).timeout
		g.enter_zone("suite")
	else:
		while visitor.visible: await process_frame
		assert(g.zone=="suite")
	while !visitor.visible: await process_frame
	print("SHARED SUITE PASSED ",net.me," arrival, patio, exit, reunion")
	await create_timer(.4).timeout
	g.enter_zone("foyer")
	g.walk.x+=1 if host else -1
	status="watch"
	g.enter_zone("chronos" if host else "foyer")
	g.walk=g.roots.foyer.to_global(Vector3(12.4 if host else 9.5,1.72,0))
	g.watches.worn=32
	g.fit_watch(g.cam,32)
	while !seen.has("leather"): await process_frame
	await create_timer(.42).timeout
	g.enter_zone("chronos")
	g.walk.z+=1 if host else -1
	g.watches.worn=55
	g.fit_watch(g.cam,55)
	wheel(4)
	await create_timer(1.56).timeout
	key(KEY_T)
	await create_timer(.96).timeout
	g.vending.equipped=[3,3]
	status="pack"
	wheel(2)
	await create_timer(2.65).timeout
	assert(g.cigarette.visible and !g.lit)
	key(KEY_C)
	await create_timer(1.77).timeout
	wheel(6)
	await create_timer(1.77).timeout
	assert(g.drags_used==1)
	key(KEY_X)
	await create_timer(1.03).timeout
	assert(seen.has("flick"))
	status="pipe"
	g.using_pipe=true
	key(KEY_C)
	await create_timer(1.97).timeout
	key(KEY_X)
	g.using_pipe=false
	status="cocktail"
	g.service.restore(g,{"drink":"Champagne","sips":4})
	wheel(5)
	await create_timer(1.85).timeout
	assert(g.service.remaining==3)
	g.club.midway.won=true
	for n in [1,3,7,8,9]:
		status="prop "+str(n)
		wheel(n)
		var kind=g.actions.active
		assert(kind>0)
		if n==7: print("Coin sent ",kind)
		while g.actions.active: await process_frame
		await create_timer(.22).timeout
	print("Saw remote coin ",result," and actions ",seen)
	assert(seen.has("briar") and seen.has("strike"))
	assert(seen.has("buzz") and seen.has("pocket") and seen.has("smoke") and seen.has("glass") and seen.has(1) and seen.has(2) and seen.has(3) and seen.has(6) and seen.has(7) and result in [4,5])
	assert(g.bank.balance==20000)
	status="restroom"
	g.enter_zone("restroom")
	g.walk.x+=1 if host else -1
	key(KEY_P)
	while !seen.has("flow"): await process_frame
	await create_timer(.68).timeout
	assert(seen.has("finish1") and seen.has("finish2"))
	status="holdem"
	g.enter_zone("bar")
	g.choose_view("holdem")
	while net.owners.count(0)!=6: await process_frame
	await create_timer(.72).timeout
	key(KEY_T)
	await create_timer(1.66).timeout
	assert(seen.has("seated"))
	key(KEY_T)
	await create_timer(1.).timeout
	status="ashtray"
	key(KEY_C)
	await create_timer(1.87).timeout
	key(KEY_A)
	await create_timer(1.45).timeout
	key(KEY_X)
	await create_timer(2.22).timeout
	assert(seen.has("ash") and seen.has("stub"))
	print("PARTY ASHTRAY PASSED ",net.me)
	print("GESTURES PASSED ",net.me)
	if host: await create_timer(.75).timeout
	g.front_door()
	quit()
