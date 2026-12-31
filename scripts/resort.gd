@abstract
extends "res://scripts/ambience.gd"

@abstract func notify(message)
@abstract func action(id)
@abstract func choose_view(id)
@abstract func leave()

var cam:Camera3D
var hud
var seat="floor"
var focus=""
var yaw=0.0
var pitch=-.082
var walk=Vector3(0,1.755,8.33)
var gait=preload("res://scripts/walk_cycle.gd").new()
var paused=false
var intro=12.0
var clock=0.0
var toast=""
var toast_time=0.0
var dealer_t=0.0
var tick_t=0.0
var aim_pos:Vector3
var aim_rot:Vector3
var aim_fov=60.0
var transitioning=0.0
var mouse_ready=false
var lockout=.0
var lever_held=false
var grab_y=0.0
var browse=false


var vending=preload("res://scripts/vending.gd").new()
var dressing=preload("res://scripts/dressing_room.gd").new()
var stream=preload("res://scripts/stream.gd").new()
const TARGET=20000
var missions=preload("res://scripts/missions.gd").new()
var snacks=preload("res://scripts/concessions.gd").new()
var cinema=preload("res://scripts/cinema.gd").new()
var club=preload("res://scripts/mezzanine.gd").new()
var library=preload("res://scripts/library.gd").new()
var suite_deck=preload("res://scripts/turntable.gd").new()
var rooftop=preload("res://scripts/pelides.gd").new()
const LOCATIONS={
	"roof":[Vector3(0,1.72,8.6),-.036,"PELIDES   •   Rooftop lounge"],
	"gallery":[Vector3(0,1.72,4.96),.034,"Level II   •   Library opposite the lift   •   Sports club on the right"],
	"library":[Vector3(0,5.32,6.69),-.233,"Stairs on both sides     •     E   Browse shelves     •     B   Books"],
	"lanes":[Vector3(0,1.72,11.23),-.095,"Ten-pin bowling   •   Approach a lane"],
	"arcade":[Vector3(0,1.72,6.14),-.06,"Shooting gallery   •   Try for the prize at the rail"],
	"sports":[Vector3(0,1.72,6.11),.02,"Sportsbook   •   Place bets at the counter"],
	"cinema":[Vector3(6.8,1.72,26.4),.10,"Level V   •   Cinema & Galleria"],
	"chronos":[Vector3(-4.19,1.72,0),.001,"Chronos Fine Watches"],
	"restroom":[Vector3(0,1.72,2.94),-.18,"Restroom"],
	"casino":[Vector3(0,1.755,8.33),-.082,"Casino floor"],
	"foyer":[Vector3(0,1.72,7.2),.13,"Grand foyer"],
	"coin":[Vector3(0,1.72,6.67),-.072,"Billiards & Darts"],
	"bar":[Vector3(0,1.72,9.38),-.074,"Vesper Poker Room"],
	"suite":[Vector3(0,1.72,5.6),-.05,"Penthouse suite"]
}
var limo=preload("res://scripts/limo.gd").new()
var lounge=preload("res://scripts/lounge.gd").new()
var controls=preload("res://scripts/quick_controls.gd").new()
var oracle=preload("res://scripts/oracle.gd").new()
var actions=preload("res://scripts/actions.gd").new()
var cheers=preload("res://scripts/cheers.gd").new()
var cart=preload("res://scripts/drinks_cart.gd").new()
var buzz=preload("res://scripts/intoxication.gd").new()
var service=preload("res://scripts/service.gd").new()
var party=preload("res://scripts/party.gd").new()
var poker=preload("res://scripts/poker.gd").new()
var hospitality
var roots={}
var limits={}
var spots={}
var zone="casino"
var screen="title"
var elapsed=0.0
var fade=1.0
var passage=""
var memory=preload("res://scripts/frank_memory.gd").new()
var prompt=""
var choice=0
var save_path="user://royale.json"
var saved={}
var end_title=""
var play_mode="gambit"
var ambience_target=-21.5

func zone_bounds(root,half):
	limits[root.name]=half

func zone_spot(root,id,location,description,reach):
	spots[root.name].append([id,root.to_global(location),description,reach])

func zone_obstacle(root,location,half):
	if root.name=="cinema":
		cinema.floorplan.block(location,half)
		return
	var p=root.to_global(Vector3(location.x,0,location.y))
	obstacles.append([Vector2(p.x,p.z),Vector2(half.y,half.x) if root.name=="coin" else half])

var frank=preload("res://scripts/frank.gd").new()

const Passage=preload("res://scripts/swing_doors.gd")
var gallery_details=preload("res://scripts/gallery_details.gd").new()
var front=Passage.new()
var billiards_door=Passage.new()

var games={}
var twins={}

func add_second_tables(start,nodes):
	for i in range(start,obstacles.size()):
		var item=obstacles[i]
		obstacles.append([item[0]+Vector2(0,SECOND.z),item[1]])
	for id in nodes:
		var live=nodes[id]
		var twin=live.duplicate(0)
		room.add_child(twin)
		twin.position=live.position+SECOND
		games[id]=live
		twins[id]=twin

# Keep the dealer, cards, chips and controls together at the selected table.
func select_table(id):
	if !games.has(id): return
	var live=games[id]
	var other=twins[id]
	if walk.distance_squared_to(other.position)<walk.distance_squared_to(live.position):
		var previous=live.position
		live.position=other.position
		other.position=previous

func build_resort():
	roots.casino=room
	spots.casino=[]
	zone_bounds_for_casino()
	for id in ["limo","foyer","coin","bar","suite","restroom","chronos","cinema","gallery","lanes","arcade","sports","roof","library"]:
		var root=group(self,Vector3(64*roots.size(),0,0),id)
		roots[id]=root
		spots[id]=[]
		root.hide()
	roots.foyer.position=Vector3(0,0,Passage.FRONT+15.3)
	roots.coin.position=Passage.SIDE+Vector3.RIGHT*8.81
	roots.coin.rotation.y=-PI/2
	roots.chronos.position=roots.foyer.position+Vector3.RIGHT*16.9
	cinema.floorplan.place(roots.cinema,roots.foyer)
	limo.build(self,roots.limo)
	var start=obstacles.size()
	oracle.build(self,room)
	add_second_tables(start,{"toss":oracle.root})
	front.build(self,Passage.FRONT,"CASINO","FOYER","casino")
	billiards_door.build(self,Passage.SIDE.z,"BILLIARDS & DARTS","CASINO","coin")
	var palace=preload("res://scripts/foyer.gd").new()
	palace.build(self,roots.foyer)
	frank.build(self,roots.foyer)
	preload("res://scripts/restroom.gd").new().build(self,roots.restroom)
	vending.install(self)
	hospitality=preload("res://scripts/hospitality.gd").new()
	hospitality.build_bar(self,roots.bar)
	gallery_details.build(self)
	lounge.build(self,roots.coin)
	cinema.build(self,roots.cinema)
	poker.build(self,roots.bar)
	var teller=Vector3(2.82,0,10.08)
	atms.bar=machine(roots.bar,teller)
	atms.bar.rotation.y=PI
	zone_spot(roots.bar,"atm",teller+Vector3.UP*1.5,"Use the ATM",2.61)
	hospitality.build_suite(self,roots.suite)
	service.build(self,roots.bar)
	cart.build(self,roots.suite)
	snacks.build(self,roots.cinema)
	missions.build(self)
	club.build(self)
	rooftop.build(self,roots.roof)
	library.build(self,roots.library)
	suite_deck.build(self,roots.suite)

func record_player():
	return suite_deck if zone=="suite" else library.deck

func zone_bounds_for_casino():
	limits.casino=Vector2(9.31,9.27)

func adjacent(a,b):
	return a==b or (a in ["casino","foyer","coin"] and b in ["casino","foyer","coin"]) or (a in ["chronos","foyer","cinema"] and b in ["chronos","foyer","cinema"])

func show_zone(id):
	if zone=="foyer" and id!="foyer" and frank.gesture.time>=0.: frank.gesture.reset()
	if zone=="suite" and id!="suite": dressing.stop()
	zone=id
	for key in roots: roots[key].visible=adjacent(key,id)
	for node in [b_table,r_table,bac_table]: node.visible=roots.casino.visible
	cinema.showing(self,id=="cinema")
	music.stream_paused=!music_on
	library.deck.update(self)
	suite_deck.update(self)
	ambience_target={"library":-51.,"cinema":-46.,"chronos":-33.0,"restroom":-39.0,"roof":-32.,"limo":-48.0,"suite":-65.0,"foyer":-25.0,"coin":-28.0}.get(id,-21.5)

func find_door(direction):
	var best=.21
	prompt=""
	for point in spots[zone]:
		if !missions.valid(point[0]): continue
		if zone=="suite" and ((point[0] in ["mirror","wardrobe"]) != (walk.x<roots.suite.global_position.x-6.2)): continue
		if point[0]=="wardrobe" and absf(direction.x)>absf(direction.y): continue
		if zone in ["library","cinema"] and absf(point[1].y-walk.y)>1.53: continue
		if zone=="cinema" and !cinema.floorplan.reachable(roots.cinema,walk,point): continue
		var v=Vector2(point[1].x-walk.x,point[1].z-walk.z)
		var score=direction.dot(v.normalized())-.062*v.length()
		if v.length()<point[3] and (score>best or v.length()<.36):
			focus=point[0]
			prompt=cinema.archive.prompt(self,focus,point[2]) if zone=="cinema" else point[2]
			if focus=="suite": prompt="Call the elevator"
			if party.online and focus=="save": prompt="Phone • solo saves only"
			best=score
	return best

func use_target():
	if transitioning>0 or passage!="": return
	if focus=="": self.notify("Move closer and face a door, table or attendant.")
	elif focus=="cab_button": club.elevator.press(self)
	elif focus in ["reel","return_reel","martini"]: missions.collect(self,focus)
	elif zone=="cinema" and (focus in ["stalls_door","arc_lamp"] or focus.begins_with("poster_") or focus.begins_with("print_")): cinema.archive.use(self,focus)
	elif zone=="cinema" and focus=="dimmer": cinema.auditorium.interior.turn(self)
	elif focus=="box_office": cinema.palace.issue(self)
	elif focus=="projector": cinema.screening.panel.show_panel(self,cinema.screening)
	elif focus in ["prix","moon"]: cinema.cue(self,focus)
	elif focus=="save": save_game()
	elif focus in ["records","chess","checkers"]: library.games.open(self,focus)
	elif focus=="stacks": library.reader.open(self,true)
	elif focus=="menu":
		screen="confirm"
		sync_mouse()
	elif focus=="lift" or (zone=="foyer" and focus=="suite") or (zone=="suite" and focus=="foyer"):
		club.elevator.open(self)
	elif focus in LOCATIONS:
		if memory.attempt(self): return
		stream.stop()
		passage=focus
		sfx("fire",-11,.71)
	elif focus=="atm" and bank.limited: self.notify("Survive   •   No withdrawals on this run")
	else: self.choose_view(focus)

func sync_mouse():
	hud.buttons.clear()
	hud.cursor=Vector2(-1,-1)
	if !playing_test:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if !paused and !library.games.active and !cinema.screening.panel.open and !library.reader.screen and !actions.wheel and screen=="play" and (seat in ["floor","sofa","film"] or watch_up) else Input.MOUSE_MODE_VISIBLE
	hud.queue_redraw()

func enter_zone(id):
	memory.stop(self)
	flick.cancel(self)
	library.reader.screen=""
	controls.clear()
	cheers.cancel()
	service.reset_table()
	stream.stop()
	vending.close(self)
	actions.reset()
	var previous=zone
	lower_arm()
	show_zone(id)
	passage=""
	screen="play"
	seat="floor"
	focus=""
	transitioning=0
	toast_time=0
	gait.reset()
	intro=9 if previous=="limo" or id in ["casino","suite","chronos","coin","cinema","roof"] else 4
	var spawn=LOCATIONS[id]
	walk=roots[id].to_global(spawn[0])
	pitch=spawn[1]
	yaw=0
	if id in ["chronos","coin"]: yaw=-PI/2
	if id=="suite" and party.online:
		var arrival=party.suite_arrival()
		walk=arrival[0]
		yaw=arrival[1]
		pitch=-.1
		party.motion=0.
	if id=="casino" and previous=="coin":
		walk=Passage.SIDE+Vector3(-3.5,1.72,0)
		yaw=PI/2
	# Return through the same door, looking back into the rotunda.
	if id=="foyer" and previous!="limo":
		for spot_data in spots.foyer:
			if spot_data[0]!=previous: continue
			var outward=spot_data[1]-roots.foyer.global_position
			outward.y=0
			walk=spot_data[1]-outward.normalized()*2.22
			walk.y=1.72
			yaw=atan2(outward.x,outward.z)
			pitch=.025
	club.arrive(self,previous)
	cam.position=walk
	cam.rotation=Vector3(pitch,yaw,0)
	cam.fov=60
	sync_mouse()
	if id=="suite" or previous=="suite": sfx("bell",-8)

func front_door():
	memory.stop(self)
	library.reader.screen=""
	controls.clear()
	lounge.reset()
	stream.stop()
	actions.reset()
	paused=false
	party.closing=true
	lower_arm()
	if seat!="floor": self.leave()
	party.stop()
	play_mode="gambit"
	service.clear()
	snacks.reset()
	cinema.palace.number=0
	cinema.palace.ticket=""
	cinema.palace.issued=-10.
	buzz.reset(self)
	extinguish()
	for item in smoke: item[0].queue_free()
	smoke.clear()
	passage=""
	show_zone("limo")
	screen="title"
	fade=1
	choice=0
	elapsed=0
	toast_time=0
	transitioning=0
	limo.pose(cam,0,false)
	load_snapshot()
	sync_mouse()

func start_mode(id):
	if screen!="title": return
	if id=="party" and !party.online:
		party.browse()
		return
	if id=="continue" and saved.is_empty(): return
	play_mode=saved.mode if id=="continue" else id
	poker.hand=poker.Holdem.new()
	bank=Bank.new()
	bank.won.connect(missions.local_win.bind(self))
	missions.reset(saved if id=="continue" else {})
	club.book.reset(saved.get("sports",{}) if id=="continue" else {})
	club.bowl.reset()
	rooftop.putt.reset()
	club.network.reset(self)
	hud.bank=bank
	bank.limited=play_mode=="survive"
	bank.balance=10000 if bank.limited else 20000
	end_title=""
	sfx("chip",-6,.86)
	if id=="continue":
		bank.balance=saved.balance
		bank.stake_idx=int(saved.chip)
		enter_zone("suite")
		service.restore(self,saved)
		snacks.restore(saved)
		buzz.restore(saved)
		fade=1.0
		self.notify("Welcome back to your suite")
	else:
		screen="arrival"
		elapsed=0
		fade=0
		sync_mouse()

func save_game():
	if party.online:
		self.notify("Party sessions are temporary.")
		return
	if zone!="suite" or seat!="floor" or bank.active(): return
	var data={"version":1,"mode":play_mode,"balance":bank.balance,"chip":bank.stake_idx}
	data.intoxication=buzz.level
	data.sports=club.book.snapshot()
	data.missions=[missions.done,missions.current,missions.progress]
	data.popcorn=snacks.left[0]
	data.candy=snacks.left[2]
	if service.carrying() and service.remaining>0:
		data.drink=service.DRINKS[service.index]
		data.sips=service.remaining
	var file=FileAccess.open(save_path,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.flush()
		var ok=file.get_error()==OK
		file.close()
		if ok:
			saved=data
			self.notify("Game saved   •   Continue from your suite")
			sfx("chip",-8,1.2)
			return
	self.notify("Could not save the game")

func load_snapshot():
	saved={}
	if !FileAccess.file_exists(save_path): return
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(save_path))!=OK: return
	var data=parser.data
	if !(data is Dictionary) or data.get("version")!=1 or data.get("mode") not in ["gambit","survive"]: return
	if typeof(data.get("balance")) not in [TYPE_INT,TYPE_FLOAT] or data.balance<0 or !is_finite(data.balance): return
	if typeof(data.get("chip")) not in [TYPE_INT,TYPE_FLOAT] or data.chip<0 or data.chip>=Bank.STAKES.size(): return
	if data.mode=="survive" and (data.balance<Bank.STAKES[0] or data.balance>=TARGET): return
	saved=data

func check_run():
	if lounge.duels.active(self) or club.book.busy: return
	if seat=="holdem" and poker.hand.state=="settled" and (poker.voice.playing or poker.queue): return
	if !bank.limited or bank.active() or screen!="play": return
	if bank.balance>=TARGET or bank.balance<Bank.STAKES[0]:
		actions.reset()
		vending.close(self)
		stream.stop()
		end_title="You made it" if bank.balance>=TARGET else "Out of chips"
		screen="finish"
		elapsed=0
		lower_arm()
		sync_mouse()

func stage_tick(dt):
	elapsed+=dt
	chatter.volume_db=move_toward(chatter.volume_db,ambience_target,dt*25)
	if zone!="cinema": music.volume_db=move_toward(music.volume_db,-14. if zone=="library" or library.reader.screen else -3.5,dt*9.)
	if screen=="title":
		limo.pose(cam,elapsed,false)
		fade=1-smoothstep(.14,1.9,elapsed)
	elif screen=="arrival":
		limo.pose(cam,elapsed,true)
		var start=elapsed-dt
		if start<.16 and elapsed>=.16: sfx("fire",-10,.72)
		for moment in [1.05,1.88,2.65,3.13,3.61,4.09,4.57,5.05,5.53,6.01]:
			if start<moment and elapsed>=moment: footstep(true,false)
		ambience_target=lerpf(-46,-25,smoothstep(1,6,elapsed))
		fade=smoothstep(limo.DURATION-.55,limo.DURATION,elapsed)
		if elapsed>=limo.DURATION: enter_zone("foyer")
	elif passage!="":
		fade=minf(1,fade+dt*4)
		if fade>=1: enter_zone(passage)
	elif screen=="play":
		fade=maxf(0,fade-dt*2.3)
		return false
	hud.queue_redraw()
	return true

func mode_action(id):
	if screen=="party":
		party.menu_action(id)
		return
	if id=="quit": get_tree().quit()
	elif id=="home":
		if screen=="confirm" and zone=="foyer" and focus=="menu" and memory.attempt(self):
			screen="play"
			sync_mouse()
			return
		front_door()
	elif screen=="confirm" and id=="back":
		screen="play"
		sync_mouse()
	elif screen=="title" and id in ["gambit","continue","survive","party"]: start_mode(id)
	elif screen=="arrival" and id=="skip": elapsed=limo.DURATION
	elif screen=="finish" and id=="again":
		front_door()
		start_mode("survive")

func front_input(event):
	if event is InputEventMouseMotion:
		hud.cursor=event.position
		if screen=="title":
			for item in hud.buttons:
				if item[0].has_point(event.position) and item[1]!="quit": choice=["gambit","party","survive","continue"].find(item[1])
		hud.queue_redraw()
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		hud.click(event.position)
	elif event is InputEventKey and event.pressed and !event.echo:
		var k=event.keycode
		if screen=="party":
			party.type_key(event)
			return
		if k==KEY_F11: self.action("full")
		if k==KEY_M: self.action("music")
		if screen=="title":
			var ids=["gambit","party","survive"]
			if !saved.is_empty(): ids.append("continue")
			match k:
				KEY_UP,KEY_DOWN:
					choice=posmod(choice+(1 if k==KEY_DOWN else -1),ids.size())
					hud.cursor=Vector2(-1,-1)
				KEY_1: start_mode("gambit")
				KEY_2: start_mode("party")
				KEY_3: start_mode("survive")
				KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: start_mode(ids[choice])
		elif screen=="arrival" and k in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]: mode_action("skip")
		elif screen=="finish" and k in [KEY_ESCAPE,KEY_ENTER]: mode_action("home")
		elif screen=="confirm" and k==KEY_ESCAPE: mode_action("back")
