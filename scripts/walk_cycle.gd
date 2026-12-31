extends RefCounted
## One revolution is a left and right step. Phase follows horizontal travel,
## including wall slides. The mirror and footstep sounds share this cycle.
const SOLE_MM=[Vector2(-85.6,1.24),Vector2(135.5,0.),Vector2(181.1,1.73),Vector2(192.7,2.63),
	Vector2(201.5,4.14),Vector2(218.3,8.87),Vector2(224.,11.11),Vector2(226.4,13.06)]
var phase:=0.
var weight:=0.
var blend:=0.
var run:=0.
var speed:=0.
var direction:=Vector3.BACK
var facing:=0.
var reverse:=false

func reset():
	phase=0.
	weight=0.
	blend=0.
	run=0.
	speed=0.
	direction=Vector3.BACK
	facing=0.
	reverse=false

func length_m() -> float:
	return lerpf(1.60,2.32,run)

func advance(local:Vector3,dt:float) -> bool:
	if dt<=0.: return false
	local.y=0.
	var distance=local.length()
	var pace=minf(5.2,distance/dt)
	var started=blend==0.
	speed=lerpf(speed,pace,1. if started else 1.-exp(-11.*dt))
	blend=move_toward(blend,clampf((speed-.02)/1.13,0.,1.) if pace>.02 else 0.,dt*(5.2 if pace>.1 else 4.2))
	weight=smoothstep(0.,1.,blend)
	if weight==0.:
		reset()
		return false
	if distance>.0001:
		# Pass through zero on reversals instead of snapping both feet across.
		var heading=local/distance
		direction=direction.lerp(heading,1. if started else 1.-exp(-19.*dt))
		# Face mostly forward while sidestepping and let the hips turn into
		# the crossing step. Hysteresis avoids flipping at a near lateral angle.
		if absf(heading.z)>.33 or started: reverse=heading.z<-.05
		var steer=heading*(-1. if reverse else 1.)
		var target=clampf(atan2(steer.x,steer.z)*.78,-.99,.99)
		facing=lerpf(facing,target,1. if started else 1.-exp(-14.*dt))
	run=move_toward(run,smoothstep(2.95,4.55,speed),dt*5.)
	var before=phase
	phase=fposmod(phase+minf(distance,dt*5.8)*TAU/length_m(),TAU)
	return (before<PI)!=(phase<PI)

func sway() -> float:
	return sin(phase)*weight

func forward_amount() -> float:
	return direction.dot(Vector3(sin(facing),0.,cos(facing)))

func drive() -> float:
	return cos(phase-.21)*weight*forward_amount()

func hand(s:float) -> Vector3:
	var swing=-s*drive()
	var bend=swing*smoothstep(0.,.35,swing)
	var height=.893-.028*weight+.031*swing*swing+.075*bend+run*weight*(.082+.102*bend)
	var reach=.048+swing*(.192+.075*run)+run*weight*.092
	return Vector3(s*(.294-.025*bend),height,reach).rotated(Vector3.UP,facing*.36*weight)

func relaxed_direction(s:float) -> Vector3:
	return Vector3(s*.085,-1.,.08-.38*s*drive()+.72*run*weight).rotated(Vector3.UP,facing*.36*weight)

# Foot origin and pitch around the heel on landing and toe at push-off.
# During support the horizontal displacement cancels the root's travel.
func contact(s:float) -> Array:
	var u=fposmod(phase/TAU+(.5 if s<0. else 0.),1.)
	var support=lerpf(.51,.365,run)
	var t=clampf((u-support)/(1.-support),0.,1.)
	var along=length_m()*(support*.5-u+smoothstep(0.,1.,t))
	var heel=1.-smoothstep(0.,.105,u)+smoothstep(.79,.985,u)
	var toe=smoothstep(support-.144,support+.06,u)*(1.-smoothstep(support+.06,.83,u))
	var along_foot=forward_amount()
	var tilt=(toe*(.48+.43*run)-heel*.205) if along_foot>=0. else (heel*.29-toe*.24)
	tilt*=weight*absf(along_foot)
	# The shoe sole curves up at the tip. Sample the lower outline of
	# the actual shoe in ankle space as the contact point rolls forward.
	var pivot=.212 if tilt>0. else -.0856
	var roll=Vector3(0.,0.,.096*sin(tilt)+pivot*(1.-cos(tilt)))
	var rise=0.
	var normal=Vector2(sin(tilt),-cos(tilt))
	for p in SOLE_MM: rise=maxf(rise,p.dot(normal))
	roll.y=rise*.001-.096*(1.-cos(tilt))
	var turn=Basis(Vector3.UP,facing)
	var spread=.09+.015*absf(direction.x)
	var target=turn*Vector3(s*spread,.096,-.034)+direction*along
	target.y+=(.078+.12*run)*pow(sin(t*PI),2)
	var rest=Vector3(s*.183,.096,-.067)
	var foot=rest.lerp(target,weight)+turn*roll
	var axes=Basis(Vector3.UP,facing*weight-s*weight*.13)
	return [foot,axes*Basis(Vector3.RIGHT,tilt)]

# Two rigid segments reach a planted ankle. The pole always points toward
# the toe, so the knee tracks forward even during reverse and lateral steps.
func leg(actor,side,foot,offset,axes):
	var sk:Skeleton3D=actor.skeleton
	var upper=actor.limbs[side+"Thigh"]
	var lower=actor.limbs[side+"Shin"]
	var shoe=actor.limbs[side+"Foot"]
	var hip=sk.get_bone_global_pose(upper).origin
	var shin_rest=sk.get_bone_global_rest(lower).origin
	var a=shin_rest-sk.get_bone_global_rest(upper).origin
	var b=sk.get_bone_global_rest(shoe).origin-shin_rest
	var delta=foot[0]-offset-hip
	var dir=delta.normalized()
	var d=clampf(delta.length(),.08,a.length()+b.length()-.00001)
	var h=(d*d+a.length_squared()-b.length_squared())/(2.*d)
	var pole=axes.z.slide(dir).normalized()
	var knee=dir*h+pole*sqrt(maxf(0.,a.length_squared()-h*h))
	actor.turn(side+"Thigh",Basis(Quaternion((axes*a).normalized(),knee.normalized()))*axes)
	actor.turn(side+"Shin",Basis(Quaternion((axes*b).normalized(),(dir*d-knee).normalized()))*axes)
	actor.turn(side+"Foot",foot[1])

func pose(actor,seated:bool) -> Vector3:
	if weight==0. or seated:
		for bone in ["Hips","Spine","Chest"]: actor.turn(bone,Basis.IDENTITY)
		actor.stride(0.,seated)
		return Vector3(0,-.251 if seated else 0.,0)
	var yaw=facing*weight
	var twist=drive()*(.081+run*.05)
	var lean=(.045+.104*run)*weight
	var shift=sway()
	actor.turn("Hips",Basis.from_euler(Vector3(0.,yaw-twist,.021*shift)))
	actor.turn("Spine",Basis.from_euler(Vector3(lean*.55,yaw*.70,0.)))
	actor.turn("Chest",Basis.from_euler(Vector3(lean,yaw*.36+twist,-.016*shift)))
	var axes=Basis(Vector3.UP,yaw)
	var left=contact(1.)
	var right=contact(-1.)
	var drop=.044+.014*cos(2.*phase-.16)-run*.021*sin(2.*phase-1.12)
	var offset=axes*Vector3(.016*shift,-weight*drop,0.)
	# Lower the pelvis just enough to keep both soles reachable. A smooth
	# minimum avoids a snap to a locked knee at the limits of the stride.
	for side in ["Left","Right"]:
		var foot=left if side=="Left" else right
		var hip=actor.skeleton.get_bone_global_pose(actor.limbs[side+"Thigh"]).origin
		var delta=hip+offset-foot[0]
		var limit=sqrt(maxf(.001,.873*.873-delta.x*delta.x-delta.z*delta.z))
		var excess=delta.y-limit
		offset.y-=.5*(excess+sqrt(excess*excess+.000144*weight))
	leg(actor,"Left",left,offset,axes)
	leg(actor,"Right",right,offset,axes)
	return offset
