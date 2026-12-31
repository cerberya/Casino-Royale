extends RefCounted
const P=preload("res://scripts/gestures.gd")
const DURATION=8.
# The host keeps one outstanding offer per pair. Only a reliable acceptance
# spends a handful. Animation snapshots cannot change anyone's portions.
var pending={}
var serial=0
var token=0
var other=0
var giving=false
var waiting=false
var side=0

func reset():
	pending.clear()
	clear()

func clear():
	token=0
	other=0
	giving=false
	waiting=false
	side=0

func seat(net,id):
	if !net.people.has(id) or !net.positions.has(id): return -1
	var p=net.positions[id]
	if p[0]!="cinema" or p[3][P.SEAT]!=P.SEATS.find("film"): return -1
	var hall=net.g.cinema
	var chair=hall.nearest(p[1])
	if Vector2(chair.x-p[1].x,chair.z-p[1].z).length()>1.76: return -1
	return hall.seats.find(chair)

func direction(net,a,b):
	var x=seat(net,a)
	var y=seat(net,b)
	# Five seats per block. Aisle seats never count as neighbours across the gap.
	if x<0 or y<0 or x/5!=y/5 or absi(x-y)!=1: return 0
	var hall=net.g.cinema
	return signi(roundi((hall.seats[y]-hall.seats[x]).dot(hall.local_right)))

func neighbour(g):
	var net=g.party
	var look=-g.cam.global_basis.z.dot(g.cinema.local_right)
	var choice=0
	for who in net.people:
		if who==net.me: continue
		var d=direction(net,net.me,who)
		if d and (!choice or d*look>0.): choice=who
	return choice

func available(g):
	return g.zone=="cinema" and g.seat=="film" and g.screen=="play" and !g.paused and !g.transitioning and !g.watch_up and !g.actions.active and !g.actions.wheel and !g.drag_t and g.service.stage!="sip" and g.snacks.active<0

func press(g):
	var net=g.party
	if !net.online or waiting: return
	if token and giving:
		cancel(g)
		return
	if !available(g): return
	if token:
		if !direction(net,net.me,other): return
		waiting=true
		net.command("table",["cinema","share",[other,token]])
		return
	if !g.snacks.left[0]:
		g.notify("Pick up popcorn at the counter to share.")
		return
	var who=neighbour(g)
	if !who:
		g.notify("Sit next to another guest to share popcorn.")
		return
	waiting=true
	net.command("table",["cinema","share",[who,0]])

func cancel(g):
	if token and !waiting and g.party.online:
		waiting=true
		g.party.command("table",["cinema","share",[other,-token]])

func prompt(h):
	var g=h.game
	var net=g.party
	if !net.online or g.transitioning or g.snacks.active in [0,2,5,6]: return
	var who=other if token else neighbour(g)
	if !who or !net.people.has(who): return
	var d=direction(net,net.me,who)
	if !d: return
	var name=net.people[who]
	var text=""
	if token:
		text="Offering popcorn to "+name+"     •     Y   Cancel" if giving else "Y    Take a handful from "+name
	elif g.snacks.left[0] and available(g):
		if g.clock-g.cinema.entered>4. and -g.cam.global_basis.z.dot(g.cinema.local_right)*d<.32: return
		text="Y    Share popcorn with "+name
	if text.is_empty(): return
	var y=626 if g.clock-g.cinema.entered<4. else 736
	h.plate(450,y,540,44,Color("123d38ed") if token and !giving else h.PANEL,h.HONEY)
	h.type_at(450,y+22,540,("◀    " if d<0 else "")+text+("    ▶" if d>0 else ""),18,h.HONEY,h.bold)

func request(net,id,data):
	if !(data is Array) or data.size()!=2 or !(data[0] is int) or !(data[1] is int): return
	var who=data[0]
	var key=data[1]
	if key==0:
		var free=direction(net,id,who)!=0
		for entry in pending.values():
			if id in [entry.a,entry.b] or who in [entry.a,entry.b]: free=false
		if !free:
			net.send(id,"table",["share","busy",0,0,0])
			return
		serial+=1
		pending[serial]={"a":id,"b":who,"until":Time.get_ticks_msec()+int(DURATION*1000),"seat":seat(net,id),"target":seat(net,who)}
		deliver(net,serial,"offer")
		return
	var k=absi(key)
	if !pending.has(k): return
	var p=pending[k]
	if key<0 and id in [p.a,p.b]: deliver(net,k,"closed")
	elif id==p.b and who==p.a and key>0:
		deliver(net,k,"taken" if valid_pair(net,p) else "closed")

func valid_pair(net,p):
	return Time.get_ticks_msec()<p.until and seat(net,p.a)==p.seat and seat(net,p.b)==p.target

func tick(net):
	if net.server:
		for k in pending.keys():
			if !valid_pair(net,pending[k]): deliver(net,k,"closed")
	if token and (net.g.seat!="film" or net.g.zone!="cinema" or (giving and net.g.snacks.active not in [3,4])): cancel(net.g)

func deliver(net,k,event):
	var p=pending[k]
	if event!="offer": pending.erase(k)
	for id in [p.a,p.b]:
		if net.people.has(id): net.send(id,"table",["share",event,k,p.a,p.b])

func valid(d):
	return d.size()==5 and d[1] in ["busy","offer","closed","taken"] and d[2] is int and d[3] is int and d[4] is int

func receive(g,d):
	var net=g.party
	if !valid(d): return
	if d[1]=="busy":
		waiting=false
		if !token: g.notify("That guest is no longer available.")
		return
	if net.me not in [d[3],d[4]]: return
	var n=g.snacks
	if d[1]=="offer":
		token=d[2]
		giving=net.me==d[3]
		other=d[4] if giving else d[3]
		side=direction(net,net.me,other)
		waiting=false
		if giving:
			if !side or !available(g) or !n.left[0]: return
			n.start(g,4 if side>0 else 3)
		g.toast_time=0.
		return
	if token!=d[2]: return
	if giving and n.active in [3,4]:
		if d[1]=="taken": n.handoff=.46
		else: n.finish()
	if d[1]=="taken":
		if giving:
			n.left[0]=maxi(0,n.left[0]-1)
			g.notify("Handful shared   •   "+str(n.left[0])+" left")
		elif waiting:
			if available(g): n.start(g,6 if side>0 else 5)
			else: n.left[0]+=1
			g.notify("Popcorn from "+net.people.get(other,"your neighbour"))
		g.toast_time=1.36
	clear()
	net.motion=0.
