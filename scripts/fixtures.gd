extends RefCounted
# The market is frozen at ticket time. The remainder of the game is simulated
# only once, and the same timeline drives the clock, result and payout.
const NAMES=[
	["Reno Aces","Bay Comets","Boston Royals","Miami Waves","Vegas Kings","Chicago Jets","Denver Peaks","LA Stars","Harlem Heat","Dallas Dukes"],
	["Denver Bison","Detroit Iron","LA Foxes","NY Knights","Bay Sharks","Texas Bulls","Tampa Storm","Utah Owls","Reno Wolves","Vegas Gold"],
	["Gold Rush","Lady Luck","Midnight Oil","After Eight","Silver Cloud","Blue Velvet","Palace Spy","Wild Honey","Lucky Strike","Vesper Moon"]]
const SPORTS=["Basketball","Football","Horse racing"]
const QUARTER=[720,900]
var rng=RandomNumberGenerator.new()
var records=[]
var cups=[]
var markets=[]

func _init():
	rng.randomize()
	reset({})

func reset(data):
	records=[]
	cups=[[],[]]
	for sport in 3:
		var league=[]
		var wins=([14,13,12,11,10,10,9,8,7,6] if sport<2 else [4,3,3,2,2,2,1,1,1,1]).duplicate()
		wins.shuffle()
		for n in wins: league.append([n,20-n])
		records.append(league)
	if data is Dictionary and data.has_all(["records","cups"]) and valid(data):
		records=data.records.duplicate(true)
		cups=data.cups.duplicate(true)
		for table in records:
			for rec in table:
				rec[0]=int(rec[0])
				rec[1]=int(rec[1])
		for cup in cups:
			for i in cup.size(): cup[i]=int(cup[i])
	refresh()

func natural(v):
	return typeof(v) in [TYPE_FLOAT,TYPE_INT] and is_finite(v) and v>=0 and v<1000000 and v==floor(v)

func valid(data):
	if !(data.records is Array and data.cups is Array) or data.records.size()!=3 or data.cups.size()!=2: return false
	for table in data.records:
		if !(table is Array) or table.size()!=10: return false
		for rec in table:
			if !(rec is Array) or rec.size()!=2 or !natural(rec[0]) or !natural(rec[1]): return false
	for cup in data.cups:
		if !(cup is Array) or (cup.size()!=0 and (cup.size()<8 or cup.size()>15)): return false
		for i in cup.size():
			if !natural(cup[i]) or cup[i]>=10: return false
			if i<8 and cup.find(cup[i])!=i: return false
			if i>=8 and cup[i] not in [cup[(i-8)*2],cup[(i-8)*2+1]]: return false
	return true

func snapshot():
	return {"records":records.duplicate(true),"cups":cups.duplicate(true)}

func rate(s,n):
	var r=records[s][n]
	return (r[0]+2.)/(r[0]+r[1]+4.)

func seed_cup(s):
	var order=range(10)
	order.sort_custom(func(a,b): return rate(s,a)>rate(s,b))
	cups[s]=[]
	for idx in [0,7,3,4,1,6,2,5]: cups[s].append(order[idx])

func refresh():
	markets=[[],[],[],[],[]]
	for s in 2:
		var pool=range(10)
		pool.shuffle()
		for i in 5: markets[s].append(fixture(s,pool[2*i],pool[2*i+1]))
		var cup=cups[s]
		if cup.size()>=8 and cup.size()<15:
			var k=(cup.size()-8)*2
			markets[s+3].append(fixture(s,cup[k],cup[k+1]))
	var field=range(10)
	field.shuffle()
	var price=[]
	var weights=[]
	var sum=0.
	for i in field:
		var form=rng.randf_range(.84,1.16)*sqrt(rate(2,i))
		weights.append(form)
		sum+=form
	for w in weights: price.append(snappedf(.94*sum/w,.01))
	markets[2].append({"ids":field,"prices":price,"time":rng.randi_range(92,127),"score":[],"weights":weights})

func points(s):
	if s==1: return 3 if rng.randf()<.31 else 7
	return [1,2,2,2,3][rng.randi_range(0,4)]

func fixture(s,a,b):
	var duration=QUARTER[s]*4
	var left=rng.randi_range(85,duration-97)
	var score=[0,0]
	var spent=1.-float(left)/duration
	var form=.5+.27*(rate(s,a)-rate(s,b))
	for i in roundi(spent*(99 if s==0 else 8)):
		score[0 if rng.randf()<form else 1]+=points(s)
	# Shorten extreme opening leads to keep late tickets competitive.
	while absi(score[0]-score[1])>14:
		score[0 if score[0]<score[1] else 1]+=points(s)
	var bias=(score[0]-score[1])/((15. if s==0 else 12.)*sqrt(float(left)/duration)+3.)
	var p=clampf(1./(1.+exp(-1.74*bias-(form-.5)*5.)),.08,.92)
	return {"ids":[a,b],"probability":p,"prices":[snappedf(.96/p,.01),snappedf(.96/(1.-p),.01)],"time":left,"score":score}

func simulate(s,matchup):
	var times=[]
	var events=[]
	var winner=0
	var final=matchup.score.duplicate()
	if s==2:
		var best=INF
		for i in 10:
			var time=-log(maxf(.000001,rng.randf()))/matchup.weights[i]
			times.append(time)
			if time<best:
				best=time
				winner=i
		for i in 10: times[i]=1.+.107*(times[i]-best)/(1.+times[i]-best)
	else:
		# Use the same probability as the displayed prices, even for a
		# last-minute comeback. Sample a scoring path to that outcome.
		winner=0 if rng.randf()<matchup.probability else 1
		var remaining=float(matchup.time)/(4*QUARTER[s])
		var plays=maxi(1,roundi(remaining*(99 if s==0 else 8)*rng.randf_range(.87,1.16)))
		var sequence=[]
		for i in plays:
			var side=rng.randi_range(0,1)
			var value=points(s)
			final[side]+=value
			sequence.append([side,value])
		while final[winner]<final[1-winner]:
			var value=points(s)
			final[winner]+=value
			sequence.insert(rng.randi_range(0,sequence.size()),[winner,value])
		var running=matchup.score.duplicate()
		for i in sequence.size():
			var play=sequence[i]
			running[play[0]]+=play[1]
			events.append([(i+rng.randf_range(.12,.94))/sequence.size(),running.duplicate()])
		if final[0]==final[1]:
			final[winner]+=points(s)
			events.append([1.,final.duplicate()])
	return {"winner":winner,"times":times,"events":events,"score":final}

func complete(page,game,winner):
	var s=page%3
	for i in game.ids.size(): records[s][game.ids[i]][int(i!=winner)]+=1
	if page>=3: cups[s].append(game.ids[winner])
	refresh()

static func clock_text(s,seconds):
	if seconds<=0: return "FINAL"
	if s==2: return "%d:%02d"%[seconds/60,seconds%60]
	var period=QUARTER[s]
	var left=(seconds-1)%period+1
	return "Q%d   %d:%02d"%[4-(seconds-1)/period,left/60,left%60]
