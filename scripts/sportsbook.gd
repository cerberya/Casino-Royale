extends "res://scripts/fixtures.gd"

const Bank=preload("res://scripts/bank.gd")
const PANEL=Color("111c22ff")
const LINE=Color("3e4944")
const ACCENT=Color("85dfc0")
var page=0
var row=0
var pick=-1
var busy=false
var result=false
var ticket={}
var timeline={}
var elapsed=0.
var stake=0
var gross=0
var boards=[]
var banner

func reset(data):
	super.reset(data)
	page=0
	clear_ticket()
	refresh_signs()

func build(g,r):
	var palace=preload("res://scripts/foyer.gd").new()
	g.box(r,Vector3(0,.57,-3.6),Vector3(14.2,1.14,1.16),g.wood)
	g.box(r,Vector3(0,1.148,-3.6),Vector3(14.4,.121,1.29),g.marble)
	g.box(r,Vector3(0,1.123,-2.935),Vector3(14.41,.038,.06),g.neon)
	g.zone_obstacle(r,Vector2(0,-5.46),Vector2(9.,2.83))
	banner=g.label3(r,Vector3(0,4.84,-7.644),"T H E    R O Y A L E    S P O R T S B O O K",.43,"ffe3a7")
	for i in 3:
		var x=(i-1)*5.41
		g.zone_spot(r,"tickets",Vector3(x,1.12,-3.),"Bet   •   "+SPORTS[i],3.44)
		var p=g.group(r,Vector3(x,2.908,-7.39))
		g.box(p,Vector3.ZERO,Vector3(5.26,3.09,.18),g.gold)
		g.box(p,Vector3.BACK*.1,Vector3(5.17,2.99,.09),g.ebony)
		g.label3(p,Vector3(0,1.178,.167),SPORTS[i].to_upper(),.271,"ffdc83")
		var lines=[]
		for n in 5:
			var y=.704-.447*n
			g.box(p,Vector3(0,y,.159),Vector3(4.97,.387,.02),g.mat("14272b",0,.4,.32))
			lines.append(g.label3(p,Vector3(0,y,.18),"",.175,"98ffd8",0,false))
		boards.append(lines)
		var till=g.group(r,Vector3(x,1.22,-3.52))
		g.box(till,Vector3(0,.16,0),Vector3(.92,.318,.47),g.ebony)
		g.box(till,Vector3(0,.44,-.14),Vector3(.78,.346,.212),g.gold)
		g.box(till,Vector3(0,.44,-.027),Vector3(.712,.262,.028),g.ebony)
		g.label3(till,Vector3(0,.44,.0),"0"+str(i+1),.191,"9dffce")
		for j in 8:
			g.box(till,Vector3((j-3.5)*.092,.329,.105),Vector3(.075,.049,.075),g.silk)
		g.label3(r,Vector3(x,.622,-2.983),SPORTS[i].to_upper(),.304,"ffdd8b")
		g.bulb(r,Vector3(x,2.49,-3.),"ffc078",1.,4.)
	for side in [-1,1]:
		var glass=g.group(r,Vector3(8.92*side,0,2.1))
		glass.rotation.y=-side*PI*.5
		palace.window(g,glass,0,8.87)
		for i in 2:
			var pos=Vector3(4.62*side,0,2.6+i*3.77)
			palace.bench(g,g.group(r,pos))
			g.zone_obstacle(r,Vector2(pos.x,pos.z+.77),Vector2(2.,1.01))
			var table=pos-Vector3.BACK*.57
			g.cyl(r,table+Vector3.UP*.31,.139,.62,g.gold)
			g.cyl(r,table+Vector3.UP*.615,.607,.079,g.wood)
			g.zone_obstacle(r,Vector2(table.x,table.z),Vector2(.83,.84))
	g.batch(r)
	refresh_signs()

func refresh_signs():
	if banner: banner.text="T H E    R O Y A L E    S P O R T S B O O K"
	for s in boards.size():
		for j in 5:
			var text=""
			if s==2:
				var game=markets[2][0]
				text="%02d     %s      •      %.2fx"%[j+1,NAMES[2][game.ids[j]],game.prices[j]]
			else:
				var m=markets[s][j]
				text="%s   %d – %d   %s      %s"%[NAMES[s][m.ids[0]],m.score[0],m.score[1],NAMES[s][m.ids[1]],clock_text(s,m.time)]
			boards[s][j].text=text

func view(g):
	var x=g.roots.sports.to_local(g.walk).x
	page=clampi(roundi(x/5.41)+1,0,2)
	g.aim_pos=g.roots.sports.to_global(Vector3(0,1.84,-.2))
	g.aim_rot=Vector3(.109,0,0)
	g.aim_fov=62.
	clear_ticket()

func clear_ticket():
	row=0
	pick=-1
	result=false
	busy=false
	ticket={}
	timeline={}
	elapsed=0.

func close(g):
	if busy: settle(g)
	clear_ticket()

func action(g,id):
	if busy: return
	if id.begins_with("page"):
		page=clampi(int(id.right(1)),0,4)
		clear_ticket()
		if page>=3 and cups[page-3].is_empty():
			seed_cup(page-3)
			refresh()
			refresh_signs()
	elif result:
		if id in ["go","next"]: clear_ticket()
	elif id=="newcup" and page>=3 and cups[page-3].size()==15:
		seed_cup(page-3)
		refresh()
		refresh_signs()
		clear_ticket()
	elif id in ["plus","minus"]:
		g.bank.stake_idx=clampi(g.bank.stake_idx+(1 if id=="plus" else -1),0,Bank.STAKES.size()-1)
		g.sfx("chip",-10)
	elif id.begins_with("pick"):
		var i=int(id.right(1))
		row=0 if page==2 else i/2
		pick=i if page==2 else i%2
		if row>=markets[page].size():
			pick=-1
			return
		g.sfx("chip",-12)
	elif id=="go" and pick>=0 and g.bank.can_bet():
		ticket=markets[page][row].duplicate(true)
		stake=g.bank.stake()
		g.bank.balance-=stake
		busy=true
		elapsed=0.
		timeline=simulate(page%3,ticket)
		g.sfx("bell",-16)

func tick(g,dt):
	if !busy: return
	elapsed=minf(1.,elapsed+dt/(7. if page==2 else 5.6))
	if elapsed>=1.: settle(g)

func settle(g):
	if !busy: return
	busy=false
	result=true
	elapsed=1.
	gross=roundf(stake*ticket.prices[pick]*100.)*.01 if timeline.winner==pick else 0.
	g.bank.balance+=gross
	complete(page,ticket,timeline.winner)
	refresh_signs()
	g.sfx("till" if gross else "card",-11,.91)
	g.notify("%s    •    %s%s"%[NAMES[page%3][ticket.ids[timeline.winner]],"+" if gross else "",Bank.money(gross-stake)])

func rec(s,i):
	return "%d – %d"%records[s][i]

func draw(h):
	h.plate(71,47,1298,711,PANEL,h.HONEY,13)
	h.type_at(111,96,664,"Royale Sportsbook",39,h.HONEY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(701,97,427,"BANK     "+Bank.money(h.bank.balance),21,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
	h.button(1158,73,176,48,"E    Leave","leave")
	for i in 5:
		var title=["Basketball","Football","Horse racing","Basketball cup","Football cup"][i]
		h.button(108+i*247,143,236,48,title,"page"+str(i),page==i,!busy,Color("263535"),19)
	if busy or result:
		live(h)
		return
	if page<2: board(h)
	elif page==2: racing(h)
	else: bracket(h)
	if page>=3 and cups[page-3].size()==15: return
	h.draw_line(Vector2(112,609),Vector2(1326,609),LINE,2.)
	h.button(114,646,54,59,"−","minus")
	h.button(351,646,54,59,"+","plus")
	h.type_at(171,657,177,"STAKE",14,h.HONEY,h.bold)
	h.type_at(171,687,177,Bank.money(h.bank.stake()),25,h.IVORY,h.serif)
	if pick>=0:
		var m=markets[page][row]
		var odds=m.prices[pick]
		h.type_at(419,656,571,NAMES[page%3][m.ids[pick]]+"     × %.2f"%odds,25,h.IVORY,h.bold)
		h.type_at(419,691,571,"Total return   "+Bank.money(roundf(h.bank.stake()*odds*100)*.01),19,ACCENT,h.bold)
	else: h.type_at(419,679,571,"Pick a winner to see your potential return",19,h.IVORY)
	h.button(1004,646,316,59,("Open betting" if h.game.party.online else "Place bet") if h.bank.can_bet() else "Lower the stake","go",true,pick>=0 and h.bank.can_bet())
	h.type_at(106,733,1224,"First ticket opens 15 seconds of betting for the Party    •    One shared event at a time" if h.game.party.online else "Simulated events    •    W–L records    •    Returns include stake    •    Leaving settles your ticket",16,h.FAINT)

func board(h):
	for x in [112,847]:
		h.type_at(x,228,472,"TEAM      /      W–L      /      RETURN",15,ACCENT,h.bold)
	h.type_at(590,228,260,"SCORE    /    CLOCK",15,h.HONEY,h.bold)
	for i in 5:
		var m=markets[page][i]
		var y=254+69*i
		for j in 2:
			var team=m.ids[j]
			var label="%s      %s      %.2fx"%[NAMES[page][team],rec(page,team),m.prices[j]]
			h.button(112+j*735,y,472,57,label,"pick"+str(i*2+j),row==i and pick==j,true,Color("21383a"),19)
		h.type_at(590,y+17,260,"%d    –    %d"%m.score,24,h.IVORY,h.bold)
		h.type_at(590,y+43,260,clock_text(page,m.time),17,h.HONEY,h.bold)

func racing(h):
	var race=markets[2][0]
	h.type_at(115,227,1210,"ROYALE DOWNS       /       Win only       •       10 runners       •       "+clock_text(2,race.time)+" to the wire",19,h.HONEY,h.bold)
	for i in 10:
		var horse=race.ids[i]
		var label="%02d     %s       %s       %.2fx"%[i+1,NAMES[2][horse],rec(2,horse),race.prices[i]]
		h.button(113+615*(i/5),254+69*(i%5),594,57,label,"pick"+str(i),pick==i,true,Color("21383a"),20)

func bracket(h):
	var s=page-3
	var cup=cups[s]
	var active=(cup.size()-8)*2
	var offset=0
	for col in 4:
		var count=8>>col
		var x=118+307*col
		h.type_at(x,221,270,["QUARTERFINALS","SEMIFINALS","FINAL","CHAMPION"][col],15,h.HONEY,h.bold)
		for i in count:
			var y=241+(i+.5)*286/count
			var idx=offset+i
			var known=idx<cup.size()
			var sel=idx in [active,active+1] and cup.size()<15
			h.plate(x,y-15,270,31,Color("195952") if sel else Color("253437"),ACCENT if sel else LINE,3)
			if known: h.type_at(x,y,270,NAMES[s][cup[idx]]+"    "+rec(s,cup[idx]),16,h.IVORY,h.bold)
			if col<3:
				var end_y=y+(1 if i%2==0 else -1)*143/count
				h.draw_polyline(PackedVector2Array([Vector2(x+270,y),Vector2(x+288,y),Vector2(x+288,end_y),Vector2(x+307,end_y)]),h.EDGE,1.5)
		offset+=count
	if cup.size()==15:
		h.type_at(135,576,1170,NAMES[s][cup.back()]+" win the "+SPORTS[s].to_lower()+" cup",32,h.HONEY,h.serif)
		h.button(553,642,334,55,"Start a new bracket","newcup",true)
		return
	var m=markets[page][0]
	for j in 2: h.button(118+j*750,540,450,54,"%s      %.2fx"%[NAMES[s][m.ids[j]],m.prices[j]],"pick"+str(j),pick==j)
	h.type_at(574,567,286,"%d – %d     •     "%m.score+clock_text(s,m.time),20,h.HONEY,h.bold)

func runner(h,x,y,i,color):
	var stride=sin(elapsed*TAU*19+i*1.8)
	var coat=[Color("b96a47"),Color("deaf7c"),Color("d3cfbc"),Color("9b7363")][i%4]
	var pos=Vector2(x,y-absf(stride)*2)
	for s in [-1,1]:
		for leg in [-1,1]:
			var hip=pos+Vector2(leg*7,2)
			var knee=hip+Vector2(leg*s*stride*5,4)
			var hoof=knee+Vector2(leg*s*stride*4-3,4)
			h.draw_polyline(PackedVector2Array([hip,knee,hoof]),coat.darkened(.29 if s<0 else .0),2.)
	h.draw_line(pos+Vector2(-7,-1),pos+Vector2(-16,2+stride*3),coat,3.)
	h.draw_rect(Rect2(pos+Vector2(-10,-4),Vector2(21,8)),coat)
	h.draw_line(pos+Vector2(7,-1),pos+Vector2(13,-9),coat,6.)
	h.draw_line(pos+Vector2(11,-10),pos+Vector2(18,-6),coat,4.)
	h.draw_rect(Rect2(pos+Vector2(-5,-5),Vector2(10,6)),color)
	h.draw_line(pos+Vector2(-3,-4),pos+Vector2(2,-10),color,5.)
	h.draw_rect(Rect2(pos+Vector2(1,-14),Vector2(6,5)),color)

func live(h,shared={}):
	var s=page%3
	var seconds=ceili(ticket.time*(1.-elapsed))
	if s==2:
		h.type_at(109,223,1222,"ROYALE DOWNS     •     "+clock_text(2,seconds),21,h.HONEY,h.bold)
		for i in 10:
			var y=260+32*i
			var color=h.HONEY if i==pick else ACCENT
			h.type_at(111,y,208,"%02d    "%(i+1)+NAMES[2][ticket.ids[i]],16,color,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
			h.draw_line(Vector2(324,y+10),Vector2(1284,y+10),LINE,1.)
			var progress=shared.positions[i] if shared else elapsed/timeline.times[i]+.034*sin(elapsed*PI)*sin(elapsed*8.+i*2.)
			var x=350+922*clampf(progress,0.,1.)
			runner(h,roundi(x),y,i,color)
		h.draw_line(Vector2(1291,245),Vector2(1291,565),h.HONEY,2.)
	else:
		var score=shared.score if shared else ticket.score
		if !shared:
			for event in timeline.events:
				if event[0]<=elapsed: score=event[1]
		var clock=clock_text(s,seconds)
		if shared.get("ot",false) or (!shared and result and timeline.events.back()[0]==1.): clock+="   /   OT"
		h.type_at(111,266,1218,SPORTS[s].to_upper()+"     •     "+clock,25,h.HONEY,h.bold)
		for j in 2:
			var x=167+j*604
			h.plate(x,303,502,228,Color("163f3b") if j==pick else Color("212c33"),ACCENT if j==pick else LINE)
			h.type_at(x,351,502,NAMES[s][ticket.ids[j]],35,h.IVORY,h.serif)
			h.type_at(x,430,502,str(score[j]),71,h.HONEY,h.bold)
			h.type_at(x,500,502,"W–L    "+rec(s,ticket.ids[j]),18,ACCENT,h.bold)
	h.draw_rect(Rect2(112,578,1215,4),LINE)
	h.draw_rect(Rect2(112,578,1215*elapsed,4),h.HONEY)
	if shared: return
	h.type_at(116,627,880,"Your pick     "+NAMES[s][ticket.ids[pick]]+"      •      "+Bank.money(stake)+"    ×    %.2f"%ticket.prices[pick],21,h.IVORY)
	if result:
		var winner=NAMES[s][ticket.ids[timeline.winner]]
		h.type_at(117,681,877,winner+" wins      •      "+("+" if gross else "")+Bank.money(gross-stake),29,ACCENT if gross else h.HONEY,h.bold)
		h.button(1017,628,293,65,"View bracket" if page>=3 else "Next events","go",true)
	else: h.type_at(1017,667,293,"Ticket locked",22,ACCENT,h.bold)
