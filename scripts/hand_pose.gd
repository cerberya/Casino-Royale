extends Node3D
## One extraction of Royale's actual hand. Poses are wrist frames and rotations
## over the same 21 bind joints. Only the wrist frame is mirrored for a left hand.
const HAND = preload("res://art/player/royale_hand.glb")
const NAMES = ["Index","Middle","Ring","Little","Thumb"]
static var poses: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/player/grips.json"))
var skeleton: Skeleton3D
var joints := []
var axes := []
var neutral := []
var profile := ""
var split_amount := -1.
var anchors := []
var wrist_tip: Vector3
var cuff_end: Vector3

func vec(v: Array) -> Vector3:
	return Vector3(v[0],v[1],v[2])

func setup(key: String, material: ShaderMaterial) -> void:
	var model = HAND.instantiate()
	add_child(model)
	skeleton = model.find_children("*","Skeleton3D",true,false)[0]
	for mesh in model.find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.material_override=material
	for i in poses.names.size():
		var joint=skeleton.find_bone(poses.names[i])
		assert(joint>=0)
		joints.append(joint)
		axes.append(vec(poses.axes[i]).normalized())
		neutral.append(Quaternion.IDENTITY)
	fit(key)

func fit(key: String) -> void:
	if key==profile and split_amount<0.: return
	split_amount=-1.
	profile=key
	var data=poses[key]
	var b=data.basis
	transform=Transform3D(Basis(vec(b[0]),vec(b[1]),vec(b[2])).orthonormalized(),vec(data.wrist))
	wrist_tip=position+basis.z*.005
	cuff_end=position+basis.z*.043
	anchors.clear()
	for point in data.pads: anchors.append(vec(point))
	for i in joints.size():
		var q=data.rotation[i]
		neutral[i]=Quaternion(q[0],q[1],q[2],q[3]).normalized()
		skeleton.set_bone_pose_rotation(joints[i],neutral[i])
	# Pin a prop to the fleshy part of a distal phalanx through subsequent flexion.
	for n in 5:
		var joint=joints[mini(5+4*n,20)]
		anchors[n]=(transform*skeleton.get_bone_global_pose(joint)).affine_inverse()*anchors[n]

func pad(n:int) -> Vector3:
	var joint=joints[mini(5+4*n,20)]
	return transform*skeleton.get_bone_global_pose(joint)*anchors[n]

func cards(amount:float) -> void:
	# Interpolate between the full deck and a half stack while retaining bone lengths.
	if amount<=.001 or amount>=.999:
		fit("packet_half" if amount>.5 else "cards")
		return
	if is_equal_approx(split_amount,amount): return
	split_amount=amount
	profile="packet_half" if amount>.5 else "cards"
	var whole=poses.cards
	var half=poses.packet_half
	var a=whole.basis
	var b=half.basis
	var start=Basis(vec(a[0]),vec(a[1]),vec(a[2])).orthonormalized()
	var end=Basis(vec(b[0]),vec(b[1]),vec(b[2])).orthonormalized()
	transform=Transform3D(start.slerp(end,amount),vec(whole.wrist).lerp(vec(half.wrist),amount))
	for i in joints.size():
		var f=whole.rotation[i]
		var h=half.rotation[i]
		neutral[i]=Quaternion(f[0],f[1],f[2],f[3]).normalized().slerp(Quaternion(h[0],h[1],h[2],h[3]).normalized(),amount)
		skeleton.set_bone_pose_rotation(joints[i],neutral[i])

func bend(i:int,angle:float,fan:float=0.) -> void:
	var q:Quaternion=neutral[i]
	if fan: q=Quaternion(Vector3.UP,fan)*q
	skeleton.set_bone_pose_rotation(joints[i],q*Quaternion(axes[i],angle))

func finger(n:int,curl:float,spread:=0.) -> void:
	var start=2+4*n
	# Preserve the base at a firm grip. Spread at the knuckle, then bend
	# about each phalanx's own lateral axis in the original character rig.
	bend(start,curl*.065)
	bend(start+1,curl*.35,spread)
	bend(start+2,curl*.39)
	bend(start+3,curl*.195)

func thumb(amount:float,swing:=0.) -> void:
	# Prop poses already contain the opposed thumb. Roll the base back when
	# opening, keeping the last two joints as hinges along their local axes.
	var a:=amount*.33
	var sweep:=Quaternion(Vector3.UP,swing)
	var roll:=Quaternion(vec(poses.thumb_axis).normalized(),amount*.59)
	skeleton.set_bone_pose_rotation(joints[18],sweep*neutral[18]*Quaternion(axes[18],a)*roll)
	bend(19,amount*.41)
	bend(20,amount*.26)

func strike_wheel(t:float) -> void:
	# Approach after the lid clears, roll over the wheel, then settle.
	var frames=poses.lighter.strike
	var ramp=[smoothstep(.181,.234,t),smoothstep(.23,.266,t),smoothstep(.264,.304,t)]
	for i in 3:
		var pose:Quaternion=neutral[18+i]
		for step in 3:
			var q=frames[step][i]
			pose=pose.slerp(Quaternion(q[0],q[1],q[2],q[3]).normalized(),ramp[step])
		# Retract over the rim before settling on the case.
		var back=frames[0][i]
		var approach:=Quaternion(back[0],back[1],back[2],back[3]).normalized()
		pose=pose.slerp(approach,smoothstep(.315,.356,t))
		pose=pose.slerp(neutral[18+i],smoothstep(.356,.402,t))
		skeleton.set_bone_pose_rotation(joints[18+i],pose)

func grasp(curl:float,opposition:float,fan:=0.) -> void:
	for i in 4: finger(i,curl*(.75+.13*i),fan*(1.5-i))
	thumb(opposition,fan*.47)
