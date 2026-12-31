extends RefCounted

const AT=Vector3(4.69,0,8.98)
const MENU=["Popcorn","Soda","Candy"]
const COST=[250,150,100]
const SERVINGS=[6,4,5]
var share=preload("res://scripts/popcorn_share.gd").new()
var left=[0,0,0]
var active=-1
var elapsed=0.
var handoff=0.
var packet
var piece
var cream
var red
var mint
var gilt
var butter
var sweets=[]

func build(g,room):
	var stand=g.group(room,AT,"Intermission • concessions")
	g.zone_obstacle(room,Vector2(AT.x,AT.z),Vector2(2.42,.92))
	for dx in [-1.48,0.,1.48]:
		g.zone_spot(room,"concessions",AT+Vector3(dx,1.2,.5),"Browse concessions",2.16)
	cream=g.mat("ffeabb",.09,.44,.38)
	red=g.mat("c52232",.19,.28,.2)
	mint=g.mat("247e79",.4,.38,.23)
	gilt=g.mat("ffb947",.55,.32,.31)
	butter=[cream,g.mat("ffb52d",.1,.5,.6),g.mat("ffdb78",0,.5,.4)]
	sweets=[red,mint,g.mat("9b356c",0,.53,.26),g.mat("f07728",0,.5,.28)]
	var dark=g.mat("16202d",.16,.48,.12)
	g.box(stand,Vector3(0,1.32,-.49),Vector3(4.28,2.64,.19),dark)
	g.box(stand,Vector3(0,.5,0),Vector3(4.24,1.,1.02),mint)
	for j in range(-19,20):
		g.cyl(stand,Vector3(j*.106,.515,.502),.047,.818,mint,1.,10)
	for y in [.11,.19,.885,.96]:
		g.box(stand,Vector3(0,y,.55),Vector3(4.23,.022,.038),gilt)
	g.box(stand,Vector3(0,1.015,0),Vector3(4.34,.092,1.16),cream)
	g.box(stand,Vector3(0,1.014,.584),Vector3(4.35,.043,.016),red)
	for j in [-1,1]:
		g.box(stand,Vector3(j*2.093,1.63,0),Vector3(.08,1.29,1.),mint)
		g.cyl(stand,Vector3(j*2.09,1.65,.521),.05,1.23,gilt)
		g.bulb(stand,Vector3(1.19*j,1.93,.49),"ffce8e",.63,2.26)
	# A two-tier bulb marquee over the soda fountain.
	g.box(stand,Vector3(0,2.427,0),Vector3(4.46,.61,1.14),gilt)
	g.box(stand,Vector3(0,2.425,.565),Vector3(4.4,.556,.062),red)
	g.box(stand,Vector3(0,2.425,.607),Vector3(4.22,.415,.043),g.wine)
	g.label3(stand,Vector3(0,2.425,.642),"C O N C E S S I O N S",.268,"ffe9a2")
	for j in range(-15,16):
		for y in [2.185,2.672]:
			g.orb(stand,Vector3(j*.139,y,.61),Vector3.ONE*.022,g.opal)
	for s in [-1,1]:
		for k in 4:
			var bar=g.box(stand,Vector3(s*1.77,2.423,.641),Vector3(.02,.305 if k%2==0 else .209,.021),g.neon)
			bar.rotation.z=k*PI*.25
	# Kettle, popcorn hopper and striped tubs.
	var pop=g.group(stand,Vector3(-1.35,1.061,-.114))
	for x in [-.548,.548]:
		for z in [-.23,.23]: g.box(pop,Vector3(x,.482,z),Vector3(.038,.961,.04),gilt)
	for y in [.084,.866]: g.box(pop,Vector3(0,y,0),Vector3(1.153,.166,.526),red)
	g.label3(pop,Vector3(0,.866,.27),"HOT  POPCORN",.117,"fff4c8")
	g.cyl(pop,Vector3.UP*.718,.039,.213,gilt)
	g.cyl(pop,Vector3.UP*.574,.201,.174,g.gold,1.26)
	g.cyl(pop,Vector3.UP*.67,.276,.041,gilt)
	for j in 104:
		var x=.495*sin(j*3.894)
		var z=.187*sin(j*.964)
		g.orb(pop,Vector3(x,.228+.052*sin(j*1.8)+.087*(1.-abs(x)),z),Vector3(.061,.054,.064),butter[j%3])
	for j in 3: tub(g,stand,Vector3(-1.65+.312*j,1.062,.359))
	# Enameled fountain with three taps, tulip glasses and chrome drip tray.
	g.box(stand,Vector3(0,1.533,-.159),Vector3(1.196,.938,.362),mint)
	g.box(stand,Vector3(0,1.465,.027),Vector3(.993,.633,.06),dark)
	g.box(stand,Vector3(0,1.844,.089),Vector3(1.238,.31,.252),cream)
	g.label3(stand,Vector3(0,1.852,.222),"Royale Cola",.18,"bd1923")
	g.box(stand,Vector3(0,1.086,.232),Vector3(1.145,.041,.41),g.gold)
	for j in 3:
		var x=(j-1)*.332
		g.cyl(stand,Vector3(x,1.62,.152),.05,.153,g.gold,.79)
		g.rod(stand,Vector3(x,1.615,.153),Vector3(x,1.58,.266),.021,g.silk)
		g.orb(stand,Vector3(x,1.58,.286),Vector3.ONE*.046,red)
		var cola=g.service.glasses[g.service.SODA].duplicate(0)
		stand.add_child(cola)
		cola.position=Vector3(x,1.112,.299)
		cola.scale=Vector3.ONE*1.61
		cola.show()
		for k in 8:
			var end=Vector3(.031+.003*k,.149+.018*k,0)
			g.rod(cola,end,end+Vector3(.003,.018,0),.005,red if k%2 else cream)
	# Tiered boxes of sweets, illustrated labels and sample jars.
	for j in 3:
		var y=1.16+j*.283
		g.box(stand,Vector3(1.354,y-.099,-.014),Vector3(1.19,.042,.422),gilt)
		for k in 3:
			var p=Vector3(.965+.39*k,y,.04)
			candy(g,stand,p,j+k)
	for j in 4:
		g.cyl(stand,Vector3(.903+j*.292,1.167,.39),.105,.204,sweets[j])
		g.cyl(stand,Vector3(.903+j*.292,1.284,.39),.109,.04,gilt)
		g.orb(stand,Vector3(.903+j*.292,1.326,.39),Vector3.ONE*.03,cream)
	for j in 3:
		var pos=Vector3(1.36*(j-1),.685,.583)
		g.box(stand,pos,Vector3(1.162,.316,.051),gilt)
		g.box(stand,pos+Vector3.BACK*.028,Vector3(1.122,.276,.03),dark)
		g.label3(stand,pos+Vector3.BACK*.052,MENU[j]+"   "+g.Bank.money(COST[j]),.12,"ffedbf")
	g.bulb(stand,Vector3(0,1.308,1.54),"ffdfad",.98,3.98)
	g.batch(stand)

func tub(g,parent,pos):
	var cup=g.group(parent,pos)
	g.cyl(cup,Vector3.UP*.154,.103,.308,cream,1.28,24)
	for i in 12:
		var a=i*TAU/12.
		var v=Vector3(sin(a),0,cos(a))
		var stripe=g.box(cup,v*.118+Vector3.UP*.154,Vector3(.034,.306,.006),red)
		stripe.rotation=Vector3(.095,a,0.)
	g.hoop(cup,Vector3.UP*.309,.133,.008,cream)
	for i in 28:
		var r=.107*sqrt(i/28.)
		g.orb(cup,Vector3(r*sin(i*2.4),.362-.39*r+.009*sin(i),r*cos(i*2.4)),Vector3.ONE*.03,butter[i%3])
	return cup

func candy(g,parent,pos,i):
	var pack=g.group(parent,pos)
	g.box(pack,Vector3.ZERO,Vector3(.362,.176,.178),sweets[i%4])
	for side in [-1.,1.]: g.box(pack,Vector3(.153*side,0,.09),Vector3(.013,.175,.009),gilt)
	g.label3(pack,Vector3(0,0,.094),["Bons","Pips","Fizz","Zing"][i%4],.091,"fff0ce",3)
	return pack

func view(g):
	g.aim_pos=g.roots.cinema.to_global(AT+Vector3(0,1.666,2.63))
	g.aim_rot=Vector3(-.081,g.roots.cinema.rotation.y,0)
	g.aim_fov=78.

func reset():
	left=[0,0,0]
	share.reset()
	finish()

func restore(data):
	for i in [0,2]:
		var count=data.get(MENU[i].to_lower(),0)
		if typeof(count) in [TYPE_INT,TYPE_FLOAT]: left[i]=clampi(int(count),0,SERVINGS[i])

func owned(g,i):
	return g.service.carrying() if i==1 else left[i]>0

func buy(g,i):
	if g.transitioning>0: return
	if owned(g,i):
		g.notify("Finish your drink first" if i==1 else "Already in your order")
		return
	if g.bank.balance<COST[i]:
		g.notify("Not enough chips")
		return
	g.bank.balance-=COST[i]
	if i==1: g.service.restore(g,{"drink":"Soda","sips":SERVINGS[i]})
	else: left[i]=SERVINGS[i]
	g.sfx("chip",-12,1.+.083*i)
	g.notify(MENU[i]+"   •   "+g.Bank.money(COST[i])+" paid")
	g.check_run()

func draw(h):
	var g=h.game
	h.plate(37,665,234,53)
	h.draw_texture_rect(h.chip,Rect2(49,674,34,34),false)
	h.type_at(91,691,170,h.Bank.money(g.bank.balance),22,h.IVORY,h.bold)
	h.button(1169,665,234,53,"E    Step away","leave",false,true,h.PANEL,18)
	h.plate(292,645,856,139)
	for i in 3:
		var x=310+276*i
		var bought=owned(g,i)
		var label=str(i+1)+"    "+MENU[i]+"   "+g.Bank.money(COST[i])
		if bought:
			label=MENU[i]+"   •   Packed"
			if i==1: label="Soda   •   In hand" if g.service.index==g.service.SODA else "Finish your drink first"
		elif g.bank.balance<COST[i]: label=MENU[i]+"   •   Short on chips"
		h.button(x,664,267,51,label,"snack"+str(i),false,!bought and g.bank.balance>=COST[i],Color("145557"),19)
	var hint="At your seat     •     1   Eat popcorn          G   Sip soda          3   Eat candy"
	h.type_at(306,749,828,g.toast if g.toast_time>0 else hint,19,h.MINT if g.toast_time>0 else h.IVORY,h.bold)

func hint(h):
	var items=[]
	if left[0]: items.append("1    Popcorn  ×"+str(left[0]))
	if h.game.service.carrying(): items.append("G    Sip "+h.game.service.DRINKS[h.game.service.index].to_lower())
	if left[2]: items.append("3    Candy  ×"+str(left[2]))
	if items:
		h.plate(428,685,584,44)
		h.type_at(428,707,584,"       •       ".join(items),17,h.HONEY,h.bold)

func eat(g,i):
	if share.waiting or share.giving or active>=0 or !left[i] or g.transitioning or g.drag_t or g.service.stage=="sip": return
	left[i]-=1
	start(g,i)
	g.notify(MENU[i]+"   •   "+(str(left[i])+" left" if left[i] else "Finished"))
	g.toast_time=1.18

func bite(g,parent,i):
	var food=g.group(parent,Vector3.ZERO)
	if i==0:
		for j in 4: g.orb(food,Vector3(.007*sin(j*3),.006*cos(j*3),.003*j),Vector3.ONE*.01,butter[j%3])
	else:
		g.orb(food,Vector3.ZERO,Vector3(.018,.012,.012),sweets[2])
		g.hoop(food,Vector3.ZERO,.013,.002,gilt).rotation.z=PI/2
	return food

# 0 and 2 are menu indices, 3/4 offer left/right, 5/6 take left/right.
func start(g,i):
	active=i
	elapsed=0.
	if i<5:
		packet=candy(g,g.cam,Vector3.ZERO,2) if i==2 else tub(g,g.cam,Vector3.ZERO)
		packet.scale=Vector3.ONE*.39
		packet.rotation=Vector3(.18,.29,-.16)
	if i not in [3,4]: piece=bite(g,g.cam,2 if i==2 else 0)
	g.party.motion=0.
	tick(g,0.)

func tick(g,dt):
	if g.zone!="cinema" or g.seat not in ["film","floor"] or g.watch_up or g.actions.active or g.actions.wheel:
		finish()
		return
	var old=elapsed
	elapsed+=dt
	var t=elapsed
	var lift=smoothstep(0.,.31,t)*(1.-smoothstep(.62,1.04,t))
	var depth=.232/tan(deg_to_rad(g.cam.fov*.5))
	if active in [3,4]:
		var d=-1. if active==3 else 1.
		if handoff>0.:
			handoff=maxf(0.,handoff-dt)
			if !handoff:
				finish()
				return
		var reach=smoothstep(0.,.34,t)
		packet.position=Vector3(d*(.153+.115*reach),-.48+.269*reach,-depth)
		packet.rotation.z=-.14*d*reach
		return
	var start=Vector3(-.364 if active==5 else .364,-.105,-depth)
	if packet:
		packet.position=Vector3(-.198,-.49+.271*lift+(.092 if active==2 else 0.),-depth)
		start=packet.position+Vector3(0,.13 if active==0 else .042,0)
	var f=smoothstep(.295,.69,t)
	piece.visible=t>=.295 and t<.69
	piece.position=start.lerp(Vector3(-.015,-.024,-.029),f)+Vector3.UP*.046*sin(f*PI)
	if old<.68 and t>=.68: g.sfx("tap",-19,1.45)
	if t>=1.04: finish()

func finish():
	handoff=0.
	if packet: packet.queue_free()
	if piece: piece.queue_free()
	packet=null
	piece=null
	active=-1
