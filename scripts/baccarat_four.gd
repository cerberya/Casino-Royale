extends RefCounted
const SEATS=[Vector3(-2.25,0,.22),Vector3(-1.24,0,1.381),Vector3(1.24,0,1.381),Vector3(2.25,0,.22)]
const INK=["79ebd8","ffd186","ff9d9d"]
const CARD=Vector2(.266,.376)
const STEP=.293
const SPOT=.094
const Bank=preload("res://scripts/bank.gd")
var faces={}
var dealt=[[],[]]

func chip(i,side):
	return Vector3((i-1.5)*.87+(side-1)*.232,1.035,.54 if i in [1,2] else .471)

func card_position(side,index):
	return Vector3((side*2-1)*.551+STEP*(index-1),1.035,-.117)

func local_slot(g):
	var net=g.get("party")
	if net and net.online and net.live.kind=="baccarat" and net.live.rows.has(net.me):
		return net.live.rows[net.me].color
	return 1

func side_at(g,p):
	var table=g.bac_table
	var hit=Plane(Vector3.UP,table.global_position.y+1.035).intersects_ray(g.cam.project_ray_origin(p),g.cam.project_ray_normal(p))
	if hit==null: return -1
	var point=table.to_local(hit)
	var slot=local_slot(g)
	for i in 3:
		if point.distance_to(chip(slot,i))<=SPOT+.016: return i
	return -1

func text(g,p,x,z,s,size,c):
	var item=g.label3(p,Vector3(x,1.032,z),s,size,c,0,false)
	item.rotation.x=-PI/2

func build(g,p):
	var rail=g.mat("331227",.06,.47)
	var accent=g.mat("e3b966",.51,.22,.13)
	var line=g.mat("97c4c4",.08,.57,.136)
	var felt=g.tex("cloth",32,16).duplicate()
	felt.albedo_color=Color("01514f")
	felt.metallic_specular=0.
	felt.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	felt.roughness=.97
	g.box(p,Vector3(0,.823,0),Vector3(3.79,.402,1.823),g.wood)
	g.box(p,Vector3(0,.637,0),Vector3(3.8,.044,1.83),accent)
	g.sheet(p,Vector3(0,1.029,0),3.8,1.83,felt)
	g.sheet(p,Vector3(0,.787,.919),3.77,.206,g.tex("greek",3,1,.15),true)
	g.obstacles.append([Vector2(g.BAC.x,g.BAC.z),Vector2(2.15,1.18)])
	g.obstacles.append([Vector2(g.BAC.x,g.BAC.z+1.13),Vector2(.66,.6)])
	for s in [-1.,1.]:
		g.cyl(p,Vector3(s*1.19,.32,0),.324,.63,g.wood,.72)
		g.hoop(p,Vector3(s*1.19,.124,0),.31,.026,accent)
		g.rod(p,Vector3(-1.865,1.01,.89*s),Vector3(1.865,1.01,.89*s),.071,rail)
		g.rod(p,Vector3(1.87*s,1.01,-.89),Vector3(1.87*s,1.01,.89),.071,rail)
		for z in [-1,1]: g.orb(p,Vector3(1.87*s,1.01,z*.89),Vector3.ONE*.076,accent)
		for i in 4: g.stack(p,Vector3(s*(1.23+i*.094),1.031,-.59),i+1,3+i)
		for j in 2:
			g.box(p,Vector3(0,1.03,(.74+j*.033)*s),Vector3(3.541,.001,.006),accent)
			g.box(p,Vector3((1.739+j*.033)*s,1.03,0),Vector3(.006,.001,1.546),accent)
		for j in range(-6,7):
			g.cyl(p,Vector3(.27*j,1.081,s*.89),.015,.005,accent)
		for line_index in 3:
			var inset=.12+line_index*.048
			for end in [-1.,1.]:
				g.rod(p,Vector3((1.73-inset)*s,1.031,.732*end),Vector3(s*1.73,1.031,(.732-inset)*end),.003,accent)
		var side=0 if s<0 else 1
		var x=card_position(side,1).x
		text(g,p,x,-.441,"P L A Y E R" if s<0 else "B A N K E R",.105,INK[side])
		# Gilt sunbursts frame the two hand payouts.
		var center=Vector3(1.343*s,1.031,-.203)
		for j in range(-5,6):
			var ray=Vector3(sin(j*.216),0,-cos(j*.216))
			g.rod(p,center+ray*.059,center+ray*(.186 if j%2 else .246),.004,accent)
		text(g,p,center.x,-.126,"PAYS  1:1" if s<0 else "PAYS  19:20",.081,"ffde9a")
		for c in 3:
			var at=card_position(side,c)
			var w=CARD.x+.016
			var depth=CARD.y+.018
			for e in [-1.,1.]:
				g.box(p,Vector3(at.x,1.03,at.z+e*depth*.5),Vector3(w,.001,.005),line)
				g.box(p,Vector3(at.x+e*w*.5,1.03,at.z),Vector3(.005,.001,depth),line)
		g.box(p,Vector3(s*.975,1.03,.185),Vector3(.604,.001,.006),accent)
		g.box(p,Vector3(s*.627,1.03,.185),Vector3(.042,.001,.042),accent).rotation.y=PI/4
	text(g,p,0,.185,"T I E    P A Y S    8:1",.092,INK[2])
	for i in 4:
		var pos=SEATS[i]
		var seat=g.stool(p,pos)
		seat.rotation.y=atan2(pos.x,pos.z+.31)
		g.obstacles.append([Vector2(g.BAC.x-pos.x,g.BAC.z-pos.z),Vector2(.47,.47)])
		var mid=chip(i,1)
		text(g,p,mid.x,mid.z-.16,"—   0"+str(i+1)+"   —",.08,"fce3ac")
		for j in 3:
			var at=chip(i,j)
			var ink=g.mat(INK[j],.16,.4,.24)
			g.hoop(p,at-Vector3.UP*.004,SPOT,.004,ink)
			g.hoop(p,at-Vector3.UP*.004,SPOT-.014,.002,ink)
			text(g,p,at.x,at.z,["P","B","T"][j],.101,INK[j])
		if i<3: g.box(p,Vector3((i-1)*.87,1.03,.494),Vector3(.006,.001,.41),accent)
	var sign=g.group(p,Vector3(-1.648,0,-.655),"Baccarat sign")
	g.cyl(sign,Vector3.UP*1.55,.025,1.05,g.gold)
	g.cyl(sign,Vector3.UP*1.078,.097,.085,g.bronze,.38)
	g.box(sign,Vector3.UP*1.96,Vector3(1.18,.36,.07),accent)
	g.box(sign,Vector3(0,1.96,.043),Vector3(1.14,.321,.033),g.mat("082b3b"))
	g.label3(sign,Vector3(0,1.993,.064),"BACCARAT",.155,"ffe3a9")
	g.label3(sign,Vector3(0,1.87,.064),"S A L O N    P R I V É",.058,"eee2c2",0,false)
	g.box(p,Vector3(1.04,1.081,-.541),Vector3(.211,.105,.291),g.ebony)
	g.sheet(p,Vector3(1.04,1.136,-.541),.178,.257,g.tex("card52",1,1,0,true))

func face_texture(card):
	if !faces.has(card): faces[card]=load("res://art/card%02d.png"%card)
	return faces[card]

func hand_panel(h,i,finished):
	var x=331+i*506
	var y=256
	var hand=dealt[i]
	var value=Bank.points(hand)
	var other=Bank.points(dealt[1-i])
	var wins=finished and value>other
	var tint=Color(INK[i])
	h.plate(x,y,272,87,Color("0b141ef2"),h.HONEY if wins else tint)
	h.type_at(x+12,y+23,99,Bank.SIDES[i],21,tint,h.bold)
	var caption="Points" if hand else "Waiting"
	if finished:
		caption="Tie" if value==other else "Winner" if wins else "Final"
		if hand.size()==2 and value>=8: caption="Natural"
	elif hand and !h.game.bank.active() and !h.game.party.live.running():
		caption="Last hand"
	h.type_at(x+12,y+58,99,caption,15,h.HONEY if wins else h.FAINT,h.bold)
	for j in 3:
		var rect=Rect2(x+108+j*38,y+18,35,50)
		if j<hand.size(): h.draw_texture_rect(face_texture(hand[j]),rect,false)
		elif !finished: h.draw_rect(rect,Color("40505a"),false,1.5,true)
	h.type_at(x+221,y+43,48,str(value) if hand else "–",34,h.HONEY if wins else tint,h.bold)

func draw(h):
	var g=h.game
	var b=g.bank
	var net=g.party
	var live=net.live
	h.anchor(0,0,true)
	var status="B A C C A R A T    /    V I V I E N N E"
	var finished=b.state=="settled" and !live.running()
	var editable=!b.active() and !live.running() and !live.locked and !g.transitioning
	if net.online and live.clock>0 and !live.running():
		status=("Ready" if live.locked else "Ready up")+"   •   %ds"%ceili(live.clock)
	elif finished: status=b.outcome
	elif b.active() or live.running(): status="Vivienne is dealing"
	h.plate(510,10,420,39)
	h.type_at(510,30,420,status,18,h.HONEY,h.bold)
	for i in 2: hand_panel(h,i,finished)
	if editable:
		var hover=side_at(g,h.cursor)
		if hover>=0:
			var at=chip(local_slot(g),hover)
			var ring=PackedVector2Array()
			for j in 33:
				var a=j*TAU/32.
				var p=at+Vector3(cos(a),0,sin(a))*(SPOT+.012)
				ring.append(g.cam.unproject_position(g.bac_table.to_global(p)))
			h.draw_polyline(ring,h.IVORY,2.,true)
	if net.online:
		var slots=[null,null,null,null]
		for id in live.rows:
			var r=live.rows[id]
			if r.color<4: slots[r.color]=[id,r]
		for i in 4: seat_panel(h,i,slots[i])
	h.anchor(720,810)
	h.bet_bar(162,712)
	for i in 3:
		var words=str(i+1)+"  "+Bank.SIDES[i]+"   "+["1:1","19:20","8:1"][i]
		h.button(457+i*184,712,172,64,words,"side"+str(i),b.baccarat_side==i,editable,Color("242030"),18)
	var label=live.ready_text() if net.online else "SPACE     Deal"
	if b.active() or live.running(): label="Dealing…"
	elif !b.can_bet(): label="Lower wager" if b.balance>=Bank.STAKES[0] else "Visit the ATM"
	h.button(1010,712,267,64,label,"deal",true,b.can_bet() and !live.running())

func seat_panel(h,i,data):
	var x=82+321*i
	var y=585
	if !data:
		h.plate(x,y+43,308,47,Color("100e16b0"))
		h.type_at(x,y+67,308,"0"+str(i+1)+"   /   Open seat",17,h.FAINT,h.bold)
		return
	var r=data[1]
	var live=h.game.party.live
	var tint=Color(live.COLORS[i])
	var mine=data[0]==h.game.party.me
	h.plate(x,y,308,110,Color("10151ff5"),h.HONEY if mine else tint)
	var label="0"+str(i+1)+"   "+r.name+("   •   You" if mine else "")
	var room=169 if r.side==2 and (live.running() or r.settled) else 280
	var fs=17
	while fs>12 and h.bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>room: fs-=1
	h.type_at(x+12,y+20,room,label,fs,tint,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(x+12,y+52,176,Bank.SIDES[r.side]+"   "+Bank.money(r.amount),17,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	var state=r.action if r.settled else "In play" if live.running() else "Ready" if r.ready else "Choosing"
	h.type_at(x+12,y+83,177,state,16,h.MINT if r.ready or state.begins_with("+") else h.FAINT,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	if !live.running() and !r.settled: return
	for k in 2:
		if r.side not in [2,k]: continue
		var y0=y+39 if r.side!=2 else y+12+46*k
		var hand=dealt[k]
		if !hand: continue
		for j in hand.size():
			h.draw_texture_rect(face_texture(hand[j]),Rect2(x+185+j*26,y0,30,42),false)
		h.type_at(x+269,y0+21,39,str(Bank.points(hand)),18,Color(INK[k]),h.bold)
