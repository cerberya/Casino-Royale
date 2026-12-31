extends RefCounted
const Rules=preload("res://scripts/match_rules.gd")
const Bank=preload("res://scripts/bank.gd")

static func draw(h,d,item):
	var g=h.game
	var i=d.IDS.find(g.seat)
	var m=d.states[i]
	var pool=i<2
	var title="8-BALL" if pool else "501"
	var name="Jules" if pool else "Mae"
	var me=d.me(g)
	var stake=d.amount()
	var busy=item.rolling if pool else item.flight>0
	var wager="Free" if !stake else Bank.money(stake)
	if m.phase in ["free","done"]:
		var y=297 if pool else 405
		if m.phase=="done":
			y=235
			h.button(28,164,208,44,"R    Free practice","rebet",false,!busy,h.PANEL,16)
		h.plate(28,y,208,157)
		h.type_at(28,y+22,208,title+"    /    STAKE",15,h.HONEY,h.bold)
		h.button(38,y+44,40,41,"−","minus",false,d.level>0,h.PANEL)
		h.type_at(78,y+64,108,wager,19,h.IVORY,h.bold)
		h.button(186,y+44,40,41,"+","plus",false,d.level<Bank.STAKES.size(),h.PANEL)
		var label="Offer "+title if g.party.online else title+" vs "+name
		h.button(38,y+99,188,45,label if stake<=g.bank.balance else "Lower stake","challenge",true,!busy and stake<=g.bank.balance,h.PANEL,17)
		if m.phase=="free": return false
		var won=m.names[m.winner]+" wins"
		if m.stake: won+="   •   "+Bank.money(2*m.stake)+" pot"
		h.plate(406,28,628,94)
		h.type_at(406,56,628,won,26,h.HONEY,h.serif)
		h.type_at(406,94,628,m.message,18,h.IVORY,h.bold)
		return true
	if m.phase=="offer":
		var owner=me==m.players[0]
		var ok=m.stake<=g.bank.balance
		h.plate(399,39,642,139)
		h.type_at(399,68,642,m.names[0]+"   •   "+title+" challenge",25,h.IVORY,h.serif)
		h.type_at(399,103,642,(Bank.money(m.stake)+" each    •    Winner takes "+Bank.money(2*m.stake)) if m.stake else "Friendly match   •   No stake",18,h.HONEY,h.bold)
		h.button(562,125,316,41,"Cancel offer" if owner else (("Accept   "+Bank.money(m.stake)) if ok else "Insufficient funds"),"withdraw" if owner else "challenge",!owner,owner or ok,h.PANEL,17)
		h.plate(441,727,558,48)
		h.type_at(441,751,558,"Waiting for a second player at this table" if owner else "Join this match or press E to step away",18,h.IVORY,h.bold)
		return true
	var mine=d.my_turn(g,m)
	var turn=m.names[m.turn]
	var pot=Bank.money(2*m.stake)+" pot" if m.stake else "Friendly"
	h.plate(401,9,638,92)
	h.type_at(401,28,638,title+"    /    "+pot+"    •    "+("Your turn" if mine else turn+" to play"),16,h.HONEY,h.bold)
	for j in 2:
		var stat=str(m.left[j])
		if pool:
			var group=m.groups[j]
			stat="Open"
			if group:
				var left=Rules.remaining(item,group)
				stat=(("Solids" if group==1 else "Stripes")+" · "+str(left)) if left else "Eight"
		h.type_at(413+310*j,56,304,m.names[j]+"   "+stat,19,h.MINT if j==m.turn else h.IVORY,h.bold)
	h.type_at(410,84,620,m.message,16,h.FAINT,h.bold)
	var hint=turn+" is playing"
	if pool:
		if busy: hint="Balls in motion"
		elif mine: hint=pool_hint(h,d,item,m)
	else:
		if mine:
			hint="Dart "+str(m.count+1)+" of 3     •     Click to throw     •     Double out"
			if !item.flight and !g.transitioning:
				var p=item.aim(g,h.cursor)
				h.draw_circle(p,10,h.MINT,false,1.9,true)
				h.draw_circle(p,2,h.IVORY)
		var n=m.left[m.turn]
		h.plate(28,167,208,119)
		h.type_at(28,190,208,"L A S T    D A R T S",13,h.HONEY,h.bold)
		for k in 3: h.type_at(39+k*62,226,62,str(item.scores[k]) if k<item.scores.size() else "—",20,h.IVORY,h.bold)
		h.type_at(28,261,208,"Bull to win" if n==50 else ("Double "+str(n/2)+" to win" if n<=40 and n%2==0 else "Start of visit   "+str(m.visit)),16,h.MINT,h.bold)
	h.plate(327,731,786,54)
	h.type_at(327,757,786,hint,17,h.IVORY,h.bold)
	if pool and item.aiming: h.draw_rect(Rect2(338,778,764*(1.46+item.charge*4.44)/5.9,4),h.MINT)
	return true

static func pool_hint(h,d,pool,m):
	var g=h.game
	if m.hand:
		pool.placement_preview(h)
		return "Ball in hand   •   Click anywhere on clear felt to place the cue ball"
	if pool.aiming:
		var power=roundi(100.*(1.46+pool.charge*4.44)/5.9)
		return ("Break" if m.opening else "Shot")+" power   %d%%   •   Release to shoot   •   Right-click to cancel"%power
	if m.opening: return "Break   •   Hold for power, release to shoot   •   An early 8 loses the rack"
	var goal=Rules.target(m,pool)
	if goal!=8 and !d.safety and !pool.aiming: h.button(28,166,208,39,"Play a safety","safe",false,true,h.PANEL,16)
	var note="Clear the eight" if goal==8 else ("Solids" if goal==1 else ("Stripes" if goal==2 else "Open table"))
	return ("Safety" if d.safety else note)+"   •   Aim, hold for power and release   •   Right-click to cancel"
