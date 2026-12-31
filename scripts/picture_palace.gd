extends RefCounted
const OFFICE=Vector3(-4.69,0,8.98)
const ELEVATOR=Vector3(6.8,0,29.)
const Stair=preload("res://scripts/cinema_floor.gd")
var shops=preload("res://scripts/galleria.gd").new()
var gilt
var ink
var teal
var crimson
var ivory
var bulbs
var title
var category
var headline=""
var clerk=preload("res://scripts/concierge.gd").new()
var stub
var number=0
var ticket=""
var issued=-10.
var print_name

func build(g,r):
	gilt=g.mat("e4ad5e",.52,.28,.28)
	ink=g.mat("160e18",.12,.35)
	teal=g.mat("09383e",.23,.35,.11)
	crimson=g.mat("85162a",.14,.42,.19)
	ivory=g.mat("ffe2a0",.06,.39,1.29)
	bulbs=g.mat("ffcc70",.05,.32,3.93)
	shops.build(g,r,self)
	west_stair(g,r)
	facade(g,r)
	box_office(g,r)

func chandelier(g,hall,pos):
	var lamp=g.group(hall,pos)
	for j in 3:
		var y=-.25-j*.37
		var rad=1.98-j*.41
		g.cyl(lamp,Vector3.UP*y,rad,.38,teal)
		g.hoop(lamp,Vector3.UP*(y-.19),rad,.036,gilt)
		g.hoop(lamp,Vector3.UP*(y-.21),rad-.075,.036,ivory)
		for k in 24:
			var a=TAU*k/24.
			g.cyl(lamp,Vector3(rad*sin(a),y,rad*cos(a)),.044,.367,ivory,1,8)
	g.cyl(lamp,Vector3.DOWN*1.176,.95,.07,ivory)
	g.bulb(lamp,Vector3.DOWN*1.83,"ffdaae",2.48,10.)

func west_stair(g,r):
	var stairs=g.group(r,Vector3(0,0,Stair.LIP),"West stair • Grand foyer")
	var run=Stair.FOOT-Stair.LIP
	for i in 30:
		var y=-i*.18-.18
		g.box(stairs,Vector3(0,y-.09,.18+i*.36),Vector3(3.64,.18,.36),crimson)
		g.box(stairs,Vector3(0,y-.019,.361+i*.36),Vector3(3.54,.029,.027),gilt)
		for s in [-1,1]:
			g.box(stairs,Vector3(1.48*s,y+.011,.18+i*.36),Vector3(.05,.014,.36),ivory)
	for s in [-1,1]:
		g.box(stairs,Vector3(1.86*s,.46,run*.5),Vector3(.25,12.2,run),teal)
		for y in [.11,1.,2.91]:
			g.rod(stairs,Vector3(1.62*s,y,0),Vector3(1.62*s,y-Stair.RISE,run),.048,gilt)
		for i in 4:
			var z=1.35+i*2.7
			g.cyl(stairs,Vector3(1.65*s,1.94-z*.5,z),.093,.84,ivory)
			g.bulb(stairs,Vector3(1.48*s,1.94-z*.5,z),"ffc284",.77,3.66)
	g.box(stairs,Vector3(0,4.22-Stair.RISE*.5,run*.5),Vector3(3.72,.27,Vector2(run,Stair.RISE).length()),ink).rotation.x=atan2(Stair.RISE,run)
	g.box(stairs,Vector3(0,5.73,0),Vector3(3.81,3.5,.32),teal)
	var arch=g.group(stairs)
	arch.rotation.y=PI
	g.box(arch,Vector3(0,4.39,.21),Vector3(4.13,.77,.18),gilt)
	g.box(arch,Vector3(0,4.39,.32),Vector3(4.03,.69,.09),ink)
	g.label3(arch,Vector3(0,4.38,.38),"G R A N D    F O Y E R",.28,"ffdf97")
	g.batch(stairs)

func facade(g,r):
	var wall=g.group(r,Vector3(0,0,14.7),"The Royale • street front")
	g.box(wall,Vector3(0,5.34,0),Vector3(22,4.13,.32),teal)
	for s in [-1,1]:
		g.box(wall,Vector3(7.31*s,1.65,0),Vector3(7.38,3.36,.31),teal)
		g.zone_obstacle(r,Vector2(s*7.31,14.7),Vector2(4.05,.49))
		for j in 24:
			var x=3.72+j*.31
			g.cyl(wall,Vector3(s*x,3.6,.19),.122,7.22,crimson if j%5 else gilt,1,12)
		for j in 4:
			var x=s*(3.62+j*.158)
			g.cyl(wall,Vector3(x,1.72,.29),.104,3.46,gilt if j%2 else ivory)
		for j in 3:
			var y=4.56+j*.36
			g.box(wall,Vector3(8.66*s,y,.43),Vector3(4.38-j*.59,.079,.12),ivory)
		var crest=g.group(wall,Vector3(s*8.53,5.98,.38))
		crest.scale=Vector3.ONE*1.99
		g.cyl(crest,Vector3.ZERO,.493,.083,ink,1,48).rotation.x=PI/2
		preload("res://scripts/foyer.gd").new().door_art(g,crest,"cinema",0,gilt).position=Vector3.BACK*.066
	var canopy=g.group(wall,Vector3(0,3.42,1.55))
	g.box(canopy,Vector3.ZERO,Vector3(14.7,.23,3.58),gilt)
	g.box(canopy,Vector3.UP*.69,Vector3(14.13,1.33,3.35),crimson)
	g.box(canopy,Vector3.UP*1.43,Vector3(14.62,.13,3.49),gilt)
	for j in range(-25,26):
		for y in [.065,1.43]:
			g.orb(canopy,Vector3(j*.279,y,1.8),Vector3.ONE*.065,bulbs)
		if j%2==0:
			for z in [-1.25,-.1,1.06]:
				g.orb(canopy,Vector3(j*.261,-.103,z),Vector3(.064,.047,.064),ivory)
	for s in [-1,1]:
		for j in 3:
			g.box(canopy,Vector3(6.32*s,.749+(j-1)*.198,1.72),Vector3(.82 if j!=1 else 1.04,.05,.057),ivory)
		g.bulb(canopy,Vector3(4.62*s,-.69,1.24),"ffd39a",1.64,5.8)
	g.box(canopy,Vector3(0,.75,1.709),Vector3(11.21,1.11,.067),gilt)
	g.box(canopy,Vector3(0,.75,1.76),Vector3(11.09,1.02,.05),ink)
	category=g.label3(canopy,Vector3(0,1.046,1.811),"NOW PLAYING",.206,"ffc171",0,false)
	title=g.label3(canopy,Vector3(0,.593,1.816),"",.56,"ffedbc")
	var sign=g.group(wall,Vector3(0,5.94,1.94))
	for j in 3:
		g.box(sign,Vector3(0,0,-.16*j),Vector3(12.84-.85*j,1.59+.38*j,.21),gilt if j==1 else crimson)
	g.box(sign,Vector3(0,0,.119),Vector3(12.68,1.46,.061),ink)
	var letters=g.label3(sign,Vector3(0,.015,.18),"ROYALE  CINEMA",1.18,"ffdaa0")
	letters.modulate=Color(1.75,1.23,.66)
	for s in [-1,1]: star(g,sign,Vector3(s*5.82,0,.19),.41)
	g.batch(wall)

func star(g,node,pos,size):
	for i in 4:
		g.box(node,pos,Vector3(.08*size,size*(2. if i%2==0 else 1.2),.023),ivory).rotation.z=PI*i*.25
	g.orb(node,pos,Vector3.ONE*size*.23,bulbs)

func box_office(g,r):
	var booth=g.group(r,OFFICE,"Box office • Otto")
	g.zone_obstacle(r,Vector2(OFFICE.x,OFFICE.z),Vector2(2.42,1.04))
	g.zone_spot(r,"box_office",OFFICE+Vector3(0,1.47,.71),"Take a free ticket",2.45)
	var base=g.group(booth)
	base.scale=Vector3(1.22,1.,.75)
	g.box(base,Vector3(0,.52,0),Vector3(3.08,1.04,1.51),teal)
	g.box(base,Vector3(0,1.64,-.94),Vector3(3.09,3.28,.25),ink)
	for i in range(-17,18):
		g.cyl(base,Vector3(i*.086,.53,.75),.042,.95,teal if i%4 else gilt,1,10)
	g.box(base,Vector3(0,1.054,0),Vector3(3.28,.104,1.8),g.marble)
	for s in [-1,1]:
		for x in [1.37,1.51]:
			g.cyl(base,Vector3(s*x,1.82,.73),.068,1.59,gilt if x>1.4 else ivory)
		g.hoop(base,Vector3(s*.91,1.91,-.8),.369,.018,gilt).rotation.x=PI/2
		star(g,base,Vector3(s*.91,1.91,-.78),.298)
	for y in [.12,.987,1.109,2.439,3.069]:
		g.box(base,Vector3(0,y,.89),Vector3(3.28,.047,.061),gilt)
	g.box(base,Vector3(0,2.76,0),Vector3(3.24,.64,1.76),teal)
	for x in [-1.48,1.48]:
		for y in [2.57,2.76,2.95]: g.orb(base,Vector3(x,y,.907),Vector3.ONE*.048,bulbs)
	g.label3(base,Vector3(0,2.768,.911),"B O X   O F F I C E",.289,"ffedb2")
	g.box(base,Vector3(0,.57,.829),Vector3(2.4,.47,.066),gilt)
	g.box(base,Vector3(0,.57,.874),Vector3(2.33,.42,.045),ink)
	g.label3(base,Vector3(0,.57,.91),"FREE   •   ADMIT ONE",.18,"ffe69e")
	g.box(base,Vector3(.87,1.22,.65),Vector3(.51,.218,.067),gilt)
	g.label3(base,Vector3(.87,1.226,.69),"OTTO",.117,"240e14")
	g.bulb(base,Vector3(0,2.24,.639),"ffdfb4",1.26,3.15)
	g.batch(base)
	clerk.trim=gilt
	clerk.paper=ivory
	clerk.cloth=crimson
	clerk.head=clerk.robot(g,booth,false)
	g.rod(booth,Vector3(.27,1.47,-.434),Vector3(.432,1.16,-.23),.079,crimson)
	g.rod(booth,Vector3(.432,1.16,-.23),Vector3(.326,1.196,.168),.064,gilt)
	g.orb(booth,Vector3(.326,1.196,.168),Vector3(.082,.067,.126),gilt)
	clerk.sleeve=g.cyl(booth,Vector3.ZERO,.078,1.,crimson)
	clerk.forearm=g.cyl(booth,Vector3.ZERO,.064,1.,gilt)
	clerk.palm=g.group(booth)
	g.orb(clerk.palm,Vector3.ZERO,Vector3(.082,.064,.081),gilt)
	for j in 4:
		g.rod(clerk.palm,Vector3(.02,.03-j*.019,.043),Vector3(.06,.04-j*.019,.098),.012,gilt)
	stub=g.group(booth,Vector3.ZERO,"Admit one")
	g.box(stub,Vector3.ZERO,Vector3(.455,.209,.006),ivory)
	for y in [-.085,.085]: g.box(stub,Vector3(0,y,.005),Vector3(.44,.009,.003),crimson)
	g.label3(stub,Vector3(0,.045,.009),"ROYALE   CINEMA",.031,"852437")
	print_name=g.label3(stub,Vector3(.021,-.027,.009),"ADMIT ONE",.044,"331118")
	stub.hide()

func programme(kind,name):
	if headline==name and category.text==kind: return
	headline=name
	category.text=kind
	title.text=name
	var width=title.font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,title.font_size).x
	title.pixel_size=minf(.54/title.font_size,10.72/maxf(1.,width))

func issue(g):
	if g.clock-issued<1.56: return
	number+=1
	issued=g.clock
	ticket=headline
	print_name.text="ADMIT ONE   %03d"%number
	g.sfx("card",-6)
	g.notify("Otto   •   Ticket %03d    /    %s"%[number,ticket.left(33)])

func tick(g):
	var t=g.clock-issued
	var reach=smoothstep(0.,.49,t)*(1.-smoothstep(1.15,1.63,t))
	var p=clerk.head.get_parent().to_local(g.walk)
	clerk.head.rotation=Vector3(.04+.16*reach,clampf(atan2(p.x,p.z),-.59,.59),.045*sin(g.clock*1.6))
	for eye in clerk.eyes: eye.scale.y=.076*(1.-.91*pow(maxf(0.,cos(g.clock*1.64)),240.))
	var joint=Vector3(-.432,1.21,-.16).lerp(Vector3(-.341,1.48,.117),reach)
	var hand=Vector3(-.296,1.21,.156).lerp(Vector3(-.233,1.47,.84),reach)
	clerk.limb(clerk.sleeve,Vector3(-.27,1.47,-.434),joint,.078)
	clerk.limb(clerk.forearm,joint,hand,.063)
	clerk.palm.position=hand
	stub.visible=t<1.51
	if stub.visible:
		var take=smoothstep(1.,1.5,t)
		stub.position=(hand+Vector3(.227,.036,.077)).lerp(stub.get_parent().to_local(g.cam.to_global(Vector3(.132,-.31,-.43))),take)
		stub.rotation.x=-.21
