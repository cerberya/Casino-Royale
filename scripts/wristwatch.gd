extends Node3D
# This little assembly owns the dial, bracelet and local clock. Local +Z
# points out of the crystal, +Y points to 12 and +X toward the crown.
var hour
var minute
var second
var date
var readout=""
var clock_parts={}
var refresh=0.0

# A 40 mm round case centred just behind the wrist crease. Both views fit
# the same oval bracelet using the arm's local axis and the back of the hand.
const WORN_SCALE=.84
const SETBACK=.020
const WIDTH=.0368
const DEPTH=.0248
const DIAL_HEIGHT=.026

func fit_wrist(wrist:Vector3,forward:Vector3,dorsal:Vector3):
	var along=forward.normalized()
	var face_normal=dorsal.slide(along).normalized()
	basis=Basis(along,face_normal.cross(along),face_normal).scaled(Vector3.ONE*WORN_SCALE)
	position=wrist-along*SETBACK+face_normal*DIAL_HEIGHT*WORN_SCALE

func band_center(a):
	return Vector3(0.,WIDTH*sin(a),DEPTH*cos(a)-DIAL_HEIGHT)

func link_angle(a):
	return atan2(-DEPTH*sin(a),WIDTH*cos(a))

const Skeletons=preload("res://scripts/skeletons.gd")
static var COLLECTION=[
	["Royale","Gold links","Emerald sunburst",0,"efb758","ffdb8b","6f441e"],
	["Mariner","Brushed steel","Navy dive dial",2500,"919aa9","edfaff","34425b"],
	["Riviera","Two-tone links","Garnet guilloché",6800,"d9a055","ffe1a0","bfc9d4"],
	["Ambassador","Cognac leather","Ivory Roman dial",1500,"d99a50","ffd181","9b4b27"],
	["Palm Springs","White leather","Seafoam sunburst",3200,"b4c3d3","eeffff","f4e4cf"],
	["Midnight","Black leather","Rose gold octagon",5200,"d88966","ffcfa9","241a21"],
	["Imperial","Gold pocket watch","Etched hunter case",9000,"d89441","ffdb86","76411f"],
	["Celeste","Silver pocket watch","Midnight enamel",14500,"a5b4d2","e3f6ff","20233e"]
]+preload("res://scripts/editions.gd").SERIES+Skeletons.SERIES

static func skeleton(i):
	return i>=Skeletons.FIRST and i<Skeletons.FIRST+Skeletons.SERIES.size()

static func family(i):
	if skeleton(i): return 0 if i<Skeletons.FIRST+8 else 1
	if i in [6,7] or i>=40: return 2
	if i in [3,4,5] or (i>=24 and i<40): return 1
	return 0

static func pocket(i):
	return family(i)==2

var index=0
var cover
var chain
static func face(i):
	return "royale_dial" if i==0 else "timepiece"+str(i)

func assemble(maker,i_model=0):
	index=i_model
	var spec=COLLECTION[index]
	name=spec[0]
	var brass=maker.mat(spec[4],.55,.27,.19)
	var polish=maker.mat(spec[5],.61,.21,.24)
	var dark=maker.mat(spec[6],.41,.35,.09)
	var pale=index in [3,4,6] or (index>=8 and spec[7])
	if family(index)==1: dark=maker.mat(spec[6],.02,.71,.044)
	var metal=maker.mat("222438",.55,.24,.12)
	var hands=metal if pale else polish
	var enamel=maker.mat("081f24",.1,.52)
	var bright=maker.mat("131934",.08,.42,.06) if pale else maker.mat("fff4ce",.03,.52,.86)
	var vermilion=maker.mat("ff4b31",.1,.42,.72)
	var strap=maker.group(self,Vector3.ZERO,"Case")
	if !pocket(index): band_and_lugs(maker,strap,brass,polish,dark)
	else: hunter(maker,strap,brass,polish,dark)
	if index==5 or (index>=8 and !pocket(index) and index%8 in [3,5,6]):
		for tier in 3:
			var frame=maker.cyl(strap,Vector3(0,0,.0006+tier*.00158),.028-tier*.00085,.002,brass if tier!=1 else polish,1,12 if index%8==3 else 8)
			frame.quaternion=Quaternion(Vector3.BACK,PI/8)*Quaternion(Vector3.RIGHT,PI/2)

	for item in [[.024,.005,-.001,dark],[.0239,.005,.0019,brass],[.0224,.002,.0041,polish],[.0213,.001,.0051,enamel]]:
		var case_ring=maker.cyl(strap,Vector3(0,0,item[2]),item[0],item[1],item[3],1,80)
		case_ring.rotation.x=PI/2
	for r in [.0224,.0234]:
		maker.hoop(strap,Vector3(0,0,.00445),r,.00042,polish).rotation.x=PI/2
	for i in (12 if index==1 or (index>=8 and index%8==2) else 80):
		var angle=i*TAU/(12 if index==1 or (index>=8 and index%8==2) else 80)
		var facet=maker.box(strap,Vector3(sin(angle)*.02349,cos(angle)*.02349,.0036),Vector3(.00078,.001,.00157),polish)
		facet.rotation.z=-angle
	if !pocket(index):
		maker.rod(strap,Vector3(.023,0,.0008),Vector3(.027,0,.0008),.0031,brass,1,24)
		for i in 4:
			var ridge=maker.hoop(strap,Vector3(.0242+.00071*i,0,.0008),.00312,.0002,polish)
			ridge.rotation.z=PI/2
	maker.batch(strap)
	var texture=maker.tex(face(index),1,1,0,true)
	texture.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	texture.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var dial_material:Material=texture
	if skeleton(index):
		var movement=ShaderMaterial.new()
		movement.shader=preload("res://art/skeleton.gdshader")
		movement.set_shader_parameter("dial",texture.albedo_texture)
		var hubs=Skeletons.centres(index-Skeletons.FIRST)
		for j in 3:
			movement.set_shader_parameter(["balance","train","pinion"][j],hubs[j])
		dial_material=movement
		hands=metal
	maker.sheet(self,Vector3(0,0,.00575),.0428,.0428,dial_material,true)
	date=maker.label3(self,Vector3(.00974,0,.00593),"01",.00285,"201912",0,false)
	date.visible=!pocket(index)
	date.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
	var pivots=[]
	for i in 2:
		var pivot=maker.group(self,Vector3(0,0,.00619+i*.00052),"Hour" if i==0 else "Minute")
		var length=.0123 if !i else .0186
		var w=.00202 if !i else .00133
		maker.box(pivot,Vector3(0,length*.40,0),Vector3(w,length*.99,.00024),hands)
		maker.box(pivot,Vector3(0,length*.508,.00016),Vector3(w*.55,length*.665,.000075),bright)
		maker.rod(pivot,Vector3(0,length*.87,0),Vector3(0,length,0),w*.5,hands,.05,8).scale.z*=.24
		pivots.append(pivot)
	hour=pivots[0]
	minute=pivots[1]
	second=maker.group(self,Vector3(0,0,.00721),"Seconds")
	maker.box(second,Vector3(0,.0069,0),Vector3(.00029,.0261,.00019),vermilion)
	maker.hoop(second,Vector3(0,-.0058,0),.00096,.00019,vermilion).rotation.x=PI/2
	maker.cyl(self,Vector3(0,0,.00745),.00119,.0005,polish).rotation.x=PI/2
	maker.cyl(self,Vector3(0,0,.0078),.00068,.0003,dark).rotation.x=PI/2
	sync_clock()

func sync_clock():
	# Query the OS, including local time zone and date rollovers. No game timer drift.
	set_dial(Time.get_datetime_dict_from_system(false))

func set_dial(parts):
	clock_parts=parts
	var s=parts.second
	var m=parts.minute+s/60.0
	var h=parts.hour%12+m/60.0
	hour.rotation.z=-TAU*h/12.0
	minute.rotation.z=-TAU*m/60.0
	second.rotation.z=-TAU*s/60.0
	date.text="%02d"%parts.day
	readout="%d:%02d:%02d %s"%[1+posmod(parts.hour-1,12),parts.minute,s,"AM" if parts.hour<12 else "PM"]

func _process(dt):
	refresh-=dt
	if is_visible_in_tree() and refresh<=0:
		refresh=.05
		sync_clock()

func leather_band(maker,strap,dark):
	# Sweep a padded cross section around the wrist, with a soft raised centre.
	var verts=PackedVector3Array()
	var normals=PackedVector3Array()
	var faces=PackedInt32Array()
	var section=[[-11.4,-1.45,-1,0],[-11.4,1.4,-1,.32],[-10.5,2.05,-.19,1],[10.5,2.05,.19,1],[11.4,1.4,1,.32],[11.4,-1.45,1,-.35],[10.6,-2.05,0,-1],[-10.6,-2.05,0,-1]]
	for step in 97:
		var a=lerpf(.52,TAU-.52,step/96.)
		var top=Vector3.BACK.rotated(Vector3.RIGHT,link_angle(a))
		var mid=band_center(a)
		for j in 8:
			var pt=section[j]
			verts.append(mid+.001*(Vector3.RIGHT*pt[0]+top*pt[1]))
			normals.append((Vector3.RIGHT*pt[2]+top*pt[3]).normalized())
			if step==0: continue
			var k=(step-1)*8+j
			var n=(step-1)*8+(j+1)%8
			faces.append_array(PackedInt32Array([k,k+8,n,n,k+8,n+8]))
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=verts
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_INDEX]=faces
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	maker.mesh_obj(strap,mesh,Vector3.ZERO,dark)

func band_and_lugs(maker,strap,brass,polish,dark):
	if family(index)==1: leather_band(maker,strap,dark)
	for i in 30:
		var a=TAU*i/30.0
		if cos(a)>.84: continue
		var p=band_center(a)
		var band=maker.group(strap,p,"Link")
		band.rotation.x=link_angle(a)
		band.scale.y=band_center(a-PI/30.).distance_to(band_center(a+PI/30.))/.00748
		if family(index)==1:
			var thread=maker.mat("966b55" if index==4 else "f3c58b",0,.71,.23)
			for x in [-1,1]:
				for j in [-1,1]:
					maker.box(band,Vector3(.0092*x,.00178*j,.00225),Vector3(.00053,.00254,.00034),thread)
			if i in [13,15,17,19,21]:
				maker.cyl(band,Vector3(0,0,.0021),.00125,.00022,maker.ebony,1,12).rotation.x=PI/2
		elif index>=8 and index%3==1:
			maker.box(band,Vector3.ZERO,Vector3(.0239,.00752,.003),dark)
			for j in range(-3,4):
				maker.box(band,Vector3(.00332*j,.001*(j%2),.00194),Vector3(.0031,.00699,.00232),polish if j%2 else brass).rotation.z=.18*sign(j)
		elif index==2 or (index>=8 and index%3==0):
			maker.box(band,Vector3.ZERO,Vector3(.024,.0074,.0035),brass)
			for j in range(-2,3):
				maker.box(band,Vector3(.00466*j,.002*(j%2),.0017),Vector3(.00436,.00698,.0035),dark if abs(j)==2 else (polish if j else brass))
		else:
			maker.box(band,Vector3.ZERO,Vector3(.024,.00743,.0041),dark)
			for x in [-1,1]:
				maker.box(band,Vector3(.008*x,.0001,.00095),Vector3(.0076,.0069,.0043),brass)
			maker.box(band,Vector3(0,.0031,.0017),Vector3(.008,.0076,.0033),polish)
	if family(index)==1:
		for x in [-1,1]:
			maker.box(strap,Vector3(.012*x,0,-.052),Vector3(.002,.019,.002),brass)
		for y in [-.009,.009]:
			maker.box(strap,Vector3(0,y,-.052),Vector3(.025,.002,.002),polish)
		maker.box(strap,Vector3(0,0,-.053),Vector3(.0019,.02,.002),brass)
	for side in [-1,1]:
		maker.box(strap,Vector3(0,side*.023,-.005),Vector3(.0228,.01,.006),dark if family(index)==1 else brass)
		for sign_x in [-1,1]:
			var lug=maker.box(strap,Vector3(sign_x*.0122,side*.0206,-.0009),Vector3(.0048,.0126,.0068),polish)
			lug.rotation.x=-side*.49

func hunter(m,base,brass,polish,dark):
	m.rod(base,Vector3.UP*.023,Vector3.UP*.029,.00176,brass)
	m.cyl(base,Vector3.UP*.027,.0038,.0031,polish,1,24)
	for i in 3: m.hoop(base,Vector3.UP*(.0259+i*.0011),.00386,.00028,brass)
	m.hoop(base,Vector3.UP*.0316,.0062,.00105,polish).rotation.x=PI/2
	m.rod(base,Vector3(.023,-.004,.008),Vector3(.023,.004,.008),.00156,brass)
	cover=m.group(self,Vector3(.023,0,.0095),"Hunter hinge")
	var lid=m.group(cover,Vector3(-.023,0,0),"Engraved cover")
	for side in [-1,1]:
		m.cyl(lid,Vector3(0,0,side*.00068),.0233,.00135,brass,1,64).rotation.x=PI/2
		m.cyl(lid,Vector3(0,0,side*.00139),.0218,.00015,dark,1,64).rotation.x=PI/2
		for radius in [.011,.0121,.0202,.0218,.0231]:
			m.hoop(lid,Vector3(0,0,side*.0016),radius,.00031,polish).rotation.x=PI/2
		var count=32 if index<8 else [24,36,16,40][index%4]
		for i in count:
			var a=TAU*i/count
			var tile=m.group(lid,Vector3(0,0,.00165*side))
			tile.rotation.z=a
			m.box(tile,Vector3(0,.0162,0),Vector3(.00042,.0067 if i%2 else .004,.00035),polish)
			m.box(tile,Vector3(0,.0137 if i%2==0 else .018,0),Vector3(.0015,.0015,.00031),brass).rotation.z=PI/4
		var monogram=m.label3(lid,Vector3(0,.001,.00189*side),"CR" if index<8 else ["A","R","III","IV","V","M","VII","VIII"][index%8],.0101 if index<8 else .0081,COLLECTION[index][5])
		if side==-1: monogram.rotation.y=PI
		m.label3(lid,Vector3(0,-.005,.00193*side),"M C M L X V I",.00195,"ffdf91").rotation.y=PI if side==-1 else 0
	m.batch(lid)
	chain=m.group(self,Vector3(0,.037,0),"Albert chain")
	# Alternating interlocking links run to the waistcoat.
	var prev=Vector3.ZERO
	for i in 38:
		var a=(i+.5)*.133
		var end=Vector3(-.017*sin(minf(a,PI*.5))-.0011*i,.004*sin(minf(PI,a*2.))-.0042*i,-.0018*i)
		var direction=(end-prev).normalized()
		var link=m.hoop(chain,(prev+end)*.5,.00193,.00043,polish)
		link.basis=Basis(Quaternion(Vector3.FORWARD,direction))*Basis(Vector3.FORWARD,float(i%2)*1.25)
		link.scale=Vector3(1,1,1.59)
		prev=end
	m.batch(chain)

func open_lid(t,sway=0.):
	if !cover: return
	cover.rotation.y=2.92*smoothstep(.48,.96,t)+.055*sin(PI*smoothstep(.87,1,t))
	chain.rotation.z=-.49+.18*sin(t*PI)+sway
	chain.rotation.x=.19
