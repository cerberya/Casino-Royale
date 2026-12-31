extends RefCounted

# Foyer-local waypoints. Keep the centre aisle clear at both thresholds.
const ROUTE=[
	Vector2(-6,4.6),Vector2(-3.3,2.6),Vector2(-3.2,-3.7),
	Vector2(0,-7.4),Vector2(0,-21.6),Vector2(1.45,-24.8),
	Vector2(0,-19),Vector2(0,-7.4),Vector2(3.3,-3.8),
	Vector2(4.6,0),Vector2(15.6,0),Vector2(5.2,0),
	Vector2(3.3,3.6),Vector2(1.6,5.1),Vector2(-2.2,5.1),
	Vector2(-6,4.7),Vector2(-6.17,8.29)]
var rig: Skeleton3D
var obstacle
var spot
var legs=[]
var index=0
var delay=6.
var distance=0.
var speed=0.
var arms_down=0.
const BREAKS=[2,5,10,14,16]
var drinking=false
var elapsed=0.
var glass: Node3D
var room="foyer"
var head_joint:int

# Optics uses host-local coordinates for the glass and cigarette.
func head_position():
	return rig.transform*rig.get_bone_global_pose(head_joint).origin

func setup(g,sk):
	rig=sk
	obstacle=g.obstacles.back()
	spot=g.spots.foyer.back()
	for side in [".L",".R"]:
		var chain=[]
		for part in ["Thigh","Shin","Foot","Upper arm","Forearm","Hand"]:
			chain.append(rig.find_bone(part+side))
		legs.append(chain)

func stop():
	arms_down=0.
	speed=0.
	drinking=false
	if glass: glass.hide()
	rig.reset_bone_poses()

func tick(g,f,dt):
	var body=f.host
	if drinking:
		sip(g,f,dt)
		return
	var p=Vector2(body.position.x,body.position.z)
	var delta=ROUTE[index]-p
	var yaw=atan2(delta.x,delta.y)
	var player=g.walk-body.global_position
	player.y=0
	var close=player.length()<1.65 and g.seat=="floor"
	if delay>0. or close:
		delay=maxf(0.,delay-dt)
		yaw=atan2(player.x,player.z) if close else (PI-.32 if index==0 else body.rotation.y)
	body.rotation.y=rotate_toward(body.rotation.y,yaw,dt*2.45)
	var wait_here=delay>0. or close or absf(angle_difference(body.rotation.y,yaw))>.48
	var target=0. if wait_here else minf(1.12,sqrt(4.8*delta.length()))
	speed=move_toward(speed,target,dt*2.8)
	var step=minf(delta.length(),speed*dt)
	p+=delta.normalized()*step
	body.position=Vector3(p.x,0,p.y)
	distance+=step
	obstacle[0]=Vector2(body.global_position.x,body.global_position.z)
	spot[1]=body.global_position+Vector3.UP*1.6
	var next="casino" if body.global_position.z<g.front.z else ("chronos" if p.x>11 else "foyer")
	if room!=next:
		g.spots[room].erase(spot)
		room=next
		g.spots[room].append(spot)
	# Keep both hands low through turns, easing back only for a real stop.
	var resting=delay>0. or close or (index in BREAKS and delta.length()<.21)
	arms_down=move_toward(arms_down,0. if resting else 1.,dt*3.)
	if speed>0. or arms_down>0.: stride(speed/1.12)
	else: rig.reset_bone_poses()
	if delta.length()-step>.001: return
	speed=0.
	var arrived=index
	index=(index+1)%ROUTE.size()
	if arrived in BREAKS:
		stop()
		delay=randf_range(3.,6.)
		if (arrived==5 and g.zone=="casino") or (arrived==2 and g.zone=="foyer" and randf()<.5):
			f.gesture.start(g)
			f.gesture.time=1.43
		elif arrived==14:
			drinking=true
			elapsed=0.
			sip(g,f,0.)

func sip(g,f,dt):
	if !glass:
		glass=g.service.glasses[0].duplicate(0)
		f.host.add_child(glass)
	elapsed+=dt
	var t=elapsed
	var lift=smoothstep(.5,1.85,t)-smoothstep(2.96,4.3,t)
	var tilt=smoothstep(1.85,2.55,t)-smoothstep(2.62,3.1,t)
	f.head.rotation=Vector3(.12*lift-.16*tilt,-.14,0)
	var lip=f.head.transform*Vector3(.016,.042,.093)
	glass.rotation.x=-.87*tilt
	var rim=glass.basis*Vector3(0,.15,-.07)
	glass.position=Vector3(.39,1.21,.32).lerp(lip-rim,lift)
	glass.position.z+=.12*sin(PI*lift)
	var weight=smoothstep(0.,.48,t)-smoothstep(4.32,4.85,t)
	glass.visible=t>.45 and t<4.38
	f.gesture.arms[0].pose(glass.transform*Vector3(.045,.076,.05),Vector3(-.92,0,.39),glass.basis.y,Vector3.ZERO,weight,weight)
	if t>=4.86: stop()

func rotate_joint(id,rotation):
	var pose=rig.get_bone_global_pose(id)
	pose.basis=rotation*pose.basis
	rig.set_bone_global_pose(id,pose)

func stride(weight):
	rig.reset_bone_poses()
	var phase=fposmod(distance/1.12,1.)
	var sway=sin(TAU*phase)
	var pelvis=rig.find_bone("Pelvis")
	var hips=rig.get_bone_global_rest(pelvis)
	hips.origin+=weight*Vector3(.026*sway,-.055-.021*cos(2.*TAU*phase),0)
	rig.set_bone_global_pose(pelvis,hips)
	rotate_joint(rig.find_bone("Chest"),Basis(Vector3.UP,.082*cos(TAU*phase)*weight))
	for i in 2:
		var chain=legs[i]
		var u=fposmod(phase+.5*i,1.)
		# The stance foot travels backwards at ground speed. Recover in an arc.
		var swing=maxf(0.,2.*u-1.)
		var z=.28-1.12*minf(u,.5)+.56*smoothstep(0.,1.,swing)
		var lift=sin(PI*swing)
		var hip=rig.get_bone_global_pose(chain[0])
		var knee=rig.get_bone_global_rest(chain[1])
		var ankle=rig.get_bone_global_rest(chain[2])
		var thigh=knee.origin-rig.get_bone_global_rest(chain[0]).origin
		var shin=ankle.origin-knee.origin
		var end=ankle.origin+weight*Vector3(0,.106*lift,z)
		var axis=(end-hip.origin).normalized()
		var reach=minf(end.distance_to(hip.origin),thigh.length()+shin.length()-.0001)
		var along=(reach*reach+thigh.length_squared()-shin.length_squared())/(2.*reach)
		var pivot=hip.origin+axis*along+Vector3.BACK.slide(axis).normalized()*sqrt(maxf(0.,thigh.length_squared()-along*along))
		rotate_joint(chain[0],Basis(Quaternion(thigh.normalized(),(pivot-hip.origin).normalized())))
		knee.origin=pivot
		ankle.origin=hip.origin+axis*reach
		knee.basis=Basis(Quaternion(shin.normalized(),(ankle.origin-pivot).normalized()))*knee.basis
		rig.set_bone_global_pose(chain[1],knee)
		ankle.basis=Basis(Vector3.RIGHT,.23*lift*sin(TAU*swing)*weight)*ankle.basis
		rig.set_bone_global_pose(chain[2],ankle)
		# The left elbow is bent outwards in the bind pose. Aim each
		# segment independently, with a slight lag at the wrist.
		var side=1. if i==0 else -1.
		var angle=TAU*u
		var swing_angle=.34*cos(angle)*weight
		for j in [3,4]:
			var joint=rig.get_bone_global_rest(chain[j])
			var rest=rig.get_bone_global_rest(chain[j+1]).origin-joint.origin
			var bend=swing_angle if j==3 else .29*cos(angle-.35)*weight-.24
			var direction=Vector3(side*(.21 if j==3 else .025),-cos(bend),-sin(bend))
			var turn=Quaternion(rest.normalized(),direction.normalized())
			joint.origin=rig.get_bone_global_pose(chain[j]).origin
			joint.basis=Basis(Quaternion.IDENTITY.slerp(turn,arms_down))*joint.basis
			rig.set_bone_global_pose(chain[j],joint)
