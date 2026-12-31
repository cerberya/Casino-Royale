extends RefCounted
const Model=preload("res://scripts/wristwatch.gd")
const GALLERIES=["Coast","Racing","Heritage","Riviera","Empire","Nocturne"]
var velvet
var onyx
var light
var trim

func build(g,w):
	velvet=g.mat("0e4241",.11,.61,.095)
	onyx=g.mat("121923",.19,.23)
	light=g.mat("ffdfa9",.08,.34,.95)
	trim=g.mat("e5b065",.51,.25,.12)
	boutique(g,g.roots.chronos,w)
	shop(g,g.roots.chronos)
	suite(g,g.roots.suite,w)

func miniature(g,base,i,dial_only=false):
	var spec=Model.COLLECTION[i]
	var metal=g.mat(spec[4],.48,.24,.23)
	var strap=g.mat(spec[6] if Model.family(i)>0 else spec[4],.16,.41,.14)
	if dial_only:
		g.label3(base,Vector3(.00974,0,.0066),"16",.00285,"201912",0,false)
	elif !Model.pocket(i):
		for s in [-1,1]:
			g.box(base,Vector3(0,s*.035,0),Vector3(.023,.037,.007),strap)
			if Model.family(i)==0:
				for j in 5:
					g.box(base,Vector3(0,s*(.025+j*.006),.003),Vector3(.021,.0046,.004),metal)
			else:
				for k in [-1,1]: g.box(base,Vector3(.009*k,.036*s,.0038),Vector3(.00094,.033,.0007),g.silk)
	else:
		g.hoop(base,Vector3(0,.031,0),.006,.0015,metal).rotation.x=PI/2
		g.cyl(base,Vector3(0,.025,0),.004,.005,metal)
	g.cyl(base,Vector3.ZERO,.024,.012,metal,1,32).rotation.x=PI/2
	g.hoop(base,Vector3(0,0,.006),.0222,.0013,metal).rotation.x=PI/2
	g.sheet(base,Vector3(0,0,.00615),.043,.043,g.tex(Model.face(i),1,1,.71,true),true)
	for sign_x in [-1,1]:
		g.rod(base,Vector3(0,0,.007),Vector3(.013*sign_x,.008,.007),.00087,metal,.53,6)

func boutique(g,r,w):
	g.zone_bounds(r,Vector2(5.33,4.029))
	g.zone_spot(r,"foyer",Vector3(-5.7,1.53,0),"Return to foyer",3.12)
	var doors=g.group(r,Vector3(-5.9,0,0),"Crystal entrance")
	doors.rotation.y=-PI/2
	var glass=StandardMaterial3D.new()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color(.36,.86,.91,.148)
	glass.metallic=.34
	glass.roughness=.059
	var frost=g.mat("b4ede9",.42,.16,.31)
	g.box(doors,Vector3(0,3.76,0),Vector3(6.31,.96,.35),onyx)
	for y in [.03,3.254,4.22]:
		g.box(doors,Vector3(0,y,0),Vector3(6.36,.071,.409),trim)
	g.label3(doors,Vector3(0,3.873,.184),"C H R O N O S",.535,"ffe8ae")
	g.label3(doors,Vector3(0,3.456,.184),"F I N E   W A T C H E S     /     G E N È V E",.153,"ffda88")
	g.label3(doors,Vector3(0,3.703,-.187),"F O Y E R",.391,"ffe8ae").rotation.y=PI
	for side in [-1,1]:
		g.box(doors,Vector3(side*3.106,1.625,0),Vector3(.14,3.25,.322),trim)
		for j in 2:
			var pane=g.group(doors,Vector3(side*(.765+j*1.53),1.63,.106-.169*j),"Glass panel")
			if !j: w.panels.append(pane)
			g.box(pane,Vector3.ZERO,Vector3(1.513,3.169,.048),glass)
			for k in [-1,1]:
				g.box(pane,Vector3(.747*k,0,0),Vector3(.034,3.19,.085),trim)
				g.box(pane,Vector3(0,k*1.548,0),Vector3(1.51,.081,.094),trim)
				g.box(pane,Vector3(0,k*1.349,0),Vector3(1.508,.02,.052),frost)
				g.box(pane,Vector3(k*.628,0,0),Vector3(.009,2.69,.052),frost)
			if j:
				for radius in [.373,.412]: g.hoop(pane,Vector3(0,.26,0),radius,.009,frost).rotation.x=PI/2
				g.label3(pane,Vector3(0,.26,.031),"CR",.309,"caede2")
				for k in [-1,1]: g.box(pane,Vector3(0,.26+k*.553,0),Vector3(.114,.114,.041),trim).rotation.z=.785
			else:
				for k in [-1,1]:
					g.cyl(pane,Vector3(-side*.515,-.208,k*.112),.036,1.217,trim)
					for y in [-.676,.264]: g.rod(pane,Vector3(-side*.515,y,0),Vector3(-side*.515,y,k*.112),.027,trim)
	var room=g.group(r,Vector3.ZERO,"Showroom")
	g.sheet(room,Vector3.ZERO,11.8,8.84,g.tex("stone",5,4))
	g.box(room,Vector3(0,4.52,0),Vector3(11.9,.25,8.89),onyx)
	g.box(room,Vector3(5.91,2.2,0),Vector3(.117,4.43,8.84),velvet)
	g.box(room,Vector3(-5.898,4.295,0),Vector3(.21,.246,8.84),onyx)
	for tier in [[3.14,trim],[3.102,onyx],[2.996,trim],[2.97,velvet]]:
		g.cyl(room,Vector3(0,.015-tier[0]*.004,0),tier[0],.006,tier[1],1,96)
	for i in 60:
		var a=i*TAU/60
		g.box(room,Vector3(2.77*sin(a),.009,2.77*cos(a)),Vector3(.043 if i%5==0 else .018,.007,.294 if i%5==0 else .121),trim).rotation.y=a
	g.label3(room,Vector3(0,.011,0),"CR",.995,"d7a353").rotation=Vector3(-PI/2,-PI/2,0)
	for side in [-1,1]:
		g.box(room,Vector3(-5.879,2.2,side*3.789),Vector3(.064,4.44,1.4),velvet)
		g.box(room,Vector3(0,2.2,side*4.444),Vector3(11.9,4.4,.097),velvet)
		for y in [.14,.79,3.67,4.218]:
			g.box(room,Vector3(0,y,side*4.331),Vector3(11.83,.065,.159),trim if y<4 else light)
		for j in 3:
			var x=3.44*(j-1)
			var niche=g.group(room,Vector3(x,0,4.33*side),"Gallery")
			if side>0: niche.rotation.y=PI
			g.box(niche,Vector3(0,2.171,.037),Vector3(3.011,2.622,.117),trim)
			g.box(niche,Vector3(0,2.171,.093),Vector3(2.917,2.535,.091),onyx)
			var first=8+8*j+(24 if side>0 else 0)
			var title=GALLERIES[j+(3 if side>0 else 0)]
			g.label3(niche,Vector3(0,3.126,.147),title.to_upper(),.173,"ffdf97")
			for k in 8:
				var p=Vector3((k%4-1.5)*.674,2.476-.846*(k/4),.244)
				var model=g.group(niche,p)
				model.scale=Vector3.ONE*4.346
				miniature(g,model,first+k)
				g.label3(niche,p+Vector3(0,-.285,.037),Model.COLLECTION[first+k][0],.072,"ffe0a7")
			for y in [1.225,2.07,2.914]:
				g.box(niche,Vector3(0,y,.212),Vector3(2.86,.019,.203),trim)
				g.box(niche,Vector3(0,y-.02,.316),Vector3(2.86,.009,.019),light)
			g.box(niche,Vector3(0,2.11,.352),Vector3(2.816,2.235,.013),glass)
			g.bulb(niche,Vector3(0,2.342,1.59),"ffe5af",1.21,3.62)
			g.zone_spot(r,"watch_shop",Vector3(x,1.68,side*4.),"Browse "+title,2.14)
	for x in [-3.52,0,3.52]:
		for spec in [[4.38,1.352,.054,trim],[4.31,1.262,.119,velvet],[4.245,1.186,.046,light],[4.17,1.088,.128,trim],[4.056,.943,.131,g.opal]]:
			g.cyl(room,Vector3(x,spec[0],0),spec[1],spec[2],spec[3],1,48)
		for j in 28: g.cyl(room,Vector3(x+cos(TAU*j/28)*.971,4.,sin(TAU*j/28)*.971),.043,.343,trim)
		g.bulb(room,Vector3(x,3.683,0),"ffdca7",2.25,6.686)
	g.batch(room)

func shop(g,r):
	var shop=g.group(r,Vector3(5.7,0,0),"Chronos • Watches")
	shop.rotation.y=-PI/2
	g.zone_obstacle(r,Vector2(4.44,0),Vector2(.84,2.58))
	g.zone_spot(r,"watch_shop",Vector3(4,1.32,0),"Browse all %d watches"%Model.COLLECTION.size(),3.24)
	g.box(shop,Vector3(0,2.112,0),Vector3(5.98,4.224,.155),onyx)
	for i in range(-22,23):
		g.cyl(shop,Vector3(i*.124,1.94,.079),.067,3.7,velvet,1,12)
	for side in [-1,1]:
		for i in 3:
			g.box(shop,Vector3(side*(2.82+.082*i),2.06,.174),Vector3(.038,4.12,.081),trim)
		var display=g.group(shop,Vector3(side*1.86,2.12,.186),"Jeweller’s niche")
		g.box(display,Vector3.ZERO,Vector3(1.38,1.77,.14),trim)
		g.box(display,Vector3(0,0,.034),Vector3(1.31,1.691,.1),onyx)
		for j in [-1,1]:
			g.box(display,Vector3(0,j*.39-.227,.219),Vector3(1.26,.026,.29),trim)
			for k in [-1,1]:
				var model=g.group(display,Vector3(k*.291,j*.39,.258))
				model.rotation.x=-.16
				model.scale=Vector3.ONE*3.86
				miniature(g,model,(2 if j>0 else 0)+(4 if side>0 else 0)+(1 if k>0 else 0))
	for z in [.21,.29]:
		g.box(shop,Vector3(0,3.73,z),Vector3(6 if z<.25 else 5.91,1.04 if z<.25 else .95,.114),trim if z<.25 else onyx)
	g.label3(shop,Vector3(0,3.856,.367),"C H R O N O S",.49,"ffe9ad")
	g.label3(shop,Vector3(0,3.458,.367),"S K E L E T O N    C O L L E C T I O N",.168,"f5c87f")
	for s in [-1,1]:
		g.box(shop,Vector3(0,3.72+s*.53,.235),Vector3(6.19,.067,.44),trim)
		for j in range(1,5):
			g.box(shop,Vector3(s*(2.074+j*.147),3.756,.379),Vector3(.033,.083*j,.03),trim)
	for i in 28:
		g.orb(shop,Vector3((i-13.5)*.211,3.192,.466),Vector3.ONE*.029,light)
	# Oversized dial with a sunburst bezel above the sales counter.
	for i in 48:
		var spoke=g.group(shop,Vector3(0,2.258,.273))
		spoke.rotation.z=i*TAU/48.
		g.box(spoke,Vector3(0,.675,0),Vector3(.038,.54 if i%2==0 else .32,.032),trim)
	var sign=g.group(shop,Vector3(0,2.258,.383))
	sign.scale=Vector3.ONE*24.
	miniature(g,sign,Model.Skeletons.FIRST+7,true)
	g.box(shop,Vector3(0,1.507,.411),Vector3(1.334,.25,.028),onyx)
	g.label3(shop,Vector3(0,1.511,.438),"G E N È V E",.157,"ffc56c")
	var base=g.group(shop,Vector3(0,0,1.265),"Display counter")
	g.box(base,Vector3(0,.48,0),Vector3(4.46,.96,.916),g.wood)
	for j in range(-26,27):
		g.box(base,Vector3(j*.082,.48,.461),Vector3(.036,.761,.084),trim if j%13==0 else g.bronze)
	for y in [.097,.81,.883]:
		g.box(base,Vector3(0,y,0),Vector3(4.58,.039,.998),trim)
	for s in [-1,1]:
		g.box(base,Vector3(0,1.321,s*.476),Vector3(4.58,.039,.046),trim)
		g.box(base,Vector3(s*2.267,1.321,0),Vector3(.046,.039,.941),trim)
	g.box(base,Vector3(0,.856,0),Vector3(4.631,.06,1.031),g.marble)
	g.box(base,Vector3(0,.932,0),Vector3(4.458,.08,.974),velvet)
	for side in [-1,1]:
		for x in [-2.25,0,2.25]:
			g.box(base,Vector3(x,1.113,side*.47),Vector3(.025,.39,.025),trim)
		g.box(base,Vector3(0,1.288,side*.449),Vector3(4.48,.019,.023),light)
	var crystal=StandardMaterial3D.new()
	crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.albedo_color=Color(.61,.96,.97,.089)
	crystal.roughness=.1
	g.box(base,Vector3(0,1.129,0),Vector3(4.491,.382,.944),crystal)
	for i in 8:
		var x=(i-3.5)*.534
		var cushion=g.group(base,Vector3(x,1.054,0),"Watch stand")
		g.orb(cushion,Vector3.ZERO,Vector3(.172,.121,.133),onyx)
		var model=g.group(cushion,Vector3(0,.092,.094))
		model.scale=Vector3.ONE*2.93
		model.rotation.x=-.69
		var featured=Model.Skeletons.FIRST+i*2+(i%2)
		miniature(g,model,featured)
		g.label3(base,Vector3(x,1.024,.347),Model.COLLECTION[featured][0],.055,"ffdf99").rotation.x=-.68
	for s in [-1,1]:
		g.bulb(shop,Vector3(s*1.59,2.955,1.246),"ffdfa3",1.39,3.91).light_specular=.073
		g.bulb(shop,Vector3(s*1.08,1.66,1.516),"ffe2ac",.54,2.7)
	g.batch(shop)

func suite(g,r,w):
	var desk=g.group(r,Vector3(5.38,0,4.635),"Watch dresser")
	desk.rotation.y=-PI/2
	g.zone_obstacle(r,Vector2(5.38,4.635),Vector2(.907,1.493))
	g.zone_spot(r,"watch_box",Vector3(5.18,1.155,4.635),"Open watch box",2.83)
	for x in [-.94,.94]:
		for z in [-.27,.27]: g.cyl(desk,Vector3(x,.222,z),.037,.448,trim,2.)
	g.box(desk,Vector3(0,.638,0),Vector3(2.29,.659,.83),g.wood)
	for x in [-.55,.55]:
		for y in [.485,.782]:
			g.box(desk,Vector3(x,y,.426),Vector3(1.062,.261,.044),g.bronze)
			g.box(desk,Vector3(x,y,.473),Vector3(.28,.029,.042),trim)
	g.box(desk,Vector3(0,.955,0),Vector3(2.34,.067,.87),trim)
	g.box(desk,Vector3(0,1,0),Vector3(2.389,.058,.927),g.marble)
	g.box(desk,Vector3(0,1.992,-.484),Vector3(2.23,1.533,.08),trim)
	g.box(desk,Vector3(0,1.992,-.431),Vector3(2.164,1.474,.04),velvet)
	g.label3(desk,Vector3(0,2.345,-.38),"WATCH BOX",.257,"ffe2a4")
	g.label3(desk,Vector3(0,2.054,-.38),"C H R O N O S    /    1 9 6 6",.092,"ffcd84")
	for s in [-1,1]:
		g.cyl(desk,Vector3(.915*s,1.314,0),.035,.531,trim)
		g.cyl(desk,Vector3(.915*s,1.085,0),.159,.098,onyx,.6)
		g.orb(desk,Vector3(.915*s,1.633,0),Vector3(.139,.203,.139),light)
		g.bulb(desk,Vector3(.915*s,1.66,.229),"ffc484",.68,2.957)
	var tray=g.group(desk,Vector3(0,1.036,.082),"Collector case")
	g.box(tray,Vector3(0,.071,0),Vector3(1.23,.142,.644),onyx)
	g.box(tray,Vector3(0,.14,0),Vector3(1.236,.022,.652),trim)
	g.box(tray,Vector3(0,.147,0),Vector3(1.184,.024,.602),g.wine)
	g.box(tray,Vector3(0,.091,.332),Vector3(.138,.088,.024),trim)
	for i in 8:
		var p=Vector3((i%4-1.5)*.292,.175,(i/4-.5)*.287)
		g.orb(tray,p,Vector3(.122,.041,.127),velvet)
		var model=g.group(tray,p+Vector3.UP*.044,"Stored watch")
		model.scale=Vector3.ONE*2.06
		model.rotation.x=-1.42
		miniature(g,model,i)
		g.batch(model)
		w.storage.append(model)
	var lid=g.group(tray,Vector3(0,.173,-.322),"Watch box lid")
	lid.rotation.x=-1.23
	g.box(lid,Vector3(0,0,.321),Vector3(1.23,.061,.644),trim)
	g.box(lid,Vector3(0,0,.321),Vector3(1.202,.066,.611),onyx)
	g.label3(lid,Vector3(0,-.036,.334),"C R",.212,"ffdc96").rotation.x=PI/2
	w.case_lid=lid
