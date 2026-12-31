extends RefCounted
# Shared prop geometry and pose curves. All dimensions are in metres.
const LIGHTER=1
const PACK=2
const PIPE=8
const DECK=3
const COIN=4 # Tails uses the next ID, so the final face travels with the animation.
const BEER=8
const Lager=preload("res://scripts/lager.gd")
const DURATION=[0.,3.12,2.37,3.08,2.8,2.8,3.22,3.52,Lager.DURATION]
var beer
var prize
var coin
var palm
var kind=0
var skin=0
# Name, main enamel, secondary finish, trim, emblem, trim ink, cost
const FINISHES=[
	[["Royale","122f34","c2cdd9","ffdc95","♠","16151a",0],
	["Red Queen","89152f","d29b53","ffe1ab","♥","501128",650],
	["Monte Carlo","143b6a","cae4f2","c8fcff","♦","123661",1200],
	["Black Jack","17131e","302438","ffb454","21","ffd88a",2400],
	["Midas","8b4418","ffca61","ffea9a","♛","552522",5000]],
	[["Royale","9c1b2c","f5e6c7","ffd078","♠","611625",0],
	["Riviera","14655e","d7ffe6","e2bd77","♣","194338",300],
	["Velvet","441242","d18b99","ffdfaa","♥","3f1131",550],
	["Starlite","284e91","141936","a4eaff","✦","d0f7ff",1000],
	["Imperial","78311e","281820","ffc670","♛","ffcf84",2000],
	["Sterling","526477","c9d5e1","f4fbff","✦","142235",3000],
	["Black Tie","151622","b8823f","ffd991","♠","271116",5500],
	["Sovereign","944620","e1a245","ffdf85","♛","481c0b",9500],
	["Bent Briar","79331d","131423","ffce72","♣","562913",4000]]
]
var root
var lid
var fire
var glow
var loose
var cards=[]
var grips=[]
var fingers=[]
var local=false
var card_tips=[Vector3.ZERO,Vector3.ZERO]

func setup(g,parent,id,first_person,finish=0):
	skin=finish
	kind=id
	local=first_person
	root=g.group(parent,Vector3.ZERO,["","Flip lighter","Royale cigarettes","Shuffle","Heads","Tails","Hip flask","Golden Six","Royale Lager"][id])
	if kind==BEER:
		beer=Lager.new()
		beer.build(g,self)
		return
	match kind:
		LIGHTER: lighter(g)
		PACK:
			if skin==PIPE: preload("res://scripts/briar.gd").new().setup(g,root)
			elif is_case(): metal_case(g)
			else: pack(g)
		DECK: deck(g)
		4,5: sovereign(g)
		6: flask(g)
		7: prize=preload("res://scripts/marksman.gd").replica(g,root)
	if local and (kind<COIN or kind>=6):
		for i in (2 if id==DECK else 1):
			var grip=g.group(root,Vector3.ZERO,"Grip")
			var palm=g.group(grip)
			var profile={LIGHTER:"lighter",PACK:"case" if is_case() else "packet",DECK:"cards",6:"flask",7:"prize"}[kind]
			var hand=g.rig_hand(palm,profile)
			fingers.append(hand)
			g.shirt_arm(hand,Vector3(.268,-.25,.185))
			if kind==PACK or i==1: palm.scale.x=-1
			if kind==LIGHTER: palm.scale=Vector3(.82,.91,.83)
			grips.append(grip)

func shell(g,p,center,w,h,d,m):
	g.box(p,center,Vector3(w-d,h,d),m)
	for side in [-1,1]:
		g.cyl(p,center+Vector3(side*(w-d)*.5,0,0),d*.5,h,m,1,24)

func lighter(g):
	var style=FINISHES[0][skin]
	var chrome=g.mat(style[2],.71,.21,.275)
	var ivory=g.mat(style[3],.61,.27,.28)
	var body=g.mat(style[1],.28,.28,.115)
	var steel=g.mat("455362",.56,.42,.18)
	shell(g,root,Vector3(0,-.008,0),.048,.05,.018,chrome)
	shell(g,root,Vector3(0,-.008,0),.0484,.045,.0183,body)
	for y in [-.0315,.015]:
		shell(g,root,Vector3(0,y,0),.0485,.0018,.0188,ivory)
	for j in range(-4,5):
		if skin==2 or skin==4:
			g.box(root,Vector3(0,-.008+.00457*j,.00929),Vector3(.03,.00075,.00027),ivory)
		else:
			g.box(root,Vector3(.00345*j,-.008,.00929),Vector3(.00051,.041,.00027),ivory).rotation.z=.24 if skin==1 else 0.
	for radius in [.0123,.011]:
		g.cyl(root,Vector3(-.003,-.008,.00965+(.0003 if radius<.012 else 0.)),radius,.00045,ivory if radius>.012 else body,1,32).rotation.x=PI/2
	g.label3(root,Vector3(-.003,-.007,.01048),style[4],.014 if skin==3 else .0175,style[3],0,false)
	g.rod(root,Vector3(-.023,.017,-.007),Vector3(-.023,.017,.007),.00255,ivory)
	lid=g.group(root,Vector3(-.023,.017,0),"Hinge")
	shell(g,lid,Vector3(.023,.011,0),.048,.021,.018,chrome)
	shell(g,lid,Vector3(.023,.002,0),.0482,.002,.0182,ivory)
	g.label3(lid,Vector3(.023,.011,.00916),["C R","Q","M C","♠","V"][skin],.011,style[5],0,false)
	g.box(root,Vector3(-.005,.0245,0),Vector3(.018,.016,.013),steel)
	for k in 3:
		for j in 3:
			g.cyl(root,Vector3(-.010+.005*k,.02+.0046*j,.00658),.00134,.00025,g.ebony,1,9).rotation.x=PI/2
	g.cyl(root,Vector3(.011,.026,0),.006,.01,steel,1,20).rotation.x=PI/2
	g.cyl(root,Vector3(.011,.026,.005),.0028,.001,chrome,1,12).rotation.x=PI/2
	g.box(root,Vector3(.017,.021,0),Vector3(.008,.003,.012),ivory)
	fire=g.group(root,Vector3(-.005,.032,0),"Flame")
	var yellow=g.mat("ff932c",0,.4,3.45)
	var core=g.mat("fff5bb",0,.4,4.6)
	g.orb(fire,Vector3(0,.008,0),Vector3(.0057,.009,.0056),yellow)
	g.rod(fire,Vector3(0,.01,0),Vector3(.003,.031,0),.00555,yellow,.012)
	g.orb(fire,Vector3(0,.006,.0022),Vector3(.0038,.0068,.004),core)
	g.rod(fire,Vector3(0,.008,.003),Vector3(.001,.021,.0025),.00358,core,.015)
	if local: glow=g.bulb(fire,Vector3(0,.011,.01),"ff8e35",.007,.196)

func pack(g):
	var style=FINISHES[1][skin]
	var red=g.mat(style[1],.14,.41,.19)
	var cream=g.mat(style[2],.03,.58,.24)
	var brass=g.mat(style[3],.37,.32,.26)
	g.box(root,Vector3(0,-.012,0),Vector3(.064,.074,.025),cream)
	g.box(root,Vector3(0,.009,0),Vector3(.0644,.031,.0253),red)
	for y in [.021,.018,-.007,-.044]:
		g.box(root,Vector3(0,y,.01282),Vector3(.0646,.00126,.00034),brass)
	g.label3(root,Vector3(.008,.007,.013),style[0],.0121 if skin==0 else .0102,"fff4ce")
	g.label3(root,Vector3(0,-.019,.01275),["S P E C I A L","M E N T H O L","R O S É","N O I R","G O L D"][skin],.006,style[5])
	g.label3(root,Vector3(0,-.033,.01275),"2 0   •   F I L T E R",.0045,style[5])
	g.box(root,Vector3(0,.029,0),Vector3(.061,.009,.0238),brass)
	lid=g.group(root,Vector3(0,.026,-.0126),"Flip top")
	g.box(lid,Vector3(0,.011,.01255),Vector3(.064,.022,.0254),red)
	g.box(lid,Vector3(0,.0016,.01255),Vector3(.0643,.0019,.0259),brass)
	g.label3(lid,Vector3(0,.013,.0254),style[4],.014,style[3],0,false)
	var paper=g.mat('fff4df',.03,.58,.24)
	for i in 7:
		for j in [-1,1]:
			var filter=g.group(root,Vector3((i-3)*.0083,.036,j*.0048))
			g.cyl(filter,Vector3.UP*.004,.00385,.009,paper,1,12)
			g.cyl(filter,Vector3.UP*.006,.00392,.00092,brass,1,12)
			if i==5 and j==1:
				loose=filter
				g.cyl(loose,Vector3.DOWN*.031,.00384,.062,paper,1,12)

func is_case():
	return kind==PACK and skin>=5 and skin<PIPE

func metal_case(g):
	var style=FINISHES[1][skin]
	var steel=g.mat(style[2],.79,.23,.33)
	var edge=g.mat(style[3],.62,.24,.41)
	var enamel=g.mat(style[1],.43,.22,.28)
	var lining=g.mat(style[5],.08,.72,.12)
	# Eight vertical channels with a sprung end slot and a five-part hinge.
	shell(g,root,Vector3(0,0,-.007),.083,.105,.005,steel)
	g.box(root,Vector3(0,0,-.0043),Vector3(.079,.1,.001),lining)
	for s in [-1.,1.]:
		g.box(root,Vector3(0,s*.051,0),Vector3(.081,.003,.011),steel)
		g.box(root,Vector3(s*.04,0,0),Vector3(.0028,.102,.011),steel)
		g.box(root,Vector3(0,s*.05,.0055),Vector3(.08,.001,.0005),edge)
	for k in 5:
		g.cyl(root,Vector3(-.041,(k-2)*.019,.006),.0025,.0187,edge if k%2 else steel)
	g.box(root,Vector3(.042,0,.005),Vector3(.004,.019,.006),edge)
	var paper=g.mat("fff8e9",.02,.64,.4)
	for j in 8:
		var stick=g.group(root,Vector3((j-3.5)*.00952,.029,.0008))
		g.cyl(stick,Vector3(0,-.039,0),.00434,.067,paper,1.,16)
		g.cyl(stick,Vector3(0,.006,0),.00436,.023,g.mat("f4d8ab",.12,.64,.31),1.,16)
		for y in [-.005,-.002]: g.cyl(stick,Vector3.UP*y,.00442,.001,g.gold)
		if j==7: loose=stick
	g.box(root,Vector3(-.005,-.015,.0056),Vector3(.068,.008,.0009),steel)
	g.box(root,Vector3(-.005,-.015,.0061),Vector3(.068,.005,.0003),edge)
	lid=g.group(root,Vector3(-.041,0,.007),"Case hinge")
	var cover=g.group(lid,Vector3(.041,0,.0019))
	shell(g,cover,Vector3.ZERO,.083,.105,.0036,steel)
	for face in [-1.,1.]:
		var panel=g.group(cover,Vector3(0,0,.00191*face))
		if face<0: panel.rotation.y=PI
		g.box(panel,Vector3.ZERO,Vector3(.075,.097,.0003),enamel if face>0 else lining)
		for s in [-1,1]:
			g.box(panel,Vector3(.035*s,0,.00025),Vector3(.0007,.092,.0003),edge)
			g.box(panel,Vector3(0,.046*s,.00025),Vector3(.071,.0007,.0003),edge)
		if face<0:
			g.label3(panel,Vector3(0,.029,.0006),"R O Y A L E",.0078,style[3])
			g.label3(panel,Vector3(0,-.029,.0006),"L A S   V E G A S",.0054,style[3])
		elif skin==5:
			for k in 48:
				var a=k*TAU/48.
				var v=Vector3(sin(a),cos(a),0)
				var r=minf(.033/maxf(.001,absf(v.x)),.044/maxf(.001,absf(v.y)))
				g.rod(panel,v*.016+Vector3.BACK*.00024,v*r+Vector3.BACK*.00024,.00034,edge,1.,6)
		elif skin==6:
			for s in [-1.,1.]:
				for j in range(-5,6):
					g.box(panel,Vector3(j*.005,s*(.024+abs(j)*.002),.00026),Vector3(.0014,.019-abs(j)*.002,.0003),edge)
		else:
			for k in range(-6,7):
				for s in [-1.,1.]:
					var a=Vector3(maxf(-.032,k*.01-.042),0,.0003)
					var b=Vector3(minf(.032,k*.01+.042),0,.0003)
					a.y=(a.x-k*.01)*s
					b.y=(b.x-k*.01)*s
					g.rod(panel,a,b,.00032,steel,1.,6)
		for j in 3:
			g.cyl(panel,Vector3(0,0,.00054+.00023*j),[.0195,.0183,.0169][j],.00024,[edge,enamel,steel][j],1,48).rotation.x=PI/2
		g.label3(panel,Vector3(0,0,.0013),style[4],.022,style[5],0,false)
		g.batch(panel)
	g.batch(cover)

func open_case(amount):
	lid.rotation.y=-2.96*amount

func pickup_point():
	return loose.position if is_case() else Vector3(.017,.085,.004)

func deck(g):
	var stock=g.mat("fff3dd",0,.61,.23)
	var print_mat=g.tex("card52",1,1,.37)
	for i in 52:
		var card=g.group(root,Vector3.ZERO,"Playing card")
		g.box(card,Vector3.ZERO,Vector3(.087,.061,.00039),stock)
		var back=g.sheet(card,Vector3(0,0,.000213),.061,.087,print_mat,true)
		back.quaternion=Quaternion(Vector3.BACK,PI/2)*Quaternion(Vector3.RIGHT,PI/2)
		if i<2:
			var face=g.sheet(card,Vector3(0,0,-.00022),.061,.087,g.tex("card%02d"%(12+i*14),1,1,.25),true)
			face.quaternion=Quaternion(Vector3.BACK,PI/2)*Quaternion(Vector3.RIGHT,-PI/2)
		cards.append(card)

func spread(t):
	return smoothstep(.13,.285,t)*(1.-smoothstep(.575,.792,t))

func pose(t):
	var up=smoothstep(.0,.19,t)*(1.-smoothstep(.823,1.,t))
	match kind:
		LIGHTER:
			lid.rotation.z=2.68*(smoothstep(.18,.264,t)-smoothstep(.721,.79,t))
			var size=smoothstep(.27,.32,t)*(1.-smoothstep(.69,.746,t))
			fire.visible=size>.005
			fire.scale=Vector3(1,maxf(.001,size*(.95+.095*sin(t*145)+.048*cos(73*t))),1)
			fire.rotation.z=.115*sin(t*63)+.08*cos(t*37)
			if glow: glow.light_energy=size*.0075
		PACK:
			if is_case():
				open_case(smoothstep(.17,.359,t)-smoothstep(.741,.891,t))
				var pop=smoothstep(.373,.486,t)
				var draw=smoothstep(.516,.657,t)
				loose.position=Vector3(.03332+.012*draw,.029+.018*pop+.038*draw,.0008+.011*pop+.022*draw)
				loose.rotation.z=-.15*draw
				loose.visible=t<.62
				return up
			lid.rotation.x=-2.05*(smoothstep(.17,.29,t)-smoothstep(.74,.848,t))
			loose.position.y=.036+.023*smoothstep(.345,.402,t)+.027*smoothstep(.482,.546,t)
			loose.rotation.z=-.19*smoothstep(.47,.65,t)
			loose.visible=t<.62
		DECK:
			var split=spread(t)
			# Slide the two halves clear before aligning their centres. Both
			# hands stay on the outer faces until the other packet has passed.
			var open=smoothstep(.275,.358,t)
			var snap=smoothstep(.269,.356,t)-smoothstep(.37,.646,t)
			var bow=sin(smoothstep(.638,.78,t)*PI)
			var offset=split*(.048-.014*smoothstep(.355,.63,t))
			var align=1.-smoothstep(.254,.307,t)
			for j in 2:
				var side=1-2*j
				var rotation_frame=Basis.from_euler(Vector3(.06*bow,side*.204*snap,side*.061*split))
				var center=Vector3(side*offset,.004*split,.015*snap+.006*bow)
				var packet_shift=side*.00598*align
				card_tips[j]=center+rotation_frame*Vector3(side*.034,0,packet_shift)
				if local:
					# The thumb clears the edge sooner than the longer fingers.
					var half=(smoothstep(.281,.406,split) if j==0 else smoothstep(.181,.289,split))*(1.-open)
					grips[j].transform=Transform3D(rotation_frame,center+rotation_frame.z*packet_shift*half)
					fingers[j].cards(half)
				for k in 26:
					var i=2*k+j
					var card=cards[i]
					var f=float(i)/51
					# Riffle about the pads holding the outer ends. Only the
					# inner ends spring free, then alternate into the full deck.
					var release=smoothstep(.333+f*.219,.421+f*.219,t)
					var pitch=side*.145*(open-release)
					var hinge=Vector3(side*(.018+.011*f),0,0)
					var twist=Basis(Vector3.UP,pitch)
					var depth=lerpf(.00046*(k-12.5),.00046*(i-25.5),open)+packet_shift
					var origin=Vector3(0,0,depth)+hinge-twist*hinge
					card.transform=Transform3D(rotation_frame*twist,center+rotation_frame*origin)
		7:
			# Two fast forward turns, a checked catch and a single reverse.
			var spin=-2.*TAU*smoothstep(.191,.519,t)+TAU*smoothstep(.59,.803,t)
			var flourish=trick(t)
			var twist=.27*flourish.y-.26*flourish.z
			prize.rotation=Vector3(.14*flourish.x,-.22*flourish.x,spin+twist)
			prize.position=Vector3(.004,.038,-.026*flourish.x)-prize.basis*Vector3(-.004,.014,0)
			if local:
				grips[0].rotation.z=-.10*flourish.x
		6:
			lid.rotation.z=1.98*(smoothstep(.18,.30,t)-smoothstep(.72,.815,t))
		4,5:
			var u=smoothstep(0.,1.,clampf((t-.215)/.426,0.,1.))
			var flight=clampf((t-.215)/.426,0.,1.)
			var toss=sin(PI*smoothstep(.145,.285,t))
			var impact=sin(PI*smoothstep(.637,.755,t))
			var h=.145*4.*flight*(1.-flight)
			var bounce=.013*sin(PI*smoothstep(.642,.73,t))
			var pos=Vector3(.012*sin(PI*u),.006+h+bounce+.022*toss-.013*impact,-.009-.028*sin(PI*u))
			coin.position=pos
			coin.rotation=Vector3(PI*(10+int(kind==5))*flight,.12*sin(PI*u),.138*sin(PI*u*4.))
			if local:
				palm.position.y=.022*toss-.013*impact
				palm.rotation.x=-.2*toss+.08*impact
	return up

func articulate(t,up):
	var hand=fingers[0]
	match kind:
		LIGHTER:
			hand.grasp(-.095*(1.-up),0.)
			if t<.41: hand.strike_wheel(t)
			else:
				var shut=sin(PI*smoothstep(.676,.813,t))
				hand.thumb(-.055*shut,-.09*shut)
		PACK:
			var knock=sin(PI*smoothstep(.285,.402,t))+sin(PI*smoothstep(.432,.546,t))
			hand.grasp(-.028*(1.-up)+.009*knock,-.065*knock)
		DECK:
			for side in 2:
				var spring=sin(PI*smoothstep(.321,.591,t))
				var ripple=sin(92.*t+side*PI)*spring
				fingers[side].grasp(-.006*spread(t),-.01*spring)
				fingers[side].thumb(-.011*spring,.009*spring+.005*ripple)
				fingers[side].finger(0,-.017*spring+.008*ripple)
		4,5:
			var toss=sin(PI*smoothstep(.145,.285,t))
			var land=sin(PI*smoothstep(.637,.755,t))
			hand.grasp(-.29*toss+.24*land,-.35*toss+.13*land,.065*toss)
			hand.finger(0,-.35*toss+.17*land,.13*toss)
		6:
			var unscrew=sin(PI*smoothstep(.18,.30,t))
			var sip=swig(t)
			hand.grasp(-.03*(1.-up)+.012*sip,0.)
			hand.thumb(-.069*unscrew,.053*unscrew+.018*sip)
		7:
			var f=trick(t)
			# Keep the index finger at the pivot while the others curl away.
			hand.finger(0,-.075*f.x)
			for n in range(1,4):
				hand.finger(n,(-.48-.051*n)*f.x-.05*f.z,.032*(2-n)*f.x)
			hand.thumb(-.27*f.x,.24*f.x)
			grips[0].position=prize.transform*Vector3(-.004,.014,0)-grips[0].basis*hand.pad(0)

func first_person(g,t):
	if kind==BEER:
		beer.first_person(g,self,t*Lager.DURATION)
		return
	var up=pose(t)
	articulate(t,up)
	var depth=(.143 if kind==DECK else .118)/tan(deg_to_rad(g.cam.fov*.5))
	var idle=Vector3(.004*sin(9*t),.002*sin(18*t),-depth)
	match kind:
		7:
			var f=trick(t)
			var dip=1.-up
			var high=sin(PI*smoothstep(.569,.823,t))
			root.position=Vector3(.08+.21*dip-.086*f.x+.032*high,-.06-.36*dip+.048*f.x-.019*f.z,-(.206+.042*f.x)/tan(deg_to_rad(g.cam.fov*.5)))
			root.rotation=Vector3(-.1+.22*f.y,.24-.43*f.x+.26*high,1.12*dip+.46*f.y-.36*f.z-.056)
		6:
			var tilt=swig(t)
			root.rotation=Vector3(-.16+tilt*1.84,-.24*(1.-tilt),.086-.14*tilt)
			var drinking=Vector3(.003,-.042,-.063)-root.basis*Vector3(0,.074,.009)
			root.position=(idle+Vector3(.036+.116*(1.-up),-.019-.27*(1.-up),-.044)).lerp(drinking,tilt)
		4,5:
			root.position=Vector3(.108*(1.-up),-.062-.31*(1.-up)+.04*smoothstep(.716,.814,t),-.14/tan(deg_to_rad(g.cam.fov*.5)))
			root.rotation=Vector3(.57+.29*smoothstep(.68,.814,t),-.08,-.061)
		LIGHTER:
			var flip=sin(PI*smoothstep(.135,.296,t))-sin(PI*smoothstep(.675,.832,t))
			root.position=idle+Vector3(.026+.109*(1.-up),-.013-.254*(1.-up)+.016*flip,0)
			root.rotation=Vector3(-.16+.31*flip,-.22-.24*flip,.083-.39*flip)
		PACK:
			if is_case():
				var opened=smoothstep(.17,.36,t)-smoothstep(.74,.89,t)
				root.position=idle+Vector3(-.014-.12*(1.-up)-.021*smoothstep(.61,.86,t),-.027-.28*(1.-up),-.028)
				root.rotation=Vector3(-.19-.09*opened,.19-.33*opened,-.065+.085*opened)
				grips[0].position=Vector3(0,0,0)
				return
			var knock=sin(PI*smoothstep(.285,.402,t))+sin(PI*smoothstep(.432,.546,t))
			root.position=idle+Vector3(-.045-.084*(1.-up),-.03-.28*(1.-up)+.023*knock,0)
			root.rotation=Vector3(-.29,.17,-.095-.16*knock)
		DECK:
			root.position=idle+Vector3(0,-.011-.31*(1.-up),-.022*spread(t))
			root.rotation=Vector3(-.73+.13*sin(t*PI*3),.04,.04*sin(t*TAU))

func trick(t):
	var release=smoothstep(.187,.265,t)-smoothstep(.451,.526,t)+smoothstep(.589,.662,t)-smoothstep(.743,.806,t)
	var wind=sin(PI*smoothstep(.131,.229,t))-sin(PI*smoothstep(.531,.638,t))
	var stop=sin(PI*smoothstep(.497,.556,t))-sin(PI*smoothstep(.774,.86,t))
	return Vector3(release,wind,stop)

func swig(t):
	return smoothstep(.31,.492,t)*(1.-smoothstep(.588,.719,t))

func flask(g):
	var brass=g.mat("eab369",.58,.21,.22)
	var chrome=g.mat("c4dbd8",.56,.25,.24)
	var hide=g.mat("663429",.02,.59)
	shell(g,root,Vector3.ZERO,.083,.111,.031,chrome)
	shell(g,root,Vector3.ZERO,.085,.088,.033,hide)
	for s in [-1,1]:
		shell(g,root,Vector3.UP*.044*s,.086,.003,.034,brass)
		for j in 11: g.box(root,Vector3((j-5)*.005,.039*s,.0167),Vector3(.0025,.0007,.0004),brass)
	g.cyl(root,Vector3.UP*.063,.011,.018,brass)
	g.cyl(root,Vector3.UP*.073,.009,.003,g.ebony)
	g.hoop(root,Vector3.UP*.073,.0105,.0018,chrome)
	g.hoop(root,Vector3(0,.008,.017),.021,.001,brass).rotation.x=PI/2
	g.label3(root,Vector3(0,.008,.018),"CR",.016,"ffdc9d")
	g.label3(root,Vector3(0,-.023,.018),"R O Y A L E",.007,"ffdc9d")
	lid=g.group(root,Vector3(-.022,.06,0))
	g.rod(lid,Vector3.ZERO,Vector3(.022,.014,0),.0025,chrome)
	g.cyl(lid,Vector3(.022,.013,0),.013,.016,brass)
	for i in 4: g.hoop(lid,Vector3(.022,.009+i*.0025,0),.013,.0006,chrome)
	g.rod(root,Vector3(-.022,.05,0),Vector3(-.022,.061,0),.003,chrome)

func sovereign(g):
	# Use the actual table sovereign, including its two minted faces and milled rim.
	coin=g.oracle.coin.duplicate(0)
	root.add_child(coin)
	coin.transform=Transform3D.IDENTITY.scaled(Vector3.ONE*(.024/.292))
	if local:
		palm=g.group(root)
		var hand=g.rig_hand(palm,"coin")
		fingers.append(hand)
		g.shirt_arm(hand,Vector3(.26,-.20,.22))
