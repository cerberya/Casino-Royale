extends "res://dev/level_check.gd"
var hall
var c

func here():
	return hall.to_local(g.walk)

func place(x,z,angle=0.,height=0.):
	g.walk=hall.to_global(Vector3(x,1.72+height,z))
	g.yaw=hall.rotation.y+angle
	tick(.06)

func travel_to(x,z):
	var goal=Vector2(x,z)
	var delta=goal-Vector2(here().x,here().z)
	g.yaw=hall.rotation.y+atan2(-delta.x,-delta.y)
	key(KEY_W,true)
	for frame in ceili(delta.length()/2.72*60):
		var before=g.walk
		tick(.016)
		assert(!g.fade and !g.passage and !g.transitioning and g.seat=="floor" and g.screen=="play")
		assert(g.walk.distance_to(before)<.082,"Jump at "+str(here()))
	key(KEY_W,false)
	tick(.04)
	assert(Vector2(here().x,here().z).distance_to(goal)<.095,"Blocked at "+str(here())+" heading to "+str(goal))

func mall():
	var gallery=c.palace.shops
	assert(gallery.wings.visible and gallery.units.size()==12 and gallery.seats.size()==12)
	for s in [-1,1]:
		travel_to(16.*s,21.23)
		travel_to(16.*s,18.1)
		for bay in 3:
			var x=(16.+10.*bay)*s
			if bay>0: travel_to(x,18.1)
			# Start at the back wall, cross the public walk and enter the opposite shop.
			travel_to(x,6.54)
			travel_to(x,37.27)
			assert(absf(here().y-1.72)<.005)
			g.party.people[22]="Visitor"
			g.party.track(22,"cinema",g.walk,g.yaw,g.party.Pose.sample(g))
			assert(g.party.positions[22][1]==g.walk)
			g.party.people.erase(22)
			g.party.positions.erase(22)
			travel_to(x,18.1)
		travel_to(39.8*s,18.1)
		travel_to(39.8*s,25.8)
		travel_to(21.*s,25.8)
		travel_to(21.*s,24.93)
		assert(g.focus=="sofa")
		tap(KEY_E)
		tick(.61)
		assert(g.seat=="sofa" and absf(here().x-21.*s)<.1)
		assert(absf(hall.to_local(g.cam.position).z-23.45)<.13)
		tap(KEY_E)
		tick(.61)
		travel_to(21.*s,25.8)
		travel_to(0.,25.8)
		travel_to(0.,21.23)
	# The glazing blocks passage both ways. The two units have a solid shared wall.
	for s in [-1,1]:
		place(19.*s,16.5)
		walk(1.)
		assert(here().z>15.1)
		place(19.*s,12.,PI)
		walk(1.6)
		assert(here().z<14.3)
		place(19.*s,10.,-s*PI/2)
		walk(1.6)
		assert(absf(here().x)<20.58)
	place(0.,21.23)
	print("MALL PASSED • every shop accessible, six crossings, two seating islands, glazing, partitions and guest bounds")

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	hall=g.roots.cinema
	c=g.cinema
	g.walk=g.roots.foyer.to_global(Vector3(-6.21,1.72,5.21))
	travel_to(0,26.)
	assert(g.zone=="cinema" and absf(here().y-1.72)<.01 and !c.palace.ticket)
	travel_to(0,9.61)
	assert(g.focus=="stalls_door")
	walk(.65)
	assert(absf(here().z-8.46)<.02)
	tap(KEY_E)
	tick(.72)
	travel_to(0,5.13)
	tick(.8)
	assert(c.dim.ambient_light_energy<.1)
	travel_to(0,6.75)
	assert(g.focus=="stalls_door")
	tap(KEY_E)
	tick(.72)
	travel_to(0,18.69)
	travel_to(5.73,18.69)
	travel_to(5.73,16.69)
	assert(g.focus=="poster_1")
	for i in c.archive.TITLES.size():
		tap(KEY_E)
		tick(.03)
		assert(c.archive.order[1]==(i+11)%12)
	travel_to(5.73,18.69)
	travel_to(-5.73,18.69)
	travel_to(-5.73,16.69)
	assert(g.focus=="poster_3")
	tap(KEY_E)
	tick(.08)
	assert(c.archive.order[3]==4)
	travel_to(-5.73,18.69)
	travel_to(0.,18.69)
	travel_to(0.,12.7)
	travel_to(-4.69,12.7)
	travel_to(-4.69,11.31)
	g.yaw=hall.rotation.y
	tick(.1)
	assert(g.focus=="box_office")
	var balance=g.bank.balance
	tap(KEY_E)
	tick(.64)
	assert(c.palace.stub.visible and c.palace.number==1 and c.palace.ticket and balance==g.bank.balance)
	tick(1.)
	assert(!c.palace.stub.visible)
	print("Uninterrupted foyer to stalls walk, dimmer, optional free ticket and animated handoff passed")
	travel_to(-4.69,13.42)
	travel_to(0,13.42)
	travel_to(4.69,13.42)
	travel_to(4.69,10.75)
	assert(g.focus=="concessions")
	travel_to(4.69,13.42)
	travel_to(9.,13.42)
	travel_to(9.,4.51)
	assert(absf(here().y-5.32)<.01)
	travel_to(6.86,4.51)
	travel_to(6.86,10.89)
	travel_to(2.85,10.89)
	g.yaw=hall.rotation.y
	tick(.06)
	var lights=c.auditorium.interior
	assert(g.focus=="dimmer",g.focus)
	for step in [1,2,3,4,5,0]:
		tap(KEY_E)
		tick(2.22)
		assert(lights.setting==step and lights.readout.text==lights.SETTINGS[step].to_upper())
		assert(is_equal_approx(lights.level,lights.LEVELS[step]))
		assert(is_equal_approx(lights.fixtures[0][0].light_energy,lights.fixtures[0][1]*lights.level))
	print("House dimmer, readout, fixture output and automatic return passed")
	travel_to(-1.455,10.89)
	for id in ["prix","projector","moon"]:
		g.yaw=hall.rotation.y
		tick(.05)
		assert(g.focus==id,"Expected "+id+" got "+g.focus)
		tap(KEY_E)
		tick(.12)
		if id=="projector":
			assert(c.screening.panel.open)
			tap(KEY_ESCAPE)
			assert(!c.screening.panel.open)
			travel_to(1.455,10.89)
		else:
			assert(c.palace.headline==("Grand Prix 1966" if id=="prix" else "Moon Cheese"))
			assert(c.screening.valid(c.screening.payload()))
			if id=="prix": travel_to(0.,10.89)
	travel_to(-2.75,10.89)
	g.yaw=hall.rotation.y
	tick(.05)
	assert(g.focus=="arc_lamp")
	for i in c.archive.TITLES.size():
		place((5.5-i)*.622,11.83,PI,3.6)
		assert(g.focus=="print_"+str(i),"Wrong canister "+g.focus)
		tap(KEY_E)
		tick(.03)
		assert(c.archive.carrying==i and !c.archive.tins[i].visible and c.archive.held.visible)
		tap(KEY_E)
		tick(.03)
		assert(c.archive.carrying==-1 and c.archive.tins[i].visible)
	place(3.421,11.83,PI,3.6)
	tap(KEY_E)
	travel_to(3.421,10.89)
	travel_to(-2.75,10.89)
	g.yaw=hall.rotation.y
	tick(.05)
	# Inspect the handoff before the next playback tick launches a browser.
	tap(KEY_E)
	assert(c.screening.video=="print:01" and c.screening.valid(c.screening.payload()))
	assert(c.archive.loaded==0 and c.archive.carrying==-1)
	tap(KEY_E)
	assert(!c.screening.video and c.archive.loaded==-1)
	print("Door, return path, posters, twelve tins, loading and unloading passed")
	travel_to(-6.86,10.89)
	travel_to(-6.86,4.55)
	travel_to(-9.,4.55)
	travel_to(-9.,13.45)
	assert(absf(here().y-1.72)<.01)
	travel_to(0.,13.45)
	travel_to(0.,21.23)
	mall()
	travel_to(0.,42.)
	assert(g.zone=="foyer" and g.cam.environment==null)
	print("Both balcony stairs, projection room, YouTube panel, two film cues, mall and return passed")
	face(7.4,-6.39,-PI/4,"suite")
	tap(KEY_5)
	tick(2.75) # 1.65 s travel plus .95 s for the doors to reopen.
	assert(g.zone=="cinema" and c.seats.size()==60)
	for i in c.seats.size():
		var seat=hall.to_local(c.seats[i])
		place(seat.x,seat.z+.79,0.,3.6 if i>=40 else 0.)
		assert(g.focus=="film","Seat "+str(i)+" at "+str(here()))
		tap(KEY_E)
		tick(.56)
		assert(g.seat=="film" and g.cam.position.distance_to(c.seats[i]+Vector3.UP*1.522)<.1,"Wrong seat "+str(i))
		for x in [-5.32,5.32]:
			for y in [.66,6.63]: assert(g.cam.is_position_in_frustum(hall.to_global(Vector3(x,y,-7.53))))
		g.leave()
		tick(.56)
	print("All 40 stalls and 20 balcony seats, all four picture corners and standing up passed")
	for i in 4:
		c.override_time=c.reel.STARTS[i]
		tick(.05)
		assert(c.palace.title.text==c.reel.TITLES[i] and c.reel.segment()==i)
	place(6.8,27.,PI)
	assert(g.focus=="lift")
	tap(KEY_E)
	tick(.76)
	tap(KEY_1)
	tick(2.75)
	assert(g.zone=="foyer" and !c.engine.playing)
	print("CINEMA PASSED • all four timed titles and elevator round trip")
	quit()

