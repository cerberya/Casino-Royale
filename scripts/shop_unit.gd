extends RefCounted
# The entrance is at local Z zero. All units open toward +Z and stay unfurnished.
const Plan=preload("res://scripts/cinema_floor.gd")
const PAINT=["135255","8c353f","263957","87483b","2e5847","522845"]
const LINING=["ad815f","6c5046","927457","606360","927363","976d65"]
var glass
var brass
var trim
var ivory
var ebony
var stone
var lamp
var plaster
var gold

func prepare(g):
	glass=ShaderMaterial.new()
	glass.shader=preload("res://scripts/shop_glass.gdshader")
	brass=g.mat("d69b52",.49,.34,.23)
	trim=g.mat("69462c",.48,.28,.1)
	ivory=g.mat("ffedc6",.04,.49,.39)
	ebony=g.mat("170f18",.11,.41,.045)
	stone=g.mat("efcca0",.06,.44,.196)
	lamp=g.mat("ffcf88",.09,.35,1.91)
	plaster=g.mat("c49b73",.11,.64,.104)
	gold=g.mat("ffd087",.38,.34,.6)

func build(g,unit,id):
	var index=posmod(id-1+(2 if id>6 else 0),PAINT.size())
	var color=g.mat(PAINT[index],.18,.34,.23)
	var wall=g.mat(LINING[index],.08,.61,.09)
	var style=(index+id/6)%3
	interior(g,unit,wall,id)
	front(g,unit,id,color,style)
	g.batch(unit)

func interior(g,u,wall,id):
	var length=Plan.DEPTH
	var floor_mat=g.tex("oak",4,4) if id%3 else g.tex("stone",4,4,.038)
	g.sheet(u,Vector3(0,.002,-length*.5),10.,length,floor_mat)
	g.box(u,Vector3(0,4.63,-length*.5),Vector3(10.,.21,length),plaster)
	g.box(u,Vector3(0,2.28,-length),Vector3(10.,4.65,.19),wall)
	for s in [-1,1]:
		g.box(u,Vector3(4.929*s,2.28,-length*.5),Vector3(.138,4.66,length),wall)
		for y in [.113,.255,4.16,4.36]:
			g.box(u,Vector3(4.828*s,y,-4.5),Vector3(.079,.048 if y==.255 else .141,8.89),trim if y<.2 else stone)
		for z in [-2.2,-6.7]:
			g.box(u,Vector3(2.43*s,4.476,z),Vector3(2.33,.105,.74),trim)
			g.box(u,Vector3(2.43*s,4.405,z),Vector3(2.194,.044,.616),lamp)
		for z in [-2.45,-4.91,-7.34]:
			g.box(u,Vector3(4.846*s,2.21,z),Vector3(.061,3.86,.054),stone)
	for y in [.113,.255,4.16,4.36]:
		g.box(u,Vector3(0,y,-8.864),Vector3(9.71,.048 if y==.255 else .141,.082),trim if y<.2 else stone)
	for i in range(-2,3):
		g.box(u,Vector3(i*1.956,2.21,-8.868),Vector3(.055,3.86,.063),stone)
	for z in [-2.21,-6.76]:
		var light=g.bulb(u,Vector3(0,3.58,z),"ffe1bc",2.28,7.8)
		light.light_specular=.172

func front(g,u,id,color,style):
	g.box(u,Vector3(0,5.413,-.068),Vector3(10.,3.894,.237),color)
	for y in [5.42,5.54,7.03,7.17]:
		g.box(u,Vector3(0,y,.132),Vector3(10.,.055,.206),brass if y<7.1 else lamp)
	for i in range(-10,11):
		g.box(u,Vector3(i*.458,6.3,.089),Vector3(.064,1.36,.119),trim)
	for s in [-1,1]:
		var x=s*4.737
		g.box(u,Vector3(x,3.59,.141),Vector3(.494,7.2,.59),stone)
		for dx in [-.12,0.,.12]:
			g.box(u,Vector3(x+dx,3.54,.436),Vector3(.038,6.64,.057),brass)
		for y in [.21,3.49,5.37,6.93]:
			g.box(u,Vector3(x,y,.157),Vector3(.54,.119,.639),trim)
		g.box(u,Vector3(1.664*s,1.773,0),Vector3(.143,3.547,.26),brass)
		g.box(u,Vector3(1.664*s,1.773,.146),Vector3(.061,3.547,.037),lamp)
		window(g,u,s,color,style,id)
		# A framed transom continues the entrance trim inside the unit.
		g.box(u,Vector3(1.665*s,1.753,-.175),Vector3(.156,3.5,.1),trim)
		g.box(u,Vector3(s*3.082,.31,-.072),Vector3(2.94,.608,.49),color)
		for y in [.1,.648,3.43]:
			g.box(u,Vector3(s*3.082,y,0),Vector3(2.969,.095,.493),brass)
	g.box(u,Vector3(0,.015,-.008),Vector3(3.239,.021,.238),brass)
	g.box(u,Vector3(0,3.48,0),Vector3(9.49,.127,.487),trim)
	g.box(u,Vector3(0,3.588,.241),Vector3(9.54,.056,.075),lamp)
	g.box(u,Vector3(0,4.402,.118),Vector3(9.21,1.493,.159),ebony)
	g.box(u,Vector3(0,4.393,.222),Vector3(9.16,1.421,.105),color)
	for y in [3.754,5.032]:
		g.box(u,Vector3(0,y,.286),Vector3(9.08,.045,.029),brass)
	g.box(u,Vector3(0,5.178,.199),Vector3(9.61,.132,.617),trim)
	g.box(u,Vector3(0,5.242,.203),Vector3(9.58,.041,.63),lamp)
	g.label3(u,Vector3(0,4.407,.303),"S H O P    %02d"%id,.632,"ffeac1")
	for s in [-1,1]:
		for j in range(-1,2):
			g.box(u,Vector3(3.22*s,4.406+j*.098,.318),Vector3(1.697 if !j else 1.21,.019,.023),gold)
		g.box(u,Vector3(2.192*s,4.406,.318),Vector3(.124,.124,.028),gold).rotation.z=PI/4
	g.bulb(u,Vector3(0,3.109,1.098),"ffe0b4",.91,4.82).light_specular=.162
	blade(g,u,id,color)

func window(g,u,s,color,style,id):
	var w=g.group(u,Vector3(s*3.108,2.062,0),"Display window")
	var pane=g.sheet(w,Vector3.ZERO,2.764,2.771,glass,true)
	pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in [-1,1]:
		g.box(w,Vector3(k*1.353,0,.045),Vector3(.048,2.793,.088),trim)
	g.box(w,Vector3(0,.834,.032),Vector3(2.752,.052,.071),trim)
	for i in range(-2,3):
		g.box(w,Vector3(i*.527,1.102,.038),Vector3(.025,.512,.074),trim)
	if s<0:
		var card=g.group(w,Vector3(-.07,-.339,.062),"Leasing placard")
		for j in [-1,1]:
			g.cyl(card,Vector3(.388*j,.707,0),.007,.946,brass,1.,6)
		g.box(card,Vector3.ZERO,Vector3(1.294,.561,.034),brass)
		g.box(card,Vector3.BACK*.025,Vector3(1.235,.503,.018),ebony)
		g.label3(card,Vector3(0,.075,.046),"FOR LEASE",.174,"ffedc7")
		g.label3(card,Vector3(0,-.113,.046),"ROYALE  GALLERIA",.074,"ffcb80",0,false)
		g.label3(card,Vector3(0,0,-.029),"SHOP   %02d"%id,.166,"29161a").rotation.y=PI
	if style==0:
		for k in 13:
			var x=(k-6)*.211
			var cloth=color if k%2==0 else ivory
			g.box(w,Vector3(x,1.171,.513),Vector3(.212,.072,1.056),cloth).rotation.x=.344
			g.box(w,Vector3(x,.903,1.009),Vector3(.212,.213,.054),cloth)
			g.cyl(w,Vector3(x,.801,1.009),.106,.056,cloth,1.,12).rotation.x=PI/2
	else:
		var depth=.61 if style==1 else .32
		g.box(w,Vector3(0,1.229,depth*.5),Vector3(2.826,.21,depth),color)
		g.box(w,Vector3(0,1.161,depth+.021),Vector3(2.812,.037,.042),gold)

func blade(g,u,id,color):
	var sign=g.group(u,Vector3(-4.338,3.71,1.086),"Unit number")
	g.rod(sign,Vector3(0,.768,-.916),Vector3(0,.768,.685),.042,trim)
	g.rod(sign,Vector3(0,.779,0),Vector3(0,.47,0),.031,brass)
	g.cyl(sign,Vector3.ZERO,.552,.14,brass,1,40).rotation.z=PI/2
	for j in [-1,1]:
		var face=g.group(sign,Vector3(.083*j,0,0))
		face.rotation.y=j*PI/2
		g.cyl(face,Vector3.ZERO,.489,.053,color,1,40).rotation.x=PI/2
		g.hoop(face,Vector3.BACK*.032,.442,.009,ivory).rotation.x=PI/2
		g.label3(face,Vector3(0,0,.044),"%02d"%id,.417,"ffefc1")

