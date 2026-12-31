extends RefCounted
# WebSocket transport. Only the elected host deals cards and settles bets.
const Pose=preload("res://scripts/gestures.gd")
const Bank=preload("res://scripts/bank.gd")
const MAX_STACK=24*Bank.STAKES[-1]
const DEFAULT_DOMAIN="royale-relay-production.up.railway.app"
const LOCAL="127.0.0.1:8787"
const SAVED="user://royale_relay.txt"
var net
var ws:WebSocketPeer
var domain=DEFAULT_DOMAIN
var pending=[]
var op=""
var age=0.
var ping=0.
var failed=false
var public_room=false
var scanned=false
var last_motion={}
var copied=0.
var domain_box:LineEdit
var code_box:LineEdit

func setup(owner):
	net=owner
	if FileAccess.file_exists(SAVED): domain=FileAccess.get_file_as_string(SAVED).strip_edges()
	var config=OS.get_executable_path().get_base_dir().path_join("relay.txt")
	if FileAccess.file_exists(config): domain=FileAccess.get_file_as_string(config).strip_edges()
	if OS.has_environment("ROYALE_RELAY"): domain=OS.get_environment("ROYALE_RELAY")
	domain=normalize(domain)

func normalize(value):
	return value.strip_edges().to_lower().trim_prefix("wss://").trim_prefix("https://").trim_suffix("/").trim_suffix("/royale/v1")

func valid_host(value):
	if value==LOCAL: return true
	var regex=RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9.-]*[.][a-z][a-z0-9-]+(:[0-9]{1,5})?$")
	return value.length()<=160 and regex.search(value)!=null

func field_at(y,hint):
	var box=net.name_box.duplicate(0)
	box.position=Vector2(245,y)
	box.size=Vector2(408,54)
	box.placeholder_text=hint
	box.max_length=176
	box.text=""
	box.add_theme_font_size_override("font_size",17)
	net.g.hud.add_child(box)
	return box

func fields():
	if !domain_box:
		domain_box=field_at(491,"Relay domain  ·  e.g. host.example.com")
		domain_box.text_changed.connect(func(_val):
			if op=="list": close()
			net.found.clear()
			net.page=0
			scanned=false
			net.status="")
		code_box=field_at(387,"Type a code or paste an invite")
		code_box.text_changed.connect(func(value):
			var parts=value.strip_edges().split(" ",false)
			if parts.size()==2 and valid_host(normalize(parts[0])):
				domain_box.text=normalize(parts[0])
				domain_box.text_changed.emit(domain_box.text)
				code_box.text=parts[1]
				code_box.caret_column=code_box.text.length()
			net.code=code_box.text.strip_edges().to_upper())
	domain_box.text=domain
	code_box.text=net.code
	domain_box.show()
	code_box.show()
	unlock(true)

func unlock(on):
	for box in [net.name_box,domain_box,code_box]:
		if box: box.editable=on

func hide_fields():
	if domain_box:
		domain_box.hide()
		code_box.hide()
	unlock(true)

func close():
	if ws: ws.close()
	ws=null
	last_motion.clear()
	pending=[]
	op=""
	copied=0.
	failed=false
	unlock(true)

func begin(action):
	if net.online or op not in ["","list"]: return
	close()
	domain=normalize(domain_box.text)
	domain_box.text=domain
	if !valid_host(domain):
		net.status="Enter the relay domain first, or switch to Local network."
		domain_box.grab_focus()
		return
	net.nickname=net.clean(net.nickname)
	if net.nickname=="": net.nickname="Guest"
	net.name_box.text=net.nickname
	if action=="join" and net.code.length()!=8:
		net.status="Use the eight characters on your invitation."
		code_box.grab_focus()
		return
	op=action
	if op=="list":
		net.status="Looking for open casinos…"
		net.found.clear()
		net.page=0
		pending=["list"]
	else:
		unlock(false)
		net.status="Connecting to the relay…"
		pending=[op,net.nickname,net.code if op=="join" else net.public_listing]
	ws=WebSocketPeer.new()
	ws.inbound_buffer_size=1048576
	ws.outbound_buffer_size=1048576
	ws.max_queued_packets=512
	age=0.
	ping=0.
	var url=("ws://" if domain==LOCAL else "wss://")+domain+"/royale/v1"
	if ws.connect_to_url(url)!=OK: error("Couldn’t open that relay address.")

func remember():
	if net.loopback_test or domain==LOCAL or OS.has_environment("ROYALE_RELAY"): return
	var f=FileAccess.open(SAVED,FileAccess.WRITE)
	if f: f.store_string(domain)

func error(message):
	close()
	if net.online: net.fail(message)
	else:
		net.me=0
		net.status=message

func write(packet):
	if ws and ws.send_text(JSON.stringify(packet))!=OK: failed=true

func send(id,kind,value):
	if !ws or failed: return
	if kind in ["move","world"]:
		if ws.get_current_outbound_buffered_amount()>16384 or last_motion.get(id)==value: return
		last_motion[id]=value
	write(["game",id,kind,value])

func tick(dt):
	if copied>0 and copied<=dt: net.g.hud.queue_redraw()
	copied=maxf(0,copied-dt)
	if !ws: return
	age+=dt
	ping+=dt
	ws.poll()
	if ws.get_ready_state()==WebSocketPeer.STATE_OPEN:
		if pending:
			write(pending)
			pending=[]
		elif ping>=8.:
			write(["ping"])
			ping=0.
	while ws and ws.get_available_packet_count()>0:
		var packet=ws.get_packet()
		if !ws.was_string_packet() or packet.size()>32768:
			error("Incompatible relay response.")
			return
		var msg=JSON.parse_string(packet.get_string_from_utf8())
		if !(msg is Array) or msg.is_empty():
			error("Invalid relay response.")
			return
		age=0.
		handle(msg)
	if ws and (failed or age>25. or ws.get_ready_state()==WebSocketPeer.STATE_CLOSED):
		error("Party connection lost. The host or relay disconnected." if net.online else "Relay unavailable. Check the domain and try Refresh.")

func handle(msg):
	match msg[0]:
		"pong": return
		"error":
			error(str(msg[1]).left(82) if msg.size()==2 else "Couldn’t join that room.")
		"ended": error("The host closed the casino.")
		"rooms":
			if op!="list" or msg.size()!=2 or !(msg[1] is Array): return
			for item in msg[1]:
				if item is Array and item.size()==3 and item[0] is String and item[1] is String and item[2] is float:
					net.found[item[0]]=[net.clean(item[1]),int(item[2]),false]
			net.status=""
			scanned=true
			remember()
			close()
		"room":
			if op not in ["host","join","quick"] or msg.size()!=4 or !(msg[1] is String) or !(msg[2] is float): return
			net.code=msg[1]
			net.me=int(msg[2])
			net.server=net.me==1
			public_room=msg[3]==true
			op="play"
			remember()
			if net.server: net.open_tables()
			else:
				net.status="Waiting for the host…"
				net.deadline=14.
		"arrived":
			if net.server and msg.size()==3 and msg[2] is String:
				var id=int(msg[1])
				net.accepted(id)
				net.process_request(id,"hello",[msg[2],net.code])
		"left":
			if net.server and msg.size()==2:
				last_motion.erase(int(msg[1]))
				net.departed(int(msg[1]))
		"game":
			if op!="play" or msg.size()!=4 or !(msg[1] is float) or !(msg[2] is String): return
			game(int(msg[1]),msg[2],msg[3])

# JSON numbers arrive as floats. Restore whole chips, card indices and numeric seat keys.
func restore(value,depth=0):
	if depth>10: return null
	if value is float and absf(value)<9e15 and floor(value)==value: return int(value)
	if value is Dictionary:
		var result={}
		for key in value:
			result[int(key) if key.is_valid_int() else key]=restore(value[key],depth+1)
		return result
	if value is Array:
		for i in value.size(): value[i]=restore(value[i],depth+1)
	return value

func pack_pose(z,p,y,style):
	return [z,snappedf(p.x,.001),snappedf(p.y,.001),snappedf(p.z,.001),snappedf(y,.001),style]

func pose(data):
	if !(data is Array) or data.size() not in [5,6] or !(data[0] is String) or !net.g.roots.has(data[0]): return []
	for i in range(1,5):
		if !(data[i] is float) or !is_finite(data[i]) or absf(data[i])>10000.: return []
	return [data[0],Vector3(data[1],data[2],data[3]),data[4],Pose.checked(data[5]) if data.size()==6 else Pose.DEFAULT]

func game(id,kind,data):
	if net.server:
		if id<=1 or !net.people.has(id): return
		if kind=="move":
			var p=pose(data)
			if p: net.track(id,p[0],p[1],p[2],p[3])
		elif kind!="hello": net.process_request(id,kind,restore(data))
	elif id==1:
		if kind=="world":
			if !(data is Dictionary): return
			var players={}
			for key in data:
				var p=pose(data[key])
				if p and net.people.has(int(key)): players[int(key)]=p
			net.world(players)
		else:
			data=restore(data)
			if !valid(kind,data):
				error("Incompatible game data. Check both game versions.")
				return
			net.receive(kind,data)

func indices(values,maximum,limit):
	if !(values is Array) or values.size()>limit: return false
	for i in values:
		if !(i is int) or i<0 or i>maximum: return false
	return true

func strings(items,limit):
	if !(items is Array) or items.size()>8: return false
	for item in items:
		if !(item is String) or item.length()>limit: return false
	return true

func amount(value):
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(value) and absf(value)<=1e15

func valid(kind,d):
	match kind:
		"enter","people":
			if !(d is Dictionary) or !d.has(net.me) or !d.has(1) or d.size()>8: return false
			for key in d:
				if !(key is int) or key<1 or !(d[key] is String) or d[key].length()>14: return false
			return kind!="enter" or !net.online
		"notice","reject": return d is String and d.length()<=180
		"answer": return d in ["join","dismiss","wait"]
	if !(d is Array): return false
	match kind:
		"chairs":
			return d.size()==7 and d[0] is Array and d[0].size()==8 and strings(d[1],14) and d[1].size()==8 and d[2] is Array and d[3] is int and d[3]>=0 and d[3]<Bank.STAKES.size()
		"table_denied": return d.size()==2 and d[0] in net.House.GAMES and d[1] is String
		"table":
			if d and d[0] is String:
				match d[0]:
					"lift": return d.size()==3 and d[1] in net.g.club.FLOORS and (d[2]=="" or (d[2] in net.g.club.FLOORS and d[2]!=d[1]))
					"stalls_door": return d.size()==1
					"dimmer": return d.size()==2 and d[1] is int and d[1]>=0 and d[1]<net.g.cinema.auditorium.interior.SETTINGS.size()
					"billboards": return d.size()==2 and indices(d[1],net.g.cinema.archive.TITLES.size()-1,net.g.cinema.archive.DISPLAY.size()) and d[1].size()==net.g.cinema.archive.DISPLAY.size()
					"programme": return net.g.cinema.screening.programme.valid(net.g.cinema.screening,d)
					"booth": return d.size()==2 and d[1] is String and d[1].length()<=100
					"vinyl": return net.g.library.deck.valid(d)
					"suite_vinyl": return net.g.suite_deck.valid(d)
					"parlour": return net.g.library.games.valid(d)
			if d and d[0] is String and d[0]=="screening": return net.g.cinema.screening.valid(d)
			if d and d[0] is String and d[0]=="share": return net.g.snacks.share.valid(d)
			if d and d[0] is String and d[0]=="club": return net.g.club.network.valid(d)
			if d and d[0] is String and d[0]=="match": return net.g.lounge.duels.valid(d)
			if d and d[0] is String and d[0]=="practice": return net.g.lounge.games.valid(d)
			if d.size()!=5 or !(d[0] is Dictionary) or !amount(d[1]) or !amount(d[2]) or !amount(d[3]) or !(d[4] is String): return false
			var info=d[0]
			if !info.has_all(["kind","phase","actor","serial","round","rows","timer","last","event","dealer"]): return false
			if info.kind not in net.House.GAMES or !amount(info.timer) or !(info.last is String): return false
			if !(info.rows is Dictionary) or !info.rows.has(net.me) or info.rows.size()>8 or !indices(info.dealer,52,22): return false
			for row in info.rows.values():
				if !(row is Dictionary) or !row.has_all(["name","color","ready","action","amount","stake","chips","cards","side","settled"]): return false
				if !(row.name is String) or !(row.action is String) or !amount(row.amount): return false
				if !indices([row.color],7,1) or !indices([row.stake],Bank.STAKES.size()-1,1) or !indices([row.side],2,1) or !indices(row.cards,52,22): return false
				if !(row.chips is Array) or row.chips.size()>49: return false
				for chip in row.chips:
					if !(chip is Array) or chip.size()!=3 or !indices([chip[0]],12,1) or chip[1] not in range(-1,37) or !(chip[2] is int) or chip[2]<50 or (chip[0]==9 and chip[1]<0): return false
			if info.event=="start":
				if !info.has_all(["result","order"]) or !(info.order is Array) or info.order.size()>6: return false
				if info.kind=="roulette" and !indices([info.result],36,1): return false
				if info.kind=="toss" and !indices([info.result],1,1): return false
				for item in info.order:
					if !indices(item,51,2) or item.size()!=2 or item[0]>1: return false
			return true
		"hand":
			if d.size()!=3 or !(d[0] is Dictionary): return false
			var hand=d[0]
			if !amount(d[1]) or !(d[2] is int): return false
			var keys=net.Session.VIEW+["local","cards"]
			if hand.size()!=keys.size() or !hand.has_all(keys) or !indices([hand.local,hand.street],7,2) or hand.street>3: return false
			if !strings(hand.cue,24) or !strings(hand.last_action,100) or !(hand.line is String): return false
			if !indices(hand.paid,MAX_STACK,8) or !indices(hand.round_paid,MAX_STACK,8): return false
			if !(hand.actor is int) or hand.actor not in range(-1,8) or !(hand.speaker is int) or hand.speaker not in range(-1,8): return false
			if !indices(hand.board,51,5) or !indices(hand.winners,7,8) or !indices(hand.seats,7,8): return false
			for k in ["cards","paid","round_paid","folded","last_action","ranks"]:
				if !(hand[k] is Array) or hand[k].size()!=8: return false
			for cards in hand.cards:
				if !indices(cards,52,2) or cards.size()!=2: return false
			return true
	return false

func draw(h,free):
	for row in [[263,"Display name   ·   up to 14 characters"],[367,"Join by code   ·   8 characters"],[471,"Relay server   ·   "+("default" if normalize(domain_box.text)==DEFAULT_DOMAIN else "custom")]]:
		h.type_at(245,row[0],413,row[1],17,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	if normalize(domain_box.text)!=DEFAULT_DOMAIN:
		h.button(552,453,101,32,"Reset","reset_relay",false,free,h.PANEL,15)
	h.button(566,283,87,54,"Edit","nickname",false,free,h.PANEL,17)
	h.button(245,570,408,40,"Host visibility     /     "+("Public" if net.public_listing else "Invite only"),"public",false,free,h.PANEL,16)
	h.draw_line(Vector2(696,250),Vector2(696,609),h.EDGE,1)
	h.type_at(743,269,227,"Open casinos",26,h.IVORY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.button(1060,247,128,43,"Refresh","scan",false,op=="",h.PANEL,16)
	if net.found.size()>5: h.button(943,247,105,43,"More ›","more",false,free,h.PANEL,16)
	var j=0
	for code in net.found.keys().slice(net.page*5,net.page*5+5):
		var item=net.found[code]
		h.button(743,306+j*60,445,52,"%s     •     %d/8     •     %s"%[item[0],item[1],code],"pick_"+code,false,free,Color("225046") if code==net.code else Color("302329"),17)
		j+=1
	if !j:
		h.star(964,378,24,h.HONEY)
		h.type_at(744,435,442,"Finding casinos…" if op=="list" else ("No open casinos" if scanned else "Play over the internet"),23,h.IVORY,h.bold)
		h.type_at(744,481,442,"Quick match joins an open casino",18,h.FAINT)
		h.type_at(744,509,442,"or starts a public one for you.",18,h.FAINT)
		h.type_at(744,570,442,"8 PLAYERS    /    5 TABLES    /    $20,000 EACH",14,h.HONEY,h.bold)
	var tip="Public casinos show your name in discovery." if net.public_listing else "Private casinos are invite only. Press Esc during play to copy an invite."
	h.type_at(200,637,1040,net.status if net.status else tip,17,h.MINT,h.bold)
	h.button(245,673,156,52,"Esc   Back","cancel")
	h.button(421,673,245,52,"Host casino","host",false,free)
	h.button(686,673,245,52,"Quick match","quick",true,free)
	h.button(951,673,237,52,"Join casino","join",false,free and net.code!="")
