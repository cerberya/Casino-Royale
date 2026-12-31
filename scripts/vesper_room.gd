extends RefCounted

var seats=[]
var brass
var midnight
var opal
var plum
var honey

func build(g,room):
	brass=g.mat("dbac5a",.5,.28,.23)
	midnight=g.mat("101932",.16,.29,.09)
	opal=g.mat("ffe6ad",.03,.48,.91)
	plum=g.mat("591836",.04,.67,.055)
	honey=g.mat("e8924b",.14,.36,.41)
	var rug=ShaderMaterial.new()
	rug.shader=preload("res://scripts/vesper_rug.gdshader")
	rug.set_shader_parameter("wool",preload("res://art/cloth.png"))
	g.sheet(room,Vector3(0,0,2.7),17,16.4,rug)
	g.sheet(room,Vector3(0,.006,-3.126),16.98,4.74,g.tex("stone",9,3))
	for z in [-.77,-.67]:
		g.box(room,Vector3(0,.009,z),Vector3(16.94,.008,.028),brass)
	for side in [-1,1]:
		windows(g,room,side)
		bar_wing(g,room,side)
		for x in [3.1,5.48,8.15]:
			g.box(room,Vector3(side*x,4.016,2.7),Vector3(.12,.131,16.4),g.wood)
			g.box(room,Vector3(side*x,3.944,2.7),Vector3(.058,.021,16.4),brass)
		for z in [-.87,1.34,7.16,10.53]:
			g.box(room,Vector3(side*5.74,4.024,z),Vector3(5.35,.12,.117),g.wood)
			g.box(room,Vector3(side*5.74,3.952,z),Vector3(5.35,.026,.061),brass)
		for z in [1.34,7.16]:
			g.box(room,Vector3(side*1.54,4.03,z),Vector3(3.08,.12,.105),brass)
	var canopy=g.group(room,Vector3(0,4.069,4.25))
	for spec in [[2.95,.04,brass],[2.89,.08,midnight],[2.52,.116,g.wood]]:
		g.cyl(canopy,Vector3.DOWN*spec[1],spec[0],.061,spec[2],1.,72).scale.z*=.73
	for radius in [2.83,2.59,2.41,1.99]:
		g.hoop(canopy,Vector3.DOWN*.144,radius,.021,opal if radius==2.59 else brass).scale.z*=.73
	for i in 36:
		var a=TAU*i/36.
		var v=Vector3(sin(a),0,.73*cos(a))
		g.rod(canopy,v*1.95-Vector3.UP*.158,v*2.42-Vector3.UP*.158,.015,brass,1,6)

func windows(g,room,s):
	var wall=g.group(room,Vector3(8.5*s,0,2.7),"Vesper • bay windows")
	wall.rotation.y=-s*PI/2
	# Preserve the solid alcove behind the cocktail counter.
	g.sheet(wall,Vector3(1.725*s,2.52,-.109),12.95,2.25,g.skyline.vista,true)
	g.sheet(wall,Vector3(1.725*s,2.52,-.085),12.95,2.25,g.skyline.glass,true)
	g.box(wall,Vector3(0,.702,-.106),Vector3(16.4,1.404,.21),g.wood)
	g.box(wall,Vector3(0,3.87,-.106),Vector3(16.4,.48,.21),midnight)
	g.box(wall,Vector3(-6.475*s,2.5,-.106),Vector3(3.45,2.26,.21),midnight)
	for z in [-.676,2.653,6.34,9.24]:
		var x=s*(z-2.7)
		var bay=g.group(wall,Vector3(x,0,0))
		for sign_x in [-1,1]:
			g.box(bay,Vector3(sign_x*.747,2.52,.019),Vector3(.036,2.29,.054),brass)
			for k in 3:
				var u=Vector3(sign_x*(.49+.2*k),3.61,.063)
				var v=Vector3(sign_x*(1.36+.088*k),2.813+.11*k,.063)
				g.rod(bay,u,v,.013,brass,1.,6)
		g.box(bay,Vector3(0,3.37,.046),Vector3(3.39,.033,.058),brass)
		g.box(bay,Vector3(0,3.365,.087),Vector3(.127,.127,.042),brass).rotation.z=PI*.25
		g.bulb(bay,Vector3(0,2.21,.53),"809bff",1.26,3.6).light_specular=.07
	for z in [-2.01,.99,4.495,7.79,10.76]:
		var post=g.group(wall,Vector3(s*(z-2.7),0,0))
		g.box(post,Vector3(0,2.53,.05),Vector3(.34,2.3,.29),g.wood)
		for i in range(-3,4):
			var fold=g.cyl(post,Vector3(i*.092,2.532,.195+.039*cos(i*PI)),.079,2.337,plum,1.,10)
			fold.scale.z*=1.27
		for y in [1.53,2.092,3.637]:
			g.box(post,Vector3(0,y,.267),Vector3(.732,.064,.174),brass)
		g.box(post,Vector3(0,2.09,.38),Vector3(.128,.128,.031),honey).rotation.z=PI*.25
	for y in [1.44,3.682]:
		g.box(wall,Vector3(1.7*s,y,.108),Vector3(13.,.081,.266),brass)

func bar_wing(g,room,s):
	var panel=g.group(room,Vector3(6.28*s,2.22,-5.31),"Cocktail list")
	for spec in [[2.39,2.68,.0,g.wood],[2.27,2.56,.058,brass],[2.21,2.5,.11,midnight]]:
		g.box(panel,Vector3.BACK*spec[2],Vector3(spec[0],spec[1],.092),spec[3])
	for side in [-1,1]:
		for k in 3:
			for top in [-1,1]:
				var u=Vector3(side*(.586+k*.117),top*1.194,.166)
				var v=Vector3(side*1.032,top*(.748+k*.117),.166)
				g.rod(panel,u,v,.011,brass,1.,6)
		g.box(panel,Vector3(.632*side,.52,.177),Vector3(.548,.021,.023),brass)
	g.label3(panel,Vector3(0,.9,.174),"S P I R I T S" if s<0 else "H O U S E",.193,"ffda94")
	g.label3(panel,Vector3(0,.526,.178),"◆",.173,"f9a66f")
	if s<0:
		for i in 3:
			g.label3(panel,Vector3(0,.21-.34*i,.18),g.service.DRINKS[i],.21,"fff0ce")
	else:
		var icon=g.group(panel,Vector3(0,.055,.19),"Martini")
		for side in [-1,1]:
			g.rod(icon,Vector3(side*.319,.206,0),Vector3(0,-.058,0),.014,g.teal)
		g.rod(icon,Vector3(-.319,.206,0),Vector3(.319,.206,0),.014,g.teal)
		g.rod(icon,Vector3(0,-.058,0),Vector3(0,-.313,0),.014,g.teal)
		g.rod(icon,Vector3(-.161,-.313,0),Vector3(.161,-.313,0),.014,g.teal)
		g.rod(icon,Vector3(.04,.071,.015),Vector3(.193,.324,.015),.009,opal)
		g.orb(icon,Vector3(.072,.109,.035),Vector3.ONE*.05,g.ruby)
		g.label3(panel,Vector3(0,-.554,.18),g.service.DRINKS[3],.247,"fff0ce")
	g.label3(panel,Vector3(0,-.913,.18),"T H E   V E S P E R",.102,"eab97c")
	g.bulb(panel,Vector3(0,.78,.89),"ffba78",1.47,3.36).light_specular=.08

func booth(g,room,side,z):
	var c=g.group(room,Vector3(side*7.83,0,z),"Vesper booth")
	c.rotation.y=-side*PI/2
	g.hospitality._banquette(g,c,Vector3.ZERO,0,g.wine)
	seats.append(c)
	g.zone_spot(room,"sofa",c.transform*Vector3(0,1,.44),"Sit in the window booth",2.99)
	for s in [-1,1]:
		g.box(c,Vector3(s*.54,.5,.503),Vector3(1.06,.019,.016),brass)
		g.cyl(c,Vector3(.328*s,.773,1.34),.095,.013,midnight)
		g.hoop(c,Vector3(.328*s,.782,1.34),.092,.005,brass)
	g.bulb(c,Vector3(0,1.833,.52),"ffa873",.61,2.34)

func closest(p):
	var best=seats[0]
	for c in seats:
		if c.global_position.distance_squared_to(p)<best.global_position.distance_squared_to(p): best=c
	return best

func marquee(g,base):
	var diffuser=StandardMaterial3D.new()
	diffuser.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	diffuser.albedo_color=Color("ffe5ab")
	var light=g.group(base,Vector3(0,3.01,0),"Vesper • opaline glass")
	for s in [-1,1]:
		for z in [-.29,.29]:
			g.cyl(light,Vector3(s*1.286,.635,z),.019,.771,brass)
			g.cyl(light,Vector3(s*1.286,.878,z),.068,.124,brass,.66)
		for layer in [[.45,0.,.367,opal],[.476,.218,.061,brass],[.482,-.217,.074,brass],[.416,-.294,.093,midnight],[.433,-.349,.029,honey]]:
			g.cyl(light,Vector3(s*1.498,layer[1],0),layer[0],layer[2],layer[3],1.,40)
		for i in range(-8,9):
			var angle=i*PI/16
			g.cyl(light,Vector3(s*(1.498+.455*cos(angle)),0,.455*sin(angle)),.014,.407,brass,1.,8)
		var face=g.group(light,Vector3(0,0,.473*s))
		if s<0: face.rotation.y=PI
		g.box(face,Vector3.ZERO,Vector3(3.021,.459,.052),midnight)
		g.label3(face,Vector3(0,.013,.033),"T E X A S   H O L D ’ E M",.184,"ffe0a0")
		for sign_x in [-1,1]:
			g.label3(face,Vector3(1.337*sign_x,.013,.035),"♠" if sign_x<0 else "♥",.21,"fff3db" if sign_x<0 else "ff806d",0,false)
			for y in [-.188,.188]:
				g.box(face,Vector3(.75*sign_x,y,.035),Vector3(1.5,.014,.027),brass)
	for spec in [[0.,.42,.91,midnight],[.219,.06,.95,brass],[-.223,.073,.961,brass],[-.294,.091,.837,midnight],[-.35,.028,.864,honey],[-.371,.013,.707,diffuser]]:
		g.box(light,Vector3.UP*spec[0],Vector3(3.,spec[1],spec[2]),spec[3])
	for x in [-1.38,-.69,0.,.69,1.38]:
		g.box(light,Vector3(x,-.381,0),Vector3(.024,.016,.718),brass)
	for x in [-1.28,0.,1.28]:
		g.bulb(light,Vector3(x,-.68,0),"ffe9ca",1.01,2.86).light_specular=.12

func chair(g,seat):
	var back=g.group(seat,Vector3(0,.916,-.378))
	back.rotation.y=PI
	g.box(back,Vector3.ZERO,Vector3(.528,.518,.014),brass)
	g.box(back,Vector3.BACK*.012,Vector3(.496,.483,.012),plum)
	g.cyl(back,Vector3(0,.069,.024),.132,.027,brass,1.,32).rotation.x=PI/2
	g.cyl(back,Vector3(0,.069,.043),.117,.016,midnight,1.,32).rotation.x=PI/2
	for s in [-1,1]:
		for j in 3:
			g.rod(back,Vector3(0,-.202+j*.023,.023),Vector3(.206*s,-.049+j*.032,.023),.008,brass,1.,6)
		for k in 5:
			g.orb(back,Vector3(.219*s,.201-k*.099,.027),Vector3.ONE*.012,brass)

func bar(g,room):
	var counter=g.group(room,Vector3(0,0,-3.1),"Vesper • midnight lacquer")
	var lacquer=g.mat("12243a",.28,.22,.076)
	var rib=g.mat("284455",.37,.24,.096)
	g.box(counter,Vector3(0,.52,.394),Vector3(8.68,.844,.046),lacquer)
	for i in range(-54,55):
		var x=i*.079
		if absf(x)<.71: continue
		g.cyl(counter,Vector3(x,.53,.413),.039,.79,rib if i%5 else brass,1.,10)
	for y in [.12,.905,.97]:
		g.box(counter,Vector3(0,y,.47),Vector3(8.78,.027,.05),brass if y!=.905 else honey)
	for layer in [[.392,.47,brass],[.356,.49,midnight],[.285,.51,brass],[.267,.528,lacquer]]:
		g.cyl(counter,Vector3(0,.526,layer[1]),layer[0],.032,layer[2],1,48).rotation.x=PI/2
	g.label3(counter,Vector3(0,.534,.554),"V",.367,"ffdc90")
	for side in [-1,1]:
		for j in range(-3,4):
			g.rod(counter,Vector3(.347*side,.526+j*.044,.474),Vector3((.99-.11*abs(j))*side,.526+j*.102,.474),.015,brass)
		for x in [1.31,2.55,3.79]:
			var stool=g.group(counter,Vector3(side*x,0,1.02))
			for y in [.167,.575,.68]: g.cyl(stool,Vector3.UP*y,.098,.047,brass,.83)
			for i in range(-5,6):
				var a=.193*i
				var p=Vector3(.32*sin(a),0,.32*cos(a))
				g.cyl(stool,p+Vector3.UP*1.035,.037,.294,plum,1.,10)
				g.orb(stool,p+Vector3.UP*1.183,Vector3.ONE*.037,plum)
				if i%5==0: g.cyl(stool,p+Vector3.UP*.977,.023,.453,brass)
				if i<6: g.rod(stool,p+Vector3.UP*1.213,Vector3(.32*sin(a+.193),1.213,.32*cos(a+.193)),.019,brass)
			g.hoop(stool,Vector3.UP*.79,.31,.011,brass)
		# Framed bottle bays with warm side lights.
		for x in [.86,2.56,4.34]:
			var pier=g.group(room,Vector3(x*side,0,-4.851))
			g.box(pier,Vector3(0,1.748,0),Vector3(.091,1.61,.09),brass)
			g.box(pier,Vector3(0,1.748,.057),Vector3(.036,1.54,.029),midnight)
			for y in [.971,1.484,2.006,2.527]:
				g.box(pier,Vector3(0,y,.033),Vector3(.132,.091,.096),brass)
		var tower=g.group(room,Vector3(side*4.64,0,-4.97))
		g.box(tower,Vector3(0,1.86,0),Vector3(.437,3.73,.37),midnight)
		for i in range(-2,3):
			g.cyl(tower,Vector3(i*.069,2.21,.199),.033,2.39-.27*abs(i),opal,1.,8)
			for sign_y in [-1,1]:
				g.cyl(tower,Vector3(i*.069,2.21+sign_y*(1.254-.135*abs(i)),.199),.037,.12,brass)
		for y in [.94,3.61]:
			g.box(tower,Vector3(0,y,.014),Vector3(.503,.081,.522),brass)
		var wing=g.group(room,Vector3(side*3.3,3.193,-4.91))
		g.box(wing,Vector3.ZERO,Vector3(2.31,1.216,.1),midnight)
		for j in range(-7,8):
			var a=j*.188
			g.rod(wing,Vector3(0,-.53,.076),Vector3(1.01*sin(a),-.53+.99*cos(a),.076),.014,brass,1.,8)
		for j in 3:
			g.cyl(wing,Vector3(0,-.53,.104+j*.018),.301-j*.076,.035,[brass,midnight,opal][j],1.,32).rotation.x=PI/2
		var rack=g.group(counter,Vector3(2.51*side,2.32,.04))
		for x in [-1.13,1.13]: g.cyl(rack,Vector3(x,.72,0),.019,1.44,brass)
		g.box(rack,Vector3.ZERO,Vector3(2.46,.081,.266),brass)
		for i in range(-4,5):
			var glass=g.group(rack,Vector3(.251*i,0,0))
			g.cyl(glass,Vector3.DOWN*.124,.009,.181,opal)
			g.cyl(glass,Vector3.DOWN*.264,.094,.13,g.skyline.glass,.12,16)
			g.hoop(glass,Vector3.DOWN*.329,.095,.006,opal)
			for s in [-1,1]: g.rod(glass,Vector3(0,-.196,0),Vector3(s*.093,-.328,0),.005,opal)
		for x in [2.38,3.65]:
			var lamp=g.group(counter,Vector3(side*x,1.116,0))
			g.cyl(lamp,Vector3.UP*.02,.13,.04,brass,.6)
			g.cyl(lamp,Vector3.UP*.178,.021,.34,brass)
			g.cyl(lamp,Vector3.UP*.369,.172,.206,opal,.56,12)
			g.hoop(lamp,Vector3.UP*.268,.17,.012,brass)
			g.orb(lamp,Vector3.UP*.488,Vector3.ONE*.039,brass)
			g.bulb(lamp,Vector3.UP*.23,"ffae68",.49,1.63).light_specular=.08
	for spec in [[3.991,10.24,3.31,midnight],[3.884,10.06,3.18,brass],[3.802,9.87,3.04,midnight],[3.742,9.76,2.96,midnight]]:
		g.box(room,Vector3(0,spec[0],-3.981),Vector3(spec[1],.099,spec[2]),spec[3])

	g.box(room,Vector3(0,3.691,-2.53),Vector3(9.68,.021,.052),opal)
