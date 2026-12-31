extends "res://scripts/salon.gd"
# The camera uses the same hand surface and nail inlays as the Party avatar.
const Timepiece=preload("res://scripts/wristwatch.gd")
var watches=preload("res://scripts/collection.gd").new()
var watch
var pocket_arm
var pocket_time=0.
var watch_up=false
var wrist_phase=0.0
var tap_palm
var relaxed
var tap_hand
var tap_time=-1.0
var tap_count=0

var smoking_hand
var smoking_sleeve
var tapping
var pocket_grip
var hand_material:ShaderMaterial
var wrist_material:=StandardMaterial3D.new()
var shirt_material:StandardMaterial3D
var sleeve_material:StandardMaterial3D
var coat_on=false
signal coat_changed(enabled:bool)
var watch_cuff
var tap_cuff

func player_linen():
	if !shirt_material:
		shirt_material=StandardMaterial3D.new()
		shirt_material.albedo_color=Color("eee6dd")
		shirt_material.roughness=.78
	return shirt_material

func rig_hand(parent,profile):
	var rig=preload("res://scripts/hand_pose.gd").new()
	parent.add_child(rig)
	if !hand_material:
		hand_material=ShaderMaterial.new()
		hand_material.shader=preload("res://scripts/grip.gdshader")
	rig.setup(profile,hand_material)
	return rig

func shirt_arm(hand,elbow,parent=null,drawn_back=false):
	# Build around the fitted wrist, including the gold trim and onyx cufflink.
	var a=hand.wrist_tip
	var b=hand.cuff_end
	var axis=hand.basis.z
	if !parent:
		parent=group(hand)
		parent.transform=hand.transform.affine_inverse()
	if drawn_back:
		# Continue the arm through the bracelet to the inside of the cuff.
		a+=axis*.04
		b+=axis*.04
		var wrist=group(parent,hand.position,"Wrist")
		wrist.basis=Basis(hand.basis.y.cross(axis),hand.basis.y,axis)
		wrist.scale=Vector3(1.54,1.,1.)
		wrist_material.roughness=.64
		wrist_material.metallic_specular=.28
		rod(wrist,Vector3.BACK*.012,Vector3.BACK*.061,.0175,wrist_material,1.19,40)
	rod(parent,a,b,.0325,player_linen(),1.15,32)
	rod(parent,a+axis*.004,a+axis*.0055,.0335,gold,1.,32)
	rod(parent,b-axis*.002,b,.037,gold,1.,32)
	var stud=a+axis*.014+hand.basis.y*.034
	rod(parent,stud-hand.basis.y*.003,stud+hand.basis.y*.003,.0066,gold,1.,24)
	rod(parent,stud+hand.basis.y*.003,stud+hand.basis.y*.004,.0043,ebony,1.,24)
	var sleeve=preload("res://scripts/player_sleeve.gd").new()
	parent.add_child(sleeve)
	if !sleeve_material: sleeve_material=player_linen().duplicate()
	sleeve.setup(b,axis,elbow,player_linen(),sleeve_material,coat_on)
	coat_changed.connect(sleeve.set_coat)
	return sleeve

func make_grip(parent):
	smoking_hand=rig_hand(parent,"cigarette")
	smoking_hand.name="Right hand"
	var ring=BoneAttachment3D.new()
	smoking_hand.skeleton.add_child(ring)
	ring.bone_name="RingProximal"
	var sk=smoking_hand.skeleton
	var axis=sk.get_bone_rest(sk.find_bone("RingMiddle")).origin.normalized()
	rod(ring,axis*.009,axis*.014,.01035,gold,.99,28)
	smoking_sleeve=shirt_arm(smoking_hand,Vector3(.313,-.26,.123))

func make_tap_hand():
	tap_hand=group(b_table,Vector3.ZERO,"Hit • two fingers")
	tap_palm=group(tap_hand)
	var p=tap_palm
	tap_hand.scale=Vector3.ONE*1.24
	tapping=rig_hand(p,"tap")
	relaxed=rig_hand(tap_hand,"watch")
	relaxed.hide()
	tap_cuff=group(tap_hand,Vector3.ZERO,"Table cuff")
	watch_cuff=group(tap_hand,Vector3.ZERO,"Retracted cuff")
	shirt_arm(tapping,Vector3(-.025,.087,.455),tap_cuff)
	shirt_arm(relaxed,Vector3(-.025,.087,.455),watch_cuff,true)
	watch_cuff.hide()
	tap_hand.hide()

func fit_watch(camera,id):
	lower_arm()
	if watch:
		watch.get_parent().remove_child(watch)
		watch.queue_free()
		watch=null
	var worn=id>=0 and !Timepiece.pocket(id)
	watch_cuff.visible=worn
	tap_cuff.visible=!worn
	if id<0: return
	watch=Timepiece.new()
	if Timepiece.pocket(id):
		if !pocket_arm:
			pocket_arm=group(camera,Vector3.ZERO,"Pocket watch • left hand")
			pocket_grip=rig_hand(pocket_arm,"pocket")
			shirt_arm(pocket_grip,Vector3(-.23,-.255,.149))
			pocket_arm.hide()
		pocket_arm.add_child(watch)
		watch.scale=Vector3.ONE*1.21
	else:
		tap_hand.add_child(watch)
		seat_watch(tapping)
	watch.assemble(self,id)

func seat_watch(hand):
	watch_cuff.transform=hand.transform*relaxed.transform.affine_inverse()
	watch.fit_wrist(hand.position,-hand.basis.z,hand.basis.y)

func lower_arm():
	watch_up=false
	wrist_phase=0
	if pocket_arm: pocket_arm.hide()
	if tap_hand.get_parent()==b_table: return
	tap_hand.hide()
	tap_hand.reparent(b_table,false)
	tap_hand.basis=Basis.IDENTITY.scaled(Vector3.ONE*1.24)
	tap_palm.show()
	relaxed.hide()
	if watch and !Timepiece.pocket(watch.index): seat_watch(tapping)

func toggle_watch(camera):
	if tap_time>=0 or !watch: return
	watch_up=!watch_up
	if !watch_up: return
	watch.sync_clock()
	if Timepiece.pocket(watch.index):
		pocket_arm.show()
		watch_tick(.001,camera)
		return
	if tap_hand.get_parent()!=camera: tap_hand.reparent(camera,false)
	tap_palm.hide()
	relaxed.show()
	seat_watch(relaxed)
	tap_hand.show()
	watch_tick(.001,camera)

func watch_tick(dt,camera):
	if !watch_up and wrist_phase==0: return
	var pocket=Timepiece.pocket(watch.index)
	wrist_phase=move_toward(wrist_phase,1.0 if watch_up else 0.0,dt*(1.22 if pocket else 2.85))
	if wrist_phase==0:
		lower_arm()
		return
	if pocket:
		pocket_time+=dt
		var reach=smoothstep(0,.72,wrist_phase)
		var turn=smoothstep(.17,.83,wrist_phase)
		var depth_p=.092/tan(deg_to_rad(camera.fov*.5))
		var arc=sin(reach*PI)
		pocket_arm.position=Vector3(-.132,-.235,-depth_p-.054).lerp(Vector3(-.021,-.001,-depth_p),reach)+Vector3(-.015*arc,.013*arc+.00063*sin(pocket_time*2.),-.042*arc)
		pocket_arm.rotation=Vector3(-.68*(1-turn)-.045,.77*(1-turn)+.047,.39*(1-turn)+.028+.008*sin(pocket_time*1.6))
		var click=sin(PI*smoothstep(.32,.81,wrist_phase))
		pocket_grip.grasp(-.09*(1.-turn),-.12*click)
		pocket_grip.thumb(-.13*click,.13*click)
		watch.open_lid(wrist_phase,.043*sin(3.1*pocket_time))
		return
	var lift=smoothstep(0,1,wrist_phase)
	var ease=sin(PI*lift)
	relaxed.grasp(-.22*ease+.035*lift,-.13*ease,.042*ease)
	var depth=.081/tan(deg_to_rad(camera.fov*.5))
	var angle=Basis.from_euler(Vector3(-.06-.68*(1-lift),.07+.4*(1-lift),.072+.31*(1-lift)))
	tap_hand.basis=(angle*watch.basis.orthonormalized().inverse()).scaled(Vector3.ONE*1.24)
	var center=Vector3(-.11,-.21,-depth-.08).lerp(Vector3(-.008,.004,-depth),lift)
	tap_hand.position=center-tap_hand.basis*watch.position

func pose_tap(t):
	var reach=smoothstep(.0,.215,t)*(1-smoothstep(.69,.97,t))
	var drop=maxf(1-smoothstep(.015,.122,abs(t-.303)),1-smoothstep(.015,.122,abs(t-.574)))
	tap_hand.position=Vector3(-.91,1.108,1.03).lerp(Vector3(-.449,1.031,.592),reach)
	# Keep both tips on the felt at impact and lift them on the rebound.
	var lift=(1.-drop)*reach
	tapping.finger(0,-.31*lift,.024*lift)
	tapping.finger(1,-.255*lift,-.017*lift)
	tapping.finger(2,.088*lift)
	tapping.finger(3,.13*lift)
	tapping.thumb(-.07*lift)
	tap_hand.rotation=Vector3((.39-.215*reach)*(1-drop),-.14,.05*(1-drop))
