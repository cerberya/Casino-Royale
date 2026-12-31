extends RefCounted
# One instance per Party table. Only the host owns the shoe and makes draws.
const Bank=preload("res://scripts/bank.gd")
const GAMES=["blackjack","roulette","baccarat","toss"]
var net
var kind
var address
var members={}
var ready=[]
var phase="bets"
var serial=0
var round_id=0
var timer=0.
var actor=0
var deck=[]
var dealer=[]
var result=-1
var order=[]
var turn_order=[]
var revealed=false
var rng=RandomNumberGenerator.new()
var last=""

func _init(party,table):
	net=party
	kind=table
	address=table

func running():
	return phase!="bets"

func note(id,action):
	members[id].action=action
	last=net.people.get(id,"Guest")+"   ·   "+action

func update_bet(id,bet):
	if !(bet is Array) or bet.size()!=3: return false
	var idx=bet[0]
	var side=bet[1]
	if !(idx is int) or idx<0 or idx>=Bank.STAKES.size(): return false
	if !(side is int) or side<0 or side>(2 if kind=="baccarat" else 1): return false
	if !(bet[2] is Array) or bet[2].size()>49: return false
	var b=members[id].bank
	var total=0
	for chip in bet[2]:
		if kind!="roulette" or !(chip is Array) or chip.size()!=3: return false
		if !(chip[0] is int) or !(chip[1] is int) or !(chip[2] is int): return false
		if chip[0]<0 or chip[0]>=Bank.CHOICES.size() or chip[2]<50 or chip[2]>b.balance or chip[2]%50: return false
		if chip[0]==9 and (chip[1]<0 or chip[1]>36): return false
		if chip[0]!=9 and chip[1]!=-1: return false
		total+=chip[2]
	if total>b.balance: return false
	b.reset()
	b.stake_idx=idx
	if kind=="baccarat": b.baccarat_side=side
	if kind=="toss": b.toss_side=side
	b.chips=bet[2].duplicate(true)
	return true

func join(id,value):
	if members.has(id): return
	if kind=="baccarat" and members.size()>=4:
		net.send(id,"table_denied",[address,"All four baccarat seats are occupied."])
		return
	if running():
		net.send(id,"table_denied",[address,"Round in progress. Sit after this round."])
		return
	if !(value is Array) or value.size()!=2 or typeof(value[0]) not in [TYPE_FLOAT,TYPE_INT]: return
	if !is_finite(value[0]) or value[0]<0 or value[0]>1.0e13: return
	var b=Bank.new()
	b.balance=value[0]
	var color=0
	for n in 8:
		if !members.values().any(func(m): return m.color==n):
			color=n
			break
	members[id]={"bank":b,"action":"Choosing","color":color}
	if !update_bet(id,value[1]):
		members.erase(id)
		return
	last=net.people[id]+" joined"
	publish()

func leave(id):
	if !members.has(id): return
	members.erase(id)
	ready.erase(id)
	turn_order.erase(id)
	last=net.people.get(id,"Guest")+" left"
	if members.is_empty():
		ready.clear()
		phase="bets"
		actor=0
		timer=0.
		dealer=[]
		return
	if actor==id:
		actor=0
		next_turn()
	elif !running() and ready.size()==members.size(): begin()
	else:
		if !running() and ready.is_empty(): timer=0.
		publish()

func input(id,cmd,value):
	if !members.has(id): return
	if cmd=="leave":
		leave(id)
		return
	if running():
		if phase=="turn" and id==actor and value is int and value==serial and cmd in ["hit","stand","double"]: play(cmd)
		return
	if cmd not in ["bet","ready","cancel","undo","clear","rebet","place","side","stake"]: return
	var b=members[id].bank
	if !update_bet(id,value): return
	ready.erase(id)
	if cmd=="ready" and (b.can_spin() if kind=="roulette" else b.can_bet()):
		ready.append(id)
		note(id,"Ready")
		if ready.size()==1: timer=30.
	else:
		var action={"cancel":"Unready","undo":"Removed chip","clear":"Cleared","rebet":"Rebet","place":"Placed chip","side":"Changed side","stake":"Changed stake"}.get(cmd,"Choosing")
		note(id,action)
	if ready.is_empty(): timer=0.
	if ready.size()==members.size(): begin()
	else: publish()

func begin():
	round_id+=1
	ready.clear()
	result=-1
	order=[]
	dealer=[]
	revealed=false
	actor=0
	turn_order=[]
	if kind=="roulette": result=rng.randi_range(0,36)
	if kind=="toss": result=rng.randi_range(0,1)
	if kind=="baccarat":
		var shoe=Bank.new()
		shoe.start_baccarat()
		order=shoe.deal_order.duplicate(true)
	for id in members:
		var b=members[id].bank
		match kind:
			"roulette":
				b.spin()
				b.result=result
			"toss":
				b.start_toss()
				b.result=result
			"baccarat":
				b.begin_round("baccarat")
				b.deal_order=order.duplicate(true)
			"blackjack": b.begin_round("play")
		members[id].action="Bet locked"
	phase="live"
	if kind=="blackjack":
		deck=range(52)
		for j in range(51,0,-1):
			var k=rng.randi_range(0,j)
			var c=deck[j]
			deck[j]=deck[k]
			deck[k]=c
		for pass_index in 2:
			for id in members: members[id].bank.player.append(deck.pop_back())
			dealer.append(deck.pop_back())
		for id in members:
			var b=members[id].bank
			b.deck=deck
			members[id].action="Dealt"
			if Bank.total(b.player)==21: members[id].action="Blackjack"
			elif Bank.total(dealer)!=21: turn_order.append(id)
		phase="opening"
		timer=.82
		last="René deals"
	else:
		timer={"roulette":4.28,"baccarat":.26+.47*order.size(),"toss":1.73}[kind]
		last={"roulette":"Wheel spinning","baccarat":"Vivienne deals","toss":"Coin in the air"}[kind]
	publish("start")

func next_turn():
	if turn_order.is_empty():
		actor=0
		phase="dealer"
		revealed=true
		timer=.76
		last="René shows "+str(Bank.total(dealer))
	else:
		actor=turn_order.pop_front()
		phase="turn"
		timer=30.
		last=net.people[actor]+" to play"
	publish()

func play(cmd):
	var b=members[actor].bank
	if cmd=="double" and !b.can_double(): return
	if cmd=="hit":
		note(actor,"Hits")
		phase="tap"
		timer=.68
		publish("tap")
		return
	if cmd=="double":
		b.hit(true)
		note(actor,"Doubles" if Bank.total(b.player)<=21 else "Double · bust")
	else:
		b.stand()
		note(actor,"Stands")
	phase="pass"
	timer=.59
	publish()

func tick(dt):
	if !timer: return
	timer=maxf(0,timer-dt)
	if timer>0: return
	match phase:
		"bets":
			# The first ready bet starts a clock. Never wager for an idle guest.
			for id in members.keys():
				if id not in ready:
					members.erase(id)
					net.send(id,"table_denied",[address,"Betting closed. You sat out this round."])
			if !members.is_empty(): begin()
		"live": settle()
		"opening","pass": next_turn()
		"turn": play("stand")
		"tap":
			var b=members[actor].bank
			b.hit()
			var total=Bank.total(b.player)
			note(actor,"Bust" if total>21 else "Hit to "+str(total))
			phase="turn" if b.state=="play" else "pass"
			timer=30. if phase=="turn" else .65
			publish()
		"dealer":
			if Bank.total(dealer)<17 and members.values().any(func(row):
				var count=Bank.total(row.bank.player)
				return count<21 or (count==21 and row.bank.player.size()>2)):
				dealer.append(deck.pop_back())
				last="René draws to "+str(Bank.total(dealer))
				timer=.76
				publish()
			else: settle()

func settle():
	for id in members:
		var b=members[id].bank
		match kind:
			"roulette": b.land()
			"toss": b.settle_toss()
			"baccarat": b.settle_baccarat()
			"blackjack":
				b.dealer=dealer.duplicate()
				var natural=Bank.total(b.player)==21 and b.player.size()==2
				if Bank.total(dealer)==21 and dealer.size()==2:
					b.resolve("Push" if natural else "Dealer blackjack",b.wager if natural else 0)
				elif natural: b.resolve("Blackjack!",b.wager*5/2)
				elif b.state!="settled":
					b.stand()
					b.dealer_step()
		members[id].action=("+" if b.profit>0 else "")+Bank.money(b.profit) if b.profit else "Push"
	phase="bets"
	timer=0.
	last="Round complete"
	publish("settle")

func publish(event="update"):
	serial+=1
	var rows={}
	for id in members:
		var row=members[id]
		var b=row.bank
		var amount=b.on_felt() if kind=="roulette" else (b.stake() if b.state=="idle" else b.wager)
		rows[id]={"name":net.people[id],"color":row.color,"ready":id in ready,"action":row.action,
			"amount":amount,"stake":b.stake_idx,"chips":b.chips.duplicate(true),"cards":b.player.duplicate() if kind=="blackjack" else [],
			"side":b.baccarat_side if kind=="baccarat" else b.toss_side,"settled":b.state=="settled"}
	var visible_dealer=dealer.duplicate()
	if !revealed and visible_dealer.size()>1: visible_dealer[1]=52
	var info={"kind":kind,"address":address,"serial":serial,"round":round_id,"phase":phase,"actor":actor,
		"timer":timer,"event":event,"rows":rows,"last":last,"dealer":visible_dealer}
	if event=="start":
		info.result=result
		info.order=order.duplicate(true)
	for id in members:
		var b=members[id].bank
		net.send(id,"table",[info,b.balance,b.wager,b.profit,b.outcome])
