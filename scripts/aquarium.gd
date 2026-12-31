extends RefCounted
var fish=[]
var bubbles=[]

func build(g,root,pos):
	var tank=g.group(root,pos,"Reef aquarium")
	tank.rotation.y=PI
	var scene=g.group(tank)
	var teal=g.mat("43cbe8",.05,.21,1.9)
	g.box(scene,Vector3(0,.5,0),Vector3(2.67,1.,.76),g.ebony)
	g.box(scene,Vector3(0,.51,.382),Vector3(2.38,.76,.03),g.wood)
	g.label3(scene,Vector3(0,.52,.403),"R O Y A L E    •    R E E F",.123,"ffda8e")
	g.box(scene,Vector3(0,1.58,-.33),Vector3(2.57,1.18,.075),g.mat("033451",.1,.4,.58))
	var water=StandardMaterial3D.new()
	water.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color=Color("33ccee24")
	water.roughness=.13
	g.box(scene,Vector3(0,1.58,0),Vector3(2.53,1.1,.66),water)
	for s in [-1,1]:
		g.box(scene,Vector3(s*1.285,1.58,0),Vector3(.045,1.19,.698),g.gold)
		g.box(scene,Vector3(0,1.58+s*.58,0),Vector3(2.71,.1,.785),g.gold)
		g.box(scene,Vector3(0,1.58+s*.516,0),Vector3(2.54,.028,.687),teal)
	g.box(scene,Vector3(0,2.268,0),Vector3(2.71,.136,.79),g.ebony)
	g.bulb(scene,Vector3(0,1.93,.14),"38dfff",.95,2.41)
	for i in 68:
		var x=1.18*cos(5.71*i)
		g.orb(scene,Vector3(x,1.062,.207*sin(i*1.32)),Vector3(.092,.036+.033*(i%3),.096),[g.marble,g.bronze,g.silk][i%3])
		if i%3==0:
			var a=Vector3(x,1.075,-.216)
			for j in 5:
				var b=a+Vector3(.054*sin(j+i),.068+.032*sin(i),.013)
				g.rod(scene,a,b,.018,g.mat("169f71",0,.4,.31),.78,6)
				g.orb(scene,b,Vector3(.063,.02,.025),g.mat("5fbb76",0,.4,.27)).rotation.z=sin(j*2.)*.72
				a=b
	for i in 9:
		var f=g.group(tank,Vector3.ZERO,"Angelfish")
		var hue=g.mat(["ff852e","fcd33d","32c6dc","fa4a59"][i%4],.08,.3,.57)
		g.orb(f,Vector3.ZERO,Vector3(.111,.059,.035),hue)
		for s in [-1,1]:
			g.orb(f,Vector3(.064,.017,.026*s),Vector3.ONE*.011,g.ebony)
			g.orb(f,Vector3(-.012,.054*s,0),Vector3(.042,.03,.009),hue).rotation.z=-.76*s
			g.orb(f,Vector3(-.03,.002,.024*s),Vector3(.012,.049,.011),g.silk).rotation.z=-.21
		var tail=g.group(f,Vector3.LEFT*.086)
		for s in [-1,1]:
			g.rod(tail,Vector3.ZERO,Vector3(-.064,.037*s,0),.007,hue,3.1,7)
		f.scale=Vector3.ONE*(.66+.14*(i%4))
		fish.append([f,tail])
	for i in 22: bubbles.append(g.orb(tank,Vector3.ZERO,Vector3.ONE*(.003+.002*(i%4)),teal))
	g.batch(scene)
	tick(0.)

func tick(t):
	for i in fish.size():
		var f=fish[i][0]
		var a=t*(.43+i*.026)+i*2.45
		f.position=Vector3(1.04*sin(a),1.361+.254*(i%3)+.118*sin(a*1.73+i),.049+.162*cos(a))
		f.rotation=Vector3(.1*cos(a),atan2(.162*sin(a),1.04*cos(a)),.145*cos(1.73*a+i))
		fish[i][1].rotation.y=.59*sin(t*11+i)
	for i in bubbles.size():
		bubbles[i].position=Vector3((.72 if i%2 else -.9)+.042*sin(i+t*3),1.17+.911*fmod(i*.119+t*.39,1.),.118)
