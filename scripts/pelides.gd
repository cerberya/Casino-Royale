extends RefCounted
const Palace=preload("res://scripts/foyer.gd")
const EMPEROR=preload("res://art/foyer_caesar.obj")
var putt=preload("res://scripts/putting.gd").new()
var fire=preload("res://scripts/roof_fire.gd").new()
var mixer=preload("res://scripts/hospitality.gd").new()
var bar
var rng=RandomNumberGenerator.new()
var chairs=[]
var tables=[]
var drops=[]
var spray=[]
var emerald
var brass
var bulb
var velvet

func build(g,root):
	rng.seed=196607
	g.zone_bounds(root,Vector2(13.24,10.78))
	emerald=g.mat("0c3937",.21,.47,.13)
	brass=g.mat("d69a42",.54,.31,.32)
	bulb=g.mat("ffdd95",.02,.34,2.1)
	velvet=g.mat("9b3244",.05,.61,.127)
	var deck=g.group(root,Vector3.ZERO,"Travertine and walnut terrace")
	skyline(g,root)
	g.sheet(deck,Vector3.ZERO,27.6,22.6,g.tex("stone",13.8,11.3,.084))
	g.sheet(deck,Vector3(0,.006,-1.1),11.51,11.51,g.tex("foyer_floor",1,1,.14))
	for r in [1.62,1.71,4.92,5.01,5.64]:
		g.hoop(deck,Vector3(0,.009,-1.1),r,.019,brass)
	for s in [-1,1]:
		for dir in 2:
			var fence=g.group(deck)
			fence.rotation.y=(PI if s==1 else 0.)+PI*.5*dir
			var half=13.72 if !dir else 11.2
			var z=-11.2 if !dir else -13.72
			var gap=1.6 if !dir and s==1 else 0.
			for end in [-1,1]:
				g.box(fence,Vector3(end*(half+gap)/2,.173,z),Vector3(half-gap,.354,.21),g.marble)
			for y in [.36,.46,1.06,1.12]:
				for end in [-1,1]: g.box(fence,Vector3(end*(half+gap)/2,y,z),Vector3(half-gap,.047,.104),brass if y!=.36 else g.neon)
			for i in 81:
				var x=(i-40)*half/40.
				if absf(x)<gap: continue
				g.box(fence,Vector3(x,.69,z),Vector3(.039,.84,.039),g.ebony)
				if i%10==0:
					g.box(fence,Vector3(x,.74,z),Vector3(.178,.88,.168),emerald)
					g.box(fence,Vector3(x,1.177,z),Vector3.ONE*.185,brass)
					g.orb(fence,Vector3(x,1.35,z),Vector3.ONE*.121,bulb)
		g.box(deck,Vector3(s*2.39,.012,8.46),Vector3(.028,.018,5.3),brass)
		sofa(g,root,deck,Vector2(3.89*s,-1.1),-s*PI/2)
		easy_chair(g,root,deck,Vector2(2.64*s,1.98),-s*2.43)
		easy_chair(g,root,deck,Vector2(2.68*s,-4.08),-s*.71)
		statue(g,root,deck,Vector2(4.21*s,-8.13),-s*.58)
		statue(g,root,deck,Vector2(3.81*s,6.92),-s*1.05)
		for z in [-8.92,5.51]:
			Palace.new().palm(g,root,Vector2(s*5.48,z))
		for z in [-8.57,5.91]:
			var start=Vector3(s*5.33,4.74,z)
			g.cyl(deck,Vector3(start.x,2.35,z),.052,4.7,brass)
			g.orb(deck,start,Vector3.ONE*.109,bulb)
			g.zone_obstacle(root,Vector2(start.x,z),Vector2.ONE*.31)
		garland(g,deck,Vector3(5.33*s,4.73,5.91),Vector3(5.33*s,4.73,-8.57),1.09)
		garland(g,deck,Vector3(5.33*s,4.73,-8.57),Vector3(0,5.64,-10.37),.65)
		garland(g,deck,Vector3(5.33*s,4.73,5.91),Vector3(0,4.11,10.39),.36)
		g.bulb(deck,Vector3(4.4*s,3.42,2.41),"ffd1a1",2.42,7.63)
	var lift=g.group(deck,Vector3(0,0,10.93),"Rooftop elevator")
	lift.rotation.y=PI
	g.box(lift,Vector3(0,3.35,-.14),Vector3(4.67,1.49,.56),emerald)
	for s in [-1,1]: g.box(lift,Vector3(1.7325*s,1.3,-.14),Vector3(1.205,2.6,.56),emerald)
	Palace.new().portal(g,lift,0,"suite","ELEVATOR",3)
	g.zone_obstacle(root,Vector2(0,10.71),Vector2(2.56,.72))
	g.zone_spot(root,"lift",Vector3(0,1.56,10.43),"Call the elevator",2.94)
	marquee(g,deck)
	garden(g,root,deck)
	build_bar(g,root)
	g.batch(deck)
	fire.build(g,root)
	putt.build(g,root)
	g.bulb(root,Vector3(8.63,4.12,-.71),"b2daff",3.8,9.)

func skyline(g,r):
	var sky=g.group(r,Vector3.ZERO,"The Strip • midnight")
	var night=g.hospitality._sky_mat(0,preload("res://art/hotel_night.png"))
	g.orb(sky,Vector3.ZERO,Vector3.ONE*44,night).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.sheet(sky,Vector3.DOWN*17.,58.,58.,g.hospitality._sky_mat(2,preload("res://art/hotel_night.png")))
	var fronts=[]
	for tint in [Vector3(1.4,.89,.51),Vector3(.46,1.09,1.65),Vector3(1.13,.56,1.28)]:
		fronts.append(g.hospitality._sky_mat(1,preload("res://art/hotel_windows.png"),tint))
	for j in 54:
		var a=TAU*j/54.
		var rad=rng.randf_range(19.9,23.3) if j%2 else rng.randf_range(28.,33.)
		var height=rng.randf_range(-6.,2.75) if j%2 else rng.randf_range(1.7,8.3)
		if cos(a)>.94: height=minf(height,2.1)
		var tower=g.group(sky,Vector3(rad*sin(a),height,-rad*cos(a)))
		var w=rng.randf_range(2.55,4.12)
		var h=height+17.
		var color=[g.neon,g.teal,g.ruby][j%3]
		g.box(tower,Vector3.DOWN*h*.5,Vector3(w,h,w*.84),fronts[j%3]).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.box(tower,Vector3.ZERO,Vector3(w+.04,.11,w*.84+.04),color)
		g.box(tower,Vector3.UP*.31,Vector3(w*.66,.55,w*.67),g.ebony)
		if j%3==1:
			g.cyl(tower,Vector3.UP*1.55,.043,2.2,g.gold)
			g.orb(tower,Vector3.UP*2.67,Vector3.ONE*.098,g.ruby)
	g.batch(sky)

func garland(g,r,a,b,dip):
	var count=ceili(a.distance_to(b)*1.85)
	var prev=a
	for j in range(1,count+1):
		var u=float(j)/count
		var p=a.lerp(b,u)-Vector3.UP*(4.*dip*u*(1.-u))
		g.rod(r,prev,p,.014,g.ebony)
		g.cyl(r,p-Vector3.UP*.048,.028,.091,brass)
		g.orb(r,p-Vector3.UP*.135,Vector3.ONE*.062,bulb)
		prev=p

func marquee(g,r):
	var sign=g.group(r,Vector3(0,.38,-10.42),"PELIDES")
	for s in [-1,1]:
		for x in [2.88,3.02]:
			g.cyl(sign,Vector3(s*x,1.67,0),.049,4.1,brass)
		g.starburst(sign,Vector3(s*2.71,3.46,.16)).scale=Vector3.ONE*.59
	g.box(sign,Vector3(0,3.34,0),Vector3(6.32,1.63,.16),emerald)
	for y in [2.54,2.68,4.,4.15]:
		g.box(sign,Vector3(0,y,.109),Vector3(6.51,.044,.047),brass if y in [2.54,4.15] else g.neon)
	g.label3(sign,Vector3(0,3.49,.134),"PELIDES",1.012,"ffdc9b").modulate=Color(2.1,1.69,.94)
	g.label3(sign,Vector3(0,2.877,.134),"R O O F T O P      L O U N G E",.193,"a2fff1",0,false)
	g.cyl(sign,Vector3.UP*4.69,.04,1.12,brass)
	g.starburst(sign,Vector3(0,4.82,.125)).scale=Vector3.ONE*.75
	for x in [-2.96,2.96]: g.zone_obstacle(g.roots.roof,Vector2(x,-10.42),Vector2(.42,.42))
	g.bulb(sign,Vector3(0,3.06,1.07),"ffe8c2",1.36,5.33)

func seat(g,r,c,kind,half):
	var p=c.position
	chairs.append(c)
	g.zone_obstacle(r,Vector2(p.x,p.z),half)
	g.zone_spot(r,"sofa",c.transform*Vector3(0,1.,.18),"Sit on the "+kind,2.21)

# Use the same facing and distance score as the interaction prompt. Two
# neighbouring seats can both be within reach on opposite sides of a player.
func chair_at(p,yaw):
	var chosen=chairs[0]
	var look=Vector2(-sin(yaw),-cos(yaw))
	var best=-INF
	for c in chairs:
		var d=c.to_global(Vector3(0,1.,.18))-p
		var v=Vector2(d.x,d.z)
		var score=look.dot(v.normalized())-.062*v.length()
		if v.length()<2.21 and score>best:
			best=score
			chosen=c
	return chosen

func sofa(g,r,deck,at,angle):
	var c=g.group(deck,Vector3(at.x,0,at.y),"Velvet couch")
	c.rotation.y=angle
	g.hospitality._banquette(g,c,Vector3.ZERO,0,velvet)
	seat(g,r,c,"couch",Vector2(.82,1.55))
	var p=c.transform*Vector3(0,0,1.34)
	g.zone_obstacle(r,Vector2(p.x,p.z),Vector2.ONE*.82)
	tables.append(p+Vector3.UP*.761)

func easy_chair(g,r,deck,at,angle):
	var c=g.group(deck,Vector3(at.x,0,at.y),"Club chair")
	c.rotation.y=angle
	g.cyl(c,Vector3.UP*.112,.491,.208,g.ebony)
	g.cyl(c,Vector3.UP*.221,.514,.04,brass)
	g.cyl(c,Vector3.UP*.362,.537,.26,emerald)
	g.orb(c,Vector3.UP*.513,Vector3(.528,.132,.514),velvet)
	for j in range(-7,8):
		var a=j*.26
		var h=.93+.306*cos(a)
		g.cyl(c,Vector3(.535*sin(a),.5*h+.136,-.531*cos(a)),.103,h-.272,emerald,1.05,12)
		g.orb(c,Vector3(.535*sin(a),h,-.531*cos(a)),Vector3(.109,.096,.109),emerald)
		g.orb(c,Vector3(.54*sin(a),.322,-.54*cos(a)),Vector3.ONE*.118,brass)
	seat(g,r,c,"chair",Vector2.ONE*.885)
	var side=-1 if at.x*(at.y+1.1)>0 else 1
	var p=c.transform*Vector3(side*.69,0,1.07)
	tables.append(p+Vector3.UP*.761)
	g.zone_obstacle(r,Vector2(p.x,p.z),Vector2.ONE*.615)
	g.cyl(deck,p+Vector3.UP*.07,.276,.128,g.bronze)
	g.cyl(deck,p+Vector3.UP*.412,.058,.65,g.gold)
	g.cyl(deck,p+Vector3.UP*.722,.394,.078,g.marble)
	g.hoop(deck,p+Vector3.UP*.708,.394,.019,g.gold)

func nearby(g):
	if g.zone!="roof": return -1
	if g.seat=="sofa": return chairs.find(chair_at(g.walk,g.yaw))
	if g.seat!="floor": return -1
	var p=g.roots.roof.to_local(g.walk)
	var nearest=-1
	var limit=1.73
	for i in tables.size():
		var dist=Vector2(p.x-tables[i].x,p.z-tables[i].z).length()
		if dist<limit:
			limit=dist
			nearest=i
	return nearest

func coaster(g,slot):
	var i=slot/3
	var angle=TAU*(slot%3)/3.+(.88 if i%3==0 else 0.)
	var delta=Vector3(sin(angle),0,-cos(angle))*(.34 if i%3==0 else .206)
	return g.roots.roof.to_global(tables[i]+chairs[i].basis*delta)

func free_slot(g,i):
	var taken=[]
	for info in g.party.positions.values():
		if info[0]=="roof": taken.append(info[3][g.party.Pose.DOWN]-2)
	for j in 3:
		if i*3+j not in taken: return i*3+j
	return -1

func statue(g,r,deck,at,angle):
	var p=g.group(deck,Vector3(at.x,0,at.y),"Marble sentinel")
	p.rotation.y=angle
	g.zone_obstacle(r,at,Vector2.ONE*.93)
	for layer in [[.071,.702,.142,g.marble],[.166,.652,.062,brass],[.581,.591,.79,emerald],[.975,.61,.045,brass],[1.057,.662,.112,g.marble]]:
		g.cyl(p,Vector3.UP*layer[0],layer[1],layer[2],layer[3],1,32)
	for j in 16:
		var a=j*TAU/16.
		g.cyl(p,Vector3(.59*sin(a),.58,.59*cos(a)),.016,.744,brass)
	var marble=g.mat("f5e4cd",.06,.65,.23)
	var emperor=g.mesh_obj(p,EMPEROR,Vector3.UP*1.11,marble,Vector3.ONE*1.12)
	if at.x>0: emperor.scale.x*=-1
	g.spot(p,Vector3(0,.79,.822),Vector3(0,2.4,0),"ffe1a7",4.1,4.6,37,false)
	g.bulb(p,Vector3(0,2.51,-.92),"7dcfff",1.3,4.82)

func garden(g,r,deck):
	var garden_area=g.group(deck,Vector3(-8.94,0,3.42),"Laurel garden")
	for z in [-2.24,2.24]:
		var bed=g.group(garden_area,Vector3(0,0,z))
		g.zone_obstacle(r,Vector2(-8.94,3.42+z),Vector2(2.88,.864))
		g.box(bed,Vector3.UP*.247,Vector3(5.17,.492,1.17),emerald)
		g.box(bed,Vector3.UP*.481,Vector3(5.24,.046,1.25),brass)
		g.box(bed,Vector3.UP*.511,Vector3(5.1,.062,1.14),g.wood)
		for j in 34:
			var point=Vector3(-2.34+4.68*(j%17)/16.,.572,rng.randf_range(-.41,.41))
			g.orb(bed,point,Vector3(.33,rng.randf_range(.24,.481),.341),g.mat(["14543a","29713c","185c53"][j%3],.02,.84,.15))
			for k in 3:
				var rose=point+Vector3(rng.randf_range(-.18,.18),rng.randf_range(.301,.449),rng.randf_range(-.13,.13))
				var petal=[g.mat("fa7686",0,.52,.65),g.silk,velvet][(j+k)%3]
				g.orb(bed,rose+Vector3.UP*.018,Vector3.ONE*.026,brass)
				for f in 5:
					var a=f*TAU/5.+j
					g.orb(bed,rose+Vector3(.045*sin(a),0,.045*cos(a)),Vector3(.036,.026,.052),petal).rotation.y=a
				g.rod(bed,rose-Vector3.UP*.184,rose,.008,emerald)
		for s in [-1,1]:
			g.cyl(bed,Vector3(2.24*s,.951,0),.047,.93,brass)
			g.orb(bed,Vector3(2.24*s,1.495,0),Vector3.ONE*.172,bulb)
	for z in [-.32,7.07]:
		Palace.new().palm(g,r,Vector2(-11.96,z))
	var fountain=g.group(garden_area,Vector3.ZERO,"Moon pool")
	g.zone_obstacle(r,Vector2(-8.94,3.42),Vector2.ONE*1.38)
	var water=ShaderMaterial.new()
	water.shader=preload("res://scripts/fountain.gdshader")
	g.cyl(fountain,Vector3.UP*.223,1.19,.446,g.marble)
	g.hoop(fountain,Vector3.UP*.396,1.174,.039,brass)
	g.cyl(fountain,Vector3.UP*.463,1.064,.049,water)
	g.cyl(fountain,Vector3.UP*.812,.193,.775,g.marble,.65)
	g.cyl(fountain,Vector3.UP*1.22,.16,.298,brass,3.1)
	g.hoop(fountain,Vector3.UP*1.362,.49,.034,g.marble)
	g.cyl(fountain,Vector3.UP*1.38,.48,.025,water)
	g.orb(fountain,Vector3.UP*1.516,Vector3.ONE*.126,bulb)
	var stream=g.mat("5dc3c9",.24,.25,.44)
	for j in 9:
		var a=j*TAU/9.
		var dir=Vector3(sin(a),0,cos(a))
		var prev=dir*.454+Vector3.UP*1.38
		for k in range(1,15):
			var t=k/14.
			var pt=dir*(.454+.49*t)+Vector3.UP*(1.38+.57*t-1.46*t*t)
			g.rod(fountain,prev,pt,.019-.006*t,stream,1.,7)
			prev=pt
		spray.append(g.hoop(r,Vector3(-8.94,.495,3.42)+dir*.944,.097,.006,stream))
	for j in 54: drops.append(g.orb(r,Vector3.ZERO,Vector3(.016,.026,.016),g.mat("c1f9ff",.16,.18,.45)))
	g.bulb(fountain,Vector3.UP*2.24,"8cecf3",2.81,6.82)

func build_bar(g,r):
	bar=g.group(r,Vector3(-8.89,0,-2.16),"Pelides • Nectar bar")
	g.zone_obstacle(r,Vector2(-8.89,-6.3),Vector2(3.09,1.92))
	for x in [-2.,-1.,0.,1.,2.]:
		g.zone_spot(r,"order",bar.transform*Vector3(x,1.34,-2.58),"Order a cocktail",2.58)
	var counter=g.group(bar,Vector3(0,0,-3.1))
	g.box(counter,Vector3.UP*.54,Vector3(5.55,1.08,.76),emerald)
	for j in range(-24,25):
		g.cyl(counter,Vector3(j*.112,.556,.38),.055,1.,brass if j%4==0 else emerald,1,10)
	g.box(counter,Vector3.UP*1.071,Vector3(5.73,.088,1.02),g.marble)
	g.box(counter,Vector3(0,1.008,.489),Vector3(5.71,.044,.032),g.neon)
	g.cyl(counter,Vector3(0,1.125,.15),.143,.02,g.silk)
	g.hoop(counter,Vector3(0,1.135,.15),.123,.005,brass)
	g.box(counter,Vector3(0,1.52,-2.34),Vector3(5.64,3.04,.2),g.wood)
	for j in 4:
		var y=.74+j*.54
		g.box(counter,Vector3(0,y,-2.1),Vector3(5.38,.08,.39),brass)
		g.box(counter,Vector3(0,y+.12,-2.219),Vector3(5.26,.133,.047),g.neon)
		for k in 22:
			g.hospitality._bottle(g,counter,Vector3((k-10.5)*.237,y+.042,-2.049),k+7*j,rng)
	g.box(counter,Vector3(0,3.34,-1.),Vector3(6.05,.303,3.56),emerald)
	g.box(counter,Vector3(0,3.34,.785),Vector3(6.08,.102,.072),brass)
	for s in [-1,1]:
		for z in [-2.1,.31]:
			g.cyl(counter,Vector3(2.61*s,1.632,z),.094,3.26,brass)
			for y in [.16,1.13,3.01]: g.cyl(counter,Vector3(2.61*s,y,z),.148,.16,g.marble)
		g.hospitality._pendant(g,counter,Vector3(1.74*s,2.879,.032),bulb)
		g.bulb(counter,Vector3(1.36*s,2.47,.34),"ffd29c",2.1,4.76)
	g.box(counter,Vector3(0,3.585,.78),Vector3(3.7,.78,.14),brass)
	g.box(counter,Vector3(0,3.585,.85),Vector3(3.635,.732,.06),emerald)
	g.label3(counter,Vector3(0,3.591,.896),"N E C T A R",.485,"ffdf93")
	g.batch(counter)
	mixer._mixologist(g,bar,"IRIS")

func tick(g,dt):
	fire.tick(g.clock)
	putt.tick(g,dt)
	for i in drops.size():
		var a=(i%9)*TAU/9.
		var t=fposmod(g.clock*.987+floori(i/9.)/6.,1.)
		var r=.454+.49*t
		if i<9: spray[i].scale=Vector3.ONE*(.56+.47*cos(g.clock*6.+a))
		drops[i].position=Vector3(-8.94+r*sin(a),1.38+.57*t-1.47*t*t,3.42+r*cos(a))
