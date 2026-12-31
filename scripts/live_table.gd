extends RefCounted
const Bank=preload("res://scripts/bank.gd")
const COLORS=["74e5cb","ffbf61","ff8594","91bfff","df9eff","c4eb77","ff9f6e","fff3cc"]
var kind=""
var address=""
var rows={}
var phase="bets"
var actor=0
var serial=0
var round_id=0
var clock=0.
var last=""
var locked=false
var exit_after=false
var card_faces={}
var markers
var inspect=0

func running():
	return phase!="bets"

func my_turn(net):
	return phase=="turn" and actor==net.me

func draft(b):
	var piles={}
	if kind=="roulette" and b.state!="settled":
		for entry in b.chips:
			var key=Vector2i(entry[0],entry[1])
			piles[key]=piles.get(key,0)+entry[2]
	var chips=[]
	for k in piles: chips.append([k.x,k.y,piles[k]])
	return [b.stake_idx,b.baccarat_side if kind=="baccarat" else b.toss_side,chips]

func sit(g):
	kind=g.seat
	address=kind+("_rear" if g.games[kind].position.z<g.SECOND.z*.5 else "")
	phase="bets"
	locked=false
	exit_after=false
	clock=0.
	inspect=0
	last="Joining table…"
	rows={}
	g.party.command("table",[address,"sit",[g.bank.balance,draft(g.bank)]])

func leave(g,force=false):
	if running() and !force:
		exit_after=!exit_after
		if exit_after and my_turn(g.party): g.party.command("table",[address,"stand",serial])
		g.notify("You’ll leave after settlement." if exit_after else "Staying at the table.")
		return false
	if locked and !force:
		# Process Ready and Leave in order on the host, including simultaneous deals.
		exit_after=true
		g.party.command("table",[address,"cancel",draft(g.bank)])
		return false
	var old=address
	address=""
	kind=""
	rows={}
	locked=false
	exit_after=false
	phase="bets"
	wipe()
	g.party.command("table",[old,"leave",0])
	g.tap_time=-1
	g.tap_hand.hide()
	g.bank.state="idle"
	return true

func edit(g,cmd):
	if running() or locked or kind=="": return
	g.party.command("table",[address,cmd,draft(g.bank)])

func ready(g):
	var b=g.bank
	if !locked and !(b.can_spin() if kind=="roulette" else b.can_bet()):
		g.notify("Place a bet you can cover first.")
		return
	var cmd="cancel" if locked else "ready"
	locked=!locked
	g.party.command("table",[address,cmd,draft(b)])

func control(g,id):
	if id.begins_with("inspect"):
		var who=int(id.substr(7))
		inspect=0 if inspect==who else who
		return true
	if id in ["hit","stand","double"]:
		if my_turn(g.party) and g.tap_time<0 and (id!="double" or g.bank.can_double()):
			g.party.command("table",[address,id,serial])
		return true
	if id in ["spin","deal","flip"]:
		if !running(): ready(g)
		return true
	if id in ["minus","plus","undo","clear","place","rebet","next","prev"] or id.begins_with("face") or id.begins_with("side") or id.begins_with("pick") or id.begins_with("browse"):
		if running() or locked: return true
		if id=="rebet" and kind=="toss":
			if !g.bank.can_repeat_toss(): g.notify("No affordable previous call.")
			else:
				g.bank.stake_idx=g.bank.last_toss_stake
				g.bank.toss_side=g.bank.last_toss_side
				g.oracle.show_pick(g)
				ready(g)
			return true
	return false

func changed(g,id):
	if id in ["minus","plus"]:
		if g.bank.state=="settled" and kind!="roulette":
			g.bank.reset()
			if kind=="blackjack": g.show_hand(false)
			# Baccarat keeps the last visible deal until the next round.
		edit(g,"stake")
	elif id.begins_with("face") or id.begins_with("side"): edit(g,"side")
	elif kind=="roulette" and id in ["place","rebet","undo","clear"]: edit(g,id)

func receive(g,data):
	var info=data[0]
	if kind!=info.kind or g.seat!=kind or address!=info.get("address",kind): return
	var me=g.party.me
	var b=g.bank
	phase=info.phase
	actor=info.actor
	serial=info.serial
	round_id=info.round
	rows=info.rows
	clock=info.timer
	last=info.last
	locked=rows[me].ready
	var event=info.event
	var mine=rows[me]
	if event=="start":
		inspect=0
		# Use the accepted wager even if a local edit and round start crossed.
		b.stake_idx=mine.stake
		if kind=="toss":
			b.toss_side=mine.side
			g.oracle.show_pick(g)
		elif kind=="baccarat":
			b.baccarat_side=mine.side
			g.place_baccarat()
		elif kind=="roulette" and draft(b)[2]!=mine.chips:
			b.reset()
			b.chips=mine.chips.duplicate(true)
			g.mark_bet()
		match kind:
			"roulette":
				g.start_spin(info.result)
				g.tick_t=0.
			"toss": g.oracle.flip(g,info.result)
			"baccarat": g.deal_baccarat(info.order)
	if kind=="blackjack" and (running() or event=="settle"):
		var new_card=b.player.size()<mine.cards.size()
		var draw=b.dealer.size()<info.dealer.size()
		var reveal=b.dealer.size()>1 and b.dealer[1]==52 and info.dealer[1]!=52
		b.player=mine.cards.duplicate()
		b.dealer=info.dealer.duplicate()
		b.state="dealer" if phase=="dealer" else "play"
		if new_card or draw or reveal or event=="start":
			g.show_hand(true,event=="start",0 if new_card else 1)
			g.sfx("card")
		if event=="tap" and actor==me:
			g.tap_count=0
			g.tap_time=0
			g.tap_hand.show()
			g.pose_tap(0)
	if event=="settle":
		# Catch up after a pause or a slow frame before applying host accounting.
		if b.state=="toss": g.oracle.tick(g,2.)
		if b.state=="spin": g.animate_wheel(5.)
		if b.state=="baccarat":
			while b.state=="baccarat": g.baccarat_tick(1.)
		b.state="settled"
		b.profit=data[3]
		if b.profit>0: g.missions.win(g,kind)
		b.outcome=data[4]
		g.sfx("chip",-5)
	if running() or event=="settle":
		b.balance=data[1]
		b.wager=data[2]
	if exit_after:
		if my_turn(g.party): auto_stand.call_deferred(g,serial)
		elif !running() and !locked:
			finish_exit.call_deferred(g,b.outcome)
			return
	if kind!="blackjack": draw_chips(g)

func auto_stand(g,version):
	if exit_after and my_turn(g.party) and version==serial:
		g.party.command("table",[address,"stand",serial])

func finish_exit(g,outcome):
	if !exit_after or kind=="" or g.seat!=kind or running(): return
	g.leave()
	if outcome!="": g.notify(outcome)

func wipe():
	if is_instance_valid(markers):
		markers.hide()
		markers.queue_free()
	markers=null

func draw_chips(g):
	wipe()
	var parent={"baccarat":g.bac_table,"roulette":g.r_table,"toss":g.oracle.root}[kind]
	markers=g.group(parent,Vector3.ZERO,"Party wagers")
	if kind=="baccarat": g.place_baccarat()
	for id in rows:
		if id==g.party.me: continue
		var row=rows[id]
		var tint=g.mat(COLORS[row.color],.08,.48,.21)
		var angle=TAU*row.color/8.+PI
		var dir=Vector3(sin(angle),0,cos(angle))
		if kind=="roulette":
			for chip in row.chips:
				var point=g.chip_position(chip[0],chip[1])+dir*.038
				token(g,point,.016,chip[2],tint)
		elif kind=="toss":
			token(g,Vector3(.8*(row.side*2-1),1.081,.147)+dir*.12,.041,row.amount,tint)
		else:
			token(g,g.four.chip(row.color,row.side),.046,row.amount,tint)

func token(g,point,r,amount,tint):
	for n in mini(3,1+int(amount/500)):
		var p=point+Vector3.UP*(.006+.012*n)
		g.cyl(markers,p,r,.011,g.chip_material(tint.albedo_color),1,28).rotation.y=n*.43

func ready_text():
	return "Space   Unready" if locked else "Space   Ready"

func panel(h):
	var me=h.game.party.me
	var low=kind in ["toss","roulette"]
	var x=18
	var y=165 if low else 30
	var step=46 if low and rows.size()>7 else (52 if low else 66)
	var width=228 if low else 270
	var title="RESULTS" if rows and rows.values().all(func(r): return r.settled) else "BETTING"
	if phase=="turn": title="YOUR TURN" if actor==me else "PLAYING"
	elif running(): title="ROUND "+str(round_id)
	var timer="   ·   %ds"%ceili(clock) if clock>0 and phase in ["turn","bets"] else ""
	h.plate(x,y,width,47+step*rows.size(),Color("100d17ef"),h.EDGE)
	h.type_at(x+11,y+22,width-22,title+timer,14,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(x+10,y+22,width-22,"%d / 8"%rows.size(),14,h.FAINT,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
	var j=0
	for id in rows:
		var row=rows[id]
		var top=y+41+step*j
		var tint=Color(COLORS[row.color])
		var rect=Rect2(x+4,top,width-8,step-2)
		var active=id==actor or inspect==id
		if active or (h.hit_rect(rect).has_point(h.cursor) and kind=="roulette"): h.draw_rect(rect,Color("25443f"))
		h.draw_rect(Rect2(x+7,top+4,3,step-10),tint)
		h.draw_line(Vector2(x+12,top),Vector2(x+width-12,top),Color("79563770"),1)
		var name=row.name+("  • You" if id==me else "")
		var size=16
		while size>11 and h.bold.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width-101: size-=1
		h.type_at(x+16,top+14,width-90,name,size,tint,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		h.type_at(x+12,top+14,width-24,Bank.money(row.amount),14,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
		var detail=row.action
		match kind:
			"toss": detail=("Heads" if row.side==0 else "Tails")+"   ·   "+detail
			"baccarat": detail=Bank.SIDES[row.side]+"   ·   "+detail
			"roulette":
				h.buttons.append([h.hit_rect(rect),"inspect"+str(id)])
				var picks=[]
				for c in row.chips: picks.append(h.bet_name(c[0],c[1]))
				if picks:
					var short=" + ".join(picks) if picks.size()<=2 else picks[0]+" +%d"%(picks.size()-1)
					detail=short+"   ·   "+detail
					if h.bold.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>width-28: detail=picks[0]+" +%d"%(picks.size()-1)+"   ·   "+row.action
			"blackjack":
				if row.cards:
					for n in row.cards.size():
						var face=row.cards[n]
						if !card_faces.has(face): card_faces[face]=load("res://art/card%02d.png"%face)
						var card=card_faces[face]
						h.draw_texture_rect(card,Rect2(x+15+n*mini(26,94/row.cards.size()),top+26,24,34),false)
					detail=str(Bank.total(row.cards))+"   ·   "+detail
		h.type_at(x+16,top+(step-16 if low else 43),width-28,detail,12 if row.cards and detail.length()>13 else 14,h.MINT if row.ready or row.settled and row.action.begins_with("+") else h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT if row.cards else HORIZONTAL_ALIGNMENT_LEFT)
		j+=1
	if !rows.has(inspect): inspect=0
	if kind=="roulette" and inspect:
		var who=rows[inspect]
		var entries=who.chips
		var cols=maxi(1,ceili(entries.size()/15.))
		var lines=clampi(entries.size(),1,15)
		h.plate(255,164,cols*220,53+25*lines,Color("100d17fc"),h.HONEY)
		h.type_at(264,188,cols*220-18,who.name+"    /    Bets",16,Color(COLORS[who.color]),h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		h.button(255+cols*220-38,173,30,29,"×","inspect0",false,true,h.PANEL,18)
		if entries.is_empty(): h.type_at(260,218,206,"No chips down",14,h.FAINT)
		for n in entries.size():
			var c=entries[n]
			var a=268+220*(n/15)
			var z=218+25*(n%15)
			h.type_at(a,z,195,h.bet_name(c[0],c[1]),15,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
			h.type_at(a,z,195,Bank.money(c[2]),15,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
	elif kind=="roulette" and !running():
		h.plate(x,y+51+step*rows.size(),width,31)
		h.type_at(x,y+66+step*rows.size(),width,"Click a name for all bets",14,h.FAINT,h.bold)
	if kind!="roulette":
		h.plate(495,29,450,44)
		h.type_at(495,51,450,last,18,h.IVORY,h.bold)
