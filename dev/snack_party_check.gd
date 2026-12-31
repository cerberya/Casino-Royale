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
	if Time.get_ticks_msec()-start>42500:
		print("FAIL ",status," ",seen," ",net.status," ",g.snacks.share.token," ",g.snacks.active," ",g.snacks.share.other)
		quit(1)
	if net and net.online and net.visitors:
		var actor=net.visitors.values()[0]
		if actor.visible and actor.active==2 and actor.props and actor.props.is_case() and actor.props.lid.rotation.y< -2.6:
			assert(actor.props.skin==(5 if host else 7))
			if actor.cig.visible and !actor.props.loose.visible: seen["case"]=true
		if actor.visible and actor.food:
			if actor.morsel and actor.morsel.visible: seen[actor.food]=true
			if actor.food in [3,4] and actor.packet and actor.packet.visible:
				seen.offer=true
			if actor.glass: assert(!actor.glass.visible)
	return false

func key(k):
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
	net=g.party
	net.loopback_test=true
	net.internet=OS.get_cmdline_user_args().has("online")
	var path="res://dev/session-snacks.json"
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
	g.enter_zone("cinema")
	var n=g.snacks
	var share=n.share
	g.choose_view("concessions")
	await create_timer(.66).timeout
	for k in [KEY_1,KEY_2,KEY_3]: key(k)
	g.leave()
	var peer=net.people.keys().filter(func(i): return i!=net.me)[0]
	var aisle=50 if OS.get_cmdline_user_args().has("balcony") else 20
	g.walk=g.cinema.seats[aisle if host else aisle+2]+g.roots.cinema.basis*Vector3(0,1.72,.8)
	g.choose_view("film")
	await create_timer(1.).timeout
	assert(!share.neighbour(g))
	key(KEY_Y)
	assert(!share.token and n.left[0]==6)
	g.walk=g.cinema.seats[aisle if host else aisle+1]+g.roots.cinema.basis*Vector3(0,1.72,.8)
	g.choose_view("film")
	status="side by side"
	while share.neighbour(g)!=peer or g.transitioning: await process_frame
	await create_timer(.27).timeout
	status="popcorn"
	key(KEY_1)
	while !seen.has(1) or n.active>=0: await process_frame
	status="candy"
	key(KEY_3)
	while !seen.has(2) or n.active>=0: await process_frame
	assert(n.left==[5,0,4])
	print("Both snack animations passed from ",net.me)
	status="cancel"
	if host:
		await create_timer(.38).timeout
		key(KEY_Y)
		while !share.token: await process_frame
		await create_timer(.88).timeout
		key(KEY_Y)
	else:
		while !share.token: await process_frame
	while share.token: await process_frame
	assert(n.left==[5,0,4])
	for sender in [true,false]:
		status="offering" if sender==host else "taking"
		if host==sender:
			await create_timer(.65).timeout
			key(KEY_Y)
			while !share.token: await process_frame
			assert(n.active in [3,4])
		else:
			while !share.token: await process_frame
			await create_timer(.61).timeout
			assert(seen.has("offer"))
			key(KEY_Y)
			key(KEY_Y)
		while share.token: await process_frame
		if host==sender:
			while !seen.has(5) and !seen.has(6): await process_frame
			assert(n.left[0]==4)
		else:
			assert(n.active in [5,6])
			while n.active>=0: await process_frame
			assert(n.left[0]==(5 if sender else 4))
		await create_timer(.69).timeout
	assert(n.left==[4,0,4] and g.bank.balance==19500 and g.service.remaining==4)
	print("SHARING PASSED • neighbours, cancel, both directions, single charge ",net.me)
	status="stand up"
	if host:
		await create_timer(.85).timeout
		key(KEY_Y)
		while !share.token: await process_frame
	else:
		while !share.token: await process_frame
		key(KEY_E)
	while share.token: await process_frame
	assert(n.left[0]==4)
	print("Standing cancels without charge")
	if host: key(KEY_E)
	await create_timer(.84).timeout
	status="metal cases"
	g.vending.equipped[1]=7 if host else 5
	key(KEY_TAB)
	key(KEY_2)
	while !seen.has("case"): await process_frame
	while g.actions.active: await process_frame
	assert(g.cigarette.visible and !g.lit)
	print("Party metal case and extraction passed")
	if host: await create_timer(.5).timeout
	g.front_door()
	quit()
