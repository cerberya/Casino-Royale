extends RefCounted

const POP=.59
const DRINK=1.05
const EMPTY=DRINK+2.
const RELEASE=3.57
const DURATION=4.32
const LIP=Vector3(0,.154,0)
var bottle
var cap
var sleeves=[]
var cap_start:Transform3D
var toss_start:Transform3D
var popped=false
var released=false

func build(g,prop):
	var r=prop.root
	bottle=g.group(r,Vector3.ZERO,"Amber longneck")
	var amber=g.mat("572408",.23,.16,.08)
	var edge=g.mat("aa5614",.3,.17,.09)
	var cream=g.mat("ffe1a3",.09,.42,.32)
	var jade=g.mat("0a4338",.15,.29,.19)
	var foil=g.mat("ffc15d",.67,.25,.34)
	for part in [[-.082,.042,.009,.94,edge],[-.012,.041,.132,1.,amber],[.067,.041,.026,.58,amber],[.088,.0238,.016,.76,amber],[.123,.018,.054,.88,amber],[.15,.019,.009,1.,edge]]:
		g.cyl(bottle,Vector3.UP*part[0],part[1],part[2],part[4],part[3])
	g.cyl(bottle,LIP,.013,.0015,g.ebony)
	g.hoop(bottle,LIP,.017,.0024,edge)
	g.cyl(bottle,Vector3.UP*.115,.0185,.032,jade,.97)
	for y in [.1,.13]: g.hoop(bottle,Vector3.UP*y,.0184,.001,foil)
	g.cyl(bottle,Vector3.UP*.008,.0416,.078,cream)
	g.cyl(bottle,Vector3.UP*.009,.042,.062,jade)
	for y in [-.026,.044]: g.hoop(bottle,Vector3.UP*y,.042,.0013,foil)
	g.label3(bottle,Vector3(0,.026,.043),"♠",.018,"ffcb61",0,false)
	g.label3(bottle,Vector3(0,.007,.043),"ROYALE",.011,"fff1be")
	g.label3(bottle,Vector3(0,-.009,.043),"L A G E R",.007,"ffce77",0,false)
	cap=g.group(r,LIP,"Crown cap")
	g.cyl(cap,Vector3.ZERO,.021,.01,foil,.96,24)
	g.cyl(cap,Vector3.UP*.0052,.017,.001,jade)
	for j in 21:
		var a=TAU*j/21.
		g.box(cap,Vector3(.021*sin(a),-.001,.021*cos(a)),Vector3(.003,.009,.002),foil).rotation.y=a
	if prop.local:
		for i in 2:
			var grip=g.group(r)
			var hand=g.rig_hand(grip,"lighter" if i else "tall")
			sleeves.append(g.shirt_arm(hand,Vector3(.28,-.28,.16)))
			grip.scale=Vector3(-1,1,1) if i else Vector3.ONE
			prop.grips.append(grip)
			prop.fingers.append(hand)

func sip(t):
	return smoothstep(.71,DRINK,t)-smoothstep(EMPTY,3.39,t)

func flick(t):
	return smoothstep(.26,.51,t)-smoothstep(.68,.91,t)

func first_person(g,prop,t):
	var r=prop.root
	var up=smoothstep(0.,.38,t)
	var tilt=sip(t)
	var drain=smoothstep(DRINK,EMPTY,t)
	var wind=sin(PI*smoothstep(3.27,RELEASE,t))
	var cast=smoothstep(3.43,3.67,t)
	var lower=smoothstep(3.66,4.08,t)
	var depth=.223/tan(deg_to_rad(g.cam.fov*.5))
	r.rotation=Vector3(lerpf(-.13,1.48+.52*drain,tilt)+.29*wind-.57*cast,-.14*(1.-tilt),.06-.23*wind+.25*cast)
	var rest=Vector3(.045+.15*(1.-up)+.104*wind+.073*cast,-.069-.43*(1.-up)-.047*wind+.106*cast-.55*lower,-depth+.063*wind-.143*cast)
	r.position=rest.lerp(Vector3(.004,-.053,-.079)-r.basis*LIP,tilt)
	var release=smoothstep(RELEASE-.055,RELEASE+.09,t)
	prop.fingers[0].grasp(.035-1.36*release,-.63*release,.11*release)
	prop.grips[0].position=Vector3(.004,-.042,.002)
	var left=prop.fingers[1]
	var snap=smoothstep(POP-.055,POP+.058,t)
	left.grasp(.13,-.24-.67*snap)
	left.thumb(-.23-.63*snap,-.16+.53*snap)
	var pad=Vector3(-.017,.143,.01)+Vector3(-.028,.065,0)*snap
	prop.grips[1].position=pad-prop.grips[1].basis*left.pad(4)+Vector3(-.32,-.46,0)*(1.-flick(t))
	prop.grips[1].visible=flick(t)>.01
	for i in 2:
		if prop.grips[i].visible:
			var elbow=Vector3(-.39 if i else .39,-.32,-.07)
			sleeves[i].extend((r.transform*prop.grips[i].transform).affine_inverse()*elbow)
	flight(r,t,true)

func flight(r,t,local):
	# Save release poses so the cap and bottle fly independently of the wrist.
	if t<POP:
		popped=false
		cap.transform=Transform3D(Basis.IDENTITY,LIP)
	elif !popped:
		cap_start=r.transform*Transform3D(Basis.IDENTITY,LIP)
		popped=true
	var a=maxf(0.,t-POP)
	cap.visible=a<.59
	if popped and cap.visible:
		var x=cap_start
		x.origin+=Vector3(-.96*a,1.92*a-4.905*a*a,(-.53 if local else .53)*a)
		x.basis=Basis(Vector3.RIGHT,31.*a)*x.basis
		cap.transform=r.transform.affine_inverse()*x
	if t<RELEASE:
		released=false
		bottle.transform=Transform3D.IDENTITY
	elif !released:
		toss_start=r.transform
		released=true
	var u=maxf(0.,t-RELEASE)
	bottle.visible=u<.6
	if released and bottle.visible:
		var x=toss_start
		x.origin+=Vector3((-1.12 if local else 1.12)*u,1.34*u-4.905*u*u,(-1.61 if local else 1.61)*u)
		x.basis=Basis(Vector3(.9,.1,.35).normalized(),-14.*u)*x.basis
		bottle.transform=r.transform.affine_inverse()*x
