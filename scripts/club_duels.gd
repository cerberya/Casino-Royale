extends RefCounted
const Bank=preload("res://scripts/bank.gd")
const Lane=preload("res://scripts/tenpin.gd")
const Green=preload("res://scripts/green_match.gd")
const SEATS=["bowl","gallery_game","putt"]
var landing=[]
var states=[]
var level=3
var escrow=[0,0,0]
var practice=false
var confirm=0.
var waiting=false
var cards=[]
var flight=[]
var last_shot=[-1.,-1.]
var heartbeat=0.

func blank(i,v):
	var state={"id":i,"v":v,"phase":"open","ids":[],"names":[],"stake":0,"turn":0,"time":0.,"winner":-1,"reason":"","totals":[0,0],"shots":[0,0],"sequence":[],"frames":[[[]],[[]]],"mask":1023,"roll":[],"serial":0,"line":""}
	if i==2:
		state.card=[[0,0,0],[0,0,0]]
		Green.tee(state,0)
	return state

func reset():
	states=[blank(0,0),blank(1,0),blank(2,0)]
	practice=false
	confirm=0.
	waiting=false
	escrow=[0,0,0]
	flight=[]
	cards=[]

func playing(i):
	return states[i].phase=="live"

func occupied(id):
	for m in states:
		if m.phase in ["offer","live"] and id in m.ids: return true
	return false

func amount():
	return 0 if !level else Bank.STAKES[level-1]

func request(g,id,cmd,a):
	var i=a[0]
	var m=states[i]
	if cmd=="shot": return shoot(g,id,m,a)
	if m.v!=a[1]: return false
	if cmd=="cancel" and m.phase=="offer" and m.ids[0]==id:
		depart(g,id)
		return true
	if cmd in ["offer","accept"]:
		if occupied(id) or a.size()!=4 or !g.club.network.affordable(g,id,a[2],a[3]): return false
		if cmd=="offer":
			if m.phase not in ["open","end"]: return false
			m=blank(i,m.v)
			states[i]=m
			m.phase="offer"
			m.stake=a[2]
			m.ids=[id]
			m.names=[g.party.people[id]]
			publish(g,m)
			return true
		if m.phase!="offer" or m.stake!=a[2] or !g.club.network.seated(g,m.ids[0],i): return false
		m.ids.append(id)
		m.names.append(g.party.people[id])
		m.phase="live"
		if i==2: Green.tee(m,0)
		elif i==0:
			cards=[Lane.new(),Lane.new()]
			m.time=45.
		else:
			last_shot=[-1.,-1.]
			m.time=23.
			for j in 12:
				var n=randi_range(0,14)
				if j and n==m.sequence[-1]: n=(n+1)%15
				m.sequence.append(n)
		publish(g,m)
		return true
	if cmd=="putt" and i==2 and playing(i) and m.ids[m.turn]==id and !m.roll and m.time>0:
		if a.size()!=5 or !g.lounge.games.numbers(a,2,3,1.): return false
		landing=Green.launch(m,a)
		if !landing: return false
		publish(g,m)
		return true
	if cmd=="roll" and i==0 and playing(i) and m.ids[m.turn]==id and m.roll.is_empty():
		if a.size()!=5 or !g.lounge.games.numbers(a,2,3,1.) or a[4]<0: return false
		m.roll=a.slice(2)
		m.serial+=1
		flight=Lane.new().simulate_throw(m.mask,m.roll)
		m.time=flight[2]
		publish(g,m)
		return true
	return false

func finish(g,m,winner,reason):
	m.phase="end"
	m.winner=winner
	m.time=0.
	m.reason=reason
	m.roll=[]
	publish(g,m)

func compare_scores(g,m):
	var diff=m.totals[0]-m.totals[1]
	finish(g,m,-1 if diff==0 else (0 if diff>0 else 1),"Final score")

func depart(g,id):
	for m in states:
		if id not in m.ids: continue
		if m.phase=="offer":
			states[m.id]=blank(m.id,m.v)
			publish(g,states[m.id])
		elif m.phase=="live": finish(g,m,1-m.ids.find(id),"Forfeit")

func land(g,m):
	var card=cards[m.turn]
	var frame=card.frames.size()
	card.record_roll(flight[0])
	m.line=m.names[m.turn]+"   •   "+card.message
	m.totals[m.turn]=card.total()
	m.frames[m.turn]=card.frames.duplicate(true)
	m.mask=1023 if card.fresh else flight[1]
	m.roll=[]
	if card.finished and m.turn==1:
		compare_scores(g,m)
		return
	if card.finished or card.frames.size()>frame: m.turn=1-m.turn
	m.time=45.
	publish(g,m)

# Every shooter plays the same twelve moving targets in the same order.
# A report is a timed point on the target plane. Only the host awards hits.
func center(n,t):
	return Vector2((n%5-2)*1.56+sin(t*2.57+n)*.74,1.23+(n/5)*.52)

func shoot(g,id,m,a):
	if m.id!=1 or m.phase!="live" or id not in m.ids or a.size()!=5: return false
	var j=m.ids.find(id)
	if a[1]!=m.shots[j] or m.shots[j]>=12 or !g.lounge.games.numbers(a,2,3,24.): return false
	var t=a[2]
	if t<0 or t>20. or absf(t-(20.-m.time))>.92 or t-last_shot[j]<.118: return false
	last_shot[j]=t
	var n=m.sequence[m.totals[j]]
	if center(n,t).distance_to(Vector2(a[3],a[4]))<=.334: m.totals[j]+=1
	m.shots[j]+=1
	if m.shots.min()==12: compare_scores(g,m)
	else: publish(g,m)
	return true

func tick(g,dt):
	heartbeat-=dt
	for m in states:
		if m.phase!="live": continue
		m.time=maxf(0.,m.time-dt)
		if g.party.server:
			if m.time<=0:
				if m.id==1: compare_scores(g,m)
				elif m.id==2 and m.roll: Green.land(g,self,m,landing)
				elif m.roll: land(g,m)
				else: finish(g,m,1-m.turn,"Turn timed out")
			elif heartbeat<=0: publish(g,m,false)
	if heartbeat<=0: heartbeat=.52
	if practice: return
	if g.seat=="bowl" and playing(0) and !g.transitioning:
		g.club.bowl.tick(g,minf(.05,dt))
	if g.seat=="gallery_game" and playing(1): pose_range(g,dt)

func pose_range(g,dt):
	var m=states[1]
	var a=g.club.midway
	a.flash=maxf(0.,a.flash-dt)
	a.ring=maxf(0.,a.ring-dt)
	var slot=maxi(0,m.ids.find(g.party.me))
	if m.ids.find(g.party.me)<0 and m.shots[0]>=12: slot=1
	var idx=m.totals[slot]
	var n=m.sequence[idx] if m.shots[slot]<12 and m.time<=20 and m.time>0 else -1
	a.show_target(n)
	a.hinges(dt)
	if n>=0: a.targets[n].position.x=center(n,20.-m.time).x

func publish(g,m,change=true):
	if change:
		m.v+=1
		apply(g,m)
	g.club.network.send(g,0,"duel",m)

func receive(g,m):
	var old=states[m.id]
	if m.v<old.v: return
	if m.v==old.v:
		old.time=m.time
		return
	states[m.id]=m
	apply(g,m)

func apply(g,m):
	var i=m.id
	var slot=m.ids.find(g.party.me)
	if i==2 and !(practice and g.seat=="putt"): Green.sync(g,m)
	if g.seat==SEATS[i]:
		waiting=false
		if !practice:
			if !i: pose_lane(g,m)
			elif i==1 and m.phase!="live": g.club.midway.cancel()
	if slot<0: return
	if m.phase=="live":
		if !escrow[i]:
			escrow[i]=m.stake
			g.bank.balance-=m.stake
		if i==1 and m.totals[slot]>=8 and !g.club.midway.won: g.club.midway.award(g)
	elif m.phase=="end":
		if i==1 and m.totals[slot]>=8 and !g.club.midway.won: g.club.midway.award(g)
		var payout=escrow[i]*(1 if m.winner<0 else (2 if m.winner==slot else 0))
		escrow[i]=0
		if payout: g.club.network.credit(g,payout)
		g.sfx("bell",-14)

func pose_lane(g,m):
	var b=g.club.bowl
	if b.rolling:
		b.rolling=false
		g.transitioning=.33
	b.sync_rack(m.mask)
	b.finished=false
	b.frames=m.frames[m.turn].duplicate(true)
	b.message=""
	if m.roll:
		b.aim=m.roll[0]
		b.curve=m.roll[1]
		b.charge=m.roll[2]
		b.launch(g)
		# A spectator can arrive mid-roll.
		var advance=maxf(0.,18.66/(6.+5.*b.charge)+.94-m.time)
		while advance>.02 and b.rolling:
			b.tick(g,.02)
			advance-=.02

func view(g):
	practice=false
	confirm=0.
	waiting=false
	if g.seat=="bowl":
		g.club.bowl.reset()
		pose_lane(g,states[0])
	elif g.seat=="putt": Green.sync(g,states[2])
	else: g.club.midway.cancel()

func leave(g,i):
	var m=states[i]
	if !g.party.closing and !practice:
		if m.phase=="live" and g.party.me in m.ids and confirm<=g.clock:
			confirm=g.clock+3.
			return false
		if g.party.me in m.ids or waiting: g.party.command("table",["club","out",[i,m.v]])
	if i==2:
		if practice: Green.sync(g,m)
		else: g.rooftop.putt.cancel()
	elif i==0:
		g.club.bowl.sync_rack(1023)
		g.club.bowl.reset()
	else: g.club.midway.cancel()
	practice=false
	waiting=false
	return true

func putt(g,aim,charge):
	waiting=true
	g.party.command("table",["club","putt",[2,states[2].v,aim.x,aim.y,charge]])

func roll(g):
	var b=g.club.bowl
	var m=states[0]
	waiting=true
	g.party.command("table",["club","roll",[0,m.v,b.aim,b.curve,b.charge]])

func can_roll(g,m):
	return m.phase=="live" and m.ids[m.turn]==g.party.me and !m.roll and !waiting

func input(g,e):
	var i=SEATS.find(g.seat)
	var m=states[i]
	if practice:
		if i==2: g.rooftop.putt.input(g,e)
		elif i: g.club.midway.input(g,e)
		else: g.club.bowl.input(g,e)
		return
	if i==2:
		if can_roll(g,m): g.rooftop.putt.input(g,e,self)
		return
	if !i:
		if can_roll(g,m): g.club.bowl.input(g,e)
		return
	if m.phase!="live" or g.party.me not in m.ids or waiting: return
	if !(e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed): return
	var a=g.club.midway
	if a.flash>0 or a.rising>.046 or a.current<0 or m.time>20. or m.time<=0: return
	var plane=a.targets[a.current].to_global(Vector3(0,.69,.063))
	var ray=g.cam.project_ray_normal(e.position)
	var p=g.cam.global_position+ray*((plane.z-g.cam.global_position.z)/ray.z)
	p=g.roots.arcade.to_local(p)
	var t=20.-m.time
	a.impact=e.position
	a.flash=.15
	g.sfx("tap",-11,.71)
	if center(a.current,t).distance_to(Vector2(p.x,p.y))<=.334:
		a.ring=.22
		g.sfx("chip",-14,1.18)
	waiting=true
	g.party.command("table",["club","shot",[1,m.shots[m.ids.find(g.party.me)],t,p.x,p.y]])

func action(g,id):
	var i=SEATS.find(g.seat)
	var m=states[i]
	if practice:
		if i==2: g.rooftop.putt.action(g,id)
		elif i: g.club.midway.action(g,id)
		else: g.club.bowl.action(g,id)
		return
	if waiting or playing(i): return
	if id=="solo" and (g.party.me not in m.ids or m.phase=="end"):
		practice=true
		if i==2: g.rooftop.putt.reset()
		elif !i: g.club.bowl.reset()
		return
	if id in ["plus","minus"] and m.phase!="offer":
		level=clampi(level+(1 if id=="plus" else -1),0,Bank.STAKES.size())
	elif id in ["challenge","cancel"]:
		var cmd="accept" if m.phase=="offer" else "offer"
		if id=="cancel": cmd="cancel"
		var stake=m.stake if m.phase=="offer" else amount()
		if cmd!="cancel" and g.bank.balance<stake: return
		waiting=true
		g.party.command("table",["club",cmd,[i,m.v,stake,g.bank.balance]])

func draw(h):
	var g=h.game
	var i=SEATS.find(g.seat)
	var m=states[i]
	if practice:
		if i==2: g.rooftop.putt.draw(h)
		elif i: g.club.midway.draw(h)
		else: g.club.bowl.draw(h)
		return
	var slot=m.ids.find(g.party.me)
	if i==2 and m.phase in ["live","end"]:
		Green.draw(h,self,m,slot)
		if m.phase=="live":
			h.button(28,24,158,43,"E    Leave","leave")
			return
	if m.phase!="live":
		h.button(28,24,158,43,"E    Leave","leave")
		preload("res://scripts/club_panel.gd").lobby(h,self,m,slot)
		return
	if !i: g.club.bowl.draw(h,true,can_roll(g,m))
	else: h.button(28,24,158,43,"E    Leave","leave")
	preload("res://scripts/club_panel.gd").match_hud(h,self,m,slot)

func valid(m):
	if !(m is Dictionary) or !m.has_all(blank(0,0).keys()): return false
	if !(m.id is int and m.id in [0,1,2] and m.v is int and m.phase in ["open","offer","live","end"]): return false
	if !(m.turn is int and m.turn in [0,1] and m.winner is int and m.winner in [-1,0,1]): return false
	if !(m.stake is int and (m.stake==0 or m.stake in Bank.STAKES) and m.mask is int and m.serial is int): return false
	if typeof(m.time) not in [TYPE_INT,TYPE_FLOAT] or !(m.time>=0 and m.time<=46): return false
	if !(m.line is String and m.reason is String) or m.line.length()>64 or m.reason.length()>32: return false
	var count=0 if m.phase=="open" else (1 if m.phase=="offer" else 2)
	if !(m.ids is Array and m.names is Array) or m.ids.size()!=count or m.names.size()!=count: return false
	for j in count:
		if !(m.ids[j] is int and m.names[j] is String) or m.names[j].length()>14: return false
	if !(m.frames is Array and m.frames.size()==2 and m.roll is Array and m.roll.size() in [0,3]): return false
	for value in m.roll:
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or !is_finite(value) or absf(value)>1: return false
	for array in [m.totals,m.shots,m.sequence]:
		if !(array is Array): return false
		for n in array:
			if !(n is int) or n<0 or n>(99999 if m.id==2 else 300): return false
	if m.shots.size()!=2 or m.shots.max()>12 or m.totals.size()!=2: return false
	if m.id==2: return Green.valid(m)
	if m.id and (m.totals[0]>m.shots[0] or m.totals[1]>m.shots[1]): return false
	if m.id and count==2 and (m.sequence.size()!=12 or m.sequence.max()>14): return false
	for frames in m.frames:
		if !(frames is Array) or frames.size()>10: return false
		for frame in frames:
			if !(frame is Array) or frame.size()>3: return false
			for n in frame:
				if !(n is int) or n<0 or n>10: return false
	return true
