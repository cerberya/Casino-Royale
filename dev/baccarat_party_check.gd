extends SceneTree
var g
var n
var started=Time.get_ticks_msec()
var step="launch"
func _initialize(): run.call_deferred()
func _process(_dt):
	if Time.get_ticks_msec()-started>35000:
		print("FAIL ",step," ",n.status," ",n.people.size())
		quit(1)
	return false

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	var i=int(OS.get_cmdline_user_args()[0])
	n=g.party
	n.loopback_test=true
	n.internet=false
	n.public_listing=false
	n.listed=false
	g.action("party")
	n.nickname="Guest"+str(i)
	if !i: g.action("host")
	else:
		n.address="127.0.0.1"
		g.action("join")
	step="connecting"
	while !n.online or n.people.size()!=5: await process_frame
	g.enter_zone("casino")
	var live=n.live
	g.bank.stake_idx=i
	step="seats"
	if i==4: await create_timer(1.53).timeout
	g.choose_view("baccarat")
	if i==4:
		while g.seat!="floor": await process_frame
		assert("occupied" in g.toast and g.bank.balance==20000)
		print("Fifth player blocked, no chips taken")
		await create_timer(3.).timeout
		g.front_door()
		quit()
		return
	while live.rows.size()!=4: await process_frame
	while g.transitioning: await process_frame
	var slot=live.rows[n.me].color
	var spot=g.four.chip(slot,i%3)
	var click=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=g.cam.unproject_position(g.bac_table.to_global(spot))
	g._input(click)
	await create_timer(2.25).timeout
	var colors=[]
	step="wagers"
	for row in live.rows.values():
		var j=int(row.name.right(1))
		assert(row.side==j%3 and row.amount==g.Bank.STAKES[j])
		assert(row.color not in colors and row.color<4)
		colors.append(row.color)
	assert(g.bac_pot.position.is_equal_approx(spot))
	# Stack heights vary by wager. Check the location of every remote bet.
	var stacks={}
	for marker in live.markers.get_children():
		var point=Vector2(marker.position.x,marker.position.z)
		stacks[point]=stacks.get(point,0)+1
	assert(stacks.size()==3)
	for id in live.rows:
		if id==n.me: continue
		var row=live.rows[id]
		var at=g.four.chip(row.color,row.side)
		assert(stacks.has(Vector2(at.x,at.z)))
	g.action("deal")
	step="round"
	while !live.running(): await process_frame
	while live.running(): await process_frame
	assert(g.four.dealt[0]==g.bank.player and g.four.dealt[1]==g.bank.dealer)
	assert(g.bac_cards.size() in [4,5,6] and g.bank.balance==20000+g.bank.profit)
	for row in live.rows.values(): assert(row.settled)
	print("Player ",i," saw ",g.four.dealt," net ",g.bank.profit," • four distinct wagers and seats passed")
	await create_timer(.88 if !i else .35).timeout
	g.front_door()
	quit()
