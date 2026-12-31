extends SceneTree

const House=preload("res://scripts/house_table.gd")
const Bank=preload("res://scripts/bank.gd")
var people={}
var denied=[]
var received={}

func send(id,key,data):
	if key=="table_denied":
		denied.append(id)
		return
	var view=data[0]
	if view.kind=="blackjack" and view.phase in ["turn","pass","tap","opening"]:
		assert(view.dealer[1]==52)
	received[id]=data

func _initialize():
	for id in range(1,9): people[id]="Player "+str(id)
	var bj=House.new(self,"blackjack")
	bj.rng.seed=1052
	for id in people: bj.join(id,[2000000,[2,0,[]]])
	var naturals=0
	var doubles=0
	var pushes=0
	for hand in 200:
		var before={}
		for id in people:
			before[id]=bj.members[id].bank.balance
			bj.input(id,"ready",[id%4,0,[]])
		assert(bj.running())
		var draws=0
		while bj.running():
			draws+=1
			assert(draws<140)
			if bj.phase=="turn" and hand%8!=0:
				var actor=bj.actor
				var b=bj.members[actor].bank
				bj.input((actor%8)+1,"stand",bj.serial)
				bj.input(actor,"stand",bj.serial-1)
				assert(bj.phase=="turn" and bj.actor==actor)
				if actor%3==1 and b.can_double():
					doubles+=1
					bj.input(actor,"double",bj.serial)
				else: bj.input(actor,"hit" if Bank.total(b.player)<16 else "stand",bj.serial)
			else: bj.tick(31.)
		var cards=bj.deck+bj.dealer
		var d=Bank.total(bj.dealer)
		for id in people:
			var b=bj.members[id].bank
			cards+=b.player
			var p=Bank.total(b.player)
			var expected=0.
			if p==21 and b.player.size()==2:
				naturals+=1
				expected=0 if d==21 and bj.dealer.size()==2 else b.wager*1.5
			elif p>21 or (d==21 and bj.dealer.size()==2): expected=-b.wager
			elif d>21 or p>d: expected=b.wager
			elif p<d: expected=-b.wager
			if expected==0: pushes+=1
			assert(b.state=="settled" and b.balance==before[id]+expected)
			assert(received[id][1]==b.balance)
		cards.sort()
		assert(cards==range(52))
	print("1,600 shared blackjack hands passed. Naturals ",naturals,", doubles ",doubles,", pushes ",pushes)
	for kind in ["baccarat","roulette","toss"]:
		var t=House.new(self,kind)
		var seats=range(1,5 if kind=="baccarat" else 9)
		for id in seats: t.join(id,[2000000,[2,0,[]]])
		for n in 100:
			var before={}
			for id in seats:
				before[id]=t.members[id].bank.balance
				var chips=[[0,-1,250],[3,-1,50],[9,id,100]] if kind=="roulette" else []
				t.input(id,"ready",[id%4,id%(3 if kind=="baccarat" else 2),chips])
			assert(t.running())
			t.tick(6.)
			assert(!t.running())
			for id in seats:
				var b=t.members[id].bank
				var other=t.members[1].bank
				assert(b.state=="settled" and b.balance==before[id]+b.profit)
				if kind=="baccarat":
					assert(b.player==other.player and b.dealer==other.dealer)
					var p=Bank.points(b.player)
					var d=Bank.points(b.dealer)
					var win=2 if p==d else (0 if p>d else 1)
					assert(b.profit==([1.,.95,8.][win]*b.wager if id%3==win else (0 if win==2 else -b.wager)))
				elif kind=="toss":
					assert(b.result==other.result and b.profit==(3*b.wager if id%2==b.result else -b.wager))
				else:
					var expected=500*int(t.result in Bank.REDS)+100*(t.result%2)+3600*int(t.result==id)-400
					assert(b.result==other.result and b.profit==expected)
		print(kind," passed ",100*seats.size()," shared wagers")
	var idle=House.new(self,"toss")
	idle.join(1,[500,[2,0,[]]])
	idle.join(2,[500,[2,1,[]]])
	idle.input(1,"ready",[2,0,[]])
	idle.tick(31)
	assert(idle.running() and denied==[2])
	idle.join(3,[100,[0,0,[]]])
	assert(denied==[2,3])
	idle.tick(3)
	assert(!idle.running())
	var disconnect=House.new(self,"blackjack")
	disconnect.rng.seed=107
	for id in [1,2]: disconnect.join(id,[20000,[2,0,[]]])
	for id in [1,2]: disconnect.input(id,"ready",[2,0,[]])
	disconnect.tick(2)
	assert(disconnect.actor==1)
	disconnect.leave(1)
	assert(disconnect.actor==2)
	for i in 12: disconnect.tick(35)
	assert(disconnect.members[2].bank.state=="settled")
	print("Timeout, late seat, turn validation and disconnect passed")
	quit()

