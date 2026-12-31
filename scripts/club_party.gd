extends RefCounted
const Bank=preload("res://scripts/bank.gd")
const SEATS=["bowl","gallery_game","putt","tickets"]
const ROOMS=["lanes","arcade","roof","sports"]
var duel=preload("res://scripts/club_duels.gd").new()
var tote=preload("res://scripts/shared_book.gd").new()
var held_credit=0.
var warning=""
var until=0.

func reset(g):
	held_credit=0.
	warning=""
	until=0.
	duel.reset()
	tote.reset(g)

func credit(g,n):
	# Seated casino balances are replicated by the other table, so wait
	# until that table releases the local wallet before applying winnings.
	held_credit+=n
	if g.seat!="holdem" and g.seat not in g.party.House.GAMES:
		g.bank.balance+=held_credit
		held_credit=0.

func tick(g,dt):
	if held_credit: credit(g,0.)
	duel.tick(g,dt)
	tote.tick(g,dt)

func depart(g,id):
	duel.depart(g,id)
	tote.depart(g,id)

func send(g,who,topic,data):
	for id in g.party.people:
		if id!=1 and (who==0 or id==who): g.party.send(id,"table",["club",topic,data])

func sync(g,id):
	for m in duel.states: send(g,id,"duel",m)
	tote.sync(g,id)

func seated(g,id,i):
	if id==1: return g.zone==ROOMS[i] and g.seat==SEATS[i]
	var info=g.party.positions.get(id,[])
	return info and info[0]==ROOMS[i] and g.party.Pose.SEATS[info[3][g.party.Pose.SEAT]]==SEATS[i]

func affordable(g,id,stake,funds):
	return stake is int and (stake==0 or stake in Bank.STAKES) and typeof(funds) in [TYPE_FLOAT,TYPE_INT] and is_finite(funds) and funds>=stake and (id!=1 or g.bank.balance>=stake)

func request(g,id,topic,args):
	if !(args is Array) or args.size()<2 or !(args[0] is int) or !(args[1] is int): return
	var i=args[0]
	if i<0 or i>2: return
	# Sports tickets keep their original wire index, distinct from putt commands.
	var ticket=i==2 and topic in ["ticket","newcup"]
	if topic=="out":
		duel.depart(g,id)
		return
	var free=id not in g.party.session.owners and !g.lounge.duels.occupied(id) and !g.party.tables.values().any(func(t): return t.members.has(id))
	if free and seated(g,id,3 if ticket else i):
		if ticket and !duel.occupied(id) and tote.request(g,id,topic,args): return
		if !ticket and duel.request(g,id,topic,args): return
	if id==1: reject(g)
	else: send(g,id,"retry",i)

func reject(g):
	warning="The table changed. Check the current offer and try again."
	until=g.clock+2.4
	tote.pending=false
	duel.waiting=false

func valid(d):
	if d.size()!=3 or !(d[1] is String): return false
	match d[1]:
		"retry": return d[2] is int
		"duel": return duel.valid(d[2])
		"board","race": return tote.valid(d[1],d[2])
	return false

func receive(g,d):
	if g.party.server or !valid(d): return
	match d[1]:
		"retry": reject(g)
		"duel": duel.receive(g,d[2])
		_: tote.receive(g,d[1],d[2])

func draw(h):
	if h.game.seat=="tickets": tote.draw(h)
	else: duel.draw(h)
	if h.game.clock<until:
		h.plate(397,4,646,39)
		h.type_at(397,23,646,warning,17,h.HONEY,h.bold)
