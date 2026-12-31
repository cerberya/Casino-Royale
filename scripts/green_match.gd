extends RefCounted
const Green=preload("res://scripts/putting.gd")
const Bank=preload("res://scripts/bank.gd")

static func tee(m,n):
	m.hole=n
	var p=Green.TEES[n]
	m.lies=[[p.x,p.y],[p.x,p.y]]
	m.done=[false,false]
	m.turn=n%2
	m.time=45.

static func lie(m,j):
	return Vector2(m.lies[j][0],m.lies[j][1])

static func launch(m,a):
	var direction=Vector2(a[2],a[3])
	if absf(direction.length()-1.)>.002 or a[4]<0: return []
	var sim=Green.new()
	sim.hole=m.hole
	sim.pos=lie(m,m.turn)
	sim.charge=a[4]
	sim.velocity=direction.normalized()*sim.power()
	var frames=0
	while sim.velocity!=Vector2.ZERO and frames<300:
		sim.advance(1./60.)
		frames+=1
	m.roll=a.slice(2)
	m.time=.54+frames/60.
	m.card[m.turn][m.hole]+=1
	m.totals[m.turn]+=1
	return [sim.pos,sim.sunk]

static func land(g,d,m,result):
	var i=m.turn
	m.roll=[]
	m.lies[i]=[result[0].x,result[0].y]
	m.done[i]=result[1]
	m.line=m.names[i]+(" holed out" if result[1] else " putted")
	m.time=45.
	if m.done[0] and m.done[1]:
		if m.hole==2:
			var diff=m.totals[0]-m.totals[1]
			d.finish(g,m,-1 if !diff else (0 if diff<0 else 1),"Fewest strokes")
			return
		tee(m,m.hole+1)
	elif !m.done[1-i]: m.turn=1-i
	d.publish(g,m)

static func sync(g,m):
	var p=g.rooftop.putt
	p.reset()
	if m.phase!="live": return
	p.start(m.hole)
	p.pos=lie(m,m.turn)
	p.ball.position=p.xyz(p.pos)
	var off=lie(m,1-m.turn)
	p.other.visible=!m.done[1-m.turn] and off.distance_to(p.pos)>2*p.R
	p.other.position=p.xyz(off)
	if m.roll:
		p.aim=Vector2(m.roll[0],m.roll[1]).normalized()
		p.charge=m.roll[2]
		p.swing=.15

static func valid(m):
	if !m.has_all(["card","lies","done","hole"]) or !(m.hole is int and m.hole in [0,1,2]): return false
	for a in [m.card,m.lies,m.done]:
		if !(a is Array and a.size()==2): return false
	for i in 2:
		var row=m.card[i]
		if !(row is Array and row.size()==3 and m.done[i] is bool): return false
		for v in row:
			if !(v is int and v>=0 and v<=99999): return false
		if row[0]+row[1]+row[2]!=m.totals[i]: return false
		if !(m.lies[i] is Array and m.lies[i].size()==2): return false
		for x in m.lies[i]:
			if typeof(x) not in [TYPE_FLOAT,TYPE_INT] or !is_finite(x) or absf(x)>5.: return false
	return true

static func draw(h,d,m,slot):
	var g=h.game
	var live=m.phase=="live"
	var turn=slot==m.turn
	var y=10 if live else 170
	h.plate(305,y,830,112,Color("101722fa"),h.EDGE)
	h.type_at(326,y+21,252,"PELIDES   /   PAR 9",15,h.HONEY,h.bold)
	for i in 4:
		h.type_at(581+72*i,y+21,72,["1","2","3","Total"][i],16,h.HONEY,h.bold)
	for j in 2:
		var tint=h.MINT if live and m.turn==j else h.IVORY
		var line=y+54+34*j
		h.type_at(321,line,260,m.names[j]+("   (you)" if j==slot else ""),18,tint,h.bold)
		for i in 3:
			var n=m.card[j][i]
			var active=live and i==m.hole and !m.done[j]
			h.type_at(581+72*i,line,72,str(n) if n or active else "–",18,h.HONEY if active else tint,h.bold)
		h.type_at(797,line,72,str(m.totals[j]),20,tint,h.bold)
	h.type_at(879,y+27,240,"Pot   "+Bank.money(2*m.stake) if m.stake else "Friendly",17,h.HONEY,h.bold)
	h.type_at(879,y+58,240,"Hole %d   •   Par %d"%[m.hole+1,Green.PAR[m.hole]] if live else "Final card",18,h.IVORY,h.bold)
	if !live: return
	var label="In play" if m.roll else ("Your turn" if turn else m.names[m.turn]+" to putt")
	if !m.roll: label+="   ·   %ds"%ceili(m.time)
	h.type_at(867,y+87,265,label,16,h.MINT,h.bold)
	if d.confirm>g.clock or !d.can_roll(g,m):
		h.plate(405,715,630,52)
		var hint="White ball in play    •    Gold marks the other ball"
		if m.roll: hint=m.names[m.turn]+"   •   Stroke "+str(m.card[m.turn][m.hole])
		elif slot<0: hint="Spectating    •    "+hint
		elif m.line: hint=m.line+"    •    White ball in play"
		h.type_at(405,741,630,"Press E again to forfeit the pot" if d.confirm>g.clock else hint,18,h.HONEY,h.bold)
	else: g.rooftop.putt.guide(h)
