extends "res://scripts/front.gd"

func _draw():
	buttons.clear()
	interface_scale=1.
	origin=Vector2.ZERO
	zoom=1.
	if game.screen!="play":
		front_panel()
	elif game.paused:
		menu()
	elif game.dressing.opened:
		game.dressing.panel.draw(self)
	elif game.cinema.screening.panel.open:
		game.cinema.screening.panel.draw(self,game.cinema.screening)
	elif game.library.games.active:
		game.library.games.ui.draw(self,game.library.games)
	elif game.library.reader.screen or (game.library.reader.closing and game.library.reader.hinge>0):
		game.library.reader.draw(self)
	elif game.actions.wheel or game.actions.active:
		game.actions.screen(self)
	elif game.vending.opened:
		game.vending.draw(self)
	elif game.watches.opened:
		game.watches.draw(self)
	elif game.watch_up or game.wrist_phase>0:
		watch_panel()
	elif game.settings.show_hud:
		game_hud()
	if game.settings.show_hud and game.screen=="play" and !game.paused and !game.library.reader.screen and !game.dressing.opened: game.controls.draw(self)
	game.buzz.focus(self)
	if game.fade>0:
		draw_rect(Rect2(0,0,1440,810),Color(0,0,0,game.fade))

func game_hud():
	var seat=game.seat
	if seat=="frank":
		game.frank.draw(self)
		return
	if game.zone=="cinema" and seat in ["floor","film"] and absf(game.roots.cinema.to_local(game.walk).x)<game.cinema.floorplan.COURT:
		game.cinema.screening.panel.hint(self,game.cinema.screening)
	if seat in game.club.VIEWS:
		game.club.draw(self)
		return
	if seat in ["concierge","journal"]:
		game.missions.draw(self)
		return
	if seat=="film":
		game.cinema.draw(self)
		return
	if seat=="concessions":
		game.snacks.draw(self)
		return
	if seat in ["slots","roulette","toss","blackjack","baccarat","holdem"]:
		interface_scale=lerpf(.92,.8,smoothstep(800.,1270.,get_window().size.x))
	if seat=="slots":
		for i in 52:
			var alpha=.47*smoothstep(0,.44,1-i/52.)
			draw_rect(Rect2(i*8,0,8,810),Color(.027,.013,.034,alpha))
			draw_rect(Rect2(1432-i*8,0,8,810),Color(.027,.013,.034,alpha))
	var by=625 if seat=="blackjack" else 25
	anchor(0,810 if by>100 else 0)
	plate(28,by,208,72)
	draw_texture_rect(chip,Rect2(44,by+15,42,42),false)
	type_at(100,by+20,135,"SURVIVE   /   $20K" if bank.limited else "B A N K",12,HONEY,bold,HORIZONTAL_ALIGNMENT_LEFT)
	type_at(99,by+46,124,Bank.money(bank.balance),25 if bank.balance<10000000 else 18,IVORY,serif,HORIZONTAL_ALIGNMENT_LEFT)
	anchor(1440,0)
	button(1224,83,188,42,"T   Check watch" if game.watch else "T   Watch stored","watch",false,game.service.stage!="sip" and game.tap_time<0,PANEL,17)
	var drink=game.service
	if seat not in ["cart","order","concessions"] and drink.carrying():
		var title=("Sipping   ·   Release to stop" if game.controls.held=="sip" and drink.remaining else "Sipping…") if drink.stage=="sip" else "G   Sip "+drink.DRINKS[drink.index].to_lower()+"   ·   "+str(drink.remaining)+" left"
		button(1162,135,250,42,title,"sip",false,drink.stage=="held" and game.drag_t<=0,PANEL,17)
		if game.controls.held=="sip" and drink.stage=="sip":
			draw_rect(Rect2(1172,173,230*drink.filled,3),MINT)
	var remaining=game.MAX_DRAGS-game.drags_used
	if game.lit and !game.using_pipe and seat in game.flick.trays:
		button(913,31,143,42,"A   Tap ash","ash",false,!game.flick.pivot and !game.drag_t and drink.stage!="sip" and game.tap_time<0,PANEL,17)
	if game.lit and remaining==0 and game.drag_t<=0:
		plate(1064,31,109,42)
		type_at(1064,52,109,"0 left",17,FAINT,bold)
		button(1183,31,229,42,"X    Empty & stow pipe" if game.using_pipe else "X    Put out cigarette","out",true,true,PANEL,17)
	elif game.lit and (!game.lighting or !game.drag_t):
		button(1064,31,112,42,"X   Put out","out",false,true,PANEL,16)
		var action_name=("Release to stop" if game.controls.held=="smoke" else ("Puffing…" if game.using_pipe else "Taking a drag…")) if game.drag_t>0 else ("C   Puff pipe   ·   " if game.using_pipe else "C   Take a drag   ·   ")+str(remaining)+" left"
		button(1185,31,227,42,action_name,"smoke",false,game.drag_t<=0 and drink.stage!="sip",PANEL,17)
		if game.controls.held=="smoke" and game.drag_t>0:
			var length=(game.paper.scale.y-game.STUB_LENGTH)/(game.PAPER_LENGTH-game.STUB_LENGTH)
			draw_rect(Rect2(1195,69,207*clampf(length,0.,1.),3),HONEY)
	else:
		button(1224,31,188,42,("Hold to continue" if game.controls.held=="smoke" else "Lighting up…") if game.drag_t>0 else ("C   Light pipe" if game.using_pipe else "C   Light cigarette"),"smoke",false,game.drag_t<=0,PANEL,17)
	if seat=="floor":
		plate(1224,187 if drink.carrying() else 135,188,39)
		type_at(1224,206 if drink.carrying() else 154,188,"TAB    Pockets",16,HONEY,bold)
		if game.zone=="restroom" or game.stream.running:
			var y=235 if drink.carrying() else 183
			plate(1192,y,220,39)
			type_at(1192,y+19,220,"Release P to stop" if game.stream.running else "Hold P to pee",16,MINT,bold)
		game.missions.tracker(self)
		if game.party.online:
			var net=game.party
			plate(28,107,282,55)
			type_at(30,124,278,("Hosting" if net.server else "Party")+"    •    %d / 8 guests"%net.people.size(),16,MINT,bold)
			if net.internet:
				type_at(30,146,278,("Public" if net.relay.public_room else "Private")+"    •    "+net.code+"    •    Esc to invite",14,IVORY)
			else: type_at(30,146,278,(net.ips.split(" ")[0] if net.server else net.address)+("    •    Code "+net.code if net.server and net.code else ""),14,IVORY)
		draw_circle(Vector2(720,405),4,Color("281322ac"))
		draw_circle(Vector2(720,405),2.3,IVORY)
		if game.focus!="" and !game.cheers.partner:
			var prompts={"blackjack":"Play blackjack","roulette":"Play roulette","atm":"Use the ATM","baccarat":"Play baccarat","slots":"Play Olympus"}
			var caption=game.prompt if game.prompt!="" else prompts.get(game.focus,"Use")
			var pad=clampf(ceilf((bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x-298.)*.5),0.,245.)
			plate(525-pad,645,390+2*pad,62)
			plate(544-pad,657,38,38,HONEY,HONEY,5)
			type_at(544-pad,676,38,"E",21,INK,bold)
			type_at(586-pad,676,320+2*pad,caption,21,IVORY,bold)
		if game.intro>0 and !game.cheers.partner:
			if game.intro>5 and game.focus=="":
				var guide_width=848 if game.zone=="suite" else 600
				plate(720-guide_width/2,673,guide_width,45)
				var guide={"cinema":"Cinema ahead    •    Shopping arcades on both sides","coin":"Billiards ahead   •   Darts by the door   •   E to sit on a couch","chronos":"E    Browse any display case or the main counter","foyer":"Elevator ahead right    •    Cinema stairs behind you on the left","roof":"Garden & bar on the left    •    Putting green on the right","casino":"Coin Toss left   •   Baccarat right   •   Billiards halfway down on the right","suite":"Shared penthouse   •   Drinks cart by the patio" if game.party.online else "Phone left   •   Watches right   •   Drinks by the patio"}
				if game.zone=="suite": guide.suite="Phone & dressing room left   •   Records by lift   •   Watches right   •   Drinks by patio"
				type_at(720-guide_width/2,695,guide_width,guide.get(game.zone,game.LOCATIONS[game.zone][2]),18,HONEY,bold)
			plate(373,733,694,50)
			type_at(373,758,694,"WASD  Move    •    Shift  Hurry    •    Mouse  Look    •    E  Use    •    Esc  Menu",18,IVORY,bold)
	elif game.lounge.uses(seat):
		game.lounge.draw(self)
	elif seat=="cart":
		game.cart.draw(self)
	elif seat=="order":
		service_ui()
	elif seat=="atm":
		atm_ui()
	else:
		var leave_text="E    Leave table"
		if seat=="slots": leave_text="E    Step away"
		if bank.active(): leave_text="E    Stand & leave" if seat=="blackjack" else "E    Settle & leave"
		if seat=="holdem" and bank.active() and !game.poker.hand.folded[game.poker.hand.local] and game.poker.hand.paid[game.poker.hand.local]<game.poker.hand.cap: leave_text="E    Fold & leave"
		if game.party.online and seat=="holdem" and bank.active(): leave_text="E    Forfeit & leave"
		if game.party.live.running(): leave_text="E    Stay seated" if game.party.live.exit_after else "E    Leave after round"
		anchor(0,810 if by>100 else 0)
		button(28,by+87,208,43,leave_text,"leave",false,true,PANEL,17)
		anchor(720,810)
		if seat=="blackjack": blackjack_ui()
		elif seat=="slots": slots_ui()
		elif seat=="baccarat": baccarat_ui()
		elif seat=="toss": toss_ui()
		elif seat=="holdem": poker_ui()
		else: roulette_ui()
		anchor(0,0)
		if game.party.live.kind not in ["","baccarat"]: game.party.live.panel(self)
	anchor(1440,0)
	drink.controls(self)
	game.buzz.meter(self)
	game.cheers.prompt(self)
	anchor(720,0)
	if game.toast_time>0:
		plate(451,106,538,46)
		type_at(451,129,538,game.toast,19,MINT,bold)

	anchor(0,0,true)

func bet_bar(x,y):
	var free=!bank.active() and !game.party.live.locked and !game.party.live.running()
	plate(x,y,280,64)
	button(x+10,y+10,44,44,"−","minus",false,free and bank.stake_idx>0)
	button(x+226,y+10,44,44,"+","plus",false,free and bank.stake_idx<Bank.STAKES.size()-1)
	type_at(x+55,y+18,170,"C H I P" if game.seat=="roulette" else "W A G E R",12,HONEY,bold)
	type_at(x+55,y+41,170,Bank.money(bank.stake() if !bank.active() or game.seat=="roulette" else bank.wager),24,IVORY,serif)
	if free and !bank.can_bet() and game.seat not in ["roulette","baccarat"]:
		plate(463,568,514,43)
		type_at(463,590,514,"Lower the wager to fit your remaining balance." if bank.limited else "Lower the wager or visit the unlimited ATM.",18,IVORY,bold)

func blackjack_ui():
	var table=game.party.live
	bet_bar(357,717)
	if game.tap_time>=0:
		plate(653,717,430,64)
		type_at(653,748,430,"Hit",23,HONEY,serif)
	elif table.running() and !table.my_turn(game.party):
		plate(653,717,430,64)
		type_at(653,748,430,"René plays his hand…" if table.phase=="dealer" else table.last,20,HONEY,bold)
	elif bank.state=="play":
		button(653,717,122,64,"H   Hit","hit",true)
		button(786,717,129,64,"S   Stand","stand")
		button(926,717,157,64,"D   Double","double",false,bank.can_double())
	elif bank.state=="dealer":
		plate(653,717,430,64)
		type_at(653,748,430,"René plays his hand…",22,HONEY,serif)
	else:
		button(653,717,430,64,table.ready_text() if game.party.online else ("SPACE     Deal again" if bank.state=="settled" else "SPACE     Deal cards"),"deal",true,bank.can_bet())
	if bank.state!="idle":
		anchor(1440,305)
		plate(1184,258,224,154)
		type_at(1184,282,224,"B L A C K J A C K",15,HONEY,bold)
		draw_line(Vector2(1200,303),Vector2(1390,303),EDGE,1)
		type_at(1204,332,108,"René",21,IVORY,serif,HORIZONTAL_ALIGNMENT_LEFT)
		type_at(1310,332,80,str(Bank.total([bank.dealer[0]]))+" + ?" if bank.state=="play" else str(Bank.total(bank.dealer)),22,IVORY,bold,HORIZONTAL_ALIGNMENT_RIGHT)
		type_at(1204,378,108,"You",21,MINT,serif,HORIZONTAL_ALIGNMENT_LEFT)
		type_at(1310,378,80,str(Bank.total(bank.player)),24,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT)
		if bank.state=="settled": result_plate(662)

func result_plate(y):
	anchor(720,810)
	plate(501,y,438,50)
	type_at(501,y+25,438,bank.outcome,23,MINT if bank.profit>0 else (IVORY if !bank.profit else Color("ffaf92")),bold)

func slots_ui():
	anchor(0,100)
	var spinning=bank.state=="reels"
	plate(28,188,294,376)
	star(63,225,14,HONEY)
	type_at(28,225,294,"Olympus",26,HONEY,serif)
	star(285,225,14,HONEY)
	for i in 6:
		var index=[0,5,3,4,2,1][i]
		var y=256+i*35
		for j in 3:
			draw_texture_rect(load("res://art/symbol"+str(index)+".png"),Rect2(54+j*38,y,31,28),false)
		type_at(202,y+14,84,"× "+str(Bank.THREE[index]),19,IVORY,bold,HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(52,473),Vector2(298,473),EDGE,1)
	for i in 2:
		type_at(54,498+i*34,150,["Two owls","Left owl only"][i],18,IVORY,bold,HORIZONTAL_ALIGNMENT_LEFT)
		type_at(202,498+i*34,84,["× 3","× 1"][i],18,IVORY,bold,HORIZONTAL_ALIGNMENT_RIGHT)
	if !spinning and !game.transitioning:
		anchor(0,0,true)
		var knob=game.machines[game.current_machine].knob
		var p=game.cam.unproject_position(knob.global_position)
		var over=game.over_handle(cursor) or game.lever_held
		draw_arc(p,48,0,TAU,48,IVORY if over else HONEY,2.0,true)
		var start=Vector2(p.x+51,p.y)
		draw_line(start,Vector2(1105,p.y),HONEY,1.4,true)
		anchor(1105,p.y)
		plate(1104,p.y-26,255,52)
		type_at(1104,p.y,255,"Pull down or click lever",19,HONEY if over else IVORY,bold)
	if bank.state=="settled":
		anchor(0,100)
		plate(28,578,294,49)
		type_at(28,602,294,bank.outcome,19,MINT if bank.profit>0 else (IVORY if !bank.profit else Color("ffaf92")),bold)
	anchor(720,810)
	bet_bar(357,717)
	button(653,717,430,64,"Reels turning…" if spinning else "SPACE     Pull lever","pull",true,bank.can_bet())

func baccarat_ui():
	game.four.draw(self)

func bet_name(kind,num):
	return "No. "+str(num) if kind==9 else Bank.CHOICES[kind]

func roulette_ui():
	var free=!bank.active() and !game.party.live.locked and !game.party.live.running()
	var pending=bank.state=="idle" and !bank.chips.is_empty()
	var piles={}
	for entry in bank.chips:
		var key=bet_name(entry[0],entry[1])
		piles[key]=piles.get(key,0)+entry[2]
	var details=[]
	for key in piles:
		if details.size()==(3 if game.party.online else 4):
			details.append("+ "+str(piles.size()-details.size())+" more")
			break
		details.append(key+"  "+Bank.money(piles[key]))
	var readout="Click to bet   •   Drag to move a stack   •   Right-click to remove"
	if details.size()>0:
		readout="     •     ".join(details)
	var width=maxf(540,sans.get_string_size(readout,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+68)
	anchor(720,0)
	plate(720-width*.5,96,width,42)
	type_at(720-width*.5,117,width,readout,18,IVORY)
	anchor(720,810)
	if bank.state=="settled":
		result_plate(549)
	elif free and !game.transitioning:
		var spot=game.felt_spot(cursor)
		if game.controls.moving: pass
		elif game.browse:
			plate(468,547,504,44)
			type_at(468,569,504,"B    Place "+Bank.money(bank.stake())+" on "+bet_name(bank.pick,bank.number),18,HONEY,bold)
		elif spot!=null:
			var name_on_felt=bet_name(spot[0],spot[1])
			plate(490,547,460,44)
			var odds="1:1" if spot[0]<6 else ("35:1" if spot[0]==9 else "2:1")
			type_at(490,569,460,name_on_felt+"   •   "+Bank.money(piles.get(name_on_felt,0))+("   •   Drag to move" if piles.has(name_on_felt) else " on felt   •   Pays "+odds),18,HONEY,bold)
		elif !bank.can_bet() and !pending:
			plate(464,546,512,45)
			type_at(464,569,512,"Choose a smaller chip." if bank.limited else "Choose a smaller chip or visit the ATM.",18,IVORY)
	for i in 9:
		var bg=Color("8a2234") if i==0 else (Color("15121a") if i==1 else Color("21181c"))
		button(134+102*i,616,96,54,Bank.CHOICES[i],"pick"+str(i),piles.has(Bank.CHOICES[i]),free,bg,17)
	button(1055,616,50,54,"−","prev",false,free)
	button(1110,616,140,54,"No. "+str(bank.number),"pick9",piles.has(bet_name(9,bank.number)),free)
	button(1255,616,50,54,"+","next",false,free)
	bet_bar(134,697)
	button(427,697,97,64,"Undo","undo",false,pending and free)
	button(533,697,97,64,"Clear","clear",false,!bank.chips.is_empty() and free)
	button(639,697,104,64,"Rebet","rebet",false,!pending and free and !bank.last_chips.is_empty())
	plate(757,697,234,64)
	type_at(757,716,234,"T O T A L    B E T",13,HONEY,bold)
	type_at(757,741,234,Bank.money(bank.on_felt()),22,IVORY,serif)
	button(1004,697,301,64,(game.party.live.ready_text() if game.party.online else "SPACE    Spin") if !bank.active() and !game.party.live.running() else "Bets closed","spin",true,bank.can_spin() and !game.party.live.running())
	if !bank.history.is_empty():
		anchor(720,0)
		var w=56+42*bank.history.size()
		plate(720-w/2,27,w,53)
		star(745-w/2,54,13,HONEY)
		for i in bank.history.size():
			var n=bank.history[i]
			var x=785-w/2+i*42
			draw_circle(Vector2(x,54),18,Color("a42334") if n in Bank.REDS else (Color("197452") if n==0 else Color("32292d")))
			type_at(x-19,54,38,str(n),16,IVORY,bold)

func atm_ui():
	button(28,112,208,43,"E    Step away","leave",false,true,PANEL,17)
	button(28,166,208,43,"ATM sound    "+("On" if game.atm_sound_on else "Off"),"atm_sound",false,true,PANEL,17)
	plate(340,581,760,198)
	type_at(340,609,760,"UNLIMITED WITHDRAWALS",18,MINT,bold)
	type_at(340,642,760,"Choose an amount to add to your bank.",19,IVORY)
	for i in Bank.WITHDRAWALS.size():
		button(361+182*i,674,172,54,Bank.money(Bank.WITHDRAWALS[i]),"cash"+str(i))
	type_at(340,752,760,"1   /   2   /   3   /   4     •     No fees or daily limit",16,FAINT,bold)


func menu():
	game.settings.draw(self)

func poker_ui():
	anchor(0,0)
	var p=game.poker
	var h=p.hand
	var net=game.party
	var party=net.online
	var me=h.local
	var ready=h.state=="idle"
	var ended=h.state=="settled"
	button(28,165,208,40,"Isla   /   Voice "+("off" if p.muted else "on"),"isla",false,true,PANEL,16)
	anchor(720,0)
	plate(455,23,530,77)
	type_at(455,44,530,"T H E   V E S P E R     /     T E X A S   H O L D ’ E M",14,HONEY,bold)
	var round_name=("Party    •    Fixed limit" if party else "Eight seats    •    Fixed limit") if ready else "Hand %d    •    %s    •    Pot  %s"%[h.hand_no,"Result" if ended else h.STREETS[h.street],Bank.money(h.pot)]
	type_at(455,75,530,round_name,24,IVORY,serif)
	if !p.talking and h.line:
		plate(432,107,576,43)
		type_at(437,128,83,"I S L A",14,HONEY,bold)
		var size=19
		while size>12 and bold.get_string_size(h.line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>472: size-=1
		type_at(524,128,472,h.line,size,IVORY,bold)
	anchor(720,810)
	if !ready or (party and net.owners.size()==8):
		for i in 8:
			anchor(0 if i<4 else 1440,275)
			var x=28+int(i/4)*1192
			var y=272+((3-i) if i<4 else (i-4))*80
			var win=!ready and h.winners.has(i)
			var hot=win or (!ended and (h.speaker==i or (i==me and h.turn())))
			var dim=!ready and h.folded[i]
			plate(x,y,192,72,Color("103635ef") if hot else PANEL,MINT if hot else EDGE)
			var title="Seat 1   You" if i==me else "Seat "+str(i+1)
			if party: title=str(i+1)+"   "+("You" if i==me else net.labels[i])
			type_at(x+12,y+19,167,title+("   •  D" if !ready and i==h.dealer else ""),14,FAINT if dim else HONEY,bold,HORIZONTAL_ALIGNMENT_LEFT)
			if party and (ready or net.owners[i]==0):
				var label="Open seat" if !net.owners[i] else ("Ready" if net.owners[i] in net.votes or net.owners[i]==-1 else "Waiting")
				type_at(x+12,y+47,167,label,16,MINT if label=="Ready" else FAINT,bold,HORIZONTAL_ALIGNMENT_LEFT)
				continue
			var detail=h.last_action[i].capitalize() if h.last_action[i] else "In hand"
			if i==me and h.turn(): detail="Your turn"
			if win: detail="Winner" if h.winners.size()==1 else "Split pot"
			if h.ranks[i]>=0:
				detail=h.RANKS[h.category(h.ranks[i])]
			if i!=me and h.ranks[i]>=0:
				for j in 2: draw_texture_rect(load("res://art/card%02d.png"%h.cards[i][j]),Rect2(x+111+36*j,y+12,34,48),false)
			type_at(x+12,y+47,167,detail,12 if h.ranks[i]>=0 and detail.length()>12 else (14 if h.ranks[i]>=0 or detail.length()>17 else 17),MINT if hot else (FAINT if dim else IVORY),bold,HORIZONTAL_ALIGNMENT_LEFT)
	anchor(720,810)
	if !ready:
		for j in 2:
			draw_texture_rect(load("res://art/card%02d.png"%h.cards[me][j]),Rect2(259+j*92,635,88,124),false)
		type_at(255,777,187,"Your cards",16,IVORY,bold)
		if h.board:
			var start=1218-h.board.size()*34
			for j in h.board.size():
				draw_texture_rect(load("res://art/card%02d.png"%h.board[j]),Rect2(start+68*j,650,64,90),false)
			plate(1129,750,178,33)
			type_at(1129,767,178,"Community cards",16,IVORY,bold)
	if party and (ready or ended):
		anchor(0,0)
		button(28,215,208,40,"Talk to Isla","talk",true,net.seated>=0,PANEL,16)
		anchor(720,810)
		if p.talking:
			plate(439,392,562,190,Color("161019fc"),HONEY)
			type_at(439,420,562,"I S L A     /     "+str(net.owners.count(-1))+" NPCs seated",18,HONEY,bold)
			var lead=net.chair==net.me
			type_at(439,455,562,("Shall I get a few more folk round the table?" if !h.line.begins_with("Right,") and !h.line.begins_with("Aye,") else h.line) if lead else "Ask "+net.people.get(net.chair,"the first guest")+" to change the seats.",18,IVORY)
			button(461,492,160,54,"Add NPC","add",true,lead and 0 in net.owners)
			button(632,492,180,54,"Remove NPC","drop",false,lead and -1 in net.owners)
			button(823,492,154,54,"Done","talk")
		elif net.owners.count(0)==7:
			plate(450,460,540,54)
			type_at(450,487,540,"Waiting for a friend   •   Click Isla to seat an NPC",18,HONEY,bold)
	if ready or ended:
		plate(465,610,510,76)
		type_at(465,631,510,"Blinds   "+Bank.money(bank.stake()/2)+"  /  "+Bank.money(bank.stake())+"     •     Stack   "+Bank.money(mini(int(bank.balance),24*bank.stake())),18,HONEY,bold)
		type_at(465,662,510,bank.outcome if ended else (("All players must ready up   •   "+str(net.votes.size())+" ready") if party else "You’re seat one. The bar is behind Isla."),19,(Color("ffb397") if bank.profit<0 else MINT) if ended else IVORY,bold)
		plate(465,706,251,68)
		button(476,717,46,46,"−","minus",false,(!party or net.chair==net.me) and bank.stake_idx>0)
		button(659,717,46,46,"+","plus",false,(!party or net.chair==net.me) and bank.stake_idx<Bank.STAKES.size()-1)
		type_at(524,727,133,"BIG BLIND",13,HONEY,bold)
		type_at(524,752,133,Bank.money(bank.stake()),22,IVORY,serif)
		var deal_text="Space    Next hand" if ended else "Space    Deal"
		if party: deal_text="Cancel ready" if net.me in net.votes else "Space    Ready"
		button(730,706,245,68,deal_text if bank.can_bet() else "Lower the blind","deal",true,bank.can_bet() and (!party or net.seated>=0))
	else:
		plate(465,609,510,74)
		type_at(465,630,510,"You’ve put in  "+Bank.money(h.paid[me])+"     •     Stack left  "+Bank.money(h.cap-h.paid[me]),17,HONEY,bold)
		var status="Folded" if h.folded[me] else ("All in" if h.paid[me]==h.cap else "Waiting for action")
		if h.turn(): status="Your turn"+("   %ds"%ceili(net.seconds) if party else "")
		if h.board.size()>=3: status+="    •    "+h.RANKS[h.category(h.best(h.cards[me]+h.board))]
		type_at(465,660,510,status,21,MINT if h.turn() else IVORY,bold)
		var call="Space    Check"
		var raise="B    Raise"
		if h.turn():
			if h.cost(): call="Space    Call "+Bank.money(h.cost())
			if h.can_raise(): raise=("B    Raise to " if h.price else "B    Bet ")+Bank.money(h.raise_to())
		button(462,706,129,64,"F   Fold","fold",false,h.turn())
		button(601,706,232,64,call,"deal",true,h.turn())
		button(843,706,228,64,raise,"place",false,h.turn() and h.can_raise())
