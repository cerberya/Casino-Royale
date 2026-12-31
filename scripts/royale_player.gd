extends Node3D
## Owns the replaceable meshes and attachments on one Royale skeleton.

const FINGERS := [&"Index", &"Middle", &"Ring", &"Little", &"Thumb"]
const SEGMENTS := ["Base", "Proximal", "Middle", "Distal"]
const FLEX := [.065, .35, .39, .195]
const THUMB_FLEX := [.33, .41, 0., .26]
const GRIP_RADIANS := [2.12, 2.49, 2.68, 2.83, 1.04]

var skeleton: Skeleton3D
var slots: Dictionary[StringName, Node3D] = {}
var limbs := {}
var last_grip := {}
var last_wrist := {}
const Appearance=preload("res://scripts/appearance.gd")
var appearance=[]
var complexion:ShaderMaterial
var colored_parts=[]
var outfit=preload("res://scripts/wardrobe.gd").new()

const GARMENTS=preload("res://art/player/royale_clothes.glb")
var sections:Dictionary={}
var layers_enabled:=[true,true,true]

func _attach_layers() -> void:
	# Only keep the skinned garment meshes. Named binds use the live skeleton
	# so sleeves, cuffs and shoes always follow the same animation as the body.
	var bundle=GARMENTS.instantiate()
	for piece in bundle.find_children("*","MeshInstance3D",true,false):
		piece.owner=null
		piece.get_parent().remove_child(piece)
		piece.skeleton=NodePath("..")
		skeleton.add_child(piece)
	bundle.free()
	for part in skeleton.find_children("*","MeshInstance3D",true,false):
		sections[String(part.name)]=part
	# Preserve fine lid and lip contours when looking into the mirror.
	sections.Face.lod_bias=3.0
	complexion=ShaderMaterial.new()
	complexion.shader=preload("res://scripts/complexion.gdshader")
	# Material names are shared by the bare body, neck inserts and both hands.
	for part in sections.values():
		for i in part.mesh.get_surface_count():
			var original=part.get_active_material(i)
			var label=original.resource_name
			if label=="Skin":
				part.set_surface_override_material(i,complexion)
			elif label in ["Contour","Iris","Nails","UpperLip","LowerLip","LipSeam","Ivory poplin","Espresso","Umber"]:
				var mat=original.duplicate()
				part.set_surface_override_material(i,mat)
				colored_parts.append([mat,label,original.albedo_color])
	_tint(Appearance.DEFAULT)
	set_layers(true,true,true)

func _tint(values:Array) -> void:
	var skin=Appearance.complexion(values)
	complexion.set_shader_parameter("skin",skin)
	for item in colored_parts:
		var mat:StandardMaterial3D=item[0]
		match item[1]:
			"Espresso","Umber":
				var dye=Color(Appearance.DYES[values[Appearance.HAIR_COLOR]])
				mat.albedo_color=item[2].lerp(dye,.65 if item[1]=="Espresso" else .8)
			"Iris": mat.albedo_color=Appearance.eyes(values)
			"Nails": mat.albedo_color=skin.lerp(Color("f1bdac"),.26)
			"Contour": mat.albedo_color=skin*Color("c69489")
			"UpperLip": mat.albedo_color=skin*Color("daaaa6")
			"LowerLip": mat.albedo_color=skin.lerp(Color("ce776c"),.29)
			"LipSeam": mat.albedo_color=skin*Color("754347")
			"Ivory poplin": mat.albedo_color=item[2]*Appearance.shirt(values)

func set_layers(top:bool,bottom:bool,shoes:bool) -> void:
	layers_enabled=[top,bottom,shoes]
	var suited=top and !appearance.is_empty() and appearance[Appearance.JACKET]!=0
	for key in ["Cuffs","Neckline","CollarInsert","WristSkin"]:
		sections[key].visible=top
	sections.Shirt.visible=top and !suited
	sections.SuitSleeves.visible=suited
	sections.Body.visible=!top
	sections.Trousers.visible=bottom
	sections.Legs.visible=!bottom
	sections.Shorts.visible=!bottom
	sections.Shoes.visible=shoes
	sections.Feet.visible=!shoes
	if outfit.jacket:
		outfit.jacket.visible=suited
		outfit.shirtfront.visible=suited
		outfit.tie.visible=top and appearance[Appearance.TIE]!=0

func set_appearance(values:Array) -> void:
	if values.size()!=Appearance.DEFAULT.size(): values=Appearance.checked(values)
	if appearance==values: return
	if appearance.is_empty(): outfit.install(self)
	appearance=values.duplicate()
	outfit.apply(values)
	_tint(values)
	set_layers(layers_enabled[0],layers_enabled[1],layers_enabled[2])

func _ready() -> void:
	skeleton = find_children("*", "Skeleton3D", true, false)[0]
	for i in skeleton.get_bone_count():
		limbs[skeleton.get_bone_name(i)] = i
	for side in ["Left", "Right"]:
		_add_slot(side + "Watch", side + "Forearm", side + "Wrist")
		_add_slot(side + "Grip", side + "Palm", side + "Palm")
	for slot in ["Hat", "Hair", "FacialHair"]:
		_add_slot(slot, "Head", slot)
	_add_slot(&"Eyewear",&"Head",&"Head")
	_add_slot(&"Tailoring",&"Chest",&"Chest")
	if skeleton.find_bone("Head")>=0: _attach_layers()

func _add_slot(slot: StringName, bone: StringName, anchor: StringName) -> void:
	var joint := skeleton.find_bone(bone)
	var target := skeleton.find_bone(anchor)
	if joint < 0 or target < 0:
		return
	var mount := BoneAttachment3D.new()
	mount.name = String(slot) + "Mount"
	skeleton.add_child(mount)
	mount.bone_name = bone
	var pivot := Node3D.new()
	pivot.name = slot
	mount.add_child(pivot)
	# Pivots have the character's axes in rest pose, regardless of bone roll.
	var origin := skeleton.get_bone_global_rest(target).origin
	pivot.transform = skeleton.get_bone_global_rest(joint).affine_inverse() * Transform3D(Basis.IDENTITY, origin)
	slots[slot] = pivot

## Radians of bend across the entire digit. Zero restores the open hand.
func flex(side: String, digit: StringName, radians: float) -> void:
	assert(side in ["Left", "Right"] and digit in FINGERS)
	var thumb := digit == &"Thumb"
	var amount := clampf(radians, 0., 1.6 if thumb else 3.65)
	for i in SEGMENTS.size():
		if thumb and i == 2:
			continue
		var joint := skeleton.find_bone(side + String(digit) + SEGMENTS[i])
		var rest := skeleton.get_bone_rest(joint).basis.get_rotation_quaternion()
		var fraction: float = THUMB_FLEX[i] if thumb else FLEX[i]
		var bend:=Quaternion(Vector3.LEFT, amount * fraction)
		if thumb and i==0:
			# The thumb sweeps from the saddle joint, rolling its pad toward the fingers.
			var sweep:=amount if side=="Left" else -amount
			bend=bend*Quaternion(Vector3.BACK,-.25*sweep)*Quaternion(Vector3.UP,.67*sweep)
		skeleton.set_bone_pose_rotation(joint, rest*bend)

func set_grip(side: String, closure: float) -> void:
	for i in FINGERS.size():
		flex(side, FINGERS[i], clampf(closure, 0., 1.) * GRIP_RADIANS[i])

## Orient in character space without moving the bind point or stretching the mesh.
func orient(bone: String, axes: Basis) -> void:
	var joint: int = limbs[bone]
	var parent := skeleton.get_bone_parent(joint)
	var frame := skeleton.get_bone_global_pose(parent).basis.orthonormalized()
	skeleton.set_bone_pose_rotation(joint, (frame.transposed() * axes).orthonormalized().get_rotation_quaternion())

func turn(bone: String, rotation: Basis) -> void:
	orient(bone, rotation * skeleton.get_bone_global_rest(limbs[bone]).basis)

func stride(swing: float, seated: bool) -> void:
	for side in ["Left", "Right"]:
		var step := swing * (-1. if side == "Left" else 1.)
		var thigh := -1.46 if seated else .40 * step
		var shin := .13 if seated else thigh + .47 * maxf(0., -step)
		turn(side+"Thigh", Basis(Vector3.RIGHT, thigh))
		turn(side+"Shin", Basis(Vector3.RIGHT, shin))
		turn(side+"Foot", Basis(Vector3.RIGHT, .07 if seated else shin*.44))

func _frame(forward: Vector3, dorsal: Vector3) -> Basis:
	var y := forward.normalized()
	var x := y.cross(dorsal)
	if x.length_squared() < .0001:
		x = y.cross(Vector3.UP if absf(y.y)<.95 else Vector3.RIGHT)
	x = x.normalized()
	return Basis(x,y,x.cross(y))

## Solve against the current shoulder, including torso turns. The target is the
## middle of the palm. Local Y points along each bone and Z out of the hand.
func reach(side: String, target: Vector3, direction: Vector3, dorsal: Vector3,
		pole: Vector3, grip: float, pinch := false, dt:=0.) -> Transform3D:
	var sign_x := 1. if side == "Left" else -1.
	var upper: int = limbs[side+"UpperArm"]
	var lower: int = limbs[side+"Forearm"]
	var wrist: int = limbs[side+"Wrist"]
	var shoulder := skeleton.get_bone_global_pose(upper).origin
	var a := skeleton.get_bone_rest(lower).origin.length()
	var b := skeleton.get_bone_rest(wrist).origin.length()
	var hand := _frame(direction,dorsal)
	if dt>0. and last_wrist.has(side):
		var previous:Basis=last_wrist[side]
		hand=previous.slerp(hand,1.-exp(-32.*dt)).orthonormalized()
	last_wrist[side]=hand
	var delta := target - hand.y*.074 - shoulder
	var axis := delta.normalized() if delta.length_squared() > .0001 else Vector3.DOWN
	var distance := clampf(delta.length(),absf(a-b)+.015,a+b-.0005)
	var out := pole.slide(axis)
	if out.length_squared() < .0001:
		out = Vector3(sign_x,0.,0.).slide(axis)
	if out.length_squared() < .0001:
		out = Vector3.UP.slide(axis)
	out = out.normalized()
	var along := (distance*distance+a*a-b*b)/(2.*distance)
	var elbow := shoulder + along*axis + out*sqrt(maxf(0.,a*a-along*along))
	var tip := shoulder + axis*distance
	var hinge := axis.cross(out) * sign_x
	var upper_frame := _frame(elbow-shoulder, hinge)
	var forearm_frame := _frame(tip-elbow, hinge)
	var twist := forearm_frame.z.signed_angle_to(_frame(tip-elbow,hand.z).z, forearm_frame.y)
	forearm_frame = forearm_frame.rotated(forearm_frame.y,clampf(twist,-1.65,1.65))
	orient(side+"UpperArm",upper_frame)
	orient(side+"Forearm",forearm_frame)
	orient(side+"Wrist",hand)
	var state := Vector2(grip, float(pinch))
	if dt>0. and last_grip.has(side):
		var start:Vector2=last_grip[side]
		state.x=move_toward(start.x,state.x,dt*5.4)
		state.y=move_toward(start.y,state.y,dt*7.2)
	if last_grip.get(side) != state:
		set_grip(side,state.x)
		if state.y>0.:
			flex(side,&"Index",lerpf(state.x*GRIP_RADIANS[0],.57,state.y))
			flex(side,&"Middle",lerpf(state.x*GRIP_RADIANS[1],.67,state.y))
			flex(side,&"Thumb",lerpf(state.x*GRIP_RADIANS[4],.88,state.y))
		last_grip[side] = state
	return skeleton.get_bone_global_pose(wrist)
