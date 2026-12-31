extends RefCounted

# Eight equal stacks per deal. The shared effective stack also caps a short
# player's last raise, so no seat can contest a pot it has not covered.
const N=8
const RANKS=["High card","One pair","Two pair","Three of a kind","Straight","Flush","Full house","Four of a kind","Straight flush","Royal flush"]
const STREETS=["Pre-flop","Flop","Turn","River"]
var rng=RandomNumberGenerator.new()
var bank
var state="idle"
var hand_no=0
var dealer=5
var street=0
var actor=-1
var cards=[]
var deck=[]
var board=[]
var paid=[]
var round_paid=[]
var folded=[]
var last_action=[]
var pending=[]
var winners=[]
var pot=0
var price=0
var unit=0
var cap=0
var raises=0
var line=""
var speaker=-1
var cue=[]
var ranks=[]
var history=[]
var waiting=false
var local=0
var humans=[0]
var seats=range(N)

func next_seat(i):
	for j in range(1,N+1):
		var k=(i+j)%N
		if k in seats: return k
	return -1

func payout(i):
	if !winners.has(i): return 0
	return pot/winners.size()+int(winners.find(i)<pot%winners.size())

static func rank(c):
	return 14 if c%13==0 else c%13+1

# Base-15 digits sort the category, repeated ranks and kickers lexicographically.
static func score(kind,values):
	var code=kind
	for j in 5: code=15*code+(values[j] if j<values.size() else 0)
	return code

static func category(code):
	return int(code/759375)

static func straight(r):
	var n=0
	for x in range(14,0,-1):
		n=n+1 if r.has(14 if x==1 else x) else 0
		if n==5: return x+4
	return 0

static func best(hand):
	var suits=[[],[],[],[]]
	var counts={}
	for c in hand:
		var x=rank(c)
		counts[x]=counts.get(x,0)+1
		suits[int(c/13)].append(x)
	var groups=[[],[],[],[],[]]
	var high=[]
	for x in range(14,1,-1):
		if counts.has(x):
			high.append(x)
			groups[counts[x]].append(x)
	for suit in suits:
		if suit.size()<5: continue
		var run=straight(suit)
		if run: return score(9 if run==14 else 8,[run])
		suit.sort()
		suit.reverse()
		return score(5,suit)
	if groups[4]:
		var q=groups[4][0]
		high.erase(q)
		return score(7,[q,high[0]])
	if groups[3]:
		var trips=groups[3][0]
		if groups[3].size()>1 or groups[2]:
			return score(6,[trips,maxi(groups[3][1] if groups[3].size()>1 else 0,groups[2][0] if groups[2] else 0)])
	var run=straight(high)
	if run: return score(4,[run])
	if groups[3]: return score(3,groups[3]+groups[1].slice(0,2))
	if groups[2].size()>1:
		high.erase(groups[2][0])
		high.erase(groups[2][1])
		return score(2,[groups[2][0],groups[2][1],high[0]])
	if groups[2]: return score(1,groups[2]+groups[1].slice(0,3))
	return score(0,high)

func announce(i,msg,words):
	speaker=i
	line=("Seat %d   "%(i+1) if i>=0 else "")+msg
	cue=(["seat"+str(i)] if i>=0 else [])+words
	history.push_front(line)
	if history.size()>5: history.pop_back()

func start(b):
	if !b.can_bet(): return
	bank=b
	bank.reset()
	bank.state="holdem"
	unit=bank.stake()
	cap=mini(unit*24,int(bank.balance))
	hand_no+=1
	dealer=next_seat(dealer)
	deck=range(52)
	for j in range(51,0,-1):
		var k=rng.randi_range(0,j)
		var x=deck[j]
		deck[j]=deck[k]
		deck[k]=x
	paid=filled(0)
	round_paid=filled(0)
	folded=filled(false)
	for i in N: folded[i]=i not in seats
	last_action=filled("")
	board=[]
	winners=[]
	ranks=filled(-1)
	pending=[]
	cards=[]
	for i in N: cards.append([deck.pop_back(),deck.pop_back()])
	street=0
	pot=0
	raises=0
	price=0
	waiting=false
	actor=dealer if seats.size()==2 else next_seat(dealer)
	state="small"
	history=[]
	announce(-1,"Hand %d   •   Texas Hold’em"%hand_no,["deal"])

func filled(v):
	var a=[]
	a.resize(N)
	a.fill(v)
	return a

func contribute(i,amount):
	pot+=amount
	round_paid[i]+=amount
	paid[i]+=amount
	if i==0:
		bank.balance-=amount
		bank.wager+=amount

func reset_order(after):
	pending=[]
	for j in range(1,N+1):
		var i=(after+j)%N
		if !folded[i] and paid[i]<cap: pending.append(i)

func cost():
	return price-round_paid[actor]

func raise_to():
	return mini(price+unit*(1 if street<2 else 2),cap-paid[actor]+round_paid[actor])

func can_raise():
	return actor>=0 and raises<4 and raise_to()>price

func turn():
	return state=="play" and waiting and actor==local

func move_player(move):
	if !waiting or state!="play": return
	if move=="raise" and !can_raise(): return
	var i=actor
	var due=cost()
	var verb=""
	var amount=0
	if move=="fold":
		folded[i]=true
		verb="fold"
	elif move=="raise":
		verb="raise" if price else "bet"
		price=raise_to()
		raises+=1
		amount=price-round_paid[i]
	elif move=="call":
		verb="call" if due else "check"
		amount=due
	else: return
	waiting=false
	if amount: contribute(i,amount)
	if move=="raise": reset_order(i)
	var label={"raise":"raises to","bet":"bets","check":"checks","call":"calls","fold":"folds"}[verb]
	if amount:
		label+=" "+bank.money(price if verb=="raise" else amount)
		if paid[i]==cap:
			label+="  •  all in"
	last_action[i]=label
	var words=[verb]
	if verb in ["bet","raise"]: words.append("usd"+str(price))
	if amount and paid[i]==cap: words.append("allin")
	announce(i,label,words)
	if folded.count(false)==1: state="award"
	elif pending.is_empty(): state="street" if street<3 else "show"

func bot():
	var hand=cards[actor]+board
	var a=rank(hand[0])
	var b=rank(hand[1])
	var strength=(a+b)/35.0
	if a==b: strength=.8+a*.013
	elif int(hand[0]/13)==int(hand[1]/13): strength+=.11
	if street:
		var kind=category(best(hand))
		strength=[.21,.53,.74,.86,.93,.95,.99,1,1,1][kind]+maxi(a,b)/140.0
	strength+=rng.randf_range(-.22,.22)
	if can_raise() and rng.randf()<(.31 if strength>.77 else .032): return "raise"
	if cost()>0 and strength<.38+.072*raises and rng.randf()<.78: return "fold"
	return "call"

func step():
	match state:
		"small","big":
			var small=state=="small"
			price=unit/2 if small else unit
			if !folded[actor]: contribute(actor,price)
			var label=("small blind  " if small else "big blind  ")+bank.money(price)
			last_action[actor]=label
			if !folded[actor]: announce(actor,label,["sb" if small else "bb"])
			else: announce(-1,"Vacant blind",[])
			if small:
				actor=next_seat(actor)
				state="big"
			else:
				raises=1
				reset_order(actor)
				state="play"
		"play":
			if waiting: return
			if pending.is_empty():
				state="street" if street<3 else "show"
				step()
				return
			actor=pending.pop_front()
			waiting=true
			if actor in humans: announce(-1,"Your turn",["yourturn"])
			else: move_player(bot())
		"street":
			street+=1
			deck.pop_back()
			for i in (3 if street==1 else 1): board.append(deck.pop_back())
			round_paid=filled(0)
			raises=0
			price=0
			for i in N:
				if !folded[i]: last_action[i]="All in" if paid[i]==cap else ""
			reset_order(dealer)
			state="play" if pending.size()>1 else ("street" if street<3 else "show")
			announce(-1,"The "+STREETS[street].to_lower(),[STREETS[street].to_lower()])
		"show":
			for i in N:
				if !folded[i]: ranks[i]=best(cards[i]+board)
			state="award"
			announce(-1,"Showdown",["show"])
		"award": award()

func award():
	var high=ranks.max()
	for j in range(1,N+1):
		var i=(dealer+j)%N
		if !folded[i] and ranks[i]==high: winners.append(i)
	var gross=payout(0)
	var tied=winners.size()>1
	var result="Your result"
	var words=["split" if tied else "wins"]
	var name=""
	if high>=0:
		name=RANKS[category(high)]
		words.append("rank"+str(category(high)))
	bank.resolve(result,gross)
	if !bank.wager: bank.outcome="You folded before betting"
	state="settled"
	announce(-1 if tied else winners[0],("Split pot" if tied else "wins "+bank.money(pot))+("   •   "+name if name else ""),words)

func finish():
	# Leaving folds an uncommitted hand. An all-in seat keeps its showdown rights.
	for k in 300:
		if state in ["idle","settled"]: return
		if waiting: move_player("fold")
		else: step()
