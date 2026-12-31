extends RefCounted
const Reader=preload("res://scripts/reader.gd")
var reader=Reader.new()
var games=preload("res://scripts/parlour.gd").new()
var deck=preload("res://scripts/turntable.gd").new()
var seats=[]
var fire
var hour
var minute
var second=-1
var walnut
var panel
var gold
var lamp
var hides
var rng=RandomNumberGenerator.new()
var spines=[]
const LEVEL=3.6
const TOP=5.
const TOE=-1.8

# The two stair corridors connect the front edge of the balcony to the ground.
# Keep each side of the rail solid even when walking diagonally.
func walk(g,previous):
	var r=g.roots.library
	var p=r.to_local(g.walk)
	var old=r.to_local(previous)
	var stair=absf(old.x)>5.5
	if old.z>=TOP:
		if p.z<TOP and (absf(p.x)<5.98 or absf(p.x)>7.75): p.z=TOP
	elif old.z<=TOE:
		if p.z>TOE and absf(p.x)>5.18 and (absf(p.x)<5.98 or absf(p.x)>7.75): p.z=TOE
	elif stair:
		p.x=signf(old.x)*clampf(absf(p.x),5.98,7.75)
	else:
		p.x=clampf(p.x,-5.18,5.18)
		p.z=minf(p.z,4.24)
	if p.z>=TOP and absf(p.x)<5.98: p.z=maxf(p.z,5.49)
	var height=LEVEL if p.z>=TOP else (LEVEL*clampf((p.z-TOE)/(TOP-TOE),0.,1.) if absf(p.x)>5.5 else 0.)
	p.y=1.72+height
	g.walk=r.to_global(p)

func seat_at(point,yaw):
	var best=-INF
	var choice=seats[0]
	for seat in seats:
		var delta=seat.to_global(Vector3(0,1,.11))-point
		var v=Vector2(delta.x,delta.z)
		var score=Vector2(-sin(yaw),-cos(yaw)).dot(v.normalized())-.062*v.length()
		if v.length()<2.15 and score>best:
			choice=seat
			best=score
	return choice

func build(g,r):
	rng.seed=196612
	g.zone_bounds(r,Vector2(8.04,8.18))
	walnut=g.mat("452218",.095,.43)
	panel=g.mat("271519",.1,.54)
	gold=g.mat("bb8444",.46,.39,.14)
	hides=g.mat("6b3026",.05,.4)
	lamp=g.mat("ffcf82",.03,.5,2.42)
	var shell=g.group(r,Vector3.ZERO,"The stacks")
	g.hospitality._city(g,r)
	var floor_finish=g.tex("oak",8,8).duplicate()
	floor_finish.albedo_color=Color("723c29")
	g.sheet(shell,Vector3.ZERO,18,18,floor_finish)
	for y in [7.83,8.02]:
		g.box(shell,Vector3(0,y,-8.62),Vector3(18,.23,.81),walnut)
		g.box(shell,Vector3(0,y-.104,-8.197),Vector3(18,.022,.043),gold)
	g.box(shell,Vector3(0,8.24,0),Vector3(18,.24,18),walnut)
	for i in range(-3,4):
		for j in 2:
			var cross=g.group(shell)
			cross.rotation.y=j*PI/2
			g.box(cross,Vector3(i*2.56,8.013,0),Vector3(.2,.241,18),panel)
			g.box(cross,Vector3(i*2.56,7.893,0),Vector3(.065,.021,18),gold)
	for s in [-1,1]:
		g.box(shell,Vector3(s*9.,4.,0),Vector3(.22,8.,18.),walnut)
		var wall=g.group(shell,Vector3(s*8.85,0,0))
		wall.rotation.y=-s*PI/2
		for j in 6:
			var at=-7.36+2.94*j
			stack(g,wall,Vector3(at,.1,0),2.91,8)
			stack(g,wall,Vector3(at,4.03,0),2.91,8)
			if s*at< -1.9: g.zone_spot(r,"stacks",Vector3(s*8.36,1.4,s*at),"Browse the library",2.38)
		for y in [.19,3.91,7.84]:
			g.box(wall,Vector3(0,y,.26),Vector3(18,.21,.63),walnut)
			g.box(wall,Vector3(0,y+.082,.581),Vector3(18,.027,.031),gold)
		window(g,shell,s)
		stairs(g,shell,s)
		chandelier(g,shell,Vector3(s*3.93,5.96,-1.46))
	g.box(shell,Vector3(0,4.,8.96),Vector3(18,8.1,.24),walnut)
	var loft=g.group(shell,Vector3(0,LEVEL,8.78))
	loft.rotation.y=PI
	for s in [-1,1]:
		for x in [3.86,7.]:
			stack(g,loft,Vector3(x*s,0,0),3.07,9)
			g.zone_spot(r,"stacks",Vector3(x*s,LEVEL+1.25,8.33),"Browse the library",2.6)
	preload("res://scripts/foyer.gd").new().portal(g,loft,0,"gallery","LEVEL  II")
	g.zone_spot(r,"gallery",Vector3(0,LEVEL+1.5,8.26),"Return to Level II",2.93)
	g.box(shell,Vector3(0,3.44,6.91),Vector3(17.82,.32,3.82),walnut)
	g.sheet(shell,Vector3(0,3.61,6.91),17.74,3.8,g.hospitality._plume(g,28.,6.))
	var lower=g.group(shell,Vector3(0,0,5.38))
	lower.rotation.y=PI
	for x in [-4.35,-1.45,1.45,4.35]:
		stack(g,lower,Vector3(x,.08,0),2.88,7)
		if absf(x)<3: g.zone_spot(r,"stacks",Vector3(x,1.32,4.94),"Browse the library",2.54)
		g.bulb(shell,Vector3(x,2.95,3.86),"ffad55",1.48,4.1)
	g.box(lower,Vector3(0,3.4,.38),Vector3(11.68,.46,.23),panel)
	for y in [3.22,3.58]: g.box(lower,Vector3(0,y,.505),Vector3(11.7,.04,.056),gold)
	g.label3(lower,Vector3(0,3.42,.52),"T H E    R O Y A L E    L I B R A R Y",.227,"ffd491")
	rail(g,shell,Vector3(-5.69,LEVEL,5.19),Vector3(5.69,LEVEL,5.19),46)
	hearth(g,r,shell)
	salon(g,r,shell)
	writing_desk(g,r,shell)
	deck.build(g,r)
	var darts=preload("res://scripts/darts.gd").new()
	var target=Vector3(3.78,1.73,4.15)
	darts.build(g,r,target,PI)
	g.lounge.boards.append(darts)
	g.zone_spot(r,"darts2",target,"Play library darts",3.67)
	g.zone_obstacle(r,Vector2(3.78,4.46),Vector2(1.56,.65))
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_colors=true
	mesh.use_custom_data=true
	mesh.mesh=BoxMesh.new()
	mesh.instance_count=spines.size()
	for i in spines.size():
		mesh.set_instance_transform(i,spines[i][0])
		mesh.set_instance_color(i,spines[i][1])
		mesh.set_instance_custom_data(i,Color(spines[i][2],0.,0.))
	var books=MultiMeshInstance3D.new()
	books.multimesh=mesh
	var binding=ShaderMaterial.new()
	binding.shader=preload("res://scripts/bindings.gdshader")
	books.material_override=binding
	books.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell.add_child(books)
	spines.clear()
	g.batch(shell)
	reader.restore(g)

func stack(g,parent,at,w,rows):
	var c=g.group(parent,at)
	var h=.43*rows+.27
	g.box(c,Vector3(0,h*.5,.085),Vector3(w,h,.17),panel)
	for s in [-1,1]:
		g.box(c,Vector3(s*(w*.5-.061),h*.5,.28),Vector3(.135,h,.524),walnut)
		g.box(c,Vector3(s*(w*.5-.061),h*.5,.544),Vector3(.023,h,.019),gold)
	for j in rows+1:
		var y=.212+j*.43
		g.box(c,Vector3(0,y,.289),Vector3(w,.063,.453),walnut)
		g.box(c,Vector3(0,y+.01,.521),Vector3(w,.011,.011),gold)
		if j==rows: continue
		var x=.15-w*.5
		while x<w*.5-.24:
			var width=rng.randf_range(.071,.141)
			var tall=rng.randf_range(.251,.352)
			var color=Color(["703328","972e27","4c2231","114c45","825533","29233a","22394b","b89562","4b2921"][rng.randi_range(0,8)])
			var p=Vector3(x+width*.5,y+.033+tall*.5,.359+rng.randf_range(-.019,.012))
			spines.append([c.transform.translated_local(p).scaled_local(Vector3(width,tall,.267)),color,rng.randf()])
			spines[-1][0]=parent.transform*spines[-1][0]
			x+=width+.006

func stairs(g,r,s):
	var x=6.87*s
	for i in 20:
		var y=LEVEL*(i+1)/20.
		var z=TOE+(i+.5)*.34
		g.box(r,Vector3(x,y*.5,z),Vector3(2.57,y,.341),walnut)
		g.box(r,Vector3(x,y-.084,z-.014),Vector3(1.76,.18,.351),g.wine)
		g.box(r,Vector3(x,y,z-.165),Vector3(2.54,.026,.036),gold)
	for edge in [5.68,8.085]:
		var a=Vector3(edge*s,0,TOE)
		var b=Vector3(edge*s,LEVEL,TOP)
		g.rod(r,a,b,.145,panel)
		rail(g,r,a,b,26)
	g.bulb(r,Vector3(x,4.64,1.08),"ffb463",2.3,6.52)

func rail(g,r,a,b,n):
	for h in [0.14,.861,.982]:
		g.rod(r,a+Vector3.UP*h,b+Vector3.UP*h,.056 if h>.9 else .024,walnut if h>.9 else gold)
	for i in n+1:
		var p=a.lerp(b,float(i)/n)
		g.cyl(r,p+Vector3.UP*.495,.026,.99,gold,1.,8)
		g.cyl(r,p+Vector3.UP*.49,.041,.35,walnut,.66,8)
		for h in [.312,.662]: g.orb(r,p+Vector3.UP*h,Vector3.ONE*.046,gold)
		if i==0 or i==n:
			g.cyl(r,p+Vector3.UP*.54,.102,1.16,walnut,1,12)
			g.orb(r,p+Vector3.UP*1.188,Vector3.ONE*.132,gold)

func window(g,r,s):
	var x=s*4.13
	for row in [[6.37,1.26],[.46,.92]]:
		g.box(r,Vector3(x,row[0],-8.85),Vector3(3.29,row[1],.23),walnut)
	g.box(r,Vector3(x,7.44,-8.85),Vector3(3.29,1.36,.23),walnut)
	for z in [-1,1]:
		g.box(r,Vector3(x+1.601*z,3.4,-8.76),Vector3(.163,5.73,.31),gold)
		for i in 6:
			var u=float(i)/5.
			var top=Vector3(x+z*(1.55-.65*u),6.23,-8.47+.065*cos(i*PI))
			var tie=Vector3(x+z*(1.605-.18*u),2.18,-8.52+.045*cos(i*PI))
			g.rod(r,top,tie,.139,g.mat("42172a",.03,.63),.65,10)
			g.rod(r,tie,Vector3(x+z*(1.56-.39*u),.1,top.z),.103,g.mat("42172a",.03,.63),1.54,10)
		g.cyl(r,Vector3(x+z*1.5,2.21,-8.48),.227,.109,gold)
	for j in range(-1,2):
		g.box(r,Vector3(x+j*.76,3.39,-8.795),Vector3(.063,5.3,.092),panel)
	for j in 6: g.box(r,Vector3(x,.97+j*.94,-8.77),Vector3(3.148,.063,.086),walnut)
	g.rod(r,Vector3(x-1.97,6.21,-8.46),Vector3(x+1.97,6.21,-8.46),.062,gold)
	g.box(r,Vector3(x,.86,-8.65),Vector3(3.32,.148,.62),walnut)
	g.box(r,Vector3(s*7.31,4.,-8.96),Vector3(3.11,8.19,.18),panel)
	for y in [.08,4.01]:
		stack(g,r,Vector3(s*7.29,y,-8.84),2.88,8)
	g.zone_spot(g.roots.library,"stacks",Vector3(s*7.29,1.38,-8.28),"Browse the library",2.4)
	g.bulb(r,Vector3(x,3.85,-7.89),"638ed4",.94,4.82)

func chandelier(g,r,at):
	var c=g.group(r,at)
	g.rod(c,Vector3.ZERO,Vector3.UP*(8.1-at.y),.032,gold)
	g.hoop(c,Vector3.ZERO,.763,.052,gold)
	g.hoop(c,Vector3.UP*.16,.76,.023,gold)
	g.orb(c,Vector3.DOWN*.023,Vector3(.2,.34,.2),gold)
	for i in 10:
		var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/10.)
		g.rod(c,dir*.08,dir*.905,.025,gold)
		g.rod(c,dir*.905,dir*.905+Vector3.UP*.31,.033,gold)
		g.cyl(c,dir*.905+Vector3.UP*.342,.142,.286,lamp,.66,12)
		g.orb(c,dir*.76+Vector3.DOWN*.168,Vector3(.038,.156,.038),g.silk)
		if i%2==0: g.rod(c,dir*.76,Vector3.UP*1.092,.013,gold)
	g.bulb(c,Vector3.DOWN*.459,"ffd194",3.83,10.82).light_specular=.27

func hearth(g,root,r):
	var c=g.group(r,Vector3(0,0,-8.82))
	g.box(c,Vector3(0,4.,0),Vector3(5.02,8.2,.42),walnut)
	for y in [2.72,6.64,7.93]:
		g.box(c,Vector3(0,y,.241),Vector3(5.08,.118,.21),gold)
	for s in [-1,1]:
		for x in [1.39,2.283]:
			g.box(c,Vector3(s*x,4.65,.234),Vector3(.075,3.88,.098),gold)
		var light=Vector3(s*1.83,4.325,.546)
		g.rod(c,light-Vector3.BACK*.368,light,.046,gold)
		for t in [-1,1]:
			g.rod(c,light,light+Vector3(t*.206,.173,0),.043,gold)
			g.cyl(c,light+Vector3(t*.206,.311,0),.155,.337,lamp,.67,16)
		g.bulb(c,light+Vector3.BACK*.283,"ffb55d",1.59,3.43)
		g.box(c,Vector3(1.37*s,1.14,.586),Vector3(.525,2.2,.807),g.marble)
		for i in 4:
			g.cyl(c,Vector3(s*(1.202+.11*i),1.111,1.013),.048,1.494,gold)
		for y in [.31,1.901]:
			g.box(c,Vector3(s*1.36,y,.682),Vector3(.719,.196,.949),g.marble)
	g.box(c,Vector3(0,.139,.85),Vector3(3.86,.266,1.47),g.marble)
	g.box(c,Vector3(0,1.057,.252),Vector3(2.4,1.8,.099),g.ebony)
	g.box(c,Vector3(0,2.093,.641),Vector3(3.441,.425,.764),g.marble)
	g.box(c,Vector3(0,2.36,.67),Vector3(3.907,.139,1.08),g.marble)
	g.box(c,Vector3(0,2.256,.669),Vector3(3.79,.044,1.022),gold)
	g.label3(c,Vector3(0,2.086,1.035),"R O Y A L E    •    M C M L X V I",.144,"552319")
	g.zone_obstacle(root,Vector2(0,-8.),Vector2(2.18,1.14))
	var dial=g.group(c,Vector3(0,4.656,.269))
	for j in 3:
		g.cyl(dial,Vector3.BACK*.074*j,1.128-.061*j,.12,[panel,gold,g.ebony][j],1.,64).rotation.x=PI/2
	for i in 12:
		var a=i*TAU/12
		var pos=Vector3(sin(a),cos(a),0.)
		g.label3(dial,pos*.831+Vector3.BACK*.221,["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"][i],.147,"ffdd91")
		g.rod(dial,pos*.605+Vector3.BACK*.216,pos*.712+Vector3.BACK*.216,.016,gold)
	# Clock hands must stay outside the static furniture batch.
	var center=root.to_local(dial.global_position)
	hour=g.group(root,center+Vector3.BACK*.236)
	minute=g.group(root,center+Vector3.BACK*.258)
	g.rod(hour,Vector3.ZERO,Vector3.UP*.518,.034,gold)
	g.rod(minute,Vector3.ZERO,Vector3.UP*.701,.022,gold)
	g.orb(dial,Vector3.BACK*.285,Vector3.ONE*.079,lamp)
	for i in 4: g.rod(c,Vector3(-.84,.352+.035*i,.453+.157*i),Vector3(.84,.371+.033*i,.453+.157*i),.105,panel)
	var flame=ShaderMaterial.new()
	flame.shader=preload("res://scripts/bonfire.gdshader")
	var mesh=CylinderMesh.new()
	mesh.height=1.
	mesh.top_radius=.008
	mesh.bottom_radius=.5
	mesh.rings=9
	mesh.radial_segments=8
	for i in 21:
		var h=rng.randf_range(.62,1.43)
		var p=Vector3((i%7-3)*.217,.435+h*.5,.477+(i/7)*.164)
		g.mesh_obj(c,mesh,p,flame,Vector3(.393,h,.345))
	fire=g.bulb(c,Vector3(0,1.09,1.524),"ff8a35",3.,6.38)
	g.bulb(c,Vector3(0,4.1,2.38),"ffc780",1.34,6.)

func salon(g,root,r):
	var center=Vector3(0,0,-2.53)
	g.box(r,center+Vector3.UP*.014,Vector3(8.53,.023,7.28),g.wine)
	g.sheet(r,center+Vector3.UP*.031,8.38,7.14,g.hospitality._plume(g,13.82,11.45,.051))
	for s in [-1,1]:
		for j in 2:
			var arm=g.group(r,Vector3(s*2.61,0,-3.75+j*2.309),"Reading chair")
			arm.rotation.y=-s*(1.93+.35*j)
			seats.append(arm)
			g.zone_obstacle(root,Vector2(arm.position.x,arm.position.z),Vector2(.865,.859))
			g.zone_spot(root,"sofa",arm.transform*Vector3(0,1,.11),"Sit by the fire",2.15)
			g.box(arm,Vector3(0,.327,0),Vector3(1.245,.412,1.13),walnut)
			g.orb(arm,Vector3(0,.53,.095),Vector3(.625,.193,.545),hides)
			g.box(arm,Vector3(0,.956,-.43),Vector3(1.236,.977,.254),hides)
			for x in range(-3,4):
				g.orb(arm,Vector3(x*.178,1.33,-.434),Vector3(.154,.221,.196),hides)
				for y in 3:
					g.orb(arm,Vector3(x*.166,1.29-y*.184,-.312),Vector3(.117,.147,.093),hides)
					g.orb(arm,Vector3(x*.166,1.29-y*.184,-.222),Vector3.ONE*.018,gold)
			for t in [-1,1]:
				g.rod(arm,Vector3(.558*t,.847,-.462),Vector3(.558*t,.847,.572),.15,hides)
				g.box(arm,Vector3(.55*t,.589,.041),Vector3(.201,.501,.91),hides)
				g.orb(arm,Vector3(.558*t,.847,.574),Vector3(.148,.149,.072),hides)
				g.cyl(arm,Vector3(.558*t,.847,.639),.042,.021,gold).rotation.x=PI/2
		var end=g.group(r,Vector3(s*2.82,0,-2.614))
		g.cyl(end,Vector3.UP*.845,.379,.081,walnut)
		g.cyl(end,Vector3.UP*.462,.11,.72,gold,.68)
		g.cyl(end,Vector3.UP*.09,.292,.13,walnut)
		g.zone_obstacle(root,Vector2(s*2.82,-2.614),Vector2(.61,.605))
		reading_lamp(g,end,Vector3.UP*.889)
	var table=g.group(r,center)
	g.zone_obstacle(root,Vector2(0,-2.53),Vector2(1.59,1.04))
	g.zone_spot(root,"stacks",center+Vector3.UP*.91,"Choose a book",2.82)
	for x in [-1.,1.]:
		for z in [-.54,.54]: g.cyl(table,Vector3(x,.338,z),.058,.592,gold,1.42)
	g.box(table,Vector3.UP*.625,Vector3(2.58,.129,1.423),walnut)
	g.box(table,Vector3.UP*.677,Vector3(2.59,.025,1.43),gold)
	g.box(table,Vector3.UP*.698,Vector3(2.536,.029,1.391),panel)
	for j in 5:
		var b=g.group(table,Vector3((j-2)*.46,.76,.196))
		b.rotation.y=.09*sin(j*7.)
		g.box(b,Vector3.ZERO,Vector3(.302,.063,.412),g.silk)
		for s in [-1,1]:
			g.box(b,Vector3.UP*.038*s,Vector3(.322,.014,.428),g.mat(["702432","194232","243243","572641","593319"][j]))
		g.label3(b,Vector3.UP*.047,"CR",.109,"f4c471").rotation.x=-PI/2
	g.label3(table,Vector3(0,.79,-.37),"T H E    L I B R A R Y",.138,"edc380").rotation.x=-PI/2
	g.bulb(r,Vector3(0,3.55,.14),"ffd398",1.64,7.22)

func writing_desk(g,root,r):
	var desk=g.group(r,Vector3(-4.65,0,-7.24),"Atlas desk")
	g.zone_obstacle(root,Vector2(-4.65,-7.24),Vector2(1.72,1.01))
	for x in [-1.12,1.12]:
		for z in [-.491,.491]:
			g.cyl(desk,Vector3(x,.421,z),.082,.817,walnut,1.34,16)
			g.cyl(desk,Vector3(x,.131,z),.113,.103,gold)
	g.box(desk,Vector3.UP*.803,Vector3(2.588,.161,1.168),panel)
	g.box(desk,Vector3.UP*.89,Vector3(2.752,.042,1.264),gold)
	g.box(desk,Vector3.UP*.948,Vector3(2.748,.086,1.26),walnut)
	reading_lamp(g,desk,Vector3(1.05,.994,-.182))
	var globe=g.group(desk,Vector3(-.87,.994,-.105))
	g.cyl(globe,Vector3.UP*.062,.235,.112,walnut,.66)
	g.cyl(globe,Vector3.UP*.16,.06,.173,gold)
	var world=g.group(globe,Vector3.UP*.57)
	world.rotation.z=.38
	g.hoop(world,Vector3.ZERO,.374,.018,gold).rotation.x=PI/2
	g.cyl(world,Vector3.ZERO,.025,.825,gold)
	var atlas=ShaderMaterial.new()
	atlas.shader=preload("res://scripts/atlas.gdshader")
	g.orb(world,Vector3.ZERO,Vector3.ONE*.341,atlas)
	g.hoop(globe,Vector3.UP*.57,.394,.02,gold)
	var other=g.group(r,Vector3(4.65,0,-7.24),"Checkers desk")
	g.zone_obstacle(root,Vector2(4.65,-7.24),Vector2(1.72,1.01))
	for x in [-1.12,1.12]:
		for z in [-.491,.491]: g.cyl(other,Vector3(x,.45,z),.089,.9,walnut,1.35)
	g.box(other,Vector3.UP*.89,Vector3(2.752,.16,1.264),gold)
	g.box(other,Vector3.UP*.948,Vector3(2.748,.086,1.26),walnut)
	reading_lamp(g,other,Vector3(-1.05,.994,-.182))
	for k in 2:
		var at=games.DESKS[k]
		var board=g.group(r,at)
		var mount=g.group(root,at)
		games.mounts.append(mount)
		games.motion[k].build(g,mount)
		for n in 8:
			var pos=(n-3.5)*.104
			for edge in [-1,1]:
				var file=g.label3(board,Vector3(pos,.03,edge*.434),"abcdefgh"[n],.026,"271519")
				var rank=g.label3(board,Vector3(edge*.434,.03,pos),str(8-n),.026,"271519")
				for tag in [file,rank]:
					tag.rotation=Vector3(-PI/2,PI if edge<0 else 0.,0.)
		g.bulb(root,at+Vector3(0,1.68,.21),"ffe3b2",1.04,2.77)
		g.box(board,Vector3.ZERO,Vector3(.909,.056,.909),gold)
		for i in 8:
			for j in 8:
				var p=Vector3(i-3.5,0,j-3.5)*.104
				g.box(board,p+Vector3.UP*.031,Vector3(.104,.018,.104),panel if (i+j)%2 else g.silk)
		games.place(g,k,games.boards[k])
		g.label3(r,at+Vector3(0,-.158,.562),"C H E C K E R S" if k else "C H E S S",.112,"ffdd9d")
		g.zone_spot(root,games.KINDS[k],at+Vector3(0,.22,.36),"Play "+games.KINDS[k],2.48)
	for side in [-1,1]:
		for j in 3:
			var p=Vector3(side*(1.02+.246*j),2.435,-8.03)
			var h=[.196,.422,.294][j]
			g.cyl(r,p+Vector3.UP*.03,.092,.055,gold)
			g.cyl(r,p+Vector3.UP*(.041+h*.5),.047,h,g.silk)
			g.orb(r,p+Vector3.UP*(h+.105),Vector3(.021,.054,.021),lamp)

func reading_lamp(g,p,at):
	var a=g.group(p,at)
	g.cyl(a,Vector3.UP*.038,.16,.07,gold,.76)
	g.cyl(a,Vector3.UP*.243,.025,.402,gold)
	g.cyl(a,Vector3.UP*.511,.282,.308,lamp,.578,24)
	g.hoop(a,Vector3.UP*.358,.279,.017,gold)
	g.bulb(a,Vector3.UP*.451,"ffb665",.92,3.2)

func tick(g):
	games.tick(g)
	deck.update(g)
	if second!=int(g.clock):
		second=int(g.clock)
		var now=Time.get_time_dict_from_system()
		minute.rotation.z=-TAU*(now.minute+now.second/60.)/60.
		hour.rotation.z=-TAU*(now.hour+now.minute/60.)/12.
	fire.light_energy=2.82+.26*sin(g.clock*12.)+.154*sin(g.clock*21.)
