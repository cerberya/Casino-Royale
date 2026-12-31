extends RefCounted
const TITLES=["The Lost Reel","A Martini for Ruby","The House Test"]
const FEES=[1250,1750,2500]
const LINES=[
	["Our projectionist left the last reel of the Grand Prix","beside the aquarium in Billiards & Darts.","Take it to the cinema on Level V. The Film Return","is beside the exit from the stalls."],
	["Ruby is waiting in Chronos, the watch boutique.","You'll know her by her red hat.","Order a martini from Félix at the back of the poker","room. Take it straight to Ruby without a sip."],
	["The pit boss needs a second opinion on two games.","Win a hand of blackjack and a round of Coin Toss","on the casino floor, in either order. Any stake will do.","A push won't count, but a loss won't erase a win."]]
const INK=Color("351f21")
const RED=Color("862332")
const GOLD=Color("af7532")
var host=preload("res://scripts/concierge.gd").new()
var current=-1
var done=0
var progress=0
var selected=-1
var phase="list"
var time=0.
var paid=-1

func build(g):
	host.build(g)
	reset()

func reset(data={}):
	current=-1
	done=0
	progress=0
	var state=data.get("missions",[])
	if state is Array and state.size()==3:
		if state.all(func(x): return typeof(x) in [TYPE_FLOAT,TYPE_INT] and is_finite(x) and floor(x)==x):
			done=clampi(int(state[0]),0,7)
			var id=int(state[1])
			if id in [0,1,2] and !(done&(1<<id)):
				current=id
				progress=clampi(int(state[2]),0,[2,1,3][id])
	phase="list"
	time=0.
	paid=-1
	update_props()

func update_props():
	host.reel.visible=current==0 and !progress
	host.drink.visible=current==1 and progress==1 or (done&2)!=0

func ready():
	return current>=0 and progress==[2,1,3][current]

func clue():
	if ready(): return "Return to Nico in the foyer"
	if current==0: return "Gold reel by the aquarium" if !progress else "Film Return in the cinema"
	if current==1: return "Bring Ruby a full martini"
	return ["Win blackjack and Coin Toss","Win at Coin Toss","Win at blackjack"][progress]

func valid(id):
	match id:
		"reel": return current==0 and progress==0
		"return_reel": return current==0 and progress==1
		"martini": return current==1 and !progress
	return true

func advance(g,n):
	if progress==n: return
	progress=n
	update_props()
	g.sfx("bell",-12,1.19)
	g.notify(clue())

func collect(g,id):
	if !valid(id): return
	match id:
		"reel": advance(g,1)
		"return_reel": advance(g,2)
		"martini":
			var s=g.service
			if s.stage!="held" or s.index!=3 or s.remaining!=s.SIPS:
				g.notify("Ruby   •   A fresh martini, please.")
				return
			s.clear()
			advance(g,1)

func local_win(g):
	if !g.party.online: win(g,g.seat)

func win(g,kind):
	if current!=2: return
	if kind=="blackjack": advance(g,progress|1)
	elif kind=="toss": advance(g,progress|2)

func view(g):
	selected=current
	time=0.
	phase="journal" if g.seat=="journal" else "list"
	if phase=="journal":
		g.aim_pos=g.walk
		g.aim_rot=Vector3(g.pitch,g.yaw,0)
		g.aim_fov=60
	else:
		g.aim_pos=host.desk.to_global(Vector3(0,1.735,2.097))
		g.aim_rot=Vector3(-.176,host.desk.rotation.y,0)
		g.aim_fov=52
		g.sfx("bell",-14,1.12)

func tick(g,dt):
	var presenting=g.seat=="concierge" and phase=="handoff"
	if presenting:
		time+=dt
		if time>=.91 and time-dt<.91: g.sfx("card",-9,.86)
		if time>=1.48 and time-dt<1.48: g.sfx("card",-11,1.13)
		if time>=1.98: phase="letter"
	if g.zone=="foyer": host.tick(g,time if presenting else 0.)

func key(g,key):
	if key in [KEY_E,KEY_ESCAPE,KEY_J]:
		if phase in ["handoff","letter"]: action(g,"back")
		else: g.leave()
	elif phase=="list" and key in [KEY_1,KEY_2,KEY_3]: action(g,"job"+str(key-KEY_1))
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if phase=="letter": action(g,"accept")
		elif phase=="journal": g.leave()
		elif phase=="paid": action(g,"back")
		elif ready(): action(g,"claim")
		elif current>=0: action(g,"read")

func action(g,id):
	if g.seat=="journal":
		if id=="leave": g.leave()
		return
	if g.seat!="concierge" or g.paused: return
	if id=="leave": g.leave()
	elif id=="back": phase="list"
	elif phase=="list":
		if id=="claim" and ready():
			paid=current
			done|=1<<current
			g.bank.balance+=FEES[current]
			current=-1
			progress=0
			phase="paid"
			g.sfx("till",-6,.9)
			g.check_run()
		elif id=="read" and current>=0:
			selected=current
			phase="letter"
		elif id in ["job0","job1","job2"] and current<0:
			selected=int(id.right(1))
			if done&(1<<selected): return
			phase="handoff"
			time=0.
			g.sfx("card",-11,.76)
	elif phase=="letter" and id=="accept" and current<0 and selected>=0 and !(done&(1<<selected)):
		current=selected
		progress=0
		update_props()
		g.leave()
		g.notify("J    Read your letter   •   "+TITLES[current])

func tracker(h):
	if current<0: return
	var y=300 if h.game.party.online else 244
	h.plate(28,y,286,62)
	h.type_at(40,y+19,263,"J     "+TITLES[current],17,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(40,y+42,263,clue(),16,h.MINT if ready() else h.IVORY,h.sans,HORIZONTAL_ALIGNMENT_LEFT)

func draw(h):
	var g=h.game
	if phase=="handoff":
		if time>1.45: letter(h,smoothstep(1.45,1.98,time))
		return
	if phase in ["letter","journal"]:
		letter(h,1.)
		return
	h.plate(28,28,197,54)
	h.type_at(28,55,197,h.Bank.money(g.bank.balance),22,h.HONEY,h.bold)
	h.button(1206,28,202,48,"E    Step away","leave",false,true,h.PANEL,17)
	h.plate(196,564,1048,218,Color("110e18f7"),h.EDGE,14)
	h.type_at(215,596,1010,"N I C O     /     C O N C I E R G E",15,h.HONEY,h.bold)
	if phase=="paid":
		h.type_at(210,643,1020,"“Nicely done. Here's your fee for "+TITLES[paid]+".”",27,h.IVORY,h.serif)
		h.type_at(213,704,560,"Paid   +"+h.Bank.money(FEES[paid])+"   •   "+h.Bank.money(g.bank.balance)+" in bank",21,h.MINT,h.bold)
		h.button(788,676,365,59,"More assignments","back",true)
	elif current>=0:
		h.type_at(210,640,1020,"“That's the job done. Shall we settle up?”" if ready() else "“How's it going with "+TITLES[current]+"?”",28,h.IVORY,h.serif)
		h.button(335,685,361,56,"Read letter","read")
		if ready(): h.button(718,685,390,56,"Turn in    +"+h.Bank.money(FEES[current]),"claim",true)
		else: h.type_at(718,712,390,clue(),21,h.HONEY,h.bold)
	else:
		h.type_at(206,636,1028,"“That's everything for tonight. Enjoy the show.”" if done==7 else "“I've got a little work for you. Which envelope shall I open?”",26,h.IVORY,h.serif)
		for i in 3:
			var x=222+337*i
			var complete=done&(1<<i)
			h.button(x,669,322,53,str(i+1)+"     "+TITLES[i],"job"+str(i),false,!complete,Color("203734"),20)
			h.type_at(x,747,322,"Paid" if complete else h.Bank.money(FEES[i])+"   reward",16,h.MINT if complete else h.HONEY,h.bold)

func letter(h,f):
	var k=selected
	h.draw_rect(Rect2(0,0,1440,810),Color(0,0,0,.49*f))
	var y=83+435*(1.-f)
	h.plate(348,y,744,536,Color("ffedc7"),GOLD,4)
	h.draw_rect(Rect2(361,y+13,718,510),GOLD,false,1.5)
	h.type_at(364,y+51,712,"C A S I N O     R O Y A L E",26,RED,h.serif)
	h.type_at(364,y+87,712,"L A S   V E G A S     •     1 9 6 6      /      P R I V A T E     0"+str(k+1),14,INK,h.bold)
	h.draw_line(Vector2(420,y+112),Vector2(1020,y+112),GOLD,1.3)
	h.type_at(364,y+154,712,TITLES[k],37,INK,h.serif)
	for j in 4: h.type_at(399,y+221+37*j,647,LINES[k][j],23,INK,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(399,y+388,647,"Report back to me in the foyer for "+h.Bank.money(FEES[k])+".",22,RED,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(393,y+449,640,"Nico, Concierge",28,INK,h.serif,HORIZONTAL_ALIGNMENT_RIGHT)
	# The lower flap remains in front while the letter slides out.
	var front=632+86*f
	h.draw_colored_polygon(PackedVector2Array([Vector2(321,front-126),Vector2(720,front-31),Vector2(1119,front-126),Vector2(1119,front+92),Vector2(321,front+92)]),Color("d2a66a"))
	h.draw_circle(Vector2(720,front-40),30,RED,true,-1,true)
	h.draw_circle(Vector2(720,front-40),24,Color("ebbf80"),false,1.5,true)
	h.type_at(689,front-40,62,"CR",19,h.IVORY,h.serif)
	if f<1.: return
	if current<0:
		h.button(359,705,296,55,"Choose another","back")
		h.button(785,705,296,55,"Accept mission","accept",true)
	else:
		h.type_at(354,584,732,clue(),19,RED,h.bold)
		h.button(791,705,290,55,"Close letter","leave" if phase=="journal" else "back",true)

