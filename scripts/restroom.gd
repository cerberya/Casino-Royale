extends RefCounted
var china
var jade
var pool
var shadow

func build(g,r):
	g.zone_bounds(r,Vector2(4.18,3.52))
	china=g.mat("fffbec",.13,.22,.105)
	jade=g.mat("114342",.22,.22,.078)
	pool=g.mat("6bb4ac",.27,.15,.173)
	shadow=g.mat("8c8d80",.19,.38)
	var ink=g.mat("23212d",.25,.205)
	var stone=g.mat("e2c8ad",.11,.26,.08)
	g.box(r,Vector3(0,-.06,0),Vector3(9,.108,8),g.ebony)
	for x in 18:
		for z in 16:
			var at=Vector3((x-8.5)*.5,0,(z-7.5)*.5)
			g.box(r,at,Vector3(.496,.009,.496),stone if (x+z)%2 else ink)
			if x>0 and z>0: g.box(r,at-Vector3(.25,-.006,.25),Vector3(.083,.006,.083),g.gold).rotation.y=.785
	g.box(r,Vector3(0,3.71,0),Vector3(9,.2,8),g.mat("684739"))
	for i in 4:
		var wall=g.group(r)
		wall.rotation.y=i*PI*.5
		var width=8 if i%2 else 9
		var d=-4.5 if i%2 else -4.
		g.box(wall,Vector3(0,1.8,d-.068),Vector3(width,3.6,.135),g.marble)
		for j in width*4:
			g.box(wall,Vector3((j+.5)*.25-width*.5,.879,d+.011),Vector3(.246,1.742,.035),jade)
		for y in [.16,.819,1.586,1.742,3.38,3.56]:
			g.box(wall,Vector3(0,y,d+.042),Vector3(width,.052,.075),g.gold if y!=3.56 else g.neon)
		g.sheet(wall,Vector3(0,1.664,d+.045),width,.114,g.tex("greek",width,1,.35),true)
	for z in [-1.98,1.93]:
		for spec in [[3.577,1.156,.067,g.wood],[3.524,1.11,.064,g.gold],[3.473,.996,.06,g.opal],[3.405,.833,.125,g.gold],[3.36,.8,.042,g.opal]]:
			g.cyl(r,Vector3(0,spec[0],z),spec[1],spec[2],spec[3],1,52)
		for j in 24:
			var a=j*TAU/24
			g.orb(r,Vector3(.91*cos(a),3.4,z+.91*sin(a)),Vector3(.045,.106,.045),g.silk)
		g.bulb(r,Vector3(0,3.06,z),"ffe4c2",2.95,6.74)
	for i in range(-2,3):
		var x=i*1.32
		if abs(i)==2:
			for k in 6:
				g.box(r,Vector3(x+(k-2.5)*.096,2.39,-3.922),Vector3(.039,.71,.119),g.gold)
			g.orb(r,Vector3(x,2.39,-3.761),Vector3(.17,.263,.181),g.opal)
			g.bulb(r,Vector3(x,2.36,-3.37),"ffca89",.98,3.61)
		else:
			urinal(g,g.group(r,Vector3(x,0,-3.89)))
			g.zone_obstacle(r,Vector2(x,-3.82),Vector2(.499,.621))
	for x in [-1.98,-.66,.66,1.98]:
		g.box(r,Vector3(x,1.043,-3.534),Vector3(.083,1.763,.858),g.marble)
		g.box(r,Vector3(x,1.043,-3.105),Vector3(.089,1.766,.054),g.gold)
		g.zone_obstacle(r,Vector2(x,-3.53),Vector2(.24,.634))
	g.label3(r,Vector3(0,2.664,-3.888),"R O Y A L E",.315,"684022")
	g.label3(r,Vector3(0,2.301,-3.888),"L A S   V E G A S     •     1 9 6 6",.109,"70412c")
	for j in range(-1,2):
		var unit=g.group(r,Vector3(-4.39,0,j*1.59))
		unit.rotation.y=PI*.5
		vanity(g,unit)
		var p=g.group(r,Vector3(4.29,0,j*1.88))
		p.rotation.y=-PI*.5
		stall(g,p)
		g.zone_obstacle(r,Vector2(4.017,j*1.88),Vector2(.69,.54))
	g.zone_obstacle(r,Vector2(-4.12,0),Vector2(.675,2.6))
	for z in [-2.82,-.94,.94,2.82]:
		g.box(r,Vector3(3.384,1.18,z),Vector3(2.23,2.104,.091),g.wood)
		g.box(r,Vector3(2.26,1.123,z),Vector3(.093,2.239,.123),g.gold)
		g.box(r,Vector3(3.38,2.237,z),Vector3(2.326,.046,.116),g.gold)
		g.zone_obstacle(r,Vector2(3.368,z),Vector2(1.335,.252))
	var exit=g.group(r,Vector3(0,0,3.89))
	exit.rotation.y=PI
	g.box(exit,Vector3(0,1.405,0),Vector3(2.27,2.81,.12),g.gold)
	for x in [-.536,.536]:
		g.box(exit,Vector3(x,1.374,.083),Vector3(1.061,2.729,.093),g.wood)
		g.box(exit,Vector3(x,1.375,.142),Vector3(.892,2.455,.033),jade)
		g.cyl(exit,Vector3(x*.434,1.18,.237),.037,.623,g.gold)
	g.box(exit,Vector3(0,3.034,.011),Vector3(2.25,.407,.166),g.ebony)
	g.label3(exit,Vector3(0,3.037,.111),"F O Y E R",.25,"ffdb93")
	g.zone_spot(r,"foyer",Vector3(0,1.5,3.668),"Return to foyer",2.85)
	g.batch(r)

func urinal(g,p):
	g.box(p,Vector3(0,.927,.044),Vector3(.559,.834,.196),china)
	g.orb(p,Vector3(0,.957,.143),Vector3(.237,.361,.024),shadow)
	g.orb(p,Vector3(0,.96,.156),Vector3(.213,.324,.022),g.mat("d7d7c9",.11,.266,.1))
	for x in [-.248,.248]:
		g.orb(p,Vector3(x,.962,.171),Vector3(.047,.411,.094),china)
	g.orb(p,Vector3(0,.515,.198),Vector3(.294,.142,.256),china)
	g.hoop(p,Vector3(0,.653,.212),.251,.038,china).scale.z=.9
	g.cyl(p,Vector3(0,.659,.218),.218,.02,pool).scale.z*=.82
	g.cyl(p,Vector3(0,.675,.224),.057,.013,g.bronze)
	g.cyl(p,Vector3(0,1.426,.072),.031,.216,g.gold)
	g.box(p,Vector3(0,1.519,.073),Vector3(.142,.124,.136),g.gold)
	g.orb(p,Vector3(0,1.519,.145),Vector3(.033,.033,.013),g.ebony)

func vanity(g,p):
	g.box(p,Vector3(0,.454,.317),Vector3(1.59,.858,.587),g.wood)
	g.box(p,Vector3(0,.846,.364),Vector3(1.593,.104,.777),g.marble)
	g.box(p,Vector3(0,.788,.681),Vector3(1.59,.036,.093),g.gold)
	g.cyl(p,Vector3(0,.941,.38),.173,.131,china,1.785)
	g.hoop(p,Vector3(0,1.005,.38),.294,.024,china)
	g.cyl(p,Vector3(0,1.009,.38),.27,.008,shadow)
	g.cyl(p,Vector3(0,1.015,.38),.245,.009,pool)
	g.cyl(p,Vector3(0,1.022,.38),.051,.007,g.gold)
	g.cyl(p,Vector3(0,1.046,.074),.025,.316,g.gold)
	g.rod(p,Vector3(0,1.189,.074),Vector3(0,1.189,.251),.026,g.gold)
	for x in [-.135,.135]: g.cyl(p,Vector3(x,.937,.078),.043,.121,g.gold)
	for s in [-1,1]:
		g.cyl(p,Vector3(s*.711,1.96,.074),.037,.993,g.opal)
		for y in [1.444,2.467]: g.cyl(p,Vector3(s*.711,y,.074),.055,.085,g.gold)
	for spec in [[.622,.017,g.gold],[.57,.043,g.mat("789499",.49,.163,.15)]]:
		g.cyl(p,Vector3(0,1.99,spec[1]+.07),spec[0],.036,spec[2],1,48).rotation.x=PI/2
	for j in 3: g.box(p,Vector3(.545,.927+j*.063,.365),Vector3(.321,.06,.366),china)
	g.cyl(p,Vector3(-.525,1.012,.322),.077,.219,jade)
	g.cyl(p,Vector3(-.525,1.156,.322),.031,.09,g.gold)
	g.bulb(p,Vector3(0,2.212,.82),"fff1cc",1.36,3.79)

func stall(g,p):
	g.box(p,Vector3(0,.77,.134),Vector3(.612,.54,.267),china)
	g.cyl(p,Vector3(.194,1.053,.136),.041,.034,g.gold)
	g.cyl(p,Vector3(0,.225,.49),.175,.42,china,1.48)
	g.orb(p,Vector3(0,.339,.49),Vector3(.321,.143,.39),china)
	g.hoop(p,Vector3(0,.49,.517),.277,.052,g.ebony).scale.z=1.213
	g.cyl(p,Vector3(0,.491,.509),.225,.023,pool).scale.z*=1.2
	g.cyl(p,Vector3(0,.767,.305),.291,.051,china).rotation.x=PI*.5
	g.cyl(p,Vector3(.782,.813,.864),.089,.198,china).rotation.x=PI*.5
