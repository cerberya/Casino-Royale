extends RefCounted

# Model space is in metres, with +Z facing the player.
const CATCH=1.15
const STRIKE=3.02
const LIGHT=3.49
const END=10.4
const OFFER_DIR=Vector3(-.78,.19,.596)
const LIGHTER_OFFSET=Vector3(.118,.061,-.032)
var time=-1.
var skeleton: Skeleton3D
var cigarette: Node3D
var coal: Node3D
var ember: StandardMaterial3D
var paper: MeshInstance3D
var lighter: Node3D
var flame: Node3D
var glow: OmniLight3D
var offer: Node3D
var player_hand
var sleeve
var smoke_at=0.
var arms=[]

# Map the hand's bind pose into a frame along the fingers, across the
# knuckles, and normal to the palm. Measure both arm lengths from the rig.
class Arm:
	var rig: Skeleton3D
	var upper: int
	var fore: int
	var hand: int
	var shoulder: Transform3D
	var elbow: Transform3D
	var wrist: Transform3D
	var grip: Basis
	var gap: Vector3
	var side: float
	var fingers=[]

	func _init(sk:Skeleton3D,suffix:String):
		rig=sk
		side=1. if suffix==".L" else -1.
		upper=rig.find_bone("Upper arm"+suffix)
		fore=rig.find_bone("Forearm"+suffix)
		hand=rig.find_bone("Hand"+suffix)
		shoulder=rig.get_bone_global_rest(upper)
		elbow=rig.get_bone_global_rest(fore)
		wrist=rig.get_bone_global_rest(hand)
		var a=joint("Index.02"+suffix)
		var b=joint("Middle.02"+suffix)
		gap=(a+b)*.5-wrist.origin
		var forward=joint("Middle.01"+suffix)-wrist.origin
		grip=frame(forward,a-b)
		for digit in ["Index","Middle","Ring","Little"]:
			for i in range(1,4):
				var id=rig.find_bone(digit+".0"+str(i)+suffix)
				var axis=rig.get_bone_global_rest(id).basis.inverse()*grip.y
				fingers.append([id,axis.normalized(),digit,i])

	func joint(n):
		return rig.get_bone_global_rest(rig.find_bone(n)).origin

	func frame(along,across):
		var x=along.normalized()
		var z=x.cross(across).normalized()
		return Basis(x,z.cross(x),z)

	func pose(point:Vector3,along:Vector3,across:Vector3,offset:Vector3,weight:float,close:float,elbow_hint=Vector3.ZERO):
		var orient=frame(along,across)
		var rotate=orient*grip.transposed()
		var target=point-rotate*gap if side>0 else point-orient*offset
		var end=wrist.origin.lerp(target,weight)
		var span=end-shoulder.origin
		var axis=span.normalized()
		var a=elbow.origin-shoulder.origin
		var b=wrist.origin-elbow.origin
		var reach=clampf(span.length(),absf(a.length()-b.length())+.002,a.length()+b.length()-.001)
		end=shoulder.origin+axis*reach
		var distance=(a.length_squared()-b.length_squared()+reach*reach)/(2.*reach)
		var hint=Vector3(side*.85,-1.,-.25) if elbow_hint==Vector3.ZERO else elbow_hint
		var pole=hint.slide(axis).normalized()
		var bind_pole=a.slide((a+b).normalized()).normalized()
		pole=bind_pole.lerp(pole,weight).slide(axis).normalized()
		var pivot=shoulder.origin+axis*distance+pole*sqrt(maxf(0.,a.length_squared()-distance*distance))
		var up=Basis(Quaternion(a.normalized(),(pivot-shoulder.origin).normalized()))
		var down=Basis(Quaternion(b.normalized(),(end-pivot).normalized()))
		rig.set_bone_global_pose(upper,Transform3D(up*shoulder.basis,shoulder.origin))
		rig.set_bone_global_pose(fore,Transform3D(down*elbow.basis,pivot))
		rig.set_bone_global_pose(hand,Transform3D(Basis.IDENTITY.slerp(rotate,weight)*wrist.basis,end))
		for f in fingers:
			var curl=.39 if side<0 else (.056 if f[2] in ["Index","Middle"] else .56)
			if f[3]==1: curl*=.57
			var rest=rig.get_bone_rest(f[0]).basis.get_rotation_quaternion()
			rig.set_bone_pose_rotation(f[0],rest*Quaternion(f[1],-side*curl*close))
		# Keep the prop attached during the blend back to the original pose.
		return Transform3D(Basis.IDENTITY.slerp(rotate,weight)*rotate.transposed(),end)

func setup(g,host):
	skeleton=host.find_children("*","Skeleton3D",true,false)[0]
	arms=[Arm.new(skeleton,".L"),Arm.new(skeleton,".R")]
	offer=g.group(host,Vector3.ZERO,"Offer")
	player_hand=g.rig_hand(offer,"cigarette")
	sleeve=g.shirt_arm(player_hand,Vector3(.32,-.22,.45))
	offer.hide()
	cigarette=g.group(host,Vector3.ZERO,"Frank's cigarette")
	g.cyl(cigarette,Vector3.UP*.014,.0056,.028,g.mat("e5ad66",.0,.68,.24))
	for y in [.021,.025]: g.cyl(cigarette,Vector3.UP*y,.0057,.0012,g.gold)
	var finish=ShaderMaterial.new()
	finish.shader=preload("res://scripts/paper.gdshader")
	paper=g.cyl(cigarette,Vector3.UP*.07,.00555,.084,finish)
	coal=g.group(cigarette)
	ember=g.mat("fe581c",0,.6,3.).duplicate()
	g.cyl(coal,Vector3.ZERO,.00568,.004,ember)
	g.cyl(coal,Vector3.UP*.0038,.00562,.004,g.mat("998a84"),.94,13)
	g.orb(coal,Vector3.UP*.005,Vector3(.004,.0015,.004),ember)
	cigarette.hide()
	lighter=g.group(host,Vector3.ZERO,"Brass lighter")
	g.box(lighter,Vector3.DOWN*.035,Vector3(.041,.056,.022),g.gold)
	g.box(lighter,Vector3.DOWN*.035,Vector3(.037,.048,.023),g.ebony)
	g.box(lighter,Vector3.DOWN*.035,Vector3(.009,.018,.024),g.gold).rotation.z=.785
	g.box(lighter,Vector3(-.004,-.003,0),Vector3(.031,.012,.019),g.gold)
	g.cyl(lighter,Vector3(-.015,.005,0),.006,.017,g.ebony,1.,14).rotation.x=PI*.5
	flame=g.group(lighter,Vector3(.006,.003,0))
	var orange=g.mat("ff761a",0,.5,3.)
	g.orb(flame,Vector3.UP*.011,Vector3(.008,.013,.006),orange)
	g.rod(flame,Vector3.UP*.014,Vector3(.003,.044,0),.0076,orange,.03)
	g.orb(flame,Vector3(0,.011,.0035),Vector3(.005,.011,.0045),g.mat("fff0aa",0,.6,5.))
	glow=g.bulb(flame,Vector3.UP*.02,"ff9b45",.09,.35)
	lighter.hide()

func reset():
	time=-1.
	for node in [offer,cigarette,lighter]: node.hide()
	skeleton.reset_bone_poses()

func start(g):
	time=0.
	smoke_at=LIGHT
	g.sfx("card",-12,1.15)

func tick(g,host,head,dt):
	var before=time
	time+=dt
	var t=time
	if g.seat=="frank" and g.transitioning<=0.:
		var close=smoothstep(1.46,2.92,t)-smoothstep(4.43,5.64,t)
		g.cam.position=g.aim_pos+host.global_basis*Vector3(-.072,.062,-.35)*close
		g.cam.fov=g.aim_fov-6.*close
	if t>=END:
		reset()
		return
	var reach=smoothstep(.12,CATCH,t)
	var lift=smoothstep(1.43,2.65,t)
	var lower=smoothstep(4.61,5.46,t)-smoothstep(6.18,7.1,t)+smoothstep(7.99,8.89,t)
	var stow=smoothstep(9.62,10.39,t)
	var draw=smoothstep(LIGHT,4.,t)-smoothstep(4.38,4.88,t)+smoothstep(7.02,7.38,t)-smoothstep(7.9,8.23,t)
	head.rotation=Vector3(.09+.22*(1.-lift)-.135*draw-.085*lower,-.14,-.045-.071*draw)
	# Keep the filter against the faceplate during both draws.
	var port=head.transform*Vector3(.016,.042,.093)
	var meet=Vector3(.119,1.59,.478)
	var present=smoothstep(.06,.96,t)
	var base=Vector3(.197,1.24,1.08).lerp(meet,present)
	var dir=OFFER_DIR.normalized()
	base=base.lerp(port,lift).lerp(Vector3(.29,1.48,.343),lower)
	base+=Vector3(.105,.034,.045)*sin(PI*lift)
	dir=dir.slerp(Vector3(-.72,-.16,.675).normalized(),lift)
	dir=dir.slerp(Vector3(-.64,.6,.47).normalized(),lower)
	# Lower the spent stub below the frame before opening the hand again.
	base=base.lerp(Vector3(.283,1.08,.226),smoothstep(8.9,9.62,t))
	cigarette.visible=t<9.62
	cigarette.position=base
	cigarette.quaternion=Quaternion(Vector3.UP,dir)
	var burnt=.016*smoothstep(LIGHT,4.8,t)+.013*smoothstep(4.8,7.,t)+.022*smoothstep(7.,9.,t)
	paper.scale.y=.084-burnt
	paper.position.y=.028+paper.scale.y*.5
	coal.position.y=.112-burnt
	coal.visible=t>=LIGHT
	ember.emission_energy_multiplier=1.45+draw*6.
	var tip=base+dir*coal.position.y
	var catch_at=meet+OFFER_DIR.normalized()*.03
	var grip=catch_at if t<CATCH else base+dir*.03
	var fingers=Vector3(-.91,.33,-.29).lerp(Vector3(-.64,.71,-.26),lower)
	arms[0].pose(grip,fingers,Vector3.UP,Vector3.ZERO,reach*(1.-stow),smoothstep(.89,1.27,t)*(1.-stow))
	offer.visible=t<1.94 and g.seat=="frank"
	if offer.visible:
		var withdraw=smoothstep(1.17,1.94,t)
		offer.position=base+dir*.083 if t<CATCH else meet+OFFER_DIR.normalized()*.083
		offer.position+=Vector3(.19,-.437,.556)*withdraw
		offer.rotation=Vector3(.08,-.36,-.72)
		sleeve.extend(offer.to_local(g.cam.to_global(Vector3(.36,-.38,.08))))
		player_hand.finger(0,-.18*withdraw,.16*withdraw)
		player_hand.finger(1,-.15*withdraw,-.18*withdraw)
	# Raise the lighter, strike below the tip and withdraw after ignition.
	var raise_lighter=smoothstep(1.96,3.,t)-smoothstep(4.27,5.29,t)
	lighter.visible=t>1.96 and t<5.29
	var contact=smoothstep(3.01,3.49,t)-smoothstep(3.92,4.27,t)
	var ignition=tip+Vector3(-.006,-.038,.0)
	var nozzle=Vector3(-.16,1.71,.32).lerp(ignition,contact)
	var right=Vector3(.86,.46,-.16)
	var palm=arms[1].pose(nozzle,right,Vector3.UP,LIGHTER_OFFSET,raise_lighter,raise_lighter)
	lighter.transform=palm*Transform3D(Basis.IDENTITY,arms[1].frame(right,Vector3.UP)*LIGHTER_OFFSET)
	flame.visible=t>STRIKE and t<4.14
	flame.scale.y=.98+.125*sin(t*65.)
	glow.light_energy=.085+.016*sin(t*47.)
	if before<STRIKE and t>=STRIKE: g.sfx("fire",-4,.96)
	if before<4.14 and t>=4.14: g.sfx("tick",-8,.77)
	if g.draw_sound_on and ((before<LIGHT and t>=LIGHT) or (before<7.05 and t>=7.05)): g.sfx("breath",-15,.86)
	if t>=smoke_at and t<9.35:
		smoke_at=t+.048
		g.wisp(host.to_global(tip),false,g.cam)
		if (t>4.91 and t<5.95) or (t>8.36 and t<9.34):
			g.wisp(host.to_global(port),true,g.cam,host.global_basis*Vector3(-.24,.18,.32))
