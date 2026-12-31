extends RefCounted
const Bank=preload("res://scripts/bank.gd")
const INK=Color("101722f9")

static func lobby(h,d,m,slot):
	var g=h.game
	var offer=m.phase=="offer"
	var owner=offer and slot==0
	var amount=m.stake if offer else d.amount()
	var can=amount<=g.bank.balance
	var title="Golden Six" if m.id else "Starlite Bowling"
	var line="Most hits in 12 shots    •    20 seconds" if m.id else "Ten frames each    •    Alternate after each frame"
	if m.id==2:
		title="PELIDES   •   Putting"
		line="Three holes    •    Alternate strokes    •    Lowest total wins"
	var tag="P A R T Y     /     H E A D   T O   H E A D"
	if offer:
		tag="O P E N    C H A L L E N G E"
		line="Waiting for a challenger…" if owner else m.names[0]+" challenges you"
	elif m.phase=="end":
		title="Tie   •   Stakes returned" if m.winner<0 else m.names[m.winner]+" wins"
		line="%s   %d      –      %d   %s"%[m.names[0],m.totals[0],m.totals[1],m.names[1]]
		tag=m.reason.to_upper()+"    /    "+(Bank.money(2*m.stake)+" POT" if m.stake else "FRIENDLY")
	h.plate(333,349,774,420,INK,h.HONEY,12)
	h.type_at(342,388,756,tag,15,h.HONEY,h.bold)
	h.type_at(342,434,756,title,36,h.IVORY,h.serif)
	h.type_at(342,480,756,line,20,h.MINT,h.bold)
	h.banner(381,512,678)
	h.type_at(378,549,294,"Bank    "+Bank.money(g.bank.balance),18,h.IVORY,h.bold)
	h.type_at(680,549,384,"Pot    "+Bank.money(2*amount)+"    •    Tie refunds both",17,h.HONEY,h.bold)
	h.button(391,582,54,56,"−","minus",false,!offer and !d.waiting)
	h.button(675,582,54,56,"+","plus",false,!offer and !d.waiting)
	h.type_at(445,610,230,Bank.money(amount)+" each" if amount else "Friendly",23,h.IVORY,h.bold)
	var caption="Cancel offer" if owner else ("Accept wager" if offer else "Challenge")
	if d.waiting: caption="Waiting…"
	elif !can: caption="Low balance"
	h.button(758,582,291,56,caption,"cancel" if owner else "challenge",!owner,!d.waiting and (owner or can))
	if owner: h.type_at(357,692,726,"Your chips stay in your bank until someone accepts.",17,h.FAINT)
	else: h.button(557,673,326,46,"Solo practice","solo",false,!d.waiting,h.PANEL,17)
	h.type_at(362,741,716,["Friends can accept from any lane","Any guest at the range can accept","White ball plays   •   45 seconds per stroke   •   Timeout forfeits"][m.id],16,h.FAINT)

static func match_hud(h,d,m,slot):
	if m.id:
		var a=h.game.club.midway
		if a.flash>0 or a.ring>0: h.draw_arc(a.impact,23,0,TAU,36,h.MINT if a.ring else Color("f5634a"),3,true)
		if h.cursor.y>111 and slot>=0: h.draw_arc(h.cursor,12,0,TAU,36,h.IVORY,1.7,true)
	var y=21 if m.id else 146
	h.plate(229,y,982,86,INK,h.EDGE)
	for j in 2:
		var label=m.names[j]+("  (you)" if slot==j else "")
		var stat="%d hits   /   %d shots"%[m.totals[j],m.shots[j]] if m.id else str(m.totals[j])+" pts"
		h.type_at(239+j*651,y+25,311,label,19,h.IVORY,h.bold)
		h.type_at(239+j*651,y+57,311,stat,21,h.MINT if m.id or m.turn==j else h.FAINT,h.bold)
	var turn="Your turn" if slot==m.turn else m.names[m.turn]+" to roll"
	var text="Rolling" if m.roll else turn
	if m.id: text="Get ready" if m.time>20 else "Range"
	h.type_at(545,y+25,350,text+"   •   %ds"%ceili(m.time if m.time<=20 or !m.id else m.time-20),18,h.HONEY,h.bold)
	h.type_at(545,y+57,350,"Pot    "+Bank.money(m.stake*2) if m.stake else "Friendly",17,h.IVORY)
	var note=""
	if m.id:
		note="Click each moving target   •   Highest hit count wins"
		if slot<0: note="Spectating    •    12 shots per player"
		elif m.shots[slot]==12: note="All shots taken    •    Waiting for "+m.names[1-slot]
	elif !m.roll and m.line: note=m.line
	if d.confirm>h.game.clock: note="Press E again to forfeit the pot"
	if note:
		var top=704 if m.id else 581
		h.plate(432,top,576,44,INK)
		h.type_at(432,top+22,576,note,18,h.IVORY,h.bold)
