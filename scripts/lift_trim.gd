extends RefCounted

static func install(g,p,floor_index):
	var suite=floor_index==2
	g.club.elevator.landings[floor_index]=p
	var gold=g.mat("e9b357",.58,.24,.46)
	var edge=g.mat("ffdf94",.54,.26,.77)
	var green=g.mat("0d2829",.23,.4,.24)
	var light=g.mat("ffd281",.21,.25,.86)
	for s in [-1,1]:
		g.box(p,Vector3(s*1.37,1.31,.23),Vector3(.48,2.62,.14),g.wood)
		g.box(p,Vector3(s*1.155,1.31,.31),Vector3(.05,2.62,.05),gold)
	g.box(p,Vector3(0,2.8,.23),Vector3(3.22,.38,.17),green)
	g.label3(p,Vector3(0,2.8,.33),"—   %02d   —"%(floor_index+1),.19,"ffdb86")
	var call=g.group(p,Vector3(1.49 if suite else 1.91,1.38,.455),"Call button")
	g.box(call,Vector3.ZERO,Vector3(.268,.57,.079),gold)
	g.box(call,Vector3(0,0,.04),Vector3(.237,.54,.015),green)
	for i in 2:
		var y=.119 if i==0 else -.119
		var lit=(i==0 and floor_index<3) or (i==1 and floor_index>0)
		g.cyl(call,Vector3(0,y,.064),.079,.037,edge,1,32).rotation.x=PI/2
		g.cyl(call,Vector3(0,y,.087),.063,.023,light if lit else green,1,32).rotation.x=PI/2
		for s in [-1,1]:
			g.box(call,Vector3(.016*s,y,.101),Vector3(.045,.01,.006),green if lit else edge).rotation.z=s*(-.8 if i==0 else .8)
