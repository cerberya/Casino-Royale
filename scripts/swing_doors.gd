extends RefCounted

# One pair of double-action leaves serves both sides of each opening.
const FRONT=10.8
const BACK_WALL=-31.8
const SIDE=Vector3(11.3,0,-10.5)
var passage:Node3D
var z:float
var hinges={}
var amount=0.
var swing=1.
var hold=0.

func build(g,center,front_title,back_title,kind):
	z=center
	passage=g.group(g.room,Vector3(0,0,z),"Passage • "+front_title)
	if kind=="coin":
		passage.position=SIDE
		passage.rotation.y=-PI/2
	var frame=g.group(passage)
	var palace=preload("res://scripts/foyer.gd").new()
	palace.trim=preload("res://scripts/rotunda.gd").new(g)
	g.box(frame,Vector3(0,-.045,0),Vector3(3.2,.09,.64),g.marble)
	g.box(frame,Vector3(0,3.12,0),Vector3(3.26,.24,.65),g.wood)
	for s in [-1,1]:
		g.box(frame,Vector3(1.63*s,1.5,0),Vector3(.11,3.,.65),g.gold)
		hinges[s]=g.group(passage,Vector3(1.555*s,0,0),"Hinge")
	for side in [1,-1]:
		var jamb=g.group(frame,Vector3(0,0,side*.3))
		if side<0: jamb.rotation.y=PI
		var faces={}
		for s in [-1,1]:
			var skin=g.group(hinges[s*side],Vector3(-1.555*s*side,0,-.181*side))
			if side<0: skin.rotation.y=PI
			faces[s]=skin
		palace.portal(g,jamb,0,kind if side>0 else "foyer",front_title if side>0 else back_title,0,faces)
	g.batch(frame)
	for hinge in hinges.values(): g.batch(hinge)

func near(p):
	var local=passage.to_local(p)
	return absf(local.x)<(2.04 if amount>0 else 1.85) and absf(local.z)<3.15

func tick(g,dt):
	var approach=null
	if z==FRONT and near(g.frank.host.global_position): approach=g.frank.host.global_position
	if g.zone in ["casino","foyer","coin"] and near(g.walk): approach=g.walk
	if g.party.online:
		for id in g.party.positions:
			if id==g.party.me: continue
			var pose=g.party.positions[id]
			if pose[0] in ["casino","foyer","coin"] and near(pose[1]):
				if approach==null or absf(passage.to_local(pose[1]).z)<absf(passage.to_local(approach).z): approach=pose[1]
	if approach!=null:
		if amount==0.: swing=-1. if passage.to_local(approach).z>0 else 1.
		hold=.38
	else: hold=maxf(0.,hold-dt)
	amount=move_toward(amount,1. if hold>0 else 0.,dt/(.56 if hold>0 else .88))
	var angle=smoothstep(0.,1.,amount)*PI*.5*swing
	for s in hinges: hinges[s].rotation.y=s*angle

func clearance():
	return clampf(1.55*(1.-cos(smoothstep(0.,1.,amount)*PI*.5))-.46,0.,1.04)
