extends RefCounted
## t runs from pocket to face. Reversing midway keeps the same hinge and wrist.
const Fit=preload("res://scripts/shade_grip.gd")
const Look=preload("res://scripts/appearance.gd")
const Wardrobe=preload("res://scripts/wardrobe.gd")
const FRONT=Basis(Vector3.LEFT,Vector3.UP,Vector3.FORWARD)
const REFLECT=Basis(Vector3.LEFT,Vector3.UP,Vector3.BACK)
const CENTER=Vector3(0.,1.71,.109)
const DURATION=1.52
var progress:=0.
var t:=0.
var active:=false
var putting_on:=false
var left:=false
var style:=0
var fit:Array
var hinge:Vector3
var carried:MeshInstance3D
var conversions={}

func begin(id,on,use_left):
	if !id: return
	if !active or style!=id:
		left=use_left
		progress=0. if on else 1.
		t=progress
	style=id
	putting_on=bool(on)
	fit=Fit.PILOT if style<=4 else Fit.CLASSIC
	hinge=Vector3(.073,.006 if style<=4 else .009,.017)
	active=true

func advance(dt):
	if !active: return
	progress=move_toward(progress,float(putting_on),dt/DURATION)
	# Spend more of the cycle guiding the open temples over the ears.
	t=progress+.068*sin(progress*TAU)
	if progress==float(putting_on):
		active=false
		t=progress

func change(old,values,use_left):
	# Only the worn edge triggers a reach. Initial snapshots and changes
	# between two already worn swatches just fit the requested pair.
	if !old:
		active=false
	elif old[Look.WORN]!=values[Look.WORN]:
		var id=values[Look.SHADES] if values[Look.WORN] else old[Look.SHADES]
		begin(id,values[Look.WORN],use_left)
	elif old[Look.SHADES]!=values[Look.SHADES]:
		active=false

func mirror() -> Basis:
	return REFLECT if left else Basis.IDENTITY

func open_amount() -> float:
	return 1.-smoothstep(.11,.187,t)+smoothstep(.681,.759,t)

func blending() -> float:
	return smoothstep(.0,.154,t)*(1.-smoothstep(.782,1.,t))

func mesh_offset() -> Transform3D:
	# Reflect the grip only. Both eyes use the original, unmirrored mesh.
	return Transform3D(mirror()*FRONT,-hinge-mirror()*FRONT*CENTER)

func hand_offset() -> Transform3D:
	var wrist:Transform3D=fit[0]
	var leave=smoothstep(.708,.88,t)
	wrist.origin+=Vector3(.087,-.051,-.037)*leave+Vector3(.025,-.018,-.01)*(1.-smoothstep(.1,.18,t))
	return wrist

func attach(torso):
	carried=MeshInstance3D.new()
	carried.name="Sunglasses in hand"
	carried.hide()
	torso.add_child(carried)

func restore(avatar):
	carried.hide()
	avatar.outfit.shades.visible=avatar.appearance[Look.WORN]!=0

func rotation() -> Basis:
	var lift=smoothstep(.176,.497,t)
	var tip=sin(PI*smoothstep(.45,.67,t))
	return Basis.from_euler(Vector3(1.44*(1.-smoothstep(.185,.554,t))+.045*tip,.16*(1.-lift),-.25*(1.-lift)))

func world_frame(avatar) -> Transform3D:
	# First bring the hooks clear of the ears, then lower the frames.
	var lift=smoothstep(.176,.497,t)
	var extend=smoothstep(.168,.37,t)
	var slide=smoothstep(.468,.655,t)
	var tip=sin(PI*smoothstep(.45,.67,t))
	var settle=1.-smoothstep(.65,.696,t)
	var p=Vector3(lerpf(-.105,0.,lift),lerpf(1.162,1.71,lift)+.016*tip,
		.304+.075*extend-.27*slide+.006*tip*settle)
	var axis=mirror()*rotation()*FRONT*mirror()
	var pose=Transform3D(axis,mirror()*p)
	var head=avatar.limbs["Head"]
	var sk:Skeleton3D=avatar.skeleton
	var head_delta=sk.get_bone_global_pose(head)*sk.get_bone_global_rest(head).affine_inverse()
	pose=Transform3D.IDENTITY.interpolate_with(head_delta,smoothstep(.32,.49,t))*pose
	return pose*Transform3D(mirror(),mirror()*hinge)

func place(avatar) -> Transform3D:
	var frame=world_frame(avatar)
	var on_face=t>=.67
	avatar.outfit.shades.visible=on_face
	if on_face:
		avatar.outfit.shades.mesh=Wardrobe.pattern(Look.SHADES,style)
	carried.visible=t>.14 and !on_face
	if carried.visible:
		carried.mesh=Wardrobe.pattern(Look.SHADES,style)
		carried.transform=frame*mesh_offset()
		carried.transparency=1.-smoothstep(.14,.197,t)
	return frame*hand_offset()

func joint_map(actor,side):
	# Convert the wrist-relative hand extraction back to each full-body
	# bind frame. The left hand has the opposite lateral axis.
	if conversions.has(side): return conversions[side]
	var sk:Skeleton3D=actor.skeleton
	var wrist=sk.get_bone_global_rest(actor.limbs[side+"Wrist"]).basis
	var axes=mirror()*Basis(Vector3.RIGHT,-PI/2)*wrist.transposed()
	var result=[]
	for item in fit[1]:
		var joint=actor.limbs[side+item[0]]
		var parent=sk.get_bone_parent(joint)
		var a=axes*sk.get_bone_global_rest(parent).basis
		var b=axes*sk.get_bone_global_rest(joint).basis
		result.append([joint,a.transposed(),b])
	conversions[side]=result
	return result

func reach(actor,side,wrist,target,forward,normal,pole,grip):
	var blend=blending()
	var palm=wrist.origin-wrist.basis.z*.074
	var weight=sin(PI*blend)
	var sign_x=1. if left else -1.
	target=target.lerp(palm,blend)+Vector3(.027*sign_x,0.,.102 if t<.5 else .18)*weight
	# Pass the palm forward between the lowered and raised poses. A
	# direct wrist slerp can take the shorter arc backwards through the arm.
	var start=actor._frame(forward,normal)
	var goal=actor._frame(-wrist.basis.z,wrist.basis.y)
	var guide=actor._frame(Vector3.BACK,Vector3(sign_x,.08,0.))
	var mid=start.slerp(guide,blend)
	var axes=mid.slerp(guide.slerp(goal,blend),blend)
	var high=smoothstep(1.14,1.56,target.y)
	pole=pole.lerp(Vector3(.5*sign_x,-1.,lerpf(-.72,.33,high)),blend)
	actor.last_grip.erase(side)
	var pose=actor.reach(side,target,axes.y,axes.z,pole,grip)
	var map=joint_map(actor,side)
	var sk:Skeleton3D=actor.skeleton
	for digit in ["Index","Middle","Ring","Little"]:
		var base=actor.limbs[side+digit+"Base"]
		var rest=sk.get_bone_rest(base).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(base,sk.get_bone_pose_rotation(base).slerp(rest,blend))
	for i in map.size():
		var item=fit[1][i]
		var q=item[1].slerp(item[2],open_amount())
		var joint=map[i][0]
		var local=map[i][1]*Basis(q)*map[i][2]
		sk.set_bone_pose_rotation(joint,sk.get_bone_pose_rotation(joint).slerp(local.orthonormalized().get_rotation_quaternion(),blend))
	# Reapply the ordinary grip when the prop is released or interrupted.
	actor.last_grip.erase(side)
	return pose
