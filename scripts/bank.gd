extends RefCounted

signal won

const WITHDRAWALS = [500,2000,10000,100000]
const STAKES = [50,100,250,500,1000,2500,5000,10000,25000,50000,100000]
const ORDER = [0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26]
const REDS = [1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36]
const CHOICES = ["Red","Black","Even","Odd","1 – 18","19 – 36","1st 12","2nd 12","3rd 12","Number","Top row","Middle row","Bottom row"]
const SIDES=["Player","Banker","Tie"]
const SYMBOLS=["Bolt","Lyre","Amphora","Owl","Temple","Trident"]
const STRIP=[0,1,2,3,4,5,1,2,4,3]
const THREE=[50,8,12,16,16,25]
var limited=false
var toss_side=0
var last_toss_side=-1
var last_toss_stake=-1
var balance=20000.0
var chips=[]
var last_chips=[]
var reels=[]
var baccarat_side=0
var deal_order=[]
var stake_idx=2
var state="idle"
var wager=0
var player=[]
var dealer=[]
var deck=[]
var outcome=""
var profit=0
var pick=0
var number=17
var result=-1
var history=[]
var rng=RandomNumberGenerator.new()

func _init():
	rng.randomize()

func stake(): return STAKES[stake_idx]
func active(): return state in ["play","dealer","spin","reels","baccarat","toss","holdem"]
func can_bet(): return !active() and balance>=stake()
func can_double(): return state=="play" and player.size()==2 and balance>=wager

static func money(amount):
	var cents=roundi(absf(amount)*100)
	var digits=str(cents/100)
	var i=digits.length()-3
	while i>0:
		digits=digits.insert(i,",")
		i-=3
	return ("−$" if amount<0 else "$")+digits+(".%02d"%(cents%100) if cents%100 else "")

func withdraw(amount):
	if !limited and amount>0 and !active(): balance+=amount

func reset():
	if active(): return
	state="idle"
	player.clear()
	dealer.clear()
	chips.clear()
	deal_order.clear()
	outcome=""
	wager=0
	profit=0
	result=-1

func resolve(title,gross):
	state="settled"
	balance+=gross
	profit=gross-wager
	if profit>0: won.emit()
	outcome=title+"   "+(("+" if profit>0 else "")+money(profit) if profit!=0 else "•  Bet returned")

static func total(hand):
	var aces=0
	var sum=0
	for card in hand:
		sum+=mini(10,card%13+1)
		if card%13==0: aces+=1
	if aces and sum<=11: sum+=10
	return sum

func start_hand():
	if !can_bet(): return
	reset()
	wager=stake()
	balance-=wager
	deck=range(52)
	for i in range(51,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=deck[i]
		deck[i]=deck[j]
		deck[j]=tmp
	player=[deck.pop_back(),deck.pop_back()]
	dealer=[deck.pop_back(),deck.pop_back()]
	state="play"
	if total(player)==21 or total(dealer)==21:
		if total(player)==total(dealer): resolve("Push",wager)
		elif total(player)==21: resolve("Blackjack!",wager*5/2)
		else: resolve("Dealer blackjack",0)

func hit(doubled=false):
	if state!="play": return
	if doubled:
		if !can_double(): return
		balance-=wager
		wager*=2
	player.append(deck.pop_back())
	if total(player)>21: resolve("Bust",0)
	elif total(player)==21 or doubled: stand()

func stand():
	if state=="play": state="dealer"

func dealer_step():
	if state!="dealer": return
	if total(dealer)<17:
		dealer.append(deck.pop_back())
		return
	var d=total(dealer)
	var p=total(player)
	if d>21: resolve("Dealer busts",2*wager)
	elif d==p: resolve("Push",wager)
	elif p>d: resolve("You win",2*wager)
	else: resolve("Dealer wins",0)

static func color_name(n):
	return "Green" if n==0 else ("Red" if n in REDS else "Black")

static func payout(kind,n,straight):
	if kind==9: return 36 if straight==n else 0
	if n==0: return 0
	if kind>=10: return 3 if (3-n%3)%3==kind-10 else 0
	if kind>=6: return 3 if (n-1)/12==kind-6 else 0
	return 2 if [n in REDS,n not in REDS,n%2==0,n%2==1,n<19,n>=19][kind] else 0

func on_felt():
	var total_stake=0
	for chip in chips: total_stake+=chip[2]
	return total_stake

func add_chip(kind,straight):
	if active(): return false
	var fresh=state=="settled"
	if stake()+(0 if fresh else on_felt())>balance: return false
	if fresh: reset()
	chips.append([kind,straight if kind==9 else -1,stake()])
	return true

func remove_chip(kind=-1,straight=-1):
	if state!="idle": return
	for i in range(chips.size()-1,-1,-1):
		if kind<0 or (chips[i][0]==kind and (kind!=9 or straight==chips[i][1])):
			chips.remove_at(i)
			return

func rebet():
	if active() or last_chips.is_empty() or (state=="idle" and !chips.is_empty()): return false
	var cost=0
	for chip in last_chips: cost+=chip[2]
	if cost>balance: return false
	reset()
	chips=last_chips.duplicate(true)
	return true

func can_spin():
	return state=="idle" and !chips.is_empty() and balance>=on_felt()

func spin():
	if !can_spin(): return
	last_chips=chips.duplicate(true)
	wager=on_felt()
	balance-=wager
	state="spin"
	result=rng.randi_range(0,36)

func land():
	if state!="spin": return
	history.push_front(result)
	if history.size()>7: history.pop_back()
	var gross=0
	for chip in chips: gross+=chip[2]*payout(chip[0],result,chip[1])
	resolve(str(result)+" "+color_name(result),gross)

func begin_round(id):
	if !can_bet(): return false
	reset()
	state=id
	wager=stake()
	balance-=wager
	return true

func pull():
	if !begin_round("reels"): return
	reels=[rng.randi_range(0,9),rng.randi_range(0,9),rng.randi_range(0,9)]

static func reel_rate(row):
	if row[0]==row[1] and row[1]==row[2]: return THREE[row[0]]
	if row.count(3)==2: return 3
	return 1 if row[0]==3 else 0

func settle_slots():
	if state!="reels": return
	var row=[STRIP[reels[0]],STRIP[reels[1]],STRIP[reels[2]]]
	var rate=reel_rate(row)
	var title="No match"
	if rate==1: title="Left owl"
	if rate==3: title="Two owls"
	if rate>3: title="Triple "+SYMBOLS[row[0]]
	if rate==50: title="Jackpot!"
	resolve(title,wager*rate)

static func pip(card): return mini(10,card%13+1)%10

static func points(hand):
	var value=0
	for card in hand: value+=pip(card)
	return value%10

static func banker_draws(value,third):
	if third<0: return value<=5
	match value:
		0,1,2: return true
		3: return third!=8
		4: return third>=2 and third<=7
		5: return third>=4 and third<=7
		6: return third in [6,7]
	return false

func start_baccarat():
	if !begin_round("baccarat"): return
	# Sample cards without replacement from eight decks, one hand per shoe.
	deck=range(52*8)
	for i in 6:
		var j=rng.randi_range(i,deck.size()-1)
		var tmp=deck[j]
		deck[j]=deck[i]
		deck[i]=tmp
	for i in 4: deal_order.append([i%2,deck[i]%52])
	var p=points([deck[0],deck[2]])
	var b=points([deck[1],deck[3]])
	if maxi(p,b)>=8: return
	var third=-1
	if p<6:
		deal_order.append([0,deck[4]%52])
		third=pip(deck[4])
	if banker_draws(b,third):
		deal_order.append([1,deck[deal_order.size()]%52])

func reveal_baccarat():
	if state!="baccarat" or deal_order.is_empty(): return
	var item=deal_order.pop_front()
	if item[0]==0: player.append(item[1])
	else: dealer.append(item[1])

func settle_baccarat():
	if state!="baccarat": return
	while !deal_order.is_empty(): reveal_baccarat()
	var p=points(player)
	var b=points(dealer)
	var winner=2 if p==b else (0 if p>b else 1)
	var gross=0.0
	if winner==baccarat_side:
		gross=[wager*2,wager*195/100.0,wager*9][winner]
	elif winner==2: gross=wager
	resolve(SIDES[winner]+"   "+str(p)+" – "+str(b),gross)

func start_toss():
	if begin_round("toss"):
		last_toss_side=toss_side
		last_toss_stake=stake_idx
		result=rng.randi_range(0,1)

func can_repeat_toss():
	return !active() and last_toss_stake>=0 and balance>=STAKES[last_toss_stake]

func settle_toss():
	if state!="toss": return
	resolve("Heads" if result==0 else "Tails",4*wager if result==toss_side else 0)
