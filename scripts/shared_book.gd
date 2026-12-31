extends RefCounted
const Bank=preload("res://scripts/bank.gd")
const Fixtures=preload("res://scripts/fixtures.gd")
const WINDOW=15.
const RUN=10.
const DISPLAY=6.
var book
var state={}
var timeline={}
var heartbeat=0.
var pending=false
var paid=-1
var funded=-1
var last_seq=-1
var validator=Fixtures.new()

func blank(round_id):
	return {"round":round_id,"seq":0,"phase":"board","page":0,"row":0,"left":0.,"progress":0.,"score":[],"positions":[],"winner":-1,"ot":false,"bets":{}}

func reset(g):
	book=g.club.book
	pending=false
	paid=-1
	funded=-1
	last_seq=-1
	state=blank(1)
	timeline={}
	if g.party.online and g.party.server:
		for i in 2: book.seed_cup(i)
		book.refresh()
		book.refresh_signs()

func game():
	return book.markets[state.page][state.row]

func sync(g,id=0):
	var board=book.snapshot()
	board.markets=book.markets
	board.event=state
	g.club.network.send(g,id,"board",board)

func publish(g):
	state.seq+=1
	apply(g)
	g.club.network.send(g,0,"race",state)

func receive(g,topic,d):
	var next=d.event if topic=="board" else d
	if next.round<state.round or (next.round==state.round and next.seq<=last_seq): return
	if topic=="board":
		book.markets=d.markets
		book.records=d.records
		book.cups=d.cups
		book.clear_ticket()
	elif next.round!=state.round: return
	if next.row>=book.markets[next.page].size(): return
	state=next
	last_seq=next.seq
	apply(g)

func request(g,id,cmd,a):
	if state.round!=a[1] or state.phase not in ["board","open"] or a.size()<3 or !(a[2] is int) or a[2] not in range(5): return false
	var page=a[2]
	if cmd=="newcup" and state.phase=="board" and page>=3 and book.cups[page-3].size()==15:
		book.seed_cup(page-3)
		new_board(g)
		return true
	if cmd!="ticket" or a.size()!=7 or state.bets.has(id): return false
	if !(a[3] is int and a[4] is int) or a[3] not in range(book.markets[page].size()): return false
	if a[4] not in range(10 if page==2 else 2): return false
	if !g.club.network.affordable(g,id,a[5],a[6]) or a[5]==0: return false
	if state.phase=="board":
		state.page=page
		state.row=a[3]
		state.phase="open"
		state.left=WINDOW
		state.score=game().score.duplicate()
		if page==2: state.positions=[0,0,0,0,0,0,0,0,0,0]
	elif state.page!=page or state.row!=a[3] or state.left<=0.: return false
	state.bets[id]=[g.party.people[id],a[4],a[5]]
	publish(g)
	return true

func depart(g,id):
	if state.phase=="open" and state.bets.has(id):
		state.bets.erase(id)
		if state.bets.is_empty(): new_board(g)
		else: publish(g)

func new_board(g):
	state=blank(state.round+1)
	timeline={}
	book.refresh()
	book.clear_ticket()
	book.refresh_signs()
	sync(g)

func tick(g,dt):
	if state.is_empty() or state.phase=="board": return
	state.left=maxf(0.,state.left-dt)
	if !g.party.server:
		if state.phase=="live" and state.page==2:
			state.progress=minf(.999,1.-state.left/RUN)
		return
	heartbeat-=dt
	if state.phase=="open" and state.left<=0:
		timeline=book.simulate(state.page%3,game())
		state.phase="live"
		state.left=RUN
		heartbeat=0.
	if state.phase=="final" and state.left<=0:
		var winner=state.winner
		var s=state.page%3
		var ids=game().ids
		for i in ids.size(): book.records[s][ids[i]][int(i!=winner)]+=1
		if state.page>=3: book.cups[s].append(ids[winner])
		new_board(g)
		return
	if state.phase=="live":
		state.progress=1.-state.left/RUN
		if state.page==2:
			for i in 10:
				var t=state.progress
				state.positions[i]=clampf(t/timeline.times[i]+.034*sin(t*PI)*sin(t*8.+i*2.),0.,1.)
		else:
			for event in timeline.events:
				if event[0]>state.progress: break
				state.score=event[1]
		if state.left<=0:
			state.phase="final"
			state.left=DISPLAY
			state.winner=timeline.winner
			state.ot=state.page!=2 and timeline.events.back()[0]==1.
			heartbeat=0.
	if heartbeat<=0.:
		heartbeat=.105 if state.phase=="live" else .75
		publish(g)

func payout(bet):
	if bet[1]!=state.winner: return 0.
	return roundf(bet[2]*game().prices[bet[1]]*100.)*.01

func apply(g):
	if state.phase=="board":
		book.refresh_signs()
		return
	var mine=state.bets.get(g.party.me,[])
	if mine and funded!=state.round:
		funded=state.round
		pending=false
		g.bank.balance-=mine[2]
		g.sfx("chip",-10)
	if state.phase=="final" and mine and paid!=state.round:
		paid=state.round
		var gross=payout(mine)
		g.club.network.credit(g,gross)
		g.sfx("till" if gross else "card",-12)
		var note="Sportsbook   •   "+("+" if gross else "")+Bank.money(gross-mine[2])
		if g.club.network.held_credit: note+="   •   Paid when you leave the table"
		g.notify(note)
	if state.seq==1 and !mine: book.pick=-1
	if state.page==2:
		var order=range(10)
		order.sort_custom(func(a,b): return state.positions[a]>state.positions[b])
		for j in 5:
			var n=order[j]
			book.boards[2][j].text="%02d    %s    •    "%[n+1,book.NAMES[2][game().ids[n]]]+("BET   %.2fx"%game().prices[n] if state.phase=="open" else ("FINISH" if state.phase=="final" else str(roundi(state.positions[n]*100))+"%"))
	else:
		var s=state.page%3
		var ids=game().ids
		var names=book.NAMES[s]
		var clock=book.clock_text(s,ceili(game().time*(1.-state.progress)))
		book.boards[s][state.row].text="%s   %d – %d   %s    %s"%[names[ids[0]],state.score[0],state.score[1],names[ids[1]],clock]
	var label="BETS OPEN   •   %ds"%ceili(state.left) if state.phase=="open" else ("LIVE" if state.phase=="live" else "FINAL")
	book.banner.text="R O Y A L E    /    "+book.SPORTS[state.page%3].to_upper()+"    /    "+label

func action(g,id):
	if pending: return
	if state.phase=="board":
		if id=="newcup":
			g.party.command("table",["club","newcup",[2,state.round,book.page]])
			return
		if id!="go":
			book.action(g,id)
			return
	elif state.phase=="open" and !state.bets.has(g.party.me):
		if id in ["plus","minus"]:
			book.action(g,id)
			return
		if id.begins_with("side"):
			book.pick=int(id.right(1))
			return
		if id!="go": return
	else: return
	if book.pick<0 or !g.bank.can_bet(): return
	var page=book.page if state.phase=="board" else state.page
	var row=book.row if state.phase=="board" else state.row
	if row>=book.markets[page].size() or book.pick>=book.markets[page][row].ids.size(): return
	pending=true
	g.party.command("table",["club","ticket",[2,state.round,page,row,book.pick,g.bank.stake(),g.bank.balance]])

func draw(h):
	if state.phase=="board":
		book.draw(h)
		return
	var g=h.game
	var mine=state.bets.get(g.party.me,[])
	var s=state.page%3
	var event=game()
	var names=book.NAMES[s]
	h.plate(65,37,1310,739,book.PANEL,h.HONEY,12)
	h.type_at(103,84,612,"Royale   /   "+book.SPORTS[s]+(" Cup" if state.page>=3 else ""),32,h.HONEY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(687,84,452,"BANK     "+Bank.money(h.bank.balance),20,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
	h.button(1159,61,176,46,"E    Leave","leave",false,!pending)
	h.banner(105,129,1226)
	if state.phase=="open":
		h.type_at(110,166,1220,"BETS OPEN    •    "+str(ceili(state.left))+"s    /    Choose a winner",22,h.MINT,h.bold)
		var chosen=mine[1] if mine else book.pick
		var available=!mine and !pending
		for j in event.ids.size():
			var name=names[event.ids[j]]
			var text=name+"      "+book.rec(s,event.ids[j])+"      %.2fx"%event.prices[j]
			var rect=Rect2(120+(j/5)*610,203+j%5*50,590,42) if s==2 else Rect2(123+j*611,278,580,76)
			if available: h.button(rect.position.x,rect.position.y,rect.size.x,rect.size.y,text,"side"+str(j),chosen==j,true,Color("21383a"),18)
			else:
				h.plate(rect.position.x,rect.position.y,rect.size.x,rect.size.y,Color("175345") if chosen==j else Color("233038"),h.MINT if chosen==j else book.LINE)
				h.type_at(rect.position.x,rect.get_center().y,rect.size.x,text,18,h.IVORY,h.bold)
		if s!=2:
			h.type_at(110,225,1220,"%d   –   %d     •     "%event.score+book.clock_text(s,event.time),28,h.HONEY,h.bold)
			h.type_at(110,406,1220,"One ticket per guest     •     Listed returns include your stake",18,h.FAINT)
		if available:
			h.button(121,476,50,53,"−","minus")
			h.type_at(174,503,190,Bank.money(h.bank.stake()),25,h.IVORY,h.bold)
			h.button(372,476,50,53,"+","plus")
			var quote="Select your pick" if chosen<0 else "Total return    "+Bank.money(h.bank.stake()*event.prices[chosen])
			h.type_at(432,504,536,quote,20,h.MINT,h.bold)
			h.button(982,476,338,53,"Place bet" if h.bank.can_bet() else "Lower stake","go",true,chosen>=0 and h.bank.can_bet())
		else:
			h.type_at(115,502,1210,"Ticket locked    •    Your bet stays live if you leave" if mine else "Sending ticket…",20,h.HONEY,h.bold)
	else:
		book.page=state.page
		book.ticket=event
		book.pick=mine[1] if mine else -1
		book.elapsed=state.progress
		book.live(h,state)
		var line="LIVE    •    "+str(ceili(state.left))+"s remaining"
		if state.phase=="final":
			line=names[event.ids[state.winner]]+" wins"
			if mine:
				var net=payout(mine)-mine[2]
				line+="     •     "+("+" if net>0 else "")+Bank.money(net)
			line+="      /      Next board in %ds"%ceili(state.left)
		h.type_at(112,163,1216,line,23,h.HONEY,h.bold)
	h.type_at(110,608,1220,"P A R T Y    T I C K E T S",14,h.HONEY,h.bold)
	var index=0
	for id in state.bets:
		var bet=state.bets[id]
		var label=bet[0]+"    •    "+names[event.ids[bet[1]]]+"    •    "+Bank.money(bet[2])
		h.type_at(116+(index%2)*606,642+31*(index/2),600,label,17,h.MINT if id==g.party.me else h.IVORY,h.bold)
		index+=1

func valid(topic,d):
	if !(d is Dictionary): return false
	if topic=="board":
		if !d.has_all(["event","markets","records","cups"]) or !validator.valid(d): return false
		if !(d.markets is Array) or d.markets.size()!=5: return false
		for p in 5:
			var rows=d.markets[p]
			if !(rows is Array) or rows.size()!=(5 if p<2 else (0 if p>=3 and d.cups[p-3].size()==15 else 1)): return false
			for m in rows:
				if !(m is Dictionary) or !m.has_all(["time","score","ids","prices"]) or !validator.natural(m.time): return false
				if !(m.ids is Array and m.prices is Array and m.score is Array): return false
				if m.ids.size()!=(10 if p==2 else 2) or m.prices.size()!=m.ids.size() or m.score.size()!=(0 if p==2 else 2): return false
				for n in m.ids:
					if !(n is int and n>=0 and n<10): return false
				for n in m.score:
					if !validator.natural(n): return false
				for n in m.prices:
					if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or !(n>0 and n<10000): return false
		return valid("race",d.event) and d.event.row<d.markets[d.event.page].size()
	if !d.has_all(blank(0).keys()) or d.phase not in ["board","open","live","final"]: return false
	for n in [d.round,d.seq,d.page,d.row,d.winner]:
		if !(n is int): return false
	if d.page not in range(5) or d.row<0 or d.row>4 or !(d.ot is bool): return false
	if !(d.bets is Dictionary) or d.bets.size()>8 or !(d.score is Array and d.positions is Array): return false
	for x in [d.left,d.progress]:
		if typeof(x) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(x) or x<0 or x>WINDOW: return false
	if d.phase=="board": return d.bets.is_empty() and d.page==0 and d.row==0
	if d.page==2:
		if d.positions.size()!=10: return false
		for x in d.positions:
			if typeof(x) not in [TYPE_INT,TYPE_FLOAT] or !(x>=0 and x<=1): return false
	else:
		if d.score.size()!=2 or !validator.natural(d.score[0]) or !validator.natural(d.score[1]): return false
	var count=10 if d.page==2 else 2
	if d.phase=="final" and d.winner not in range(count): return false
	for id in d.bets:
		var bet=d.bets[id]
		if !(id is int and bet is Array) or bet.size()!=3 or !(bet[0] is String) or bet[0].length()>14: return false
		if !(bet[1] is int) or bet[1] not in range(count) or !(bet[2] is int) or bet[2] not in Bank.STAKES: return false
	return true
