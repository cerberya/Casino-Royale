extends RefCounted
const Rules=preload("res://scripts/match_rules.gd")
const MatchPanel=preload("res://scripts/match_panel.gd")
const Bank=preload("res://scripts/bank.gd")
const IDS=["pool0","pool1","darts0","darts1","darts2"]
var states=[]
var escrow=[0,0,0,0,0]
var level=3
var safety=false
var confirm=0.
var think=.0
var npc_plan=[]
var rng=RandomNumberGenerator.new()

func _init():
	rng.randomize()
	reset()

func reset():
	states=[]
	for i in IDS.size(): states.append(Rules.blank())
	escrow=[0,0,0,0,0]
	clear_call()

func clear_call():
	safety=false
	confirm=0.

func me(g):
	return g.party.me if g.party.online else 1

func active(g):
	var i=IDS.find(g.seat)
	return i>=0 and states[i].phase=="play"

func my_turn(g,m):
	return m.phase=="play" and m.players[m.turn]==me(g)

func occupied(id):
	for m in states:
		if m.phase in ["offer","play"] and id in m.players: return true
	return false

func amount():
	return Bank.STAKES[level-1] if level else 0

func can_aim(g):
	var i=IDS.find(g.seat)
	if i<0: return false
	var m=states[i]
	if m.phase=="free": return i>=2 or (!g.lounge.current.scratch and !g.lounge.current.result)
	return my_turn(g,m) and !m.hand

func send(g,i,cmd,args=[]):
	var payload=[states[i].version,cmd]+args
	if g.party.online: g.party.command("table",[IDS[i],"match",payload])
	else: request(g,1,IDS[i],payload)

func action(g,id):
	var i=IDS.find(g.seat)
	if i<0: return
	var m=states[i]
	match id:
		"plus","minus":
			if m.phase in ["free","done"]:
				level=clampi(level+(1 if id=="plus" else -1),0,Bank.STAKES.size())
				g.sfx("chip",-9)
		"challenge":
			var stake=m.stake if m.phase=="offer" else amount()
			if stake>g.bank.balance:
				g.notify("Choose a stake you can cover.")
				return
			send(g,i,"accept" if m.phase=="offer" else "offer",[stake,g.bank.balance])
		"withdraw": send(g,i,"withdraw")
		"rebet":
			if m.phase=="done": send(g,i,"release")
			elif m.phase=="free": g.lounge.restart(g)
		"safe":
			clear_call()
			safety=true
			g.lounge.cancel()

func leave(g):
	var i=IDS.find(g.seat)
	if i<0: return true
	var m=states[i]
	if m.phase=="play" and me(g) in m.players and !(g.party.online and g.party.closing):
		if confirm<=g.clock:
			confirm=g.clock+3.
			g.notify("Press E again to forfeit the match.")
			return false
	if g.party.online or m.phase in ["offer","play"]:
		send(g,i,"exit")
	clear_call()
	return true

func depart(g,id):
	for i in IDS.size():
		var m=states[i]
		if id not in m.players: continue
		if m.phase=="offer":
			states[i]=Rules.blank(m.version)
			update(g,i)
		elif m.phase=="play":
			Rules.finish(m,1-m.players.find(id),"Opponent forfeited")
			update(g,i)

func valid_seat(g,id,seat):
	var room="library" if seat=="darts2" else "coin"
	if id==1: return g.zone==room and g.seat==seat
	var info=g.party.positions.get(id,[])
	return info and info[0]==room and g.party.Pose.SEATS[info[3][g.party.Pose.SEAT]]==seat

func request(g,id,seat,msg):
	var i=IDS.find(seat)
	if i<0 or !(msg is Array) or msg.size()<2 or !(msg[0] is int) or !(msg[1] is String): return
	var m=states[i]
	if msg[1]=="exit":
		depart(g,id)
		return
	if !valid_seat(g,id,seat) or msg[0]!=m.version: return
	var item=g.lounge.games.tables(g)[i]
	if msg[1]=="withdraw":
		if m.phase=="offer" and m.players[0]==id: depart(g,id)
		return
	if (item.rolling if i<2 else item.flight>0): return
	if msg[1]=="release" and m.phase=="done":
		states[i]=Rules.blank(m.version)
		item.reset()
		update(g,i,true)
		return
	if msg[1] in ["offer","accept"]:
		if occupied(id) or msg.size()!=4 or !(msg[2] is int) or (msg[2]!=0 and msg[2] not in Bank.STAKES): return
		if typeof(msg[3]) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(msg[3]) or msg[3]<msg[2]: return
		if id==1 and g.bank.balance<msg[2]: return
		var who=g.party.people.get(id,"You")
		if msg[1]=="offer":
			if m.phase not in ["free","done"]: return
			m=Rules.blank(m.version)
			states[i]=m
			m.players=[id]
			m.names=[who]
			m.phase="offer"
			m.stake=msg[2]
			if g.party.online:
				update(g,i)
				return
			m.players.append(-1)
			m.names.append("Jules" if i<2 else "Mae")
		else:
			if m.phase!="offer" or msg[2]!=m.stake: return
			m.players.append(id)
			m.names.append(who)
		m.phase="play"
		m.message="Opening break" if i<2 else "501   •   Double out"
		item.reset()
		update(g,i,true)
		return
	if m.phase!="play" or m.players[m.turn]!=id: return
	if msg[1]=="place" and msg.size()==4 and i<2 and m.hand and g.lounge.games.numbers(msg,2,2,1.4):
		var white=Vector2(msg[2],msg[3])
		if !item.clear_at(white,false,0): return
		item.place_white(white)
		m.hand=0
		m.message="Cue ball placed"
		update(g,i,true)
	elif msg[1]=="play" and msg.size()==6 and g.lounge.games.numbers(msg,2,2,6.) and msg[4] is int and msg[5] is int:
		shoot(g,i,Vector2(msg[2],msg[3]),msg[4],msg[5])

func shoot(g,i,v,n,_k):
	var t=g.lounge.games.tables(g)[i]
	var m=states[i]
	if i<2:
		if m.hand or v.length()<.1 or v.length()>6.01: return
		m.target=Rules.target(m,t)
		m.safety=n==-1 and !m.opening and m.target!=8
		t.strike(g,v)
	else:
		if v.length()>.659: return
		if !m.count: t.reset()
		t.throw_dart(g,Vector3(v.x,v.y,0))
	update(g,i,true)

func resolve(g,i,item):
	var m=states[i]
	if m.phase!="play": return
	if i<2:
		Rules.rack(m,item)
		if m.hand: item.balls[0].hide()
	else: Rules.dart(m,item)
	update(g,i)

func tick(g,dt):
	if g.party.online: return
	var i=IDS.find(g.seat)
	if i<0: return
	var m=states[i]
	if m.phase!="play" or m.players[m.turn]!=-1: return
	var item=g.lounge.current
	if (item.rolling if i<2 else item.flight>0): return
	think-=dt
	if i<2 and !m.hand:
		if !npc_plan: npc_plan=Rules.plan(m,item,rng)
		if npc_plan:
			var t=clampf(1.-think/1.42,0.,1.)
			var angle=.24*sin(7.*t)*pow(1.-t,2)
			var backswing=.22+.18*sin(t*15.)+.52*smoothstep(.58,.9,t)
			item.show_cue(npc_plan[0].normalized().rotated(angle),backswing*(1.-smoothstep(.91,1.,t)))
	if think>0: return
	if i>=2:
		shoot(g,i,Rules.dart_aim(m,item,rng),0,-1)
	elif m.hand:
		for j in 120:
			var p=Vector2(rng.randf_range(-1.18,1.17),rng.randf_range(-.53,.53))
			if item.clear_at(p,false,0):
				item.place_white(p)
				m.hand=0
				update(g,i)
				return
	else:
		if npc_plan: shoot(g,i,npc_plan[0],0,-1)

func update(g,i,physical=false):
	var m=states[i]
	m.version+=1
	apply_local(g,i)
	npc_plan=[]
	think=1.42 if i<2 else 1.04
	if !g.party.online: return
	if physical:
		g.lounge.games.serial[i]+=1
		g.lounge.games.publish(g,i)
	for id in g.party.people:
		if id!=1: sync(g,i,id)

func sync(g,i,id):
	g.party.send(id,"table",["match",i,states[i]])

func apply_local(g,i):
	var m=states[i]
	if g.seat==IDS[i]:
		clear_call()
		g.lounge.cancel()
	var slot=m.players.find(me(g))
	if slot<0: return
	if m.phase=="play" and !escrow[i] and m.stake:
		escrow[i]=m.stake
		g.bank.balance-=m.stake
		g.sfx("chip",-7)
	if m.phase=="done":
		if slot==m.winner: g.bank.balance+=escrow[i]*2
		escrow[i]=0
		g.sfx("chip",-5,1.17 if slot==m.winner else .8)

static func valid(data):
	if data.size()!=3 or !(data[1] is int) or data[1]<0 or data[1]>=IDS.size() or !(data[2] is Dictionary): return false
	var m=data[2]
	if !m.has_all(Rules.blank().keys()) or !(m.version is int) or m.phase not in ["free","offer","play","done"]: return false
	if !(m.stake is int) or (m.stake!=0 and m.stake not in Bank.STAKES): return false
	if !(m.players is Array) or !(m.names is Array) or !(m.message is String) or m.message.length()>96: return false
	var count=0 if m.phase=="free" else (1 if m.phase=="offer" else 2)
	if m.players.size()!=count or m.names.size()!=count: return false
	for j in count:
		if !(m.players[j] is int) or !(m.names[j] is String) or m.names[j].length()>14: return false
	for vals in [m.left,m.groups]:
		if !(vals is Array) or vals.size()!=2: return false
		for n in vals:
			if !(n is int) or n<0 or n>501: return false
	for n in [m.turn,m.winner,m.count,m.hand,m.target,m.pocket,m.called,m.visit]:
		if !(n is int): return false
	return m.turn in [0,1] and m.winner in ( [0,1] if m.phase=="done" else [-1] ) and m.count in [0,1,2,3] and m.groups.max()<=2 and m.opening is bool and m.safety is bool

func receive(g,data):
	if g.party.server or !valid(data): return
	var i=data[1]
	var next=data[2]
	if next.version<=states[i].version: return
	states[i]=next
	apply_local(g,i)

func click(g,item,p,pressed):
	var i=IDS.find(g.seat)
	var m=states[i]
	if m.phase=="free":
		if i>=2: return false
		if item.result: return true
		if !item.scratch or item.rolling: return false
		if pressed:
			var pos=item.pointer(g,p)
			if item.clear_at(pos,false,0): g.lounge.games.place(g,pos)
			else: g.notify("Choose clear felt.")
		return true
	if !my_turn(g,m): return true
	if i>=2 or item.rolling: return false
	if !pressed: return !item.aiming
	if m.hand:
		var white=item.pointer(g,p)
		if item.clear_at(white,false,0): send(g,i,"place",[white.x,white.y])
		else: g.notify("Choose clear felt.")
		return true
	return false

func panel(h,item):
	return MatchPanel.draw(h,self,item)
