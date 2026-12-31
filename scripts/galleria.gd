extends RefCounted
const Plan=preload("res://scripts/cinema_floor.gd")
const Fitout=preload("res://scripts/shop_unit.gd")
const MID=Plan.CENTER
const W=Plan.HALF_WIDTH
const D=Plan.LIP-Plan.NORTH
const COURT=Plan.COURT
const STEP=Plan.FRONT
var wings
var units=[]
var seats=[]
var brass
var ink
var enamel
var ivory
var walnut
var metal
var fixture=preload("res://scripts/foyer.gd").new()

func build(g,r,cinema):
	brass=cinema.gilt
	ink=cinema.ink
	enamel=cinema.teal
	ivory=cinema.ivory
	walnut=g.mat("53251d",.24,.41,.06)
	metal=g.mat("673f2e",.41,.43,.16)
	var floor_mat=ShaderMaterial.new()
	floor_mat.shader=preload("res://scripts/galleria_floor.gdshader")
	floor_mat.set_shader_parameter("marble",preload("res://art/stone.png"))
	g.sheet(r,Vector3(0,0,MID),2.*W,D,floor_mat)
	var court=g.group(r,Vector3.ZERO,"Royale Galleria • Cinema Court")
	g.sheet(court,Vector3(0,.009,MID),5.92,D,g.hospitality._plume(g,11,26,.066))
	g.box(court,Vector3(0,7.46,MID),Vector3(22,.25,D),ink)
	for s in [-1,1]:
		for x in [2.78,2.89]:
			g.box(court,Vector3(x*s,.016,MID),Vector3(.045,.014,D),brass)
		for x in [3.06,3.3,10.74]:
			g.box(court,Vector3(x*s,7.25,MID),Vector3(.096,.18,D),brass)
		for z in [16.9,26.93]:
			var c=g.group(court,Vector3(10.65*s,0,z))
			c.scale.y=1.45
			fixture.pillar(g,c,Vector2.ZERO,false)
			g.zone_obstacle(r,Vector2(10.65*s,z),Vector2(.79,.79))
		var back=fixture.wall(g,court,Vector3(6.37*s,0,Plan.LIP),PI,9.38,-.43 if s>0 else INF)
		g.box(back,Vector3(0,7.12,0),Vector3(9.38,.64,.22),enamel)
		if s<0: directory(g,back)
		cinema.chandelier(g,court,Vector3(5.*s,7.29,MID))
		g.bulb(court,Vector3(s*7.14,3.44,25.9),"ffd896",2.,7.)
	var lift=g.group(court,cinema.ELEVATOR,"Elevator • V")
	lift.rotation.y=PI
	fixture.portal(g,lift,0,"suite","ELEVATOR",4)
	g.zone_spot(r,"lift",cinema.ELEVATOR+Vector3(0,1.56,-.48),"Call the elevator",3.1)
	g.zone_obstacle(r,Vector2(6.8,29.),Vector2(2.64,.82))
	g.batch(court)
	wings=g.group(r,Vector3.ZERO,"The shopping arcades")
	var builder=Fitout.new()
	builder.prepare(g)
	for s in [-1,1]:
		var wing=g.group(wings,Vector3.ZERO,"West arcade" if s<0 else "East arcade")
		roof(g,wing,s)
		gateway(g,wing,s)
		garden(g,wing,r,s)
		end_wall(g,wing,s)
		fountain(g,wing,r,s)
		g.batch(wing)
		# Twin rows facing the same public walk. Every doorway opens directly onto it.
		for col in 3:
			for side in [-1,1]:
				var id=1+units.size()
				var x=s*(COURT+(col+.5)*STEP)
				var z=Plan.NORTH if side<0 else Plan.LIP
				var unit=g.group(wings,Vector3(x,0,z),"Shop %02d"%id)
				unit.rotation.y=0. if side<0 else PI
				builder.build(g,unit,id)
				units.append(unit)
				# Two glazed sections divided by a three-metre opening.
				for j in [-1,1]:
					g.zone_obstacle(r,Vector2(x+j*3.32,z),Vector2(1.99,.46))
				for edge in ([0,1] if col==0 else [1]):
					var wall_x=s*(COURT+(col+edge)*STEP)
					g.zone_obstacle(r,Vector2(wall_x,z+side*Plan.DEPTH*.5),Vector2(.44,Plan.DEPTH*.5+.24))

func directory(g,parent):
	var d=g.group(parent,Vector3(0,2.69,.16),"Arcade directory")
	g.box(d,Vector3.ZERO,Vector3(6.72,2.94,.16),brass)
	g.box(d,Vector3.BACK*.084,Vector3(6.59,2.81,.072),enamel)
	for y in [-1.289,1.289,.139]:
		g.box(d,Vector3(0,y,.13),Vector3(6.26,.022,.018),brass)
	g.label3(d,Vector3(0,.991,.147),"L E V E L     V",.191,"ffd28a")
	g.label3(d,Vector3(0,.533,.147),"Royale Galleria",.533,"fff3cf")
	for s in [-1,1]:
		var x=s*1.42
		g.label3(d,Vector3(x,-.337,.147),"EAST ARCADE" if s<0 else "WEST ARCADE",.241,"fff1ce")
		g.label3(d,Vector3(x,-.805,.147),"07    –    12" if s<0 else "01    –    06",.289,"ffd17c")
		for j in [-1,1]:
			g.box(d,Vector3(s*2.74,-.566+.095*j,.153),Vector3(.298,.038,.021),ivory).rotation.z=-s*j*PI/4
	g.box(d,Vector3(0,-.58,.154),Vector3(.014,1.,.021),brass)

func gateway(g,node,s):
	var gate=g.group(node,Vector3(s*11.,0,MID))
	gate.rotation.y=-s*PI/2
	for x in [-2.76,2.76]:
		g.cyl(gate,Vector3(x,6.32,0),.036,2.1,brass)
	g.box(gate,Vector3(0,5.19,0),Vector3(6.43,1.15,.15),brass)
	for j in [-1,1]:
		var face=g.group(gate,Vector3(0,5.19,j*.08))
		if j<0: face.rotation.y=PI
		g.box(face,Vector3.ZERO,Vector3(6.32,1.043,.052),enamel)
		var name="W E S T    A R C A D E" if s<0 else "E A S T    A R C A D E"
		var span="SHOPS    01 – 06" if s<0 else "SHOPS    07 – 12"
		g.label3(face,Vector3(0,.146,.048),name if j>0 else "R O Y A L E   C I N E M A",.36,"ffefc4")
		g.label3(face,Vector3(0,-.226,.048),span if j>0 else "FOYER     •     ELEVATOR",.184,"ffcc78",0,false)
		for k in [-1,1]:
			g.box(face,Vector3(k*2.682,0,.046),Vector3(.163,.163,.034),ivory).rotation.z=PI/4

func roof(g,node,s):
	var vault=g.group(node,Vector3(26.*s,0,MID),"Barrel skylight")
	var sky=g.hospitality._sky_mat(0,preload("res://art/hotel_night.png"))
	for j in [-1,1]:
		g.box(vault,Vector3(0,7.42,j*5.69),Vector3(30.05,.23,3.02),ink)
		for z in [4.26,4.44,6.13,6.39]:
			g.box(vault,Vector3(0,7.245,j*z),Vector3(30.,.163,.117),brass if z!=4.44 else ivory)
		for i in 12:
			var x=-13.75+i*2.5
			g.cyl(vault,Vector3(x,7.23,5.31*j),.186,.141,brass)
			g.cyl(vault,Vector3(x,7.147,5.31*j),.146,.053,ivory)
	# A glazed arch spans the length of each arcade. Bronze mullions follow the curve.
	for k in 12:
		var a=PI*k/12.
		var b=PI*(k+1)/12.
		var p=Vector3(0,7.29+2.24*sin(a),4.24*cos(a))
		var q=Vector3(0,7.29+2.24*sin(b),4.24*cos(b))
		var pane=g.box(vault,(p+q)*.5,Vector3(30.04,.062,p.distance_to(q)+.012),sky)
		pane.rotation.x=atan2(q.y-p.y,p.z-q.z)
		g.rod(vault,p+Vector3.LEFT*15,p+Vector3.RIGHT*15,.059,metal)
		for v in 13:
			var shift=Vector3.RIGHT*(v*2.5-15.)
			g.rod(vault,p+shift,q+shift,.134 if v%4==0 else .047,brass if v%4==0 else metal)
	for x in [-10.,0.,10.]:
		pendant(g,vault,Vector3(x,5.91,0))
		for j in [-1,1]:
			g.bulb(vault,Vector3(x,4.53,j*4.21),"ffdeb4",2.15,8.43).light_specular=.23
	for x in [-14.92,14.92]:
		g.box(vault,Vector3(x,8.46,0),Vector3(.15,2.41,8.62),ink)

func pendant(g,parent,at):
	var lamp=g.group(parent,at,"Opal pendant")
	g.cyl(lamp,Vector3.UP*2.05,.04,3.1,brass)
	g.cyl(lamp,Vector3.UP*.59,.26,.41,brass,.51)
	for y in [-.36,.405]:
		g.hoop(lamp,Vector3.UP*y,.645,.043,brass)
		g.cyl(lamp,Vector3.UP*y,.61,.099,enamel)
	for i in 12:
		var a=TAU*i/12.
		g.cyl(lamp,Vector3(.58*cos(a),0,.58*sin(a)),.111,.72,ivory,1,10)
		g.cyl(lamp,Vector3(.71*cos(a),.026,.71*sin(a)),.019,.823,brass)
	g.orb(lamp,Vector3.DOWN*.41,Vector3(.531,.243,.531),ivory)
	g.orb(lamp,Vector3.DOWN*.69,Vector3.ONE*.09,brass)
	g.bulb(lamp,Vector3.DOWN*1.14,"ffdeab",2.71,8.44)


func garden(g,node,r,s):
	var x=s*21.
	var island=g.group(node,Vector3(x,0,MID),"Palm court")
	g.box(island,Vector3.UP*.12,Vector3(5.9,.24,1.55),enamel)
	g.box(island,Vector3.UP*.36,Vector3(5.83,.46,1.49),g.marble)
	g.box(island,Vector3.UP*.613,Vector3(5.91,.065,1.56),brass)
	g.box(island,Vector3.UP*.655,Vector3(5.72,.044,1.37),ink)
	g.zone_obstacle(r,Vector2(x,MID),Vector2(3.32,1.08))
	for j in [-1,1]:
		var seat=g.group(island,Vector3(0,0,j*.699))
		if j<0: seat.rotation.y=PI
		fixture.bench(g,seat)
		for k in [-1,0,1]:
			var cushion=g.group(seat,Vector3(k*1.018,0,.76),"Palm court seat")
			seats.append(cushion)
			g.zone_spot(r,"sofa",r.to_local(cushion.to_global(Vector3(0,1.,.26))),"Sit by the palms",2.16)
		g.zone_obstacle(r,Vector2(x,MID+j*1.42),Vector2(2.01,.94))
		palm(g,island,Vector3(j*2.28,.654,0),1.12)
		for k in 6:
			var pos=Vector3(j*(.14+k*.305),.739,.34*sin(k*3.46))
			g.orb(island,pos,Vector3(.36,.35,.48),g.mat("24513a" if k%2 else "327045"))
			g.orb(island,pos+Vector3(.07,.31,.1),Vector3(.108,.064,.105),g.mat("ec8754",0,.55,.24))
	for j in [-1,1]:
		g.bulb(island,Vector3(2.18*j,2.16,.25),"ffe4aa",.77,3.28)

func closest_seat(point):
	var chosen=seats[0]
	for seat in seats:
		if point.distance_squared_to(seat.global_position)<point.distance_squared_to(chosen.global_position):
			chosen=seat
	return chosen

func palm(g,node,pos,factor):
	var tree=g.group(node,pos,"Kentia")
	tree.scale=Vector3.ONE*factor
	g.cyl(tree,Vector3.UP*1.11,.103,2.22,g.bronze,.63,9)
	for i in 11: g.cyl(tree,Vector3.UP*(.12+i*.184),.112-.003*i,.048,walnut,.93,9)
	for i in 18:
		var a=i*2.4
		var length=1.21+.35*sin(i*3.7)
		var tilt=.72+.34*sin(i*.91)
		var axis=Vector3(cos(a),0,sin(a))
		var tangent=Vector3(-sin(a),0,cos(a))
		var leaf=g.mat(["206545","378354","538c41"][i%3],.04,.67,.11)
		var last=Vector3.UP*2.1
		for j in 6:
			var t=(j+1)/6.
			var tip=axis*length*t+Vector3.UP*(2.1+tilt*t*(3.22-2.86*t))
			g.rod(tree,last,tip,.021,leaf,1,5)
			for k in [-1,1]:
				var width=(.125+.236*sin(t*PI))*(1.1-t*.55)
				var end=last+axis*.35+k*tangent*width+Vector3.DOWN*(.1+.28*t)
				g.rod(tree,last,end,.067*(1.1-.53*t),leaf,.05,5)
			last=tip

func end_wall(g,node,s):
	var end=g.group(node,Vector3(W*s,0,MID),"Panoramic window")
	end.rotation.y=-s*PI/2
	g.box(end,Vector3(0,3.74,-.091),Vector3(D,7.55,.18),ink)
	g.sheet(end,Vector3(0,3.93,.028),14.25,6.62,g.tex("strip",1,1,1.02),true)
	for i in range(-4,5):
		g.box(end,Vector3(1.77*i,3.67,.13),Vector3(.111,7.35,.21),metal)
		g.box(end,Vector3(1.77*i,3.67,.241),Vector3(.029,7.35,.024),brass)
	for y in [.22,.61,4.83,6.62,7.22]:
		g.box(end,Vector3(0,y,.129),Vector3(D,.097,.214),brass)
	g.box(end,Vector3(0,.347,.15),Vector3(D,.605,.21),enamel)
	var sign=g.group(end,Vector3(0,5.72,.33))
	g.box(sign,Vector3.ZERO,Vector3(10.12,1.28,.154),brass)
	g.box(sign,Vector3.BACK*.093,Vector3(9.96,1.16,.066),enamel)
	g.label3(sign,Vector3(0,.142,.145),"Royale Galleria",.677,"ffe8ae")
	g.label3(sign,Vector3(0,-.334,.145),"L A S    V E G A S     •     1 9 6 6",.16,"ffdf98")
	for x in [-3.76,3.76]:
		for i in 4:
			g.box(sign,Vector3(x,0,.146),Vector3(.031,.76 if i%2==0 else .48,.022),ivory).rotation.z=PI*.25*i

func fountain(g,node,r,s):
	# Centre the basin between shop entrances to keep all six crossings clear.
	var at=Vector3(s*31.,0,MID)
	var pool=g.group(node,at,"The wishing pool")
	var water=ShaderMaterial.new()
	water.shader=preload("res://scripts/fountain.gdshader")
	var stream=g.mat("78e5e4",.15,.25,.66)
	var radius=2.08
	# Keep the corners of the round basin walkable.
	for i in 7:
		var dz=(i-3)*.68
		var half=sqrt(2.41*2.41-pow(maxf(0.,absf(dz)-.34),2))
		g.zone_obstacle(r,Vector2(at.x,MID+dz),Vector2(half,.341))
	g.cyl(pool,Vector3.UP*.135,radius,.27,enamel,1.,64)
	g.cyl(pool,Vector3.UP*.378,1.98,.339,g.marble,1.07,64)
	g.hoop(pool,Vector3.UP*.257,2.013,.036,brass)
	g.hoop(pool,Vector3.UP*.555,2.069,.078,brass)
	g.cyl(pool,Vector3.UP*.566,1.958,.062,water,1.,64)
	g.cyl(pool,Vector3.UP*1.169,.361,1.204,brass,.48)
	g.cyl(pool,Vector3.UP*1.71,.229,.379,enamel,3.8)
	g.hoop(pool,Vector3.UP*1.907,.883,.051,brass)
	g.cyl(pool,Vector3.UP*1.921,.846,.035,water)
	g.cyl(pool,Vector3.UP*2.123,.144,.425,brass,.66)
	g.orb(pool,Vector3.UP*2.36,Vector3.ONE*.197,ivory)
	for k in 3:
		var ring=g.hoop(pool,Vector3.UP*2.36,.548,.033,brass)
		ring.rotation=Vector3(PI/2,k*PI/3,.43)
	for k in 18:
		var a=TAU*k/18.
		var v=Vector3(cos(a),0,sin(a))
		var last=v*.834+Vector3.UP*1.927
		for j in 9:
			var t=(j+1)/9.
			var pt=v*(.834+.86*t)+Vector3.UP*(1.927+.37*t-1.711*t*t)
			g.rod(pool,last,pt,.018,stream,1.,6)
			last=pt
		g.hoop(pool,v*1.694+Vector3.UP*.608,.124,.008,stream)
	g.bulb(pool,Vector3.UP*2.94,"a4efee",2.6,6.6)
