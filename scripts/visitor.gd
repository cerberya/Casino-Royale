extends Node3D
const Service=preload("res://scripts/service.gd")
const P=preload("res://scripts/gestures.gd")
const Model=preload("res://scripts/wristwatch.gd")
const Props=preload("res://scripts/pocket_props.gd")
var stream=preload("res://scripts/stream.gd").new()
var result
var torso
const Player = preload("res://art/player/royale_player.tscn")
var avatar
var head_angle := Vector3.ZERO
var tag
var watch
var worn=-1
var cig
const Flick=preload("res://scripts/flick.gd")
var flick_time=0.
var dish
var dish_seat=""
var last_tap=false
var flick_launch:Transform3D
var flick_velocity:Vector3
var flick_axis:Vector3
var briar
var matchstick
var ash
var glass
var drink=-1
var rest
var guest_id
var table_slot=0
var vapor=[]
var props
var active=0
var playhead=0.
var gait=preload("res://scripts/walk_cycle.gd").new()
var follow_velocity=Vector3.ZERO
var shades=preload("res://scripts/shade_motion.gd").new()
var shade_wrist:Transform3D
var mirror_pitch=0.
var moving:float:
	get: return gait.weight
var pose=P.DEFAULT
var checking=0.
var draw=0.
var sip=0.
var elapsed=0.
var seated=false
var same_room=false
var previous=-1
var food=0
var snack_time=0.
var packet
var morsel

func build(g,id,title):
	name="Guest "+str(id)
	guest_id=id
	torso=g.group(self)
	avatar=Player.instantiate()
	torso.add_child(avatar)
	shades.attach(torso)
	tag=g.label3(torso,Vector3(0,2.025,0),title,.112,"ffdf91",9,false)
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	result=g.label3(torso,Vector3(0,1.916,0),"",.076,"ffecb3",9,false)
	result.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	cig=g.group(torso)
	g.rod(cig,Vector3.ZERO,Vector3(0,0,.142),.007,g.silk,1,12)
	g.cyl(cig,Vector3(0,0,.029),.0071,.003,g.gold).rotation.x=PI/2
	ash=g.cyl(cig,Vector3(0,0,.142),.0074,.012,g.ruby)
	ash.rotation.x=PI/2
	for i in 5:
		var puff=Sprite3D.new()
		torso.add_child(puff)
		puff.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		puff.texture=preload("res://art/mist.png")
		vapor.append(puff)
	hide()

func dress(g,style):
	if worn!=style[P.WATCH]:
		worn=style[P.WATCH]
		avatar.outfit.watch_fit(worn>=0 and !Model.pocket(worn))
		if watch: watch.queue_free()
		watch=null
		if worn>=0:
			watch=Model.new()
			torso.add_child(watch)
			watch.assemble(g,worn)
			if watch.chain: watch.chain.hide()
	if drink!=style[P.GLASS]:
		drink=style[P.GLASS]
		if glass: glass.queue_free()
		glass=null
		if drink>=0:
			glass=g.service.glasses[drink].duplicate(0)
			torso.add_child(glass)
			var fluid=glass.get_node("Drink").get_child(0)
			fluid.mesh=fluid.mesh.duplicate()
			glass.transform=Transform3D.IDENTITY
			glass.scale=Vector3.ONE*.96
			glass.show()
	if active!=style[P.PROP] or (props and props.skin!=style[P.SKIN]):
		active=style[P.PROP]
		playhead=style[P.TIME]*.01
		if props: props.root.queue_free()
		props=null
		if active:
			props=Props.new()
			props.setup(g,torso,active,false,style[P.SKIN])
			props.root.scale=Vector3.ONE*(1. if active==Props.BEER else 1.68)

func arm_pose(i,target,lift,dt):
	var side="Left" if i==0 else "Right"
	var s=1.-2.*i
	var raised=smoothstep(.91,1.23,target.y)
	var holding=glass and glass.visible and !(rest and rest.visible) and i==1
	var smoke=i==1 and (cig.visible or (briar and briar.root.visible))
	var prop=props and props.root.visible and (active==3 or (i==0 if active==2 else i==1))
	var pinch=smoke or (prop and active in [3,4,5]) or (food and morsel and morsel.visible)
	var grip=.36 if seated else .28+moving*(.06+.15*gait.run)
	if prop or food: grip=.73
	if smoke: grip=.76
	if holding: grip=.96 if drink in [0,1] else .86
	if lift>.01: grip=lerpf(grip,.9 if Model.pocket(worn) else .53,lift)
	var forward=Vector3(.085*s,-1.,.08).lerp(Vector3(-.21*s,-.045,.98),raised)
	if moving and !seated and !prop and !food and !smoke and !holding:
		forward=gait.relaxed_direction(s)
	var normal=Vector3(s,.03,.10)
	if seated and !prop and !smoke and !holding and !food:
		normal=Vector3(.42*s,1.,.18)
	if holding:
		var frame=Service.sip_grip(glass.basis,sip)
		forward=frame*Vector3(.09,.03,1.)
		normal=frame*Vector3(-1.,.0,.09)
	elif smoke:
		forward=Vector3(.29,.30+.31*draw,.78)
	elif prop and active==3:
		forward=Vector3(-.79*s,.23,.49)
		normal=Vector3(.64*s,.6,.74)
	if lift>0.:
		forward=forward.lerp(Vector3(-.96,.14,.22),lift)
		normal=normal.lerp(Vector3(.09,.82,-.58),lift)
	var pole=Vector3(s*(.22+.36*raised),-1.,-.69)
	if holding: pole=Service.sip_elbow(pole,sip)
	var wrist:Transform3D
	if shades.active and shades.left==(i==0):
		wrist=shades.reach(avatar,side,shade_wrist,target,forward,normal,pole,grip)
	else:
		wrist=avatar.reach(side,target,forward,normal,pole,grip,pinch,dt)
	if i==0 and watch and !Model.pocket(worn):
		var forearm=avatar.skeleton.get_bone_global_pose(avatar.limbs["LeftForearm"])
		var axis=forearm.basis.y.normalized()
		var face=forearm.basis.z.normalized()
		watch.fit_wrist(wrist.origin,axis,face)

func table_smoke(g,seat,right,down,dt):
	var tapping=pose[P.CIG]==2
	var duration=Flick.Tray.RETURN if tapping else Flick.Tray.STOW
	var stamp=pose[P.TIME]*.01*duration
	if !dish:
		dish=Flick.Tray.new()
		dish.build(g,self,Vector3.ZERO)
		dish.top_level=true
	dish_seat=seat
	dish.show()
	var table=g.flick.trays[seat].get_parent()
	dish.global_transform=table.global_transform*Transform3D(Basis.IDENTITY,Flick.Tray.guest_point(g,seat,table_slot))
	if stamp<flick_time-.19 or tapping!=last_tap: flick_time=0.
	last_tap=tapping
	var before=flick_time
	flick_time=stamp if !before or absf(stamp-before)>.17 else lerpf(before+dt,stamp,.2)
	var t=flick_time
	dish.animate(g,t,before,tapping,true,.142*cig.scale.z)
	var reach=Flick.Tray.reach(t,tapping)
	var press=0. if tapping else smoothstep(.83,Flick.Tray.PRESS,t)
	var axis=Vector3(.34,-.44-.24*Flick.Tray.beat(t),.82).lerp(Vector3(.1,-.97,.21),press).normalized()
	var goal=torso.to_local(dish.to_global(dish.tip))-axis*.142*cig.scale.z
	var grip=Vector3(.018,.014,.047)
	var idle=Vector3(-.273,1.36 if seated else 1.228,.312)
	if glass and !down and t<duration-.15: glass.hide()
	cig.visible=tapping or t<Flick.Tray.LET_GO
	ash.visible=t<Flick.Tray.PRESS
	cig.quaternion=Quaternion(Vector3.BACK,axis)
	cig.position=(idle+grip).lerp(goal,reach)
	if !tapping and !cig.visible: goal.y+=.1*smoothstep(1.34,1.53,t)
	return (right if t>.8 else idle).lerp(goal-grip,reach)

func flick_pose(g,right,down,dt):
	var seat=P.SEATS[pose[P.SEAT]]
	if dish and seat!=dish_seat: dish.hide()
	if seat in g.flick.trays and !active and pose[P.CIG] in [0,2] and pose[P.TIME]:
		return table_smoke(g,seat,right,down,dt)
	var stamp=pose[P.TIME]*.01
	if !stamp or active or pose[P.CIG]:
		flick_time=0.
		return right
	var before=flick_time
	# Bridge the gaps between pose packets, including a late first packet.
	flick_time=stamp if absf(stamp-before)>.15 or before==0. else lerpf(before+dt,stamp,.16)
	var t=flick_time
	var wind=smoothstep(0.,Flick.COCK,t)
	var snap=smoothstep(Flick.COCK,Flick.FOLLOW,t)
	var recover=smoothstep(Flick.FOLLOW,Flick.END,t)
	var ready=Vector3(-.273,1.36 if seated else 1.228,.312)
	var cock=Vector3(-.30,1.435,.266)
	var reach=Vector3(-.074,1.51,.541)
	var hand=ready.lerp(cock,wind).lerp(reach,snap)
	if glass and !down and t<.77: glass.hide()
	cig.visible=t<Flick.END
	cig.rotation=Vector3(-.26,.72,.04)
	cig.position=hand+Vector3(.023,.044,.043)
	if t>=Flick.RELEASE:
		if before<Flick.RELEASE:
			cig.position+=cock.lerp(reach,smoothstep(Flick.COCK,Flick.FOLLOW,Flick.RELEASE))-hand
			flick_launch=cig.global_transform
			flick_velocity=global_basis*Vector3(.93,1.23,1.58)
			flick_axis=global_basis*Vector3(-.39,.31,-.87).normalized()
		cig.global_transform=Flick.arc(flick_launch,Vector3.BACK*.071,flick_velocity,flick_axis,t-Flick.RELEASE)
	return hand.lerp(right,recover)

func animate_guest(g,dt):
	dress(g,pose)
	var alpha=1.-exp(-22.*dt)
	checking=lerpf(checking,pose[P.RAISE]*.01,alpha)
	var drag=pose[P.DRAW]*.01
	draw=lerpf(draw,smoothstep(0.,.35,drag)*(1.-smoothstep(.64,1.,drag)),alpha)
	var sip_time=pose[P.SIP]*.0155
	sip=lerpf(sip,smoothstep(.08,.66,sip_time)*(1.-smoothstep(.97,1.52,sip_time)),alpha)
	var lift=smoothstep(0.,.83,checking)
	var offset=gait.pose(avatar,seated)
	head_angle.x=.36*lift+.1*draw-.12*sip
	head_angle.y=.19*lift
	var left=gait.hand(1.)
	var right=gait.hand(-1.)
	if seated:
		left=Vector3(.208,1.321,.425)
		right=Vector3(-.208,1.321,.425)
	left=left.lerp(Vector3(-.05,1.376,.402),lift)
	if watch and Model.pocket(worn):
		left=left.lerp(Vector3(.105,1.307,.377),lift)
		watch.position=Vector3(.102,1.164,.218).lerp(left+Vector3(.006,.083,.052),lift)
		watch.rotation=Vector3(-.16*lift,.14*lift,.07)
		watch.scale=Vector3.ONE*2.13
		watch.open_lid(checking)
	var smoke=pose[P.CIG]>0
	var fireside=pose[P.DOWN]>=2 and P.SEATS[pose[P.SEAT]] in ["floor","sofa"] and g.zone=="roof"
	var down=glass and (fireside or (pose[P.DOWN]==1 and (P.SEATS[pose[P.SEAT]] in g.service.Rest.TABLES)))
	if rest: rest.visible=down
	if smoke and (!glass or down): right=Vector3(-.273,1.228 if !seated else 1.36,.312)
	if glass:
		if !down: right=Vector3(-.263,1.34 if seated else 1.206,.36)
		glass.visible=down or (!active and draw<.1)
		glass.rotation.x=-sip*(.51+.45*(1.-pose[P.FILL]*.01))
		var sp=g.service
		var grip=sp.GRIP_HEIGHT[drink]/sp.SIZE[drink]
		var rim=Vector3(0,sp.TOP[drink],-sp.RIM[drink])
		var idle=right+Vector3(.045,-grip,.053)
		glass.position=idle.lerp(Vector3(-.018,1.633,.154)-glass.basis*rim,sip)
		if down:
			if !rest: rest=sp.Rest.coaster(g,self)
			rest.show()
			rest.global_transform=Transform3D(Basis.IDENTITY,g.rooftop.coaster(g,pose[P.DOWN]-2) if fireside else sp.Rest.point(g,P.SEATS[pose[P.SEAT]],table_slot))
			glass.global_transform=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.96),rest.global_position+Vector3.UP*.009)
		else:
			var toast=g.cheers.guest_lift(g.party,guest_id)
			if toast>0.:
				var goal=g.cheers.rim_target(g.party,guest_id,drink)-Vector3.UP*sp.TOP[drink]*.96
				glass.position=glass.position.lerp(torso.to_local(goal),toast)
			right=glass.position+Service.sip_grip(glass.basis,sip)*Vector3(-.052,grip,-.037)
		var fluid=glass.get_node("Drink")
		fluid.visible=pose[P.FILL]>0
		if fluid.visible: sp.fill_glass(fluid,drink,pose[P.FILL]*.01,elapsed)
	right=right.lerp(Vector3(-.071,1.582,.193),draw)
	var pipe=pose[P.CIG]>=3
	if pipe and !briar:
		briar=preload("res://scripts/briar.gd").new()
		briar.setup(g,torso)
		briar.root.scale=Vector3.ONE*1.38
	if briar:
		briar.root.visible=pipe and !active and (!glass or down or draw>.1)
		briar.root.position=right+Vector3(.002,.038,.055)
		briar.root.rotation=Vector3(.04,PI+.42+.22*draw,-.16)
		briar.burn(pose[P.CIG]==4 and (pose[P.USED]<5 or draw>.1),draw,pose[P.USED])
	if pipe and !active and pose[P.TIME] in range(1,100):
		if !matchstick:
			matchstick=preload("res://scripts/matchstick.gd").new()
			matchstick.setup(g,torso,false)
			matchstick.root.rotation.y=PI
			matchstick.root.scale=Vector3.ONE*1.65
			matchstick.root.position=Vector3(.13,1.49,-.08)
		var moment=pose[P.TIME]*.01
		var wrist=matchstick.pose(moment,matchstick.root.to_local(briar.origin()))
		var raise=smoothstep(0,.1,moment)-smoothstep(.85,1.,moment)
		left=left.lerp(matchstick.root.transform*wrist+Vector3(.047,-.027,0),raise)
	elif matchstick: matchstick.root.hide()
	cig.visible=!pipe and smoke and ((active==2 and pose[P.TIME]>=62) or (!active and (!glass or down or pose[P.DUAL] or draw>.1)))
	cig.position=right+Vector3(.05,.042,-.052)
	cig.scale=Vector3(1.,1.,1.-pose[P.USED]*.114)
	cig.rotation=Vector3(.16,.72,.04)
	if glass and !down and pose[P.DUAL] and draw<=.1:
		cig.position=right+Vector3(-.037,.015,.029)
		cig.rotation=Vector3(-.23,-1.3,.04)
	ash.visible=pose[P.CIG]==2
	right=flick_pose(g,right,down,dt)
	for j in vapor.size():
		var puff=vapor[j]
		puff.visible=pose[P.BREATH]>0 or (ash.visible and cig.visible and pose[P.USED]<5) or (pipe and briar.root.visible and briar.coals.visible)
		if !puff.visible: continue
		var f=fmod(elapsed*1.15+j*.2,1.)
		var exhale=pose[P.BREATH]>0
		var start=Vector3(0,1.635,.16) if exhale else cig.transform*Vector3(0,0,.15)
		if pipe and !exhale: start=torso.to_local(briar.origin())
		puff.position=start+Vector3(.026*sin(f*5+j),.35*f,.49*f if exhale else .04*f)
		puff.pixel_size=(.058+f*(.39 if exhale else .12))/128.
		puff.modulate=Color(.9,.94,1.,.39*(1.-f))
	if props:
		var target=pose[P.TIME]*.01
		playhead=target if absf(target-playhead)>.16 else lerpf(playhead,target,alpha)
		var progress=playhead
		var up=props.pose(progress)
		var p=props.root
		if active==1:
			right=right.lerp(Vector3(-.157,1.342,.354),up)
			p.position=right+Vector3(.021,.082,.064)
		elif active==2:
			left=left.lerp(Vector3(.143,1.274,.372),up)
			p.position=left+Vector3(0,.024,.058)
			if props.is_case():
				p.rotation.y=PI
				p.position=left+Vector3(-.071,.062,.066)
				var reach=smoothstep(.42,.608,progress)*(1.-smoothstep(.65,.882,progress))
				var filter_pos=p.transform*props.pickup_point()
				right=right.lerp(filter_pos+Vector3(-.043,-.015,.029),reach)
				cig.position=right+Vector3(.036,.023,.026)
				cig.rotation.x=lerpf(cig.rotation.x,1.56,reach)
			elif progress>.45:
				right=right.lerp(p.position+Vector3(-.052,.137,.01),up)
				cig.position=right+Vector3(.036,.023,.026)
		elif active==3:
			p.position=Vector3(0,1.32-.31*(1.-up),.399)
			p.rotation.x=-.62
			left=left.lerp(p.transform*props.card_tips[0]+Vector3(.049,0,-.033),up)
			right=right.lerp(p.transform*props.card_tips[1]+Vector3(-.049,0,-.033),up)
		elif active==Props.BEER:
			var beer=props.beer
			var seconds=progress*beer.DURATION
			var tilt=beer.sip(seconds)
			var cast=smoothstep(3.43,3.67,seconds)
			var wind=sin(PI*smoothstep(3.27,beer.RELEASE,seconds))
			var lift_bottle=smoothstep(0.,.38,seconds)-smoothstep(3.66,4.08,seconds)
			p.rotation=Vector3(-tilt*(1.36+.55*smoothstep(beer.DRINK,beer.EMPTY,seconds))+.58*cast,0.,.23*wind)
			var rest=Vector3(-.15-.15*wind-.12*cast,1.34+.15*cast,.41-.16*wind+.13*cast)
			var mouth=Vector3(0,1.58,.133)-p.basis*beer.LIP
			p.position=(right+Vector3(.04,.03,.055)).lerp(rest.lerp(mouth,tilt),lift_bottle)
			right=p.position+Vector3(-.04,-.03,-.055)
			left=left.lerp(p.position+Vector3(.062,.111+.066*smoothstep(.54,.65,seconds),-.02),beer.flick(seconds))
			head_angle.x-=.18*tilt
			beer.flight(p,seconds,false)
			up=1.
		elif active==7:
			var f=props.trick(progress)
			right=right.lerp(Vector3(-.188+.113*f.x,1.34+.108*f.x-.035*f.z,.407+.044*f.x),up)
			p.position=right+Vector3(.047,.009,.113)
			p.rotation=Vector3(-.12,PI+.28*f.x,.44*f.y-.39*f.z)
		elif active==6:
			var tilt=props.swig(progress)
			right=right.lerp(Vector3(-.18,1.311,.367).lerp(Vector3(-.085,1.54,.37),tilt),up)
			p.rotation.x=-tilt*1.4
			p.position=right+Vector3(.02,.034,.01)
		else:
			right=right.lerp(Vector3(-.166,1.29,.384),up)
			p.position=right+Vector3(.006,.074,.018)
			p.rotation.x=.27
		p.visible=up>.09
	result.visible=active in [4,5] and playhead>=.64
	if result.visible: result.text="Heads" if active==4 else "Tails"
	if pose[P.FLOW] and !seated and same_room:
		stream.running=true
		stream.tick(g,self,global_position,rotation.y-PI,pose[P.AIM]*.01-1.4,dt,false)
	else: stream.stop()
	var eating=pose[P.FOOD] if same_room and g.zone=="cinema" and !active and !pose[P.RAISE] and !pose[P.DRAW] and !pose[P.SIP] else 0
	if eating!=food:
		food=eating
		if packet: packet.queue_free()
		if morsel: morsel.queue_free()
		packet=null
		morsel=null
		snack_time=0.
		if food>0 and food<5:
			packet=g.snacks.candy(g,torso,Vector3.ZERO,2) if food==2 else g.snacks.tub(g,torso,Vector3.ZERO)
			packet.scale=Vector3.ONE*(.81 if food==2 else .74)
			g.batch(packet)
		if food in [1,2,5,6]:
			morsel=g.snacks.bite(g,torso,2 if food==2 else 0)
			morsel.scale=Vector3.ONE*1.74
	if food:
		if glass: glass.hide()
		cig.hide()
		if briar: briar.root.hide()
		var t=pose[P.BITE]*.01
		snack_time=lerpf(snack_time,t,alpha) if absf(t-snack_time)<.2 else t
		var hands=snack_pose(left,right,snack_time)
		left=hands[0]
		right=hands[1]
	head_angle.x+=mirror_pitch
	if shades.active:
		var guide=smoothstep(.27,.52,shades.t)*(1.-smoothstep(.54,.8,shades.t))
		head_angle.x=lerpf(head_angle.x,.073,guide)
	avatar.turn("Head",Basis.from_euler(head_angle))
	if shades.active: shade_wrist=shades.place(avatar)
	else: shades.restore(avatar)
	arm_pose(0,left,lift,dt)
	arm_pose(1,right,0.,dt)
	torso.position=offset
	var sway=sin(elapsed*1.47)*pose[P.BUZZ]*.00065
	torso.rotation.z=sway
	torso.position.x+=.879*sway

func snack_pose(left,right,t):
	# Local +X is the player's left. The nearer hand passes the tub across
	# the armrest, or reaches over it when accepting somebody else's offer.
	var side=1. if food in [3,5] else -1.
	var passing=food in [3,4]
	var reach=smoothstep(.0,.31,t)
	var lift=reach if passing else reach*(1.-smoothstep(.72,1.04,t))
	if passing:
		var pos=Vector3(.486*side,1.318,.361)
		packet.position=pos+Vector3(-side*.21,-.36,-.054)*(1.-reach)
		packet.rotation.z=-side*.085
		var grip=packet.position+Vector3(-side*.102,.104,.011)
		if side>0: left=left.lerp(grip,reach)
		else: right=right.lerp(grip,reach)
		head_angle.y=.57*reach*side
		head_angle.x=.16*reach
		return [left,right]
	var take=Vector3(.54*side,1.58,.35)
	if packet:
		packet.position=Vector3(.107,1.147 if food==2 else 1.031,.376)-Vector3.UP*.33*(1.-lift)
		packet.rotation=Vector3(-.41,.62,.086) if food==2 else Vector3(.11,.21,.086)
		left=left.lerp(packet.position+Vector3(.12,-.057 if food==2 else .102,0),lift)
		take=packet.position+Vector3(-.055,.109 if food==2 else .271,.009)
	var to_mouth=smoothstep(.305,.688,t)
	var bite=take.lerp(Vector3(0,1.627,.16),to_mouth)+Vector3.UP*.082*sin(PI*to_mouth)
	var fingers=bite+Vector3(.047*side,-.024,.05)
	var hand=lift if t<.688 else 1.-smoothstep(.688,1.04,t)
	if side>0: left=left.lerp(fingers,hand)
	else: right=right.lerp(fingers,hand)
	morsel.position=bite
	morsel.visible=t>=.284 and t<.704
	head_angle.x=.22*lift*(1.-to_mouth)-.072*sin(PI*smoothstep(.644,.963,t))
	head_angle.y=side*lift*(.48 if food>=5 else .11)*(1.-to_mouth)
	return [left,right]

func update_pose(g,net,id,info,dt):
	var z=info[0]
	same_room=z==g.zone
	var poker=net.owners.find(id)
	var at_poker=poker>=0 and z=="bar"
	var slot=posmod(poker-maxi(0,net.seated),8)
	table_slot=slot
	if at_poker: g.poker.patrons[slot].hide()
	pose=info[3] if info.size()>3 else P.DEFAULT
	var old_look=avatar.appearance
	avatar.set_appearance(pose.slice(P.LOOK))
	var seat=P.SEATS[pose[P.SEAT]]
	var at_table=seat in net.House.GAMES and z=="casino"
	var table_offset=g.SECOND if info[1].z<g.SECOND.z*.5 else Vector3.ZERO
	var common=at_table and seat==g.seat and net.live.rows.has(id)
	var same=g.screen=="play" and g.adjacent(g.zone,z)
	var dest=Vector3(info[1].x,clampf(info[1].y-1.72,0.,3.6) if z=="library" else 0.,info[1].z)
	var angle=info[2]+PI
	if z=="cinema": dest.y=clampf(info[1].y-1.72,0.,g.cinema.floorplan.RISE+g.cinema.floorplan.DECK+.72)
	var lift=g.club.elevator
	if lift.moving and z==lift.active and lift.inside(z,info[1]):
		dest.y+=lift.cars[z].position.y
	seated=at_poker or at_table
	if z=="cinema" and seat=="film":
		seated=true
		dest=g.cinema.nearest(info[1])+Vector3(0,-.078,0)
		angle=g.roots.cinema.rotation.y+PI
	elif z in ["bar","casino","coin","roof","library","cinema"] and seat=="sofa":
		seated=true
		var couch=g.rooftop.chair_at(info[1],info[2]) if z=="roof" else g.lounge.closest(info[1])
		if z=="bar": couch=g.hospitality.vesper.closest(info[1])
		if z=="casino": couch=g.gallery_details.closest(info[1])
		if z=="library": couch=g.library.seat_at(info[1],info[2])
		if z=="cinema": couch=g.cinema.palace.shops.closest_seat(info[1])
		dest=couch.to_global(Vector3(0,-.056,.15))
		angle=couch.global_rotation.y
	elif z=="coin" and seat in ["pool0","pool1"]:
		var others=[]
		for who in net.positions:
			var v=net.positions[who]
			if v.size()>=4 and v[0]==z and v[3][P.SEAT]==pose[P.SEAT] and who!=net.me: others.append(who)
		others.sort()
		table_slot=clampi(others.find(id),0,6)
	elif at_poker:
		var chair=g.poker.patrons[slot]
		dest=chair.global_position
		angle=chair.global_rotation.y
	elif at_table and seat=="baccarat":
		table_slot=net.live.rows[id].get("color",posmod(id,4)) if common else posmod(id,4)
		var chair=g.four.SEATS[clampi(table_slot,0,3)]
		dest=g.BAC+table_offset+chair.rotated(Vector3.UP,PI)
		angle=atan2(chair.x,chair.z+.31)
	elif at_table:
		var origin={"roulette":g.ROU,"blackjack":g.BJ,"baccarat":g.BAC,"toss":g.TOSS}[seat]+table_offset
		var peers=[]
		for who in net.positions:
			var v=net.positions[who]
			if v.size()>=4 and v[0]==z and v[3][P.SEAT]==pose[P.SEAT] and who!=net.me and absf(v[1].z-info[1].z)<10.: peers.append(who)
		peers.sort()
		var seat_index=maxi(0,peers.find(id))
		table_slot=mini(seat_index,6)
		var side=1 if seat_index%2==0 else -1
		var a=side*[2.16,2.61,1.71,1.24][mini(3,seat_index/2)]
		if seat=="baccarat": a+=PI
		dest=origin+Vector3((1.81 if seat=="toss" else 1.96)*sin(a),0,1.61*cos(a))
		angle=a+PI
	var toast=g.cheers.guest_lift(net,id)
	if toast>0:
		var facing=net.positions[g.cheers.pairs[id][0]][1]-info[1]
		angle=lerp_angle(angle,atan2(facing.x,facing.z),toast)
	var show_here=same and (g.seat in ["floor","sofa","film"] or (z=="coin" and seat==g.seat and seat in ["pool0","pool1"]) or (at_poker and g.seat=="holdem") or common) and g.cam.global_position.distance_to(dest+Vector3.UP*1.55)>.66
	if show_here and z=="coin" and seat in ["pool0","pool1"]:
		var pool_index=int(seat.right(1))
		var pool=g.lounge.pools[pool_index]
		# Keep standing spectators at the rail out of the overhead match view.
		# The active opponent has a separate, cue-aligned model.
		if g.seat==seat and g.lounge.duels.states[pool_index].phase=="play": show_here=false
		elif pool.bridge.visible and pool.shooting_guest==id: show_here=false
	if !show_here:
		stream.stop()
		hide()
		return
	var delta=dest-position
	var snap=!visible or delta.length()>2. or previous!=pose[P.SEAT]
	var last=position
	# Keep velocity continuous between Party position updates so each
	# packet doesn't start a burst of fast steps followed by a slowdown.
	if snap or seated:
		follow_velocity=Vector3.ZERO
		position=dest if snap else position.lerp(dest,1.-exp(-16.*dt))
	else:
		var decay=exp(-23.*dt)
		var rate=follow_velocity-23.*delta
		position=dest+(rate*dt-delta)*decay
		follow_velocity=(follow_velocity-23.*rate*dt)*decay
	rotation.y=angle if snap else lerp_angle(rotation.y,angle,1.-exp(-19.*dt))
	if snap: shades.active=false
	else:
		shades.change(old_look,avatar.appearance,(pose[P.GLASS]>=0 and !pose[P.DOWN]) or pose[P.CIG]>0)
		if pose[P.PROP] or pose[P.FOOD] or pose[P.RAISE]: shades.active=false
		shades.advance(dt)
	if snap or seated: gait.reset()
	else: gait.advance(basis.transposed()*(position-last),dt)
	previous=pose[P.SEAT]
	elapsed+=dt
	tag.visible=!seated or g.seat=="floor"
	show()
	animate_guest(g,dt)
