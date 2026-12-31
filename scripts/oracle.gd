extends RefCounted
# The physical coin has the profile on +Y and the eagle on -Y.
var coin
var token
var shadow
var time=0.0
var start_angle=0.0
const DURATION=1.64

var root

func build(g,casino):
	root=g.group(casino,g.TOSS,"Coin Toss")
	var hall=g.group(root,Vector3.ZERO,"Oracle • Coin Toss")
	var navy=g.mat("0a2436")
	var blue=g.mat("10494c")
	var brass=g.mat("eac075",.47,.35,.13)
	var glow=g.mat("ffc16a",0,.4,1.48)
	var ivory=g.mat("ffdf98",0,.3,.58)
	var steel=g.mat("5c392b",.51)
	var faces=[g.tex("mint0",1,1,.33,true),g.tex("mint1",1,1,.33,true)]
	for m in faces:
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	g.zone_obstacle(casino,Vector2(g.TOSS.x,g.TOSS.z),Vector2(1.68,1.68))
	for side in [-1,1]:
		g.cyl(hall,Vector3(side*.68,1.49,-1.12),.019,.95,brass)
	g.box(hall,Vector3(0,2.024,-1.12),Vector3(1.72,.484,.072),brass)
	g.box(hall,Vector3(0,2.024,-1.12),Vector3(1.67,.444,.082),navy)
	for side in [-1,1]:
		var signboard=g.group(hall,Vector3(0,2.024,-1.12+side*.044))
		signboard.rotation.y=PI if side<0 else 0.
		g.label3(signboard,Vector3.UP*.057,"COIN TOSS",.188,"ffe79a")
		g.label3(signboard,Vector3.DOWN*.13,"T H E   O R A C L E    •    3   T O   1",.067,"ffe8ba")
	g.bulb(hall,Vector3(0,3.81,0),"ffe4c3",3.33,6.1)
	g.spot(hall,Vector3(0,4.06,0),Vector3.ZERO,"ffecbf",5,6,32,false)
	# Stepped bronze pedestal and stitched rail.
	for layer in [[0,.12,.99,steel],[.12,.16,.93,brass],[.16,.71,.49,g.wood],[.64,.72,.8,brass],[.72,.93,1.43,g.wood],[.79,.83,1.442,brass],[.95,1.04,1.39,g.ebony],[1.04,1.07,1.231,brass]]:
		g.cyl(hall,Vector3(0,(layer[0]+layer[1])*.5,0),layer[2],layer[1]-layer[0],layer[3],1,80)
	g.hoop(hall,Vector3(0,1.031,0),1.337,.113,g.ebony)
	for r in [1.265,1.41]: g.hoop(hall,Vector3(0,1.115,0),r,.009,brass)
	for i in 28:
		var a=i*TAU/28
		g.cyl(hall,Vector3(1.337*sin(a),1.146,1.337*cos(a)),.021,.006,brass)
	var cloth=g.tex("oracle",1,1,.15,true)
	cloth.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	g.sheet(hall,Vector3.UP*1.073,2.46,2.46,cloth)
	for s in [-1,1]:
		for j in 3:
			for i in (4+j*2):
				var p=Vector3((.57+j*.131)*s,1.088+.022*i,-.63+.095*j)
				g.cyl(hall,p,.063,.021,[g.wine,blue,g.ebony][j])
				g.cyl(hall,p,.064,.004,brass)
	g.batch(hall)
	token=g.group(root,Vector3.ZERO,"Side marker")
	g.cyl(token,Vector3.ZERO,.068,.028,g.wine)
	g.sheet(token,Vector3.UP*.0145,.136,.136,g.tex("chip",1,1,.1,true))
	show_pick(g)
	coin=g.group(root,Vector3(0,1.104,0),"Gold sovereign")
	g.cyl(coin,Vector3.ZERO,.292,.05,brass,1,80)
	for i in 2:
		var sign_y=1-i*2
		var side=Vector3.UP*sign_y
		g.hoop(coin,side*.024,.283,.009,ivory)
		g.sheet(coin,side*.026,.556,.556,faces[i]).rotation.x=i*PI
	for i in 80:
		var a=i*TAU/80
		g.box(coin,Vector3(sin(a)*.291,0,cos(a)*.291),Vector3(.008,.04,.008),steel)
	g.batch(coin)
	shadow=g.cyl(root,Vector3.UP*1.076,.3,.002,g.mat("11232a"))

func flip(g,side=-1):
	g.bank.start_toss()
	if side>=0: g.bank.result=side
	time=0
	start_angle=coin.rotation.x
	g.sfx("chip",0,1.27)

func tick(g,dt):
	var before=time
	time+=dt
	var t=minf(time/DURATION,1)
	var h=4*t*(1-t)
	coin.position.y=1.106+h*.91
	coin.rotation.x=lerpf(start_angle,TAU*4+PI*g.bank.result,t)
	coin.rotation.z=sin(t*TAU)*.22
	shadow.scale.x=.311-.159*h
	shadow.scale.z=shadow.scale.x
	if time>=DURATION:
		coin.rotation=Vector3(PI*g.bank.result,0,0)
		g.bank.settle_toss()
		g.sfx("chip",1,.74)
	elif int(before*5)!=int(time*5): g.sfx("tick",-14,1.1)

func show_pick(g):
	token.position=Vector3(.8*(g.bank.toss_side*2-1),1.092,.147)

func click(g,p):
	var ray=g.cam.project_ray_normal(p)
	var hit=Plane(Vector3.UP,1.074).intersects_ray(g.cam.project_ray_origin(p),ray)
	if hit==null: return
	var pos=root.to_local(hit)
	var xz=Vector2(pos.x,pos.z)
	if xz.length()<.31: g.action("flip")
	elif Vector2(absf(xz.x)-.8,xz.y).length()<.254:
		g.action("face0" if xz.x<0 else "face1")
