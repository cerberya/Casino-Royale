extends Node
# Host-authoritative Hold'em. Only accepted guests receive table or world data.
const Pose=preload("res://scripts/gestures.gd")
const Visitor=preload("res://scripts/visitor.gd")
const PORT=29666
const SCAN=29667
const QUERY="ROYALE66-2"
const House=preload("res://scripts/house_table.gd")
var live=preload("res://scripts/live_table.gd").new()
var tables={}
const Session=preload("res://scripts/table_session.gd")
var g
var peer
var internet=true
var public_listing=false
var relay=preload("res://scripts/relay.gd").new()
var server=false
var online=false
var me=0
var people={}
var pending={}
var session
var nickname="Guest"
var code=""
var address=""
var listed=true
var field="nickname"
var name_box:LineEdit
var status=""
var ips=""
var udp
var found={}
var scan_left=0.
var deadline=0.
var motion=0.
var positions={}
var visitors={}
var owners=[]
var labels=[]
var votes=[]
var chair=0
var busy=false
var version=0
var seconds=0.
var loopback_test=false
var page=0
var selected_all=true
var seated=-1
var leaving=false
var closing=false

func _ready():
	g=get_parent()
	relay.setup(self)
	multiplayer.connected_to_server.connect(connected)
	multiplayer.connection_failed.connect(lost)
	multiplayer.server_disconnected.connect(lost)
	multiplayer.peer_connected.connect(accepted)
	multiplayer.peer_disconnected.connect(departed)
	multiplayer.server_relay=false
	for ip in IP.get_local_addresses():
		if ip.contains(":") or ip.begins_with("127.") or ip.begins_with("169.254."): continue
		if ips!="": ips+="   /   "
		ips+=ip
		if ips.length()>20: break
	if ips.is_empty(): ips="127.0.0.1"

func edit_name():
	field="nickname"
	name_box.grab_focus()
	name_box.select_all()

func setup_name():
	if !name_box:
		name_box=LineEdit.new()
		name_box.position=Vector2(245,283)
		name_box.size=Vector2(311,54)
		name_box.placeholder_text="Enter your name"
		name_box.max_length=14
		name_box.select_all_on_focus=true
		name_box.clear_button_enabled=true
		name_box.add_theme_font_override("font",g.hud.bold)
		name_box.add_theme_font_size_override("font_size",20)
		name_box.add_theme_color_override("font_color",g.hud.IVORY)
		name_box.add_theme_color_override("caret_color",g.hud.HONEY)
		name_box.add_theme_color_override("selection_color",Color("396f68"))
		for key in ["normal","focus"]:
			var box=StyleBoxFlat.new()
			box.bg_color=Color("221920")
			box.set_corner_radius_all(6)
			box.set_border_width_all(2 if key=="focus" else 1)
			box.border_color=g.hud.HONEY if key=="focus" else g.hud.EDGE
			box.content_margin_left=15
			box.content_margin_right=10
			name_box.add_theme_stylebox_override(key,box)
		g.hud.add_child(name_box)
		name_box.text_changed.connect(func(val): nickname=val)
		name_box.focus_entered.connect(func(): field="nickname")
	name_box.text=nickname
	name_box.show()
	edit_name()

func browse(refresh=true):
	g.screen="party"
	g.fade=0.
	status=""
	field="nickname"
	selected_all=true
	g.sync_mouse()
	setup_name()
	if internet: relay.fields()
	if refresh and (!internet or relay.domain!=""): scan()

func switch_mode(web):
	if internet==web: return
	close_udp()
	relay.close()
	relay.hide_fields()
	internet=web
	found.clear()
	page=0
	code=""
	browse()

func close_udp():
	if udp: udp.close()
	udp=null

func scan():
	if peer: return
	if internet:
		relay.begin("list")
		return
	close_udp()
	found.clear()
	page=0
	udp=PacketPeerUDP.new()
	if udp.bind(0,"0.0.0.0")!=OK:
		status="Discovery unavailable. Enter an address to join."
		close_udp()
		return
	udp.set_broadcast_enabled(true)
	scan_left=3.
	for ip in (["127.0.0.1"] if loopback_test else ["127.0.0.1","255.255.255.255"]):
		udp.set_dest_address(ip,SCAN)
		udp.put_packet(QUERY.to_utf8_buffer())

func discover(dt):
	if !udp: return
	scan_left=maxf(0.,scan_left-dt)
	for k in mini(24,udp.get_available_packet_count()):
		var buf=udp.get_packet()
		if buf.size()>120: continue
		var ip=udp.get_packet_ip()
		var packet=buf.get_string_from_utf8()
		if server:
			if listed and packet==QUERY:
				udp.set_dest_address(ip,udp.get_packet_port())
				udp.put_packet(("%s|%s|%d|%d"%[QUERY,nickname,people.size(),int(!code.is_empty())]).to_utf8_buffer())
		elif scan_left>0:
			var parts=packet.split("|")
			if parts.size()!=4 or parts[0]!=QUERY or found.size()>=32: continue
			if ip=="127.0.0.1" or ip in IP.get_local_addresses():
				if found.has("127.0.0.1"): continue
				ip="127.0.0.1"
			found[ip]=[clean(parts[1]),clampi(int(parts[2]),1,8),parts[3]=="1"]
	if !server and scan_left<=0: close_udp()

func clean(value):
	var out=""
	for ch in value.left(14):
		if ch in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -_": out+=ch
	return out.strip_edges()

func start(local):
	if peer: return
	if internet:
		relay.begin("host" if local else "join")
		return
	nickname=clean(nickname)
	if nickname=="": nickname="Guest"
	name_box.text=nickname
	address=address.strip_edges()
	if !local and !address.is_valid_ip_address():
		status="Select a casino or enter its IP address."
		return
	close_udp()
	server=local
	peer=ENetMultiplayerPeer.new()
	if local and loopback_test: peer.set_bind_ip("127.0.0.1")
	var err=peer.create_server(PORT,12) if local else peer.create_client(address,PORT)
	if err!=OK:
		peer=null
		server=false
		status="Couldn’t open the casino. Is the port in use?" if local else "Couldn’t connect to that address."
		return
	name_box.hide()
	multiplayer.multiplayer_peer=peer
	if server:
		if listed:
			udp=PacketPeerUDP.new()
			if udp.bind(SCAN,"127.0.0.1" if loopback_test else "0.0.0.0")!=OK:
				close_udp()
				listed=false
		open_tables()
	else:
		deadline=8.
		status="Joining "+address+"…"

func open_tables():
	me=1
	people={1:nickname}
	session=Session.new()
	session.host=self
	for key in House.GAMES:
		tables[key]=House.new(self,key)
		tables[key+"_rear"]=House.new(self,key)
		tables[key+"_rear"].address=key+"_rear"
	launch()
	session.lobby()

func launch():
	relay.hide_fields()
	name_box.hide()
	closing=false
	leaving=false
	online=true
	deadline=0.
	status=""
	g.screen="title"
	g.start_mode("party")
	g.poker.seating([0,0,0,0,0,0,0,0],-1)

func connected():
	if peer and !server: request.rpc_id(1,"hello",[nickname,code])

func accepted(id):
	if server: pending[id]=6.

func departed(id):
	pending.erase(id)
	if server and people.has(id):
		var who=people[id]
		people.erase(id)
		g.lounge.duels.depart(g,id)
		g.library.games.depart(g,id)
		g.club.network.depart(g,id)
		positions.erase(id)
		session.leave(id)
		for table in tables.values(): table.leave(id)
		broadcast("people",people)
		broadcast("notice",who+" left the casino.")

func lost():
	if peer and !server: fail("The host disconnected." if online else "Couldn’t reach that casino.")

func fail(reason):
	if online: g.front_door()
	else: stop()
	browse(!internet)
	status=reason

func stop():
	g.club.elevator.locked_until.clear()
	g.cinema.screening.reset()
	g.cinema.auditorium.interior.set_dimmer(0)
	g.library.games.reset(g)
	g.library.deck.set_track(g,-1)
	g.suite_deck.set_track(g,-1)
	g.cheers.reset()
	g.snacks.share.reset()
	relay.close()
	relay.hide_fields()
	found.clear()
	page=0
	if internet: code=""
	if name_box: name_box.hide()
	close_udp()
	server=false
	online=false
	deadline=0.
	if peer:
		peer.close()
		multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
		peer=null
	if session: session.host=null
	session=null
	tables.clear()
	live.wipe()
	live=preload("res://scripts/live_table.gd").new()
	for actor in visitors.values(): actor.queue_free()
	visitors.clear()
	people={}
	pending.clear()
	positions={}
	owners=[]
	votes=[]
	labels=[]
	me=0
	chair=0
	seated=-1
	leaving=false
	busy=false
	version=0
	if g.poker.table: g.poker.seating()

func send(id,kind,data):
	if id==1: receive(kind,data)
	elif internet: relay.send(id,kind,data)
	elif peer and id in multiplayer.get_peers():
		var connection=peer.get_peer(id)
		if connection and connection.get_state()==ENetPacketPeer.STATE_CONNECTED:
			receive.rpc_id(id,kind,data)

func broadcast(kind,data):
	for id in people: send(id,kind,data)

func command(kind,value=null):
	if !online: return
	if server: process_request(1,kind,value)
	elif internet: relay.send(1,kind,value)
	elif peer and peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED: request.rpc_id(1,kind,value)

@rpc("any_peer","call_remote","reliable")
func request(kind:String,value):
	if server and kind.length()<16: process_request(multiplayer.get_remote_sender_id(),kind,value)

func process_request(id,kind,value):
	if kind=="hello":
		if pending.get(id,0.)<=.6 or people.has(id): return
		if !(value is Array) or value.size()!=2 or !(value[0] is String) or !(value[1] is String): return
		var invalid=!code.is_empty() and value[1]!=code
		if invalid or people.size()>=8:
			send(id,"error","Incorrect room code." if invalid else "Casino full.")
			pending[id]=.6
			return
		pending.erase(id)
		var who=clean(value[0])
		if who.is_empty(): who="Guest"
		var base=who.left(11)
		var n=2
		while who in people.values():
			who=base+" "+str(n)
			n+=1
		people[id]=who
		send(id,"enter",people)
		if g.cinema.screening.revision: send(id,"table",g.cinema.screening.payload())
		g.club.network.sync(g,id)
		send(id,"table",g.cinema.screening.programme.data())
		send(id,"table",["billboards",g.cinema.archive.order])
		send(id,"table",["dimmer",g.cinema.auditorium.interior.setting])
		send(id,"table",g.library.deck.packet())
		send(id,"table",g.suite_deck.packet())
		for i in 2: send(id,"table",g.library.games.packet(i))
		for i in g.lounge.games.IDS.size():
			g.lounge.games.publish(g,i,id)
			g.lounge.duels.sync(g,i,id)
		broadcast("people",people)
		session.lobby()
		broadcast("notice",who+" joined the casino.")
	elif people.has(id):
		if kind=="table":
			if !(value is Array) or value.size()!=3 or !(value[0] is String) or !(value[1] is String): return
			if value[0]=="lift":
				g.club.elevator.request(g,id,value[1],value[2])
				return
			if value[0]=="cinema" and value[1]=="doors":
				var pos=["cinema",g.walk] if id==1 and g.zone=="cinema" else positions.get(id,[])
				var doors=g.cinema.auditorium.interior
				if pos and pos[0]=="cinema" and g.roots.cinema.to_local(pos[1]).distance_to(Vector3(0,1.72,doors.DOOR_Z))<3.12:
					broadcast("table",["stalls_door"])
				return
			if value[0]=="cinema" and value[1]=="poster":
				var slot=value[2]
				var pos=positions.get(id,[])
				var rack=g.cinema.archive
				if slot is int and slot>=0 and slot<rack.DISPLAY.size() and pos and pos[0]=="cinema":
					var p=g.roots.cinema.to_local(pos[1])
					if p.z>15. and p.distance_to(Vector3(rack.DISPLAY[slot],1.7,15.33))<3.3: rack.cycle(g,slot)
				return
			if value[0]=="cinema" and value[1]=="programme":
				g.cinema.screening.programme.apply(g,g.cinema.screening,id,value[2])
				return
			if value[0]=="suite" and value[1]=="record":
				g.suite_deck.choose(g,id,value[2])
				return
			if value[0]=="library":
				if value[1]=="board": g.library.games.request(g,id,value[2])
				elif value[1]=="record": g.library.deck.choose(g,id,value[2])
				return
			if value[0]=="cinema" and value[1]=="share":
				g.snacks.share.request(self,id,value[2])
				return
			if value[0]=="club":
				g.club.network.request(g,id,value[1],value[2])
				return
			if g.club.network.duel.occupied(id): return
			if value[1]=="match":
				if id not in session.owners and !tables.values().any(func(t): return t.members.has(id)):
					g.lounge.duels.request(g,id,value[0],value[2])
				return
			if g.lounge.duels.occupied(id): return
			if value[1]=="practice":
				g.lounge.games.request(g,id,value[0],value[2])
				return
			if !tables.has(value[0]): return
			var table=tables[value[0]]
			if value[1]=="sit":
				if id in session.owners or tables.values().any(func(t): return t.members.has(id)): return
				table.join(id,value[2])
			else: table.input(id,value[1],value[2])
		elif !g.club.network.duel.occupied(id) and !g.lounge.duels.occupied(id) and !tables.values().any(func(t): return t.members.has(id)):
			session.command(id,kind,value)

@rpc("authority","call_remote","reliable")
func receive(kind:String,data):
	if !peer and !relay.ws: return
	match kind:
		"table":
			if data is Array and data and data[0] is String:
				match data[0]:
					"lift":
						g.club.elevator.receive(g,data[1],data[2])
						return
					"stalls_door":
						g.cinema.auditorium.interior.remote_until=g.clock+2.65
						return
					"dimmer":
						if !server and data.size()==2: g.cinema.auditorium.interior.set_dimmer(data[1])
						return
					"billboards":
						if !server and data.size()==2: g.cinema.archive.set_posters(data[1])
						return
					"programme":
						g.cinema.screening.programme.receive(g,g.cinema.screening,data)
						return
					"booth":
						if data.size()==2 and data[1] is String: g.cinema.screening.programme.feedback(g,data[1])
						return
					"parlour":
						g.library.games.receive(g,data)
						return
					"suite_vinyl":
						if g.suite_deck.valid(data): g.suite_deck.set_track(g,data[1],data[2],data[3])
						return
					"vinyl":
						if g.library.deck.valid(data): g.library.deck.set_track(g,data[1],data[2],data[3])
						return
			if data is Array and data and data[0] is String and data[0]=="screening": g.cinema.screening.receive(g,data)
			elif data is Array and data and data[0] is String and data[0]=="share": g.snacks.share.receive(g,data)
			elif data is Array and data and data[0] is String and data[0]=="practice": g.lounge.games.receive(g,data)
			elif data is Array and data and data[0] is String and data[0]=="club": g.club.network.receive(g,data)
			elif data is Array and data and data[0] is String and data[0]=="match": g.lounge.duels.receive(g,data)
			else: live.receive(g,data)
		"table_denied":
			if live.address==data[0] and g.seat==live.kind:
				live.locked=false
				g.leave()
				g.notify(data[1])
		"error": fail(data)
		"enter":
			if !internet: me=multiplayer.get_unique_id()
			people=data
			launch()
		"people":
			people=data
			for id in visitors.keys():
				if !people.has(id):
					visitors[id].queue_free()
					visitors.erase(id)
		"notice": g.notify(data)
		"chairs":
			owners=data[0]
			labels=data[1]
			votes=data[2]
			chair=data[4]
			busy=data[5]
			seated=owners.find(me)
			g.poker.seating(owners,seated)
			if seated>=0 and g.seat=="holdem":
				g.poker.hand.local=seated
				g.bank.stake_idx=data[3]
				if !busy and !data[6] and g.poker.hand.state=="settled":
					g.poker.hand.state="idle"
					g.poker.clear()
					g.bank.reset()
				if g.poker.hand.state=="idle": g.poker.hand.line="Seat %d   •   Ready up when you’re set."%(seated+1)
		"answer":
			if g.seat=="holdem":
				g.poker.say([data])
				g.poker.hand.line={"join":"Right, pull up a wee chair.","dismiss":"Aye, cheers for the game.","wait":"Invite a friend or ask Isla for an opponent."}[data]
		"reject":
			if g.seat=="holdem": g.leave()
			g.notify(data)
		"hand":
			if g.seat!="holdem" or leaving: return
			var h=g.poker.hand
			for key in Session.VIEW+["local","cards"]: h.set(key,data[0][key])
			version=data[2]
			seconds=30.
			g.poker.talking=false
			g.bank.balance=data[1]
			g.bank.wager=h.paid[h.local]
			g.bank.state="holdem"
			if h.state=="settled":
				var gross=h.payout(h.local)
				g.bank.balance-=gross
				g.bank.resolve("Your result",gross)
				if !g.bank.wager: g.bank.outcome="No chips wagered"
			g.poker.refresh(g)

func sit():
	leaving=false
	g.poker.hand.line="Taking a seat…"
	command("sit",g.bank.balance)

func stand():
	leaving=true
	command("stand")
	g.bank.state="idle"
	g.poker.leave(true)
	g.poker.seating(owners,-1)

func control(id):
	var p=g.poker
	if id=="isla":
		p.play(g,id)
		return
	if seated<0: return
	if busy:
		if p.hand.turn() and id in ["deal","place","fold"]:
			command({"deal":"call","place":"raise","fold":"fold"}[id],version)
		return
	match id:
		"talk":
			p.talking=!p.talking
			if p.talking:
				p.hand.line="Shall I get a few more folk round the table?"
				p.say(["chat"])
		"deal":
			p.talking=false
			command("ready")
		"plus","minus","add","drop":
			if me==chair: command(id)
			else: g.notify("Ask "+people.get(chair,"the first player")+" to change the table.")

@rpc("any_peer","call_remote","unreliable_ordered",1)
func move_guest(z:String,p:Vector3,y:float,style:Array):
	if !server: return
	track(multiplayer.get_remote_sender_id(),z,p,y,style)

func track(id,z,p,y,style):
	if !people.has(id) or !g.roots.has(z) or !p.is_finite() or !is_finite(y): return
	if z=="cinema":
		var point=g.roots.cinema.to_local(p)
		if absf(point.x)>g.limits.cinema.x or point.z< -8. or point.z>g.limits.cinema.y+.3 or absf(point.y)>7.: return
	elif z=="casino":
		if absf(p.x)>g.Passage.SIDE.x+.5 or absf(p.y)>7. or p.z<g.Passage.BACK_WALL-.5 or p.z>g.front.z+.5: return
	elif p.distance_to(g.roots[z].global_position)>=24.: return
	positions[id]=[z,p,y,Pose.checked(style)]

@rpc("authority","call_remote","unreliable_ordered",2)
func world(data:Dictionary):
	if server: return
	positions.clear()
	for id in data:
		var info=data[id]
		if info is Array and info.size()>=3 and info[0] is String and info[1] is Vector3 and typeof(info[2]) in [TYPE_INT,TYPE_FLOAT]:
			track(id,info[0],info[1],info[2],info[3] if info.size()>3 else [])

func suite_arrival():
	# Opposite spots first, so two guests arriving together see each other.
	var peers=people.keys()
	peers.sort()
	var start=maxi(0,peers.find(me))
	var center=g.roots.suite.to_global(Vector3(0,1.72,4.32))
	for j in 8:
		var a=[0,4,2,6,1,5,3,7][(start+j)%8]*TAU/8
		var point=center+Vector3(cos(a)*1.76,0,sin(a)*1.58)
		var free=true
		for id in positions:
			var p=positions[id]
			if id!=me and p[0]=="suite" and p[1].distance_to(point)<.9:
				free=false
				break
		if free or j==7: return [point,atan2(point.x-center.x,point.z-center.z)]
	return [center,0.]

func avatar(id):
	var obj=Visitor.new()
	g.add_child(obj)
	obj.build(g,id,people[id])
	return obj

func _process(dt):
	if internet: relay.tick(dt)
	else: discover(dt)
	if !online:
		if deadline>0:
			deadline-=dt
			if deadline<=0: fail("Host did not respond." if internet else "Connection timed out. Check the address and port.")
		return
	g.lounge.games.tick(g,minf(.05,dt))
	g.club.network.tick(g,dt)
	g.cinema.screening.step(g)
	seconds=maxf(0.,seconds-dt)
	live.clock=maxf(0.,live.clock-dt)
	if server:
		for id in pending.keys():
			pending[id]-=dt
			if pending[id]<=0:
				pending.erase(id)
				if peer: peer.disconnect_peer(id)
		session.tick(dt)
		for table in tables.values(): table.tick(dt)
	motion-=dt
	if motion<=0:
		motion=.077
		var point=g.club.elevator.network_position(g)
		if server:
			positions[1]=[g.zone,point,g.yaw,Pose.sample(g)]
			var packed={}
			if internet:
				for id in positions:
					var p=positions[id]
					packed[id]=relay.pack_pose(p[0],p[1],p[2],p[3])
			for id in people:
				if id==1: continue
				if internet: relay.send(id,"world",packed)
				elif id in multiplayer.get_peers(): world.rpc_id(id,positions)
		elif internet: relay.send(1,"move",relay.pack_pose(g.zone,point,g.yaw,Pose.sample(g)))
		else: move_guest.rpc_id(1,g.zone,point,g.yaw,Pose.sample(g))
	g.cheers.sync(self)
	g.snacks.share.tick(self)
	for id in positions:
		if id==me or !people.has(id): continue
		var info=positions[id]
		if !visitors.has(id):
			if g.screen!="play" or !g.adjacent(g.zone,info[0]): continue
			visitors[id]=avatar(id)
		visitors[id].update_pose(g,self,id,info,dt)


func menu_action(id):
	if id=="cancel":
		stop()
		g.screen="title"
		g.choice=1
		g.sync_mouse()
		return
	if peer or relay.op not in ["","list"]: return
	if name_box: name_box.release_focus()
	if id in ["internet","local"]:
		switch_mode(id=="internet")
		return
	if internet:
		match id:
			"reset_relay":
				relay.domain_box.text=relay.DEFAULT_DOMAIN
				code=""
				relay.code_box.text=""
				scan()
			"public": public_listing=!public_listing
			"quick": relay.begin("quick")
			_:
				if id.begins_with("pick_"):
					code=id.substr(5)
					relay.code_box.text=code
					status="Casino selected. Press Join casino to connect."
					return
	match id:
		"nickname": edit_name()
		"address","code":
			field=id
			selected_all=true
		"listed": listed=!listed
		"host": start(true)
		"join": start(false)
		"scan": scan()
		"more": page=(page+1)%maxi(1,ceili(found.size()/5.))
		_:
			if id.begins_with("pick_"):
				address=id.substr(5)
				if !found.has(address): return
				field="code"
				selected_all=true
				if !found[address][2]: code=""
				status="Enter the room code, then join." if found[address][2] else "Casino selected. Press Join to connect."

func type_key(e):
	if e.keycode==KEY_ESCAPE:
		menu_action("cancel")
		return
	if peer or relay.op not in ["","list"]: return
	if internet:
		if e.keycode==KEY_TAB:
			g.get_viewport().set_input_as_handled()
			var boxes=[name_box,relay.code_box,relay.domain_box]
			var i=boxes.find(g.get_viewport().gui_get_focus_owner())
			boxes[posmod(i+(-1 if e.shift_pressed else 1),3)].grab_focus()
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			g.get_viewport().set_input_as_handled()
			if relay.domain_box.has_focus(): scan()
			elif name_box.has_focus(): relay.code_box.grab_focus()
			else: start(false)
		return
	if name_box.has_focus() and e.keycode not in [KEY_TAB,KEY_ENTER,KEY_KP_ENTER]: return
	if e.keycode==KEY_TAB or (field=="nickname" and e.keycode in [KEY_ENTER,KEY_KP_ENTER]):
		g.get_viewport().set_input_as_handled()
		name_box.release_focus()
		field={"nickname":"address","address":"code","code":"nickname"}[field]
		if field=="nickname": edit_name()
		selected_all=true
		return
	if e.keycode in [KEY_ENTER,KEY_KP_ENTER]:
		start(false)
		return
	var value=get(field)
	if e.keycode in [KEY_BACKSPACE,KEY_DELETE]:
		set(field,"" if selected_all else value.left(-1))
		selected_all=false
		return
	if field=="nickname": return
	if e.unicode<32 or e.unicode>126: return
	var ch=String.chr(e.unicode)
	var chars="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
	if field=="address": chars="0123456789."
	elif field=="nickname": chars+=" -_"
	if ch not in chars: return
	if selected_all: value=""
	selected_all=false
	set(field,(value+ch).left({"address":15,"nickname":14,"code":12}[field]))
	if field=="code": code=code.to_upper()

func draw(h):
	h.draw_rect(Rect2(0,0,1440,810),Color("090610ac"))
	h.plate(190,59,1060,696,Color("160e18fa"),h.HONEY,14)
	h.banner(429,103,582)
	h.type_at(190,155,1060,"Casino Royale   /   Party",46,h.IVORY,h.serif)
	var free=!peer and relay.op in ["","list"]
	h.button(490,190,224,42,"Online","internet",internet,free,h.PANEL,17)
	h.button(726,190,224,42,"Local network","local",!internet,free,h.PANEL,17)
	if internet:
		relay.draw(h,free)
		return
	for row in [["nickname",263,"Display name   ·   up to 14 characters","Your name"],["code",367,"Room code   ·   optional","Leave blank for open play"],["address",471,"Join by IPv4 address","Select a casino or enter IP"]]:
		var key=row[0]
		h.type_at(245,row[1],413,row[2],17,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		if key=="nickname":
			h.button(566,283,87,54,"Edit","nickname",false,free,h.PANEL,17)
			continue
		var val=get(key)
		if key=="code" and val!="": val="•".repeat(val.length())
		if field==key and free and !selected_all: val+="│"
		h.button(245,row[1]+20,408,54,val if val!="" else row[3],key,false,free,Color("24443e") if field==key else Color("302329"),18)
	h.button(245,570,408,40,"List hosted casino on LAN     "+("On" if listed else "Off"),"listed",false,free,h.PANEL,16)
	h.draw_line(Vector2(696,250),Vector2(696,609),h.EDGE,1)
	h.type_at(743,269,285,"Casino discovery",26,h.IVORY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.button(1060,247,128,43,"Refresh","scan",false,free,h.PANEL,16)
	var j=0
	if found.size()>5: h.button(952,247,96,43,"More ›","more",false,free,h.PANEL,16)
	for ip in found.keys().slice(page*5,page*5+5):
		var item=found[ip]
		h.button(743,306+j*60,445,52,"%s   •   %d/8   •   %s   •   %s"%[item[0],item[1],"Code" if item[2] else "Open",ip],"pick_"+ip,false,free,Color("225046") if ip==address else Color("302329"),16)
		j+=1
		if j==5: break
	if !j:
		h.star(964,388,22,h.HONEY)
		h.type_at(744,450,442,"Looking for local casinos…" if scan_left>0 else "No nearby casinos found",21,h.IVORY,h.bold)
		h.type_at(744,491,442,"Host here or join a friend by address.",17,h.FAINT)
	h.type_at(200,637,1040,status if status!="" else "Your local address   "+ips+"     •     UDP "+str(PORT),17,h.MINT,h.bold)
	h.button(245,673,180,52,"Esc   Back","cancel")
	h.button(477,673,337,52,"Host casino","host",true,free)
	h.button(849,673,339,52,"Join casino","join",false,free and address!="")
