extends RefCounted
# Practice tables use the same reliable table channel as the casino.
# The host owns the balls, the throw in progress and the three-dart total.
const IDS=["pool0","pool1","darts0","darts1","darts2"]
var timers=[0.,0.]
var serial=[0,0,0,0,0]

func tables(g):
	return g.lounge.pools+g.lounge.boards

func clear():
	serial=[0,0,0,0,0]
	timers=[0.,0.]

func play(g,v=null):
	var i=IDS.find(g.seat)
	if i<0: return
	var d=g.lounge.duels
	if d.states[i].phase!="free":
		if v!=null and d.my_turn(g,d.states[i]):
			# Preserve the message layout used by darts and previous pool clients.
			d.send(g,i,"play",[v.x,v.y,-1 if d.safety else 0,-1])
		return
	var move=[serial[i]]
	if v!=null: move.append_array([v.x,v.y])
	if g.party.online: g.party.command("table",[g.seat,"practice",move])
	else: request(g,1,g.seat,move)

func place(g,p):
	var i=IDS.find(g.seat)
	var move=[serial[i],p.x,p.y,"place"]
	if g.party.online: g.party.command("table",[g.seat,"practice",move])
	else: request(g,1,g.seat,move)

func request(g,id,seat,move):
	var i=IDS.find(seat)
	if i<0 or !(move is Array) or move.size() not in [1,3,4] or !(move[0] is int) or move[0]!=serial[i]: return
	if g.lounge.duels.states[i].phase!="free": return
	if id!=1:
		var p=g.party.positions.get(id,[])
		if !p or p[0]!=("library" if i==4 else "coin") or g.party.Pose.SEATS[p[3][g.party.Pose.SEAT]]!=seat: return
	var item=tables(g)[i]
	if (item.rolling if i<2 else item.flight>0): return
	if move.size()==1:
		item.reset()
	elif move.size()==4:
		if i>=2 or move[3]!="place" or !item.scratch or item.result or !numbers(move,1,2,1.4): return
		var p=Vector2(move[1],move[2])
		if !item.clear_at(p,false,0): return
		item.place_white(p)
	else:
		if !numbers(move,1,2,6.1): return
		var v=Vector2(move[1],move[2])
		if i<2:
			if item.scratch or item.result or item.sunk>=15 or v.length()>6.01 or v.length()<.1: return
			item.strike(g,v)
		else:
			if item.scores.size()>=3 or v.length()>.659: return
			item.throw_dart(g,Vector3(v.x,v.y,0))
	serial[i]+=1
	if g.party.online: publish(g,i)

func tick(g,dt):
	var items=tables(g)
	for i in IDS.size():
		var item=items[i]
		var busy=item.rolling if i<2 else item.flight>0
		if !busy and g.zone!=("library" if i==4 else "coin"): continue
		item.tick(g,dt)
		if !busy: continue
		var stopped=!item.rolling if i<2 else !item.flight
		if stopped and (!g.party.online or g.party.server):
			if i<2 and g.lounge.duels.states[i].phase=="free": item.finish_practice()
			else: g.lounge.duels.resolve(g,i,item)
		if !g.party.server: continue
		if i<2:
			timers[i]-=dt
			if item.rolling and timers[i]>0.: continue
			timers[i]=.2
		elif item.flight: continue
		publish(g,i)

func publish(g,i,who=0):
	var item=tables(g)[i]
	var data=["practice",i,serial[i]]
	if i<2:
		data.append_array([item.shots,item.rolling,item.scratch])
		for j in 16:
			var p=item.pos[j]
			var v=item.vel[j]
			data.append_array([item.balls[j].visible,p.x,p.y,v.x,v.y])
		data.append_array([item.practice_group,item.result])
	else:
		data.append_array([item.best,item.flight])
		for j in item.scores.size()+int(item.flight>0.):
			var p=item.target if j==item.scores.size() else item.darts[j].position
			data.append_array([p.x,p.y])
	for id in g.party.people:
		if id!=1 and (!who or who==id): g.party.send(id,"table",data)

static func numbers(data,start,n,limit):
	for j in range(start,start+n):
		if typeof(data[j]) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(data[j]) or absf(data[j])>limit: return false
	return true

static func valid(d):
	if d.size()<5 or !(d[1] is int) or d[1]<0 or d[1]>=IDS.size() or !(d[2] is int) or d[2]<0: return false
	if d[1]<2:
		if d.size() not in [86,88] or !(d[3] is int) or d[3]<0 or !(d[4] is bool) or !(d[5] is bool): return false
		if d.size()==88 and (!(d[86] is int) or !(d[87] is int) or d[86] not in [0,1,2] or d[87] not in [-1,0,1]): return false
		for i in 16:
			if !(d[6+i*5] is bool) or !numbers(d,7+i*5,2,1.5) or !numbers(d,9+i*5,2,7.): return false
		return true
	return d.size() in [5,7,9,11] and d[3] is int and d[3]>=0 and d[3]<=180 and numbers(d,4,1,.361) and d[4]>=0 and (d[4]==0 or d.size()>5) and numbers(d,5,d.size()-5,.66)

func receive(g,d):
	if g.party.server or !valid(d): return
	var i=d[1]
	var item=tables(g)[i]
	var changed=serial[i]!=d[2]
	serial[i]=d[2]
	if i<2:
		if changed and !d[4]: item.cancel()
		item.shots=d[3]
		item.rolling=d[4]
		item.scratch=d[5]
		item.practice_group=d[86] if d.size()==88 else 0
		item.result=d[87] if d.size()==88 else 0
		item.sunk=0
		for j in 16:
			var k=6+j*5
			item.balls[j].visible=d[k]
			if j>0 and !d[k]: item.sunk+=1
			item.pos[j]=Vector2(d[k+1],d[k+2])
			item.vel[j]=Vector2(d[k+3],d[k+4])
			item.balls[j].position=item.xyz(item.pos[j])
		if changed and item.rolling:
			item.follow_through(item.vel[0])
			if g.zone=="coin": g.sfx("tap",-7,.93)
	else:
		item.reset()
		item.best=d[3]
		for j in (d.size()-5)/2:
			var p=Vector3(d[5+j*2],d[6+j*2],0)
			if d[4]>0 and j*2+7==d.size():
				item.throw_dart(g,p)
				item.flight=d[4]
			else:
				var n=item.score(Vector2(p.x,p.y))
				item.scores.append(n)
				item.total+=n
				item.darts[j].show()
				item.darts[j].position=p
				item.darts[j].rotation=Vector3(-.206,.097,.54)
