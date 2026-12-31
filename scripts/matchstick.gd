extends RefCounted
# The strike, shake and throw have their own clock. Holding C can freeze the draw at the lips.
var root
var hand
var fingers
var stick
var fire
var head
var charred
var glow
var time=1.

func setup(g,parent,local):
	root=g.group(parent,Vector3.ZERO,"Match")
	stick=g.group(root)
	g.rod(stick,Vector3(-.075,0,0),Vector3.ZERO,.00195,g.mat("ecc794",0,.55,.4),1,6)
	charred=g.rod(stick,Vector3(-.017,0,0),Vector3.ZERO,.00214,g.mat("342328",0,.8,.25),1,6)
	head=g.orb(stick,Vector3.ZERO,Vector3(.005,.0035,.0035),g.mat("ae2120",0,.5,.6))
	fire=g.group(stick)
	var flame=g.mat("ff881a",0,.61,3.1)
	var core=g.mat("fff1a3",0,.51,4.1)
	g.orb(fire,Vector3.UP*.008,Vector3(.0063,.011,.005),flame)
	g.rod(fire,Vector3.UP*.011,Vector3(.004,.034,0),.0061,flame,.02)
	g.orb(fire,Vector3(0,.006,.003),Vector3(.004,.008,.003),core)
	g.rod(fire,Vector3(0,.006,.003),Vector3(.002,.021,.003),.0039,core,.03)
	if local:
		glow=g.bulb(fire,Vector3.UP*.012,"ff9b3c",.01,.22)
		hand=g.group(root)
		fingers=g.rig_hand(hand,"match")
		g.shirt_arm(fingers,Vector3(.26,-.25,.185))
		hand.scale=Vector3(-.87,.87,.87)
	root.hide()

func pose(t,bowl):
	time=t
	root.visible=t>0. and t<1.
	var strike=smoothstep(.07,.16,t)
	var reach=smoothstep(.16,.34,t)-smoothstep(.46,.62,t)
	var shake=sin(4.*PI*smoothstep(.56,.765,t))
	var flick=smoothstep(.745,.83,t)
	var flight=clampf((t-.826)/.174,0.,1.)
	var up=smoothstep(.0,.092,t)-smoothstep(.845,1.,t)
	var wrist=Vector3(-.15,-.035,-.294)+Vector3(.043,.043,.015)*strike
	wrist+=Vector3(-.048,-.31,0)*(1.-up)
	wrist=wrist.lerp(bowl+Vector3(-.062,.028,.003),reach)
	wrist+=Vector3(-.022*shake-.071*flick,.032*shake+.052*flick,0)
	var angle=-.42+.46*shake+.86*flick
	var grip=Vector3(.063,0,0).rotated(Vector3.BACK,angle)
	stick.position=wrist+grip+Vector3(-.39*flight,.12*flight-.32*flight*flight,-.28*flight)
	stick.rotation.z=angle+flight*TAU*1.46
	charred.visible=t>.19
	head.visible=t<.21
	fire.rotation.z=-stick.rotation.z-.37*reach-.55*shake+.09*sin(t*131)
	var size=(smoothstep(.105,.15,t)-smoothstep(.599,.667,t))*(1.+.17*sin(97*t)+.43*sin(PI*smoothstep(.11,.24,t)))
	fire.visible=size>.01
	fire.scale.y=maxf(.002,size)
	if hand:
		var release=smoothstep(.785,.857,t)
		fingers.finger(0,-.16*release,.15*release)
		for i in range(1,4):
			fingers.finger(i,.08*shake-.46*release,.035*release*(1-i))
		fingers.thumb(-.37*release,-.19*release)
		glow.light_energy=.012*size
		hand.rotation=Vector3(.08,.04,angle*.76+.11)
		hand.position=wrist-hand.basis*Vector3(-.026,.011,.005)
	return wrist
