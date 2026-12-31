extends "res://scripts/set.gd"
const BJ = Vector3(-3.75,0,-3.2)
const ROU = Vector3(3.75,0,-3.2)
const SECOND=Vector3(0,0,-21)
var skyline=preload("res://scripts/casino_sky.gd").new()
const ATM = Vector3(5.85,0,-29.9)
var room
var obstacles=[]
var cabinets=[]
const BAC=Vector3(3.75,0,5.0)
const TOSS=Vector3(-3.75,0,4.65)
var atms={}
var plumes=[]
var decor_rng=RandomNumberGenerator.new()

func furnish():
	decor_rng.seed=1966
	var stage=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("34182a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("ffe2e7")
	env.ambient_light_energy=.3
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.15
	env.tonemap_white=4.0
	env.glow_enabled=true
	env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_intensity=.58
	env.glow_bloom=.018
	env.glow_hdr_threshold=1.15
	env.ssao_enabled=true
	env.ssao_radius=.66
	env.ssao_intensity=2.4
	env.ssao_power=1.6
	env.fog_enabled=true
	env.fog_density=.012
	env.fog_light_color=Color("b9897f")
	env.fog_light_energy=.42
	env.fog_sky_affect=.35
	env.fog_aerial_perspective=.1
	env.volumetric_fog_enabled=true
	env.volumetric_fog_density=.012
	env.volumetric_fog_length=20
	env.volumetric_fog_albedo=Color("c7abb1")
	env.volumetric_fog_anisotropy=.35
	env.volumetric_fog_ambient_inject=.08
	stage.environment=env
	add_child(stage)
	room=group(self,Vector3.ZERO,"Casino Royale • Las Vegas 1966")
	skyline.build(self)
	var carpet_mat=preload("res://scripts/gallery_details.gd").carpet(false)
	for offset in [0.,SECOND.z]:
		sheet(room,Vector3(0,0,offset),22,21,carpet_mat)
		box(room,Vector3(0,5.55,offset),Vector3(22,.2,21),mat("29172a"))
		for s in [-1,1]:
			for x in [1.73,1.84,6.3,6.46]:
				box(room,Vector3(s*x,5.4,offset),Vector3(.067,.13,21),gold)
			for z in [2.66,2.77,5.75]:
				box(room,Vector3(0,5.4,z*s+offset),Vector3(22,.13,.069),gold)
		for x in [-6,0,6]:
			for local_z in [-6.4,0,6.4]:
				var z=local_z+offset
				cyl(room,Vector3(x,5.43,z),1.36,.12,wood)
				hoop(room,Vector3(x,5.36,z),1.28,.045,gold)
				hoop(room,Vector3(x,5.34,z),1.18,.023,neon)
				if local_z==0 or (x==0 and absf(z+10.5)>5.): chandelier(x,z)
				else: cyl(room,Vector3(x,5.34,z),.46,.05,opal)
	for section in [[0,-21.],[1,0.],[1,-21.],[2,0.],[3,0.],[3,-21.]]:
		var side=section[0]
		var facing=group(room,Vector3(0,0,section[1]),"Gallery")
		facing.rotation.y=side*PI*.5
		var extent=10.5 if side%2==0 else 11
		var wall=group(facing,Vector3(0,0,-extent),"Wall")
		# Solid piers and spandrels leave open bays for recessed glass.
		var end=side%2==0
		var width=22. if end else 21.
		var spans=[[-6.2925,9.415],[6.2925,9.415]] if end else [[0.,width]]
		var plaster=mat("3f1024")
		# Each gallery contributes half the opening on the east wall.
		var cut=(-1 if section[1]==0 else 1) if side==3 else 0
		if cut:
			spans=[[-cut*.7925,width-1.585]]
			box(wall,Vector3(cut*9.7075,4.25,-.13),Vector3(1.585,2.5,.23),plaster)
		if side==0:
			box(wall,Vector3(0,1.5,-.13),Vector3(3.17,3.,.23),wood)
			for y in [.12,1.04,2.94]:
				box(wall,Vector3(0,y,.05),Vector3(3.17,.06,.16),gold)
		for span in spans:
			box(wall,Vector3(span[0],.595,-.13),Vector3(span[1],1.19,.23),plaster)
			box(wall,Vector3(span[0],4.975,-.13),Vector3(span[1],1.05,.23),plaster)
		for s in [-1,1]:
			if s==cut: continue
			box(wall,Vector3(s*(width*.5+9.655)*.5,2.82,-.13),Vector3(width*.5-9.655,3.26,.23),plaster)
			if end: box(wall,Vector3(s*1.895,2.82,-.13),Vector3(.62,3.26,.23),plaster)
		if end: box(wall,Vector3(0,4.25,-.13),Vector3(3.17,2.5,.23),plaster)
		else: box(wall,Vector3(0,2.82,-.13),Vector3(4.41,3.26,.23),plaster)
		for info in [[.12,.24,wood],[.28,.03,gold],[1.04,.14,wood],[1.14,.05,gold],[4.52,.14,gold],[4.68,.18,marble],[4.81,.06,neon],[5.1,.47,wood],[5.32,.09,gold]]:
			for span in (spans if info[0]<3 else [[0.,width]]):
				box(wall,Vector3(span[0],info[0],.07),Vector3(span[1],info[1],.2),info[2])
		sheet(wall,Vector3(0,5.08,.181),21,.36,tex("greek",9,1,.13),true)
		for j in [-1,1]:
			if j==cut:
				box(wall,Vector3(j*5.56,2.82,-.13),Vector3(6.71,3.26,.23),wood)
				for i in 3:
					var panel=group(wall,Vector3(j*(3.37+2.17*i),2.82,.014))
					box(panel,Vector3.ZERO,Vector3(2.06,3.02,.065),gold)
					box(panel,Vector3(0,0,.04),Vector3(1.99,2.95,.065),wine)
					starburst(panel,Vector3(0,0,.102))
				continue
			var window=group(wall,Vector3(5.93*j,0,0),"Night windows")
			skyline.glaze(self,window)
			for k in [-1,1]:
				box(window,Vector3(k*1.03,2.82,.065),Vector3(.05,3.24,.08),bronze)
				for a in 6:
					var fold=cyl(window,Vector3(k*(2.98+a*.13),2.77,.15+.09*sin(a*2)),.16,3.39,wine,1,12)
					fold.scale.z*=1.3
				box(window,Vector3(3.08*k,2.2,.28),Vector3(.84,.09,.3),gold)
			for k in 3:
				orb(window,Vector3(-2.24+k*2.24,4.41,.16),Vector3(1.45,.38,.17),wine)
			bulb(window,Vector3(0,2,.85),"bbadff",1.33,4.3)
		for x in [-9.63,-2.17,2.17,9.63]:
			if cut and x*cut>9: continue
			column(wall,x*1.29 if end and absf(x)<3 else x)
		if !end:
			for i in range(-9,10):
				cyl(wall,Vector3(i*.219,2.79,.091),.153,3.54,wine if i%2 else mat("71142c"),1,12)
			portico(wall)
			for x in [-1.26,-.42,.42,1.26]: slot(wall,x)
			for z in [-4.5,4.5]:
				plant(Vector3(9.65*(1 if side==3 else -1),0,z+section[1]))
	for offset in [0.,SECOND.z]:
		for x in [-6.95,6.95]:
			for local_z in [-5.74,5.95]:
				var z=local_z+offset
				var post=group(room,Vector3(x,0,z),"Portico")
				column(post,0,false)
				obstacles.append([Vector2(x,z),Vector2(.64,.64)])
				spot(room,Vector3(x,.22,z+.81),Vector3(x,3,z),"ffa765",5,4.45,26,false)
		for x in [BJ.x,ROU.x]:
			spot(room,Vector3(x,4.46,BJ.z+offset+1),Vector3(x,.72,BJ.z+offset-.18),"ffe3b4",6.4,7,34)
			bulb(room,Vector3(x,2.37,BJ.z+offset-2.03),"d75c40",2,3.9)
		bulb(room,Vector3(0,3.83,2.8+offset),"ffb99a",3.2,7)
		bulb(room,Vector3(0,3.36,-7.8+offset),"ffac66",3.1,5.7)
	atms.casino=machine(room,ATM)
	air()
	batch(room)

func column(parent,x,wall=true):
	var col=group(parent,Vector3(x,0,.4 if wall else 0),"Fluted column")
	var h=4.56 if wall else 5.4
	for y in [0,h-.28]:
		box(col,Vector3(0,y+.14,0),Vector3(.94,.28,.94),marble)
	cyl(col,Vector3(0,h/2,0),.316,h-.44,marble,.91)
	for i in 16:
		var a=i*TAU/16
		var v=Vector3(sin(a),0,cos(a))
		rod(col,v*.3+Vector3.UP*.56,v*.273+Vector3.UP*(h-.67),.046,marble,.93,8)
	for list in [[.29,.43,.065,gold],[.4,.385,.15,marble],[.51,.39,.07,gold],[.59,.35,.046,bronze],[h-.71,.339,.07,gold],[h-.59,.36,.16,bronze],[h-.47,.399,.08,gold],[h-.37,.45,.12,marble],[h-.27,.47,.065,gold]]:
		cyl(col,Vector3.UP*list[0],list[1],list[2],list[3])
	for k in 12:
		var a=k*TAU/12
		orb(col,Vector3(sin(a)*.365,h-.565,cos(a)*.365),Vector3(.065,.126,.065),gold)

func chandelier(x,z):
	var g=group(room,Vector3(x,5.32,z),"Crystal drops")
	cyl(g,Vector3(0,-.3,0),.038,.63,gold)
	for tier in 3:
		var y=-.6-tier*.24
		var r=.84-tier*.204
		hoop(g,Vector3(0,y,0),r,.054,gold)
		hoop(g,Vector3(0,y-.05,0),r-.06,.024,neon)
		var num=36-8*tier
		for i in num:
			var a=i*TAU/num
			var p=Vector3(r*sin(a),y-.15,r*cos(a))
			cyl(g,p,.044,.23+.08*(i%2),opal if i%3==0 else neon,.62,6)
			if tier==0 and i%6==0:
				rod(g,p+Vector3.UP*.15,Vector3(0,-.17,0),.016,gold)
	orb(g,Vector3(0,-1.22,0),Vector3(.13,.21,.13),opal)
	bulb(g,Vector3(0,-1.36,0),"ffbd69",1.65,3.68)

func starburst(parent,p):
	var deco=group(parent,p,"Sputnik sconce")
	for i in 16:
		var a=PI*i/8
		var edge=Vector3(cos(a),sin(a),0)*(.49 if i%4==0 else (.37 if i%2==0 else .241))
		rod(deco,Vector3.ZERO,edge,.023,gold,.22)
		orb(deco,edge,Vector3.ONE*(.037 if i%2==0 else .021),neon)
	orb(deco,Vector3.ZERO,Vector3(.103,.103,.074),gold)
	orb(deco,Vector3(0,0,.043),Vector3.ONE*.083,opal)
	return deco

func portico(wall):
	var temple=group(wall,Vector3(0,2.43,.47),"Temple of Zeus")
	var lapis=mat("102a4f",.22,.4)
	for band in [[0,3.83,.12,gold],[.108,3.75,.11,marble],[.51,3.62,.74,lapis],[.885,3.8,.084,gold]]:
		box(temple,Vector3.UP*band[0],Vector3(band[1],band[2],.35),band[3])
	sheet(temple,Vector3(0,.121,.186),3.72,.153,tex("greek",3,1,.6),true)
	label3(temple,Vector3(0,.545,.198),"O L Y M P U S",.393,"ffe4a1",2)
	for i in 12:
		box(temple,Vector3(0,.945+.042*i,0),Vector3(3.65-.30*i,.046,.277),lapis)
	for s in [-1,1]:
		rod(temple,Vector3(0,1.456,.178),Vector3(1.94*s,.919,.178),.044,gold)
		rod(temple,Vector3(0,1.406,.189),Vector3(1.89*s,.881,.189),.013,neon)
		for i in 3:
			rod(temple,Vector3(.165*s,1.022+.078*i,.172),Vector3(s*(.51+.057*i),1.066+.074*i,.172),.021,gold,.24)
		var star=starburst(temple,Vector3(1.50*s,.52,.189))
		star.scale=Vector3.ONE*.45
		for j in 4:
			orb(temple,Vector3((.8+.207*j)*s,1.007,.163),Vector3.ONE*.027,neon)
	rod(temple,Vector3(.08,1.373,.19),Vector3(-.094,1.14,.19),.019,opal,2.1)
	rod(temple,Vector3(-.094,1.14,.19),Vector3(.087,1.14,.19),.035,opal)
	rod(temple,Vector3(.087,1.14,.19),Vector3(-.078,.938,.19),.034,opal,.15)

func slot(wall,x):
	var g=group(wall,Vector3(x,0,.83),"Olympus")
	cabinets.append(g)
	box(g,Vector3(0,1.03,0),Vector3(.79,2.06,.68),ebony)
	box(g,Vector3(0,1.493,.355),Vector3(.758,1.08,.1),gold)
	box(g,Vector3(0,1.49,.408),Vector3(.708,1.025,.044),mat("0b2131"))
	for s in [-1,1]:
		box(g,Vector3(.356*s,.47,.36),Vector3(.027,.68,.044),teal)
		box(g,Vector3(.367*s,1.49,.438),Vector3(.026,1.064,.114),bronze)
		for i in 9:
			orb(g,Vector3(.363*s,1.06+i*.11,.50),Vector3.ONE*.016,opal if i%2==0 else neon)
	box(g,Vector3(0,.53,.36),Vector3(.49,.22,.13),gold)
	box(g,Vector3(0,.53,.43),Vector3(.44,.15,.02),ebony)
	box(g,Vector3(0,.91,.5),Vector3(.775,.127,.45),bronze)
	cyl(g,Vector3(0,2.09,0),.11,.078,gold)
	orb(g,Vector3(0,2.15,0),Vector3(.09,.112,.09),teal)
	sheet(g,Vector3(0,1.891,.46),.676,.184,tex("slot",1,1,1.21),true)
	sheet(g,Vector3(0,1.106,.46),.674,.184,tex("olympus",1,1,1.08),true)
	for v in [1.237,1.748]:
		box(g,Vector3(0,v,.538),Vector3(.708,.066,.229),gold)
		sheet(g,Vector3(0,v,.666),.687,.049,tex("greek",1,1,.53),true)
	for i in [-1,0,1,2]:
		box(g,Vector3(-.13+.202*i,1.495,.63),Vector3(.012,.468,.034),gold)
	for s in [-1,1]:
		box(g,Vector3(-.029+.319*s,1.495,.665),Vector3(.05,.014,.011),ruby)

func plant(pos):
	var g=group(room,pos,"Kentia palm")
	obstacles.append([Vector2(pos.x,pos.z),Vector2(.55,.55)])
	cyl(g,Vector3(0,.39,0),.27,.78,ebony,1.43)
	for y in [.08,.64,.77]: hoop(g,Vector3.UP*y,.273+y*.15,.029,gold)
	for i in 22:
		var a=i*2.4
		var v=Vector3(cos(a),0,sin(a))
		var h=decor_rng.randf_range(.37,1.34)
		var p=Vector3.UP*.75
		for j in 6:
			var u=(j+1)/6.0
			var q=v*pow(u,1.5)*(.91-h*.25)+Vector3.UP*(.75+h*(2.65*u-1.8*u*u))
			rod(g,p,q,.014+.055*sin(PI*u),mat("236047" if i%2 else "134935"),.36 if j==5 else 1,6)
			p=q

func machine(parent,location):
	var g=group(parent,location,"Infinite ATM")
	var center=g.global_position
	obstacles.append([Vector2(center.x,center.z),Vector2(.91,.64)])
	box(g,Vector3(0,1.05,0),Vector3(1.24,2.10,.75),ebony)
	box(g,Vector3(0,1.37,.28),Vector3(1.14,1.39,.28),mat("646556",.4,.3))
	box(g,Vector3(0,1.9,.437),Vector3(1.05,.29,.06),gold)
	box(g,Vector3(0,1.9,.475),Vector3(1,.239,.033),ebony)
	label3(g,Vector3(0,1.9,.5),"A T M",.21,"ffdc88",0,false)
	for s in [-1,1]:
		box(g,Vector3(.581*s,1.15,.387),Vector3(.022,1.78,.03),teal)
	box(g,Vector3(0,1.409,.42),Vector3(.904,.59,.09),ebony)
	box(g,Vector3(0,1.41,.467),Vector3(.805,.486,.025),mat("043931",0,.2,.87))
	label3(g,Vector3(0,1.47,.49),"CASHIER",.11,"acffaf",0,false)
	label3(g,Vector3(0,1.33,.49),"OPEN  24  HOURS",.058,"acffaf",0,false)
	box(g,Vector3(0,.995,.497),Vector3(1.1,.11,.35),bronze)
	for row in 4:
		for j in 3: box(g,Vector3(-.26+j*.097,1.064,.484+row*.05),Vector3(.082,.025,.043),silk if row!=3 else gold)
	box(g,Vector3(.25,1.055,.52),Vector3(.31,.057,.056),teal)
	box(g,Vector3(0,.74,.435),Vector3(.66,.14,.064),gold)
	box(g,Vector3(0,.747,.48),Vector3(.56,.054,.032),ebony)
	cyl(g,Vector3.UP*.13,.77,.26,bronze)
	bulb(g,Vector3(0,1.48,.96),"66d8ce",.38,2.52).light_specular=0
	return g

func air():
	for i in 36:
		var puff=Sprite3D.new()
		room.add_child(puff)
		puff.texture=preload("res://art/mist.png")
		puff.modulate=Color(.86,.8,1,.082)
		puff.pixel_size=.045
		puff.scale.y=.35
		puff.shaded=false
		puff.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		puff.position=Vector3(decor_rng.randf_range(-7,7),decor_rng.randf_range(1.4,4),decor_rng.randf_range(-27,6))
		plumes.append([puff,puff.position])

# Static copies share one draw call per mesh and material.
func batch(root):
	var buckets={}
	for n in root.find_children("*","MeshInstance3D",true,false):
		var key=[n.mesh,n.material_override]
		if not buckets.has(key): buckets[key]=[]
		buckets[key].append(n)
	for key in buckets:
		var items=buckets[key]
		if items.size()<4: continue
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=key[0]
		mm.instance_count=items.size()
		var obj=MultiMeshInstance3D.new()
		obj.multimesh=mm
		obj.material_override=key[1]
		obj.cast_shadow=items[0].cast_shadow
		root.add_child(obj)
		var inv=root.global_transform.affine_inverse()
		for i in items.size():
			var n=items[i]
			mm.set_instance_transform(i,inv*n.global_transform)
			n.free()
