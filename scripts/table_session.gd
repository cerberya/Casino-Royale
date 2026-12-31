extends RefCounted
# Runs on the host even when the host is away from the table.
const Bank=preload("res://scripts/bank.gd")
const Holdem=preload("res://scripts/holdem.gd")
var game=Holdem.new()
var owners=[0,0,0,0,0,0,0,0] # 0 vacant, -1 robot, -2 disconnected during hand
var wallets={}
var votes=[]
var stake=2
var remaining=0.
var version=0
var host
var leader=0
# Fill the chairs facing the camera before putting players at the sides.
func available():
	for index in [0,4,5,3,6,2,7,1]:
		if owners[index]==0: return index
	return -1

func active():
	return game.state not in ["idle","settled"]

func chair():
	if leader not in wallets: leader=wallets.keys()[0] if wallets else 0
	return leader

func lobby():
	var labels=[]
	for i in 8:
		var id=owners[i]
		labels.append(host.people.get(id,"NPC" if id==-1 else ("Left" if id==-2 else "")))
	host.broadcast("chairs",[owners.duplicate(),labels,votes.duplicate(),stake,chair(),active(),game.state=="settled"])

func reset_lobby():
	votes.clear()
	for i in 8:
		if owners[i]==-2: owners[i]=0
	if !chair(): owners.fill(0)
	game.state="idle"
	lobby()

func leave(id):
	var i=owners.find(id)
	if i<0: return
	owners[i]=-2 if active() else 0
	wallets.erase(id)
	votes.erase(id)
	if !chair(): reset_lobby()
	elif active():
		# Forfeit the seat immediately, including if its player was all in.
		if !game.folded[i] and game.folded.count(false)>1:
			game.folded[i]=true
			game.ranks[i]=-1
			game.last_action[i]="Left"
			game.pending.erase(i)
			if game.actor==i: game.waiting=false
			if game.folded.count(false)==1:
				game.state="award"
				game.waiting=false
			elif game.state=="play" and !game.waiting and game.pending.is_empty():
				game.state="street" if game.street<3 else "show"
			game.announce(i,"leaves the table",["fold"])
			publish()
		lobby()
	else: reset_lobby()

func command(id,cmd,value):
	var i=owners.find(id)
	if cmd=="sit":
		if i>=0: return
		if active(): return host.send(id,"reject","Hand in progress. Join after the showdown.")
		i=available()
		if i<0: i=owners.rfind(-1)
		if i<0: return host.send(id,"reject","This table is full.")
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(value) or value<50 or value>1.0e13:
			return host.send(id,"reject","Visit the ATM before taking a seat.")
		owners[i]=id
		wallets[id]=value
		reset_lobby()
		return
	if i<0: return
	if cmd=="stand":
		leave(id)
		return
	if active():
		if !game.waiting or game.actor!=i or value!=version: return
		if cmd not in ["call","raise","fold"]: return
		if cmd=="raise" and !game.can_raise(): return
		game.move_player(cmd)
		publish()
		return
	if cmd in ["add","drop","plus","minus"]:
		if id!=chair(): return
		if cmd in ["add","drop"]:
			var slot=available() if cmd=="add" else owners.rfind(-1)
			if slot<0: return
			owners[slot]=-1 if cmd=="add" else 0
		else: stake=clampi(stake+(1 if cmd=="plus" else -1),0,Bank.STAKES.size()-1)
		reset_lobby()
		if cmd in ["add","drop"]: host.broadcast("answer","join" if cmd=="add" else "dismiss")
	elif cmd=="ready":
		if owners.count(0)>6:
			host.send(id,"answer","wait")
			return
		if wallets[id]<Bank.STAKES[stake]:
			host.send(id,"notice","Lower the blind or use the ATM.")
			return
		if id in votes: votes.erase(id)
		else: votes.append(id)
		if votes.size()!=wallets.size():
			lobby()
			return
		game.seats=[]
		game.humans=[]
		for j in 8:
			if owners[j]!=0: game.seats.append(j)
			if owners[j]>0: game.humans.append(j)
		var pot_bank=Bank.new()
		pot_bank.balance=wallets.values().min()
		pot_bank.stake_idx=stake
		game.start(pot_bank)
		votes.clear()
		lobby()
		publish()

const VIEW=["state","hand_no","dealer","street","actor","board","paid","round_paid","folded","last_action","winners","pot","price","unit","cap","raises","line","speaker","cue","ranks","waiting","seats","humans"]

func snapshot(i):
	# Never transmit the deck, RNG or unrevealed opponent cards.
	var view={}
	for key in VIEW:
		view[key]=game.get(key)
	view.local=i
	view.cards=[]
	for j in 8:
		view.cards.append(game.cards[j] if j==i or game.ranks[j]>=0 else [52,52])
	if game.waiting and game.actor!=i:
		view.line="Waiting for "+host.people.get(owners[game.actor],"seat "+str(game.actor+1))
		view.cue=[]
	return view.duplicate(true)

func publish():
	version+=1
	var done=game.state=="settled"
	for i in 8:
		var id=owners[i]
		if id<=0: continue
		var balance=wallets[id]-game.paid[i]
		if done:
			balance+=game.payout(i)
			wallets[id]=balance
		host.send(id,"hand",[snapshot(i),balance,version])
	if done:
		for i in 8:
			if owners[i]==-2: owners[i]=0
		lobby()
	elif game.waiting:
		remaining=30. if owners[game.actor]>0 else 0.
	else:
		remaining=.23
		for key in host.get_parent().poker.expand(game.cue):
			remaining+=host.get_parent().poker.sounds[key].get_length()+.045

func tick(dt):
	if !active(): return
	remaining-=dt
	if remaining>0: return
	if game.waiting:
		game.move_player("fold" if game.cost() or owners[game.actor]<0 else "call")
	else: game.step()
	publish()
