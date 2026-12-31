extends RefCounted

# Times in seconds. Party guests use the same release beat and ballistic arc.
const COCK=.29
const RELEASE=.39
const FOLLOW=.48
const END=.94
var pivot:Node3D
var butt:Node3D
var start:Transform3D
var ember:StandardMaterial3D
var elapsed=0.
var used=0
var middle=Vector3.ZERO
var launch:Transform3D
var velocity:Vector3
var spin:Vector3

const Tray=preload("res://scripts/ashtray.gd")
var trays={}
var tray
var tapping=false
var sleeve
var sleeve_at_rest:Vector3
var end_y=0.
var glowing=false

func install(g):
	var places=Tray.stations(g)
	for id in places:
		var dish=Tray.new()
		dish.build(g,places[id][0],places[id][1])
		trays[id]=dish

func duration():
	return (Tray.RETURN if tapping else Tray.STOW) if tray else END

func lowering():
	return pivot and elapsed<duration()-(.105 if tray else .17)

func begin(g,tap_only=false):
	tray=trays.get(g.seat)
	tapping=tap_only
	glowing=g.lit
	# Keep the exact paper length, ash and filter even halfway through a draw.
	# The live cigarette can reset immediately, independently of the spent one.
	pivot=g.group(g.cigarette.get_parent(),Vector3.ZERO,"Flick")
	start=g.cigarette.transform
	if !g.bare_hand.visible or start.origin.z>-.1:
		start=Transform3D(Basis.IDENTITY,Vector3(.19,-.31,-.37))
	pivot.transform=start
	g.bare_hand.reparent(pivot,false)
	g.bare_hand.show()
	butt=g.cigarette.get_node("Cigarette axis").duplicate()
	pivot.add_child(butt)
	end_y=g.burn_end.position.y
	middle=Vector3.UP*(end_y-.024)*.5
	if tray:
		sleeve=g.smoking_sleeve
		sleeve_at_rest=sleeve.previous
		if tapping:
			g.cigarette.get_node("Cigarette axis").hide()
			g.fire.light_energy=0.
	ember=g.coal.duplicate()
	for part in butt.find_children("*","MeshInstance3D",true,false):
		if part.material_override==g.coal: part.material_override=ember
	for light in butt.find_children("*","OmniLight3D",true,false): light.hide()
	used=g.drags_used
	elapsed=0.

func cancel(g):
	if !pivot: return
	if tray:
		sleeve.extend(sleeve_at_rest)
		if tapping: g.cigarette.get_node("Cigarette axis").show()
		tray=null
		tapping=false
	g.bare_hand.reparent(g.cigarette,false)
	g.smoking_hand.grasp(0.,0.)
	pivot.hide()
	pivot.queue_free()
	pivot=null
	butt=null
	ember=null

static func arc(origin:Transform3D,center:Vector3,v:Vector3,axis:Vector3,t:float):
	# Rotate around the butt's own centre, not the pinch point at the filter.
	var size=1.-smoothstep(.39,END-RELEASE,t)
	var b=origin.basis.rotated(axis,17.*t).scaled(Vector3.ONE*maxf(.001,size))
	var p=origin*center+v*t+Vector3.DOWN*4.905*t*t
	return Transform3D(b,p-b*center)

func pose(g,t):
	var wind=smoothstep(0.,COCK,t)
	var snap=smoothstep(COCK,FOLLOW,t)
	var drop=smoothstep(FOLLOW,END,t)
	var spring=smoothstep(RELEASE-.026,FOLLOW,t)*(1.-smoothstep(.55,.83,t))
	var cock=wind*(1.-snap)
	var p=start.origin.lerp(Vector3(.155,-.054,-.296),wind)
	p=p.lerp(Vector3(.071,-.012,-.42),snap)
	p.y+=.023*sin(PI*wind)-.016*sin(PI*snap)
	p=p.lerp(Vector3(.207,-.38,-.31),drop)
	var wrist=start.basis.get_rotation_quaternion().slerp(Quaternion.from_euler(Vector3(-.21,-.35,-.43)),wind)
	wrist=wrist.slerp(Quaternion.from_euler(Vector3(-.08,.29,-.175)),snap)
	pivot.position=p
	pivot.quaternion=wrist.slerp(Quaternion.from_euler(Vector3(-.23,.04,-.24)),drop)
	var hand=g.smoking_hand
	hand.finger(0,.08*cock-.31*spring,.155*spring)
	hand.finger(1,.07*cock-.16*spring,-.066*spring)
	hand.finger(2,.16*cock+.09*spring)
	hand.finger(3,.22*cock+.13*spring)
	hand.thumb(.24*cock-.12*spring,.07*spring)

func at_table(g,cam,before):
	var t=elapsed
	var scale_at_table=1.62
	tray.animate(g,t,before,tapping,glowing,(end_y+.024)*scale_at_table)
	var reach=Tray.reach(t,tapping)
	var knock=Tray.beat(t)
	var press=0. if tapping else smoothstep(.83,Tray.PRESS,t)
	var twist=sin(TAU*smoothstep(Tray.PRESS,Tray.LET_GO,t)) if !tapping else 0.
	var release=0. if tapping else smoothstep(1.31,1.52,t)
	# Aim the live end at the bowl, compensating for both remaining paper and seat angle.
	var axis=butt.basis.y
	var direction=Vector3(-.78,-.38-.24*knock,-.48).normalized().lerp(Vector3(-.39,-.91,-.14).normalized(),press).normalized()
	var rot=tray.global_basis*Basis(Vector3.UP,twist*.27)*Basis(Quaternion(axis,direction))
	var hand=tray.to_global(tray.tip)-rot*axis*(end_y+.004)*scale_at_table
	hand+=Vector3.UP*.105*release
	var target=cam.global_transform.affine_inverse()*Transform3D(rot,hand)
	var home=start
	if !tapping and t>Tray.LET_GO: home.origin=Vector3(.27,-.422,-.32)
	pivot.transform=home.interpolate_with(target,reach)
	pivot.scale=Vector3.ONE*lerpf(1.,scale_at_table,reach)
	# Extend the tailored sleeve back toward the shoulder during the long reach.
	var elbow=pivot.to_local(cam.to_global(Vector3(.52,-.39,-.09)))
	var tail=Vector3(.313,-.26,.123).lerp(elbow,reach)
	sleeve.extend(tail)
	var fingers=g.smoking_hand
	fingers.finger(0,.022*knock-.13*release,.126*release)
	fingers.finger(1,.016*knock,-.078*release)
	fingers.finger(2,.14*reach)
	fingers.finger(3,.19*reach)
	fingers.thumb(.22*knock+.09*press)
	butt.visible=tapping or t<Tray.LET_GO
	if t>=Tray.HITS[0]:
		butt.get_node("Ember and ash/Ash").scale.y=.14
		if tapping: g.ash_after=g.drags_used
	var cool=0. if tapping else smoothstep(1.03,1.19,t)
	ember.emission_energy_multiplier=(.67+knock*.58)*(1.-cool)
	ember.albedo_color=g.coal.albedo_color.lerp(Color("49403a"),cool)

func tick(g,cam,dt):
	if !pivot: return
	var before=elapsed
	elapsed+=dt
	if elapsed>=duration() or (g.cigarette.visible and !tapping) or g.actions.active or g.watch_up or g.service.stage=="sip" or g.snacks.active>=0:
		cancel(g)
		return
	if tray:
		at_table(g,cam,before)
		return
	if elapsed>=RELEASE and !butt.top_level:
		# Sample the exact release pose even when a frame crosses the snap.
		pose(g,RELEASE)
		launch=butt.global_transform
		velocity=cam.global_basis*Vector3(-.93,1.23,-1.58)
		spin=cam.global_basis*Vector3(.39,.31,.87).normalized()
		butt.top_level=true
		if butt.get_node("Ember and ash").visible:
			g.wisp(launch*(middle*2.+Vector3.UP*.024),false,cam)
		g.sfx("tap",-19,1.26)
	pose(g,elapsed)
	var cool=smoothstep(COCK,FOLLOW,elapsed)
	ember.emission_energy_multiplier=(.12 if used==g.MAX_DRAGS else .69)*(1.-cool)
	ember.albedo_color=g.coal.albedo_color.lerp(Color("49403a"),cool)
	if butt.top_level:
		butt.global_transform=arc(launch,middle,velocity,spin,elapsed-RELEASE)
