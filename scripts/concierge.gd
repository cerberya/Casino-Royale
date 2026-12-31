extends RefCounted
const DESK=Vector3(8.08,0,7.08)
const TIN=Vector3(-6.21,0,7.51)
const SLOT=Vector3(-3.27,0,7.64)
const GUEST=Vector3(-1.26,0,-2.05)
var desk
var head
var sleeve
var forearm
var palm
var letter
var eyes=[]
var reel
var drop
var drink
var client
var trim
var lacquer
var cloth
var paper
var scarlet

func build(g):
	trim=g.mat("ebbc68",.59,.24,.24)
	lacquer=g.mat("0f3235",.3,.29,.17)
	cloth=g.mat("1b4646",.16,.68,.11)
	scarlet=g.mat("b81431",.04,.44,.23)
	paper=g.mat("ffebc4",0,.67,.49)
	var r=g.roots.foyer
	desk=g.group(r,DESK,"Nico • Concierge")
	desk.rotation.y=-PI*.75
	for i in range(-3,4):
		var center=desk.to_global(Vector3(i*.43,0,0))-r.global_position
		g.zone_obstacle(r,Vector2(center.x,center.z),Vector2(.83,.83))
	g.zone_spot(r,"concierge",desk.transform*Vector3(0,1.43,.68),"Talk to Nico   •   Concierge",2.48)
	var base=g.group(desk)
	# Fluted front, brass kick plates and the hotel key pigeonholes.
	g.box(base,Vector3(0,.527,.222),Vector3(2.95,1.05,.814),g.wood)
	for j in range(-24,25):
		g.cyl(base,Vector3(.059*j,.55,.629),.029,.85,lacquer if j%4 else trim,1,10)
	for y in [.101,.18,.948,1.041]:
		g.box(base,Vector3(0,y,.644),Vector3(2.985,.039,.058),trim)
	g.box(base,Vector3(0,1.079,.226),Vector3(3.087,.098,.965),g.marble)
	g.box(base,Vector3(0,1.111,.713),Vector3(3.082,.02,.018),trim)
	g.box(base,Vector3(0,.61,.68),Vector3(2.17,.457,.08),trim)
	g.box(base,Vector3(0,.61,.722),Vector3(2.133,.419,.022),lacquer)
	g.label3(base,Vector3(0,.613,.74),"C O N C I E R G E",.196,"ffe3a2")
	g.box(base,Vector3(0,1.135,.189),Vector3(1.23,.013,.629),cloth)
	g.box(base,Vector3(0,1.464,-.799),Vector3(2.7,1.79,.159),g.wood)
	for s in [-1,1]:
		for i in 3:
			for j in 5:
				var p=Vector3(s*(.573+i*.29),1.225+.222*j,-.706)
				g.box(base,p,Vector3(.26,.197,.054),trim)
				g.box(base,p+Vector3.BACK*.031,Vector3(.247,.182,.043),g.ebony)
				if (i+j*5+s)%4:
					g.hoop(base,p+Vector3(0,.03,.065),.028,.005,trim).rotation.x=PI/2
					g.box(base,p+Vector3(0,-.019,.071),Vector3(.037,.076,.012),trim)
					g.box(base,p+Vector3(0,-.057,.074),Vector3(.046,.046,.014),g.wine if j%2 else lacquer).rotation.z=.785
		g.cyl(base,Vector3(s*1.35,1.766,-.694),.048,1.36,trim)
		g.orb(base,Vector3(s*1.35,2.46,-.694),Vector3.ONE*.071,g.neon)
	g.box(base,Vector3(0,2.413,-.74),Vector3(2.696,.301,.173),trim)
	g.box(base,Vector3(0,2.413,-.635),Vector3(2.64,.259,.049),lacquer)
	g.label3(base,Vector3(0,2.418,-.6),"G U E S T    S E R V I C E S",.123,"ffe9ae")
	for j in 4: g.box(base,Vector3(.869,1.143+.027*j,.23),Vector3(.381,.023,.27),g.wine if j%2 else paper).rotation.y=j*.053
	var bell=g.group(base,Vector3(.601,1.129,.482))
	g.cyl(bell,Vector3.UP*.019,.097,.037,g.ebony)
	g.orb(bell,Vector3.UP*.044,Vector3(.082,.06,.082),trim)
	g.cyl(bell,Vector3.UP*.11,.013,.064,trim)
	g.cyl(bell,Vector3.UP*.139,.027,.009,trim)
	var lamp=g.group(base,Vector3(-1.09,1.135,.289))
	g.cyl(lamp,Vector3.UP*.023,.152,.045,trim,.64)
	g.cyl(lamp,Vector3.UP*.246,.019,.451,trim)
	g.cyl(lamp,Vector3.UP*.466,.191,.174,g.mat("188359",.25,.26,.63),.69,24)
	g.hoop(lamp,Vector3.UP*.382,.191,.009,trim)
	g.orb(lamp,Vector3.UP*.374,Vector3(.13,.028,.13),g.opal)
	g.bulb(lamp,Vector3.UP*.298,"ffca70",.26,1.33)
	g.box(base,Vector3(-.646,1.198,.546),Vector3(.423,.135,.054),trim)
	g.label3(base,Vector3(-.646,1.201,.579),"N I C O",.077,"291123")
	g.batch(base)
	head=robot(g,desk,false)
	sleeve=g.cyl(desk,Vector3.ZERO,.071,1.,cloth,1.,20)
	forearm=g.cyl(desk,Vector3.ZERO,.059,1.,g.bronze,1.,20)
	palm=g.group(desk)
	g.orb(palm,Vector3.ZERO,Vector3(.067,.054,.063),trim)
	for i in 4:
		g.rod(palm,Vector3(.008,i*.021-.037,.024),Vector3(.081,i*.021-.037,.035),.01,trim)
	g.rod(palm,Vector3(.022,.042,.032),Vector3(.087,.01,.079),.015,g.gold)
	g.rod(desk,Vector3(.262,1.469,-.419),Vector3(.411,1.191,-.19),.077,cloth)
	g.rod(desk,Vector3(.411,1.191,-.19),Vector3(.308,1.207,.134),.061,g.bronze)
	g.orb(desk,Vector3(.309,1.196,.16),Vector3(.074,.054,.109),trim)
	g.bulb(desk,Vector3(.12,2.24,.78),"ffdfbd",1.22,3.38)
	letter=g.group(desk,Vector3.ZERO,"Sealed invitation")
	g.box(letter,Vector3.ZERO,Vector3(.296,.173,.008),paper)
	for s in [-1.,1.]:
		g.rod(letter,Vector3(.146*s,.081,.005),Vector3(0,-.016,.005),.0016,trim)
		g.rod(letter,Vector3(.146*s,-.082,.005),Vector3(.038*s,.007,.005),.001,trim)
	g.cyl(letter,Vector3(0,-.014,.008),.027,.009,scarlet,1,28).rotation.x=PI/2
	g.hoop(letter,Vector3(0,-.014,.013),.022,.0013,trim).rotation.x=PI/2
	g.label3(letter,Vector3(0,-.014,.015),"CR",.018,"ffe699")
	tick(g,0.)
	build_errands(g)

func robot(g,parent,lady):
	var suit=scarlet if lady else cloth
	var body=g.group(parent,Vector3(0,0,0 if lady else -.434))
	g.cyl(body,Vector3.UP*1.179,.188,.604,suit,1.36)
	g.orb(body,Vector3.UP*1.475,Vector3(.323,.125,.211),suit)
	g.cyl(body,Vector3.UP*1.574,.089,.194,trim)
	for j in 4: g.orb(body,Vector3(0,1.199+j*.074,.245),Vector3.ONE*.015,trim)
	for s in [-1,1]:
		g.box(body,Vector3(.083*s,1.409,.219),Vector3(.054,.293,.031),paper).rotation.z=-.44*s
		g.orb(body,Vector3(s*.271,1.469,0),Vector3.ONE*.088,trim)
		if lady:
			g.rod(body,Vector3(.12*s,.13,0),Vector3(.12*s,.879,0),.072,g.ebony)
			g.orb(body,Vector3(.12*s,.086,.043),Vector3(.095,.076,.169),g.wine)
			g.rod(body,Vector3(.268*s,1.45,0),Vector3(.331*s,1.115,.08),.066,suit)
			g.rod(body,Vector3(.331*s,1.115,.08),Vector3(.158*s,1.219,.346),.052,g.bronze)
			g.orb(body,Vector3(.158*s,1.219,.346),Vector3.ONE*.068,trim)
		else: g.orb(body,Vector3(s*.046,1.521,.208),Vector3(.053,.036,.029),g.wine)
	var face=g.group(body,Vector3.UP*1.788)
	g.orb(face,Vector3.ZERO,Vector3(.235,.224,.216),g.mat("bbc0bd",.73,.24,.17))
	g.orb(face,Vector3(0,.01,.079),Vector3(.224,.169,.162),g.ebony)
	for s in [-1,1]:
		g.orb(face,Vector3(.218*s,.017,0),Vector3(.036,.081,.072),trim)
		var eye=g.orb(face,Vector3(.084*s,.032,.232),Vector3(.025,.038,.014),g.teal)
		if !lady: eyes.append(eye)
		g.hoop(face,Vector3(.083*s,.032,.24),.068,.006,trim).rotation.x=PI/2
		g.rod(face,Vector3(0,-.091,.213),Vector3(.046*s,-.076,.209),.006,trim)
	g.rod(face,Vector3(-.019,.034,.241),Vector3(.019,.034,.241),.006,trim)
	var hat=g.group(face,Vector3.UP*.182)
	hat.rotation.z=.14 if lady else -.047
	g.cyl(hat,Vector3.ZERO,.338 if lady else .245,.028,suit)
	g.cyl(hat,Vector3.UP*.066,.192,.124,suit,1.05)
	for y in [.027,.122]: g.hoop(hat,Vector3.UP*y,.2,.008,trim)
	g.orb(hat,Vector3(0,.069,.198),Vector3(.042,.042,.013),trim)
	g.label3(hat,Vector3(0,.07,.215),"CR",.032,"412019")
	if lady:
		g.cyl(body,Vector3.UP*.746,.343,.493,suit,.61)
		g.label3(body,Vector3.UP*2.307,"R U B Y",.106,"ffdc8c",6)
	return face

func build_errands(g):
	var r=g.roots.coin
	var plinth=g.group(r,TIN)
	g.zone_obstacle(r,Vector2(TIN.x,TIN.z),Vector2(.5,.52))
	g.cyl(plinth,Vector3.UP*.54,.221,1.08,lacquer)
	g.cyl(plinth,Vector3.UP*1.112,.325,.063,trim)
	reel=g.group(plinth,Vector3.UP*1.367)
	g.cyl(reel,Vector3.ZERO,.223,.116,trim,1,48).rotation.x=PI/2
	for j in 6:
		g.cyl(reel,Vector3(.153*cos(j*TAU/6),.153*sin(j*TAU/6),-.06),.041,.009,g.ebony).rotation.x=PI/2
	g.hoop(reel,Vector3.FORWARD*.062,.203,.009,g.neon).rotation.x=PI/2
	g.label3(reel,Vector3(0,0,-.075),"CR",.088,"261323").rotation.y=PI
	g.label3(reel,Vector3.UP*.356,"GRAND PRIX   •   REEL 3",.079,"ffde8e",5).rotation.y=PI
	g.zone_spot(r,"reel",TIN+Vector3.UP*1.35,"Take the gold reel",2.25)
	r=g.roots.cinema
	drop=g.group(r,SLOT)
	drop.rotation.y=PI
	g.zone_obstacle(r,Vector2(SLOT.x,SLOT.z),Vector2(.98,.61))
	g.box(drop,Vector3.UP*.873,Vector3(1.42,1.74,.61),g.wood)
	g.box(drop,Vector3(0,1.224,.321),Vector3(1.19,.428,.033),trim)
	g.box(drop,Vector3(0,1.221,.349),Vector3(1.075,.262,.035),g.ebony)
	g.box(drop,Vector3(0,1.72,.11),Vector3(1.51,.064,.841),trim)
	g.label3(drop,Vector3(0,1.559,.335),"FILM RETURN",.154,"ffdb93")
	g.zone_spot(r,"return_reel",SLOT+Vector3.UP*1.25,"Return the gold reel",2.35)
	r=g.roots.chronos
	client=g.group(r,GUEST)
	client.rotation.y=-.57
	robot(g,client,true)
	g.zone_obstacle(r,Vector2(GUEST.x,GUEST.z),Vector2(.55,.55))
	g.zone_spot(r,"martini",GUEST+Vector3.UP*1.32,"Give Ruby a martini",2.)
	drink=g.service.glasses[3].duplicate(0)
	client.add_child(drink)
	drink.position=Vector3(-.109,1.157,.374)
	drink.hide()

func limb(n,a,b,r):
	n.position=(a+b)*.5
	n.scale=Vector3(r,a.distance_to(b),r)
	n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func tick(g,t):
	var extend=smoothstep(.0,.89,t)*(1.-smoothstep(1.04,1.52,t))
	head.rotation=Vector3(.07+.241*extend+.026*sin(g.clock*2.),.087*sin(g.clock*1.3),0.)
	for eye in eyes: eye.scale.y=.076*(1.-.91*pow(maxf(0.,cos(g.clock*1.49)),260.))
	letter.visible=t>0. and t<1.53
	var grab=Vector3(-.32,1.217,.138).lerp(Vector3(-.206,1.478,.686),extend)
	grab.y+=.102*sin(PI*extend)
	limb(sleeve,Vector3(-.258,1.47,-.434),Vector3(-.465,1.18,.014+extend*.163),.076)
	limb(forearm,Vector3(-.465,1.18,.014+extend*.163),grab,.062)
	palm.position=grab
	letter.position=grab+Vector3(.187,.036,.048)
	letter.rotation=Vector3(-.31,-.15,.08)
	var take=smoothstep(.93,1.54,t)
	if take>0:
		letter.position=Vector3(-.019,1.514,.734).lerp(Vector3(0,1.633,1.729),take)
		letter.rotation=Vector3(-.31,-.15,.08).lerp(Vector3(-.19,0,0),take)

