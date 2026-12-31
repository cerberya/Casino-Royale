extends SceneTree
## Exercise the same guest construction and pose packets used in a Party game.
const P = preload("res://scripts/gestures.gd")
var g
var actor
var net
var show_views: bool

func _initialize():
	run.call_deferred()

func picture(label):
	if not show_views:
		return
	await create_timer(.23).timeout
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://dev/player/game_"+label+".png")==OK)

func test_pose(data, pos):
	var packet = [g.zone,pos,PI,P.checked(data)]
	for frame in 18:
		actor.update_pose(g,net,2,packet,.016)
	assert(actor.visible)
	var sk = actor.avatar.skeleton
	for id in sk.get_bone_count():
		var t = sk.get_bone_global_pose(id)
		assert(t.is_finite() and absf(t.basis.determinant()-1.)<.001)
		var parent = sk.get_bone_parent(id)
		if parent>=0:
			var len = t.origin.distance_to(sk.get_bone_global_pose(parent).origin)
			assert(absf(len-sk.get_bone_rest(id).origin.length())<.001)

func discard(data, pos):
	var packet=data.duplicate()
	packet[P.LOOK+P.Look.HAIR]=3
	packet[P.LOOK+P.Look.BEARD]=5
	packet[P.LOOK+P.Look.HAIR_COLOR]=2
	packet[P.USED]=5
	var table=packet[P.SEAT]!=0
	for i in range(1,94):
		packet[P.TIME]=i
		actor.update_pose(g,net,2,[g.zone,pos,PI,P.checked(packet)],.0193 if table else .01)
		assert(actor.avatar.outfit.hair.visible and actor.avatar.outfit.beard.visible)
		if i==(63 if table else 29):
			assert(actor.cig.visible)
		if i==(76 if table else 62):
			if table: assert(!actor.cig.visible and actor.dish.spent.visible)
			else:
				var flight=actor.flick_time-actor.Flick.RELEASE
				var center=Vector3.BACK*.071
				var expected=actor.flick_launch*center+actor.flick_velocity*flight+Vector3.DOWN*4.905*flight*flight
				assert(actor.cig.visible and actor.cig.position.z>.64)
				assert((actor.cig.global_transform*center).distance_to(expected)<.001)
	test_pose(data,pos)
	assert(!actor.avatar.outfit.hair.visible)

func run():
	show_views=DisplayServer.get_name()!="headless"
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.playing_test=true
	g.save_path="res://dev/player/session.json"
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.walk=g.roots.foyer.to_global(Vector3(0,1.72,7.2))
	g.yaw=0.
	g.pitch=-.296
	g.intro=0.
	g.fade=0.
	net=g.party
	net.set_process(false)
	net.me=1
	net.people={1:"Host",2:"Oscar"}
	actor=net.avatar(2)
	await create_timer(.75).timeout
	for item in [["idle",2,0,0,0,-1,0,0],["watch",2,100,0,0,-1,0,0],
			["pocket",6,100,0,0,-1,0,0],["smoke",4,0,2,45,-1,0,0],
			["glass",1,0,0,0,3,0,0],["sip",1,0,0,0,3,50,0],
			["cards",5,0,0,0,-1,0,3],["flip",3,0,0,0,-1,0,4]]:
		var pos=g.walk+Vector3(0,0,-2.09 if item[0]=="idle" else -1.41)
		var data=[item[1],item[2],item[3],1,item[4],0,item[5],60,item[6],item[7],42 if item[7] else 0,0]
		test_pose(data,pos)
		await picture(item[0])
	discard(P.DEFAULT,g.walk+Vector3(0,0,-1.41))
	for i in 12:
		actor.update_pose(g,net,2,["foyer",g.walk+Vector3(.048*i,0,-2.09),PI,P.DEFAULT],.016)
	assert(actor.moving>.1)
	await picture("walk")
	actor.hide()
	g.service.restore(g,{"drink":"Martini","sips":4})
	await create_timer(.56).timeout
	assert(g.service.holder.visible and g.service.grips[g.service.index].visible)
	await picture("first_person")
	g.service.clear()
	for seat in ["holdem","blackjack","baccarat"]:
		g.enter_zone("bar" if seat=="holdem" else "casino")
		g.choose_view(seat)
		g.fade=0.
		net.owners=[1,0,0,0,2,0,0,0] if seat=="holdem" else []
		net.seated=0
		if seat=="holdem": g.poker.seating(net.owners,0)
		net.live.rows={2:{"color":2}}
		var pose=P.checked([2,0,0,0,0,0,-1,0,0,0,0,P.SEATS.find(seat)])
		net.positions[2]=[g.zone,g.walk,0.,pose]
		test_pose(pose,g.walk)
		assert(actor.seated)
		await create_timer(.7).timeout
		await picture(seat)
		discard(pose,g.walk)
		net.live.rows.clear()
		g.leave()
	actor.queue_free()
	g.enter_zone("coin")
	g.choose_view("pool0")
	await create_timer(.8).timeout
	var table=g.lounge.current
	g.set_process(false)
	table.pos[0]=Vector2(.38,0)
	table.balls[0].position=table.xyz(table.pos[0])
	table.show_cue(Vector2.RIGHT,.47,true,2)
	assert(table.bridge.visible and table.shooter.player.visible and not table.shooter.npc.visible)
	await picture("pool")
	for ball in [Vector2(-.58,0), Vector2(1.23,-.42), Vector2(-1.2,.55)]:
		table.pos[0]=ball
		table.balls[0].position=table.xyz(ball)
		for angle in 36:
			table.show_cue(Vector2.RIGHT.rotated(angle*TAU/36.),.6,true,2)
			var feet=table.base.to_local(table.shooter.player.global_position)
			assert(absf(feet.x)>1.78 or absf(feet.z)>1.10)
			if angle==0 and is_equal_approx(ball.x,-.58): await picture("close")
	table.show_cue(Vector2.RIGHT,.60)
	assert(table.shooter.npc.visible and not table.shooter.player.visible)
	assert(is_equal_approx(table.cue.scale.x,1.) and table.shooting_guest==0)
	table.cancel()
	print("Party avatar passed • idle, action props, walk, seated tables and pool")
	quit()
