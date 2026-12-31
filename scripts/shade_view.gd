extends RefCounted
## Camera-space copy of the same grip. The camera is a single eye, so the
## final approach lines up one lens with it before handing off to the tint.
const Wardrobe=preload("res://scripts/wardrobe.gd")
const Look=preload("res://scripts/appearance.gd")
const Watch=preload("res://scripts/wristwatch.gd")
var root:Node3D
var glasses:MeshInstance3D
var arm:Node3D
var hand
var sleeve
var rig_key
var watch

func setup(g,motion):
	if !root:
		root=g.group(g.cam,Vector3.ZERO,"Sunglasses gesture")
		glasses=MeshInstance3D.new()
		root.add_child(glasses)
		glasses.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var worn=g.watches.worn if motion.left and g.watches.worn>=0 and !Watch.pocket(g.watches.worn) else -1
	var key=[motion.style<=4,worn]
	if rig_key!=key:
		rig_key=key
		if arm:
			arm.hide()
			arm.queue_free()
		arm=g.group(root)
		hand=g.rig_hand(arm,"tap")
		hand.skeleton.reset_bone_poses()
		hand.transform=motion.fit[0]
		hand.wrist_tip=hand.position+hand.basis.z*.005
		hand.cuff_end=hand.position+hand.basis.z*.043
		sleeve=g.shirt_arm(hand,Vector3(.22,-.24,.14),arm,worn>=0)
		watch=null
		if worn>=0:
			watch=Watch.new()
			arm.add_child(watch)
			watch.assemble(g,worn)
			watch.fit_wrist(hand.position,-hand.basis.z,hand.basis.y)
		for obj in root.find_children("*","VisualInstance3D",true,false):
			obj.layers=g.dressing.FIRST_PERSON_LAYER
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glasses.mesh=Wardrobe.pattern(Look.SHADES,motion.style)
	glasses.transform=motion.mesh_offset()

func hide():
	if root: root.hide()

func draw(g,motion):
	var t=motion.t
	if t<.175 or t>.655:
		hide()
		return
	if !root or !root.visible: setup(g,motion)
	root.show()
	var lift=smoothstep(.13,.465,t)
	var seat=smoothstep(.46,.656,t)
	var eye=smoothstep(.498,.635,t)
	var arc=sin(PI*lift)
	var pivot=Vector3(.096*(1.-lift)-.037*eye,-.346*(1.-lift)-.009+.011*seat+.008*arc,
		-.305-.044*arc+.278*seat)
	var tilt=motion.FRONT*motion.rotation()*motion.FRONT
	var mirror=motion.mirror()
	root.transform=Transform3D(mirror*tilt,mirror*(pivot+tilt*motion.hinge))
	arm.position=motion.hand_offset().origin-motion.fit[0].origin
	for item in motion.fit[1]:
		hand.skeleton.set_bone_pose_rotation(hand.skeleton.find_bone(item[0]),item[1].slerp(item[2],motion.open_amount()))
	var elbow=Vector3(-.32 if motion.left else .32,-.318,.055)
	sleeve.extend(arm.transform.affine_inverse()*(root.transform.affine_inverse()*elbow))
	glasses.transparency=smoothstep(.603,.651,t)
	glasses.set_instance_shader_parameter("lens_visibility",1.-smoothstep(.531,.639,t))
