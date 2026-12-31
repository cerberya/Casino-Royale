extends "res://scripts/garment_mesh.gd"
const Look=preload("res://scripts/appearance.gd")
# Tailor's sections in bind space, from hem to collar. Each row gives
# height, half width, front depth and back depth in metres.
const SHAPE=[
	[.955,.189,.147,.151],[.982,.184,.15,.149],[1.03,.17,.154,.143],
	[1.09,.156,.155,.129],[1.145,.155,.158,.122],[1.2,.16,.157,.12],
	[1.26,.175,.159,.135],[1.33,.182,.159,.15],[1.39,.189,.148,.166],
	[1.429,.194,.135,.167],[1.46,.194,.118,.163],[1.49,.184,.097,.157],
	[1.517,.171,.089,.145],[1.537,.148,.079,.13],[1.548,.132,.07,.116],
	[1.554,.108,.065,.106],[1.559,.087,.062,.096]]
var style:int
var main:Material
var satin:Material
var gold:Material
var horn:Material
var white:Material

func section(y):
	for i in range(1,SHAPE.size()):
		var a=SHAPE[i-1]
		var b=SHAPE[i]
		if y<=b[0]:
			var t=clampf((y-a[0])/(b[0]-a[0]),0.,1.)
			return Vector3(a[1],a[2],a[3]).lerp(Vector3(b[1],b[2],b[3]),t)
	return Vector3(.095,.061,.119)

func front(x,y,lift=0.):
	var s=section(y)
	var r=clampf(absf(x)/s.x,0.,1.)
	var depth=s.y*pow(maxf(0.,1.-pow(r,2.42)),1./2.42)
	return Vector3(x,y,depth+lift)

func opening(y):
	var start=1.256 if style==7 else 1.193
	return minf(.087,maxf(.0,y-start)*(.341 if style==7 else .282))-.012*smoothstep(1.485,1.54,y)+.061*pow(clampf((1.066-y)/.111,0.,1.),3.)

# Shirt and lapels share a pattern. The visible shirt extends under both
# front edges, clear of the facing. The full loose shirt is used on its own.
const SHIRT_INSET=.016
const FACING=.006
func linen(x,y,raised=0.):
	var p=front(x,y,-SHIRT_INSET+raised)
	var a=smoothstep(.01,.053,absf(x))
	p.z+=a*(.0014*sin(y*73.+x*24.)+.0008*sin(y*135.-x*48.))
	return p

func shirtfront(double_breasted:bool,buttoned:bool):
	style=7 if double_breasted else 1
	var poplin=ShaderMaterial.new()
	poplin.shader=preload("res://scripts/wardrobe.gdshader")
	poplin.set_shader_parameter("garment",4)
	var pearl=cloth("ead9b8",.36,.13)
	var bottom=1.238 if double_breasted else 1.175
	for s in [-1,1]:
		var rows=[]
		for j in 45:
			var y=lerpf(bottom,1.548,j/44.)
			var gap=0. if buttoned else maxf(0.,(y-1.484)*.455)
			var row=[]
			for k in 21:
				var x=lerpf(gap,opening(y)+lerpf(.022,.005,smoothstep(1.49,1.525,y)),k/20.)
				row.append(linen(s*x,y))
			rows.append(row)
		panel(poplin,rows,false,s<0)
		collar_point(poplin,s,buttoned)
	# A pressed placket with turned edges runs beneath the knot.
	var strip=[]
	for j in 39:
		var y=lerpf(bottom,1.515 if buttoned else 1.484,j/38.)
		var row=[]
		for x in [-.013,-.0125,-.011,0.,.011,.0125,.013]:
			row.append(linen(x,y,.00035+.0024*(1.-smoothstep(.011,.013,absf(x)))))
		strip.append(row)
	panel(poplin,strip)
	for y in [1.248,1.321,1.394,1.467]:
		if y>bottom+.021:
			roundel(pearl,linen(0.,y,.004),Vector3(.005,.005,.0019),12)
	# Inside stand. The top of the shirt sits just above the coat collar.
	var stand=[]
	for info in [[.064,.084,1.493,1.525],[.067,.082,1.522,1.552],
			[.064,.076,1.551,1.579],[.062,.074,1.553,1.581],[.059,.071,1.551,1.58]]:
		var row=[]
		var cut=.0 if buttoned else .435
		for i in 65:
			var a=lerpf(cut,TAU-cut,i/64.)
			row.append(Vector3(info[0]*sin(a),lerpf(info[2],info[3],smoothstep(.0,1.25,1.-cos(a))),info[1]*cos(a)-.009))
		stand.append(row)
	panel(poplin,stand)
	return finish()

func collar_point(mat,s,buttoned):
	# Rows run from collar fold to point, from the knot toward the lapel.
	var root=.019 if buttoned else .029
	var rows=[]
	for spec in [[root,1.553,.069, .066,1.567,.007],
			[root-.003,1.546,.079, .072,1.557,.028],
			[root+.007,1.534,.092, .076,1.543,.053],
			[.032,1.51,.105, .074,1.523,.073],
			[.043,1.485,.113, .065,1.494,.094],
			[.055,1.466,.121, .058,1.468,.119]]:
		var row=[]
		for i in 13:
			var t=i/12.
			var p=Vector3(spec[0],spec[1],spec[2]).lerp(Vector3(spec[3],spec[4],spec[5]),t)
			p.z+=.008*sin(PI*t)
			p.x*=s
			row.append(p)
		rows.append(row)
	panel(mat,rows,false,s>0)
	# Turn the linen under itself at the free edges of each collar point.
	for k in [0,-1]:
		var edge=[]
		for row in rows: edge.append([row[k]-Vector3(0,.001,.0025),row[k]])
		panel(mat,edge,false,(k==0)==(s>0))

func collar_roll(side):
	# Roll the jacket around the stand from the lapel to centre back.
	var rows=[]
	for spec in [[.127,.147,1.512,.108,.049],[.115,.126,1.542,.103,.058],
			[.088,.099,1.563,.097,.068],[.078,.09,1.568,.090,.068],
			[.073,.087,1.565,.088,.060],[.072,.086,1.545,.087,.043]]:
		var row=[]
		for i in 33:
			var t=i/32.
			var a=lerpf(1.06,PI,t)
			var blend=smoothstep(.0,.29,t)
			var x=lerpf(spec[3],spec[0]*sin(a),blend)
			var z=lerpf(spec[4],spec[1]*cos(a)-.011,blend)
			row.append(Vector3(side*x,spec[2]-.026*(1.-blend),z))
		rows.append(row)
	panel(satin,rows,false,side<0)

func shell(side):
	var rows=[]
	for spec in SHAPE:
		var y=spec[0]
		var cut=asin(pow(clampf(opening(y)/spec[1],0.,1.),1.21))
		var row=[]
		for i in 41:
			var t=lerpf(cut,PI,i/40.)
			var x=side*spec[1]*pow(maxf(0.,sin(t)),1./1.21)
			# The seam can land exactly on PI/2. Roundoff in cos(t) must
			# never send a negative base into a fractional power.
			var c=cos(t)
			var z=(spec[2] if c>=0. else -spec[3])*pow(absf(c),1./1.21)
			row.append(Vector3(x,y,z))
		rows.append(row)
	panel(main,rows,false,side<0)
	# Turned front edge, with a little thickness at the V and hem.
	var edge=[]
	for row in rows: edge.append([row[0]-Vector3(0,0,FACING),row[0]])
	panel(satin,edge,false,side<0)
	panel(satin,[rows[0].map(func(p):return p*Vector3(.92,1,.9)),rows[0]],false,side<0)

func lapel(side):
	# Satin shawl, peak and notch cuts have different revers and break lines.
	var outer=[[1.192,.004],[1.229,.034],[1.304,.084],[1.384,.13],[1.436,.151],
		[1.454,.117],[1.463,.148],[1.493,.135],[1.516,.113],[1.542,.096],[1.55,.094]]
	if style in [1,2]:
		outer=[[1.192,.004],[1.226,.028],[1.29,.071],[1.36,.109],[1.411,.126],
			[1.456,.132],[1.504,.122],[1.54,.104],[1.55,.094]]
	elif style in [6,7]:
		outer=[[1.253 if style==7 else 1.192,.004],[1.30,.066],[1.36,.109],
			[1.401,.117],[1.449,.163],[1.454,.105],[1.481,.132],[1.52,.116],[1.55,.096]]
	var rows=[]
	for pair in outer:
		var y=pair[0]
		var row=[]
		for i in 10:
			var t=i/9.
			var x=lerpf(maxf(0.,opening(y)-.002),pair[1],t)
			var fold=.012*smoothstep(1.473,1.538,y)
			var turn=smoothstep(1.509,1.55,y)
			row.append(front(x*side,y,.009+.009*sin(PI*t)+.003*t+fold-.008*turn))
		rows.append(row)
	panel(satin,rows,false,side<0)
	var piping=[]
	for row in rows:
		piping.append([row[-1]-Vector3(0,0,.006+.016*smoothstep(1.473,1.538,row[-1].y)),row[-1]])
	panel(horn,piping,false,side<0)

func welt(side,lower,width,y,depth):
	var rows=[]
	for j in 3:
		var row=[]
		for i in 13:
			var t=i/12.
			var x=lower+width*t
			row.append(front(x*side,y+.013*t+depth*j*.5,.007+.004*sin(j*PI*.5)))
		rows.append(row)
	panel(satin,rows,false,side<0)

func create(id):
	style=id
	main=ShaderMaterial.new()
	main.shader=preload("res://scripts/wardrobe.gdshader")
	main.set_shader_parameter("fabric",Color(Look.SUITS[id]))
	main.set_shader_parameter("style",id)
	var tint=Color(Look.SUITS[id])
	if style in [1,2,6]: tint=Color("17151d")
	elif style in [3,5]: tint=tint.darkened(.16)
	else: tint=tint.darkened(.24)
	satin=cloth(tint,.42 if style in [1,2,6] else .55)
	horn=cloth("17131b",.28)
	gold=cloth("daa455",.26,.63)
	white=cloth("fff6df",.48)
	for s in [-1,1]:
		shell(s)
		collar_roll(s)
		lapel(s)
		welt(s,.052,.091,1.065,.017 if style in [1,2] else .031)
	# Folded silk handkerchief and breast pocket.
	var hanky=[[],[]]
	for p in [[.128,1.39],[.138,1.409],[.142,1.401],[.151,1.413],[.155,1.405],[.164,1.41],[.173,1.392]]:
		hanky[0].append(front(p[0],1.383,.007))
		hanky[1].append(front(p[0],p[1],.008))
	panel(white,hanky)
	welt(1,.118,.061,1.371,.015)
	var button=gold if style in [4,7] else horn
	if style==7:
		for s in [-1,1]:
			for j in 3:
				var p=front(s*(.038+j*.01),1.091+j*.079,.007)
				roundel(button,p,Vector3(.012,.012,.006))
	else:
		for j in (1 if style in [1,2,6] else 2):
			var p=front(0.,1.18-j*.082,.007)
			roundel(button,p,Vector3(.011,.011,.006))
			roundel(gold if style==4 else satin,p+Vector3.BACK*.005,Vector3(.007,.007,.002))
	return finish()

func neckwear(id,coat):
	var silk=cloth(Look.TIES[id],.3)
	var offset=.023 if coat else 0.
	var edge=cloth(Color(Look.TIES[id]).darkened(.32),.34)
	if id<4:
		for s in [-1,1]:
			var rows=[]
			for spec in [[.004,.009,.01],[.032,.024,.015],[.054,.031,.013],[.066,.029,.01],[.068,.025,.005]]:
				var row=[]
				for i in 24:
					var t=i*TAU/24.
					row.append(Vector3(s*spec[0],1.518+sin(t)*spec[1],offset+.112+cos(t)*spec[2]-.09*spec[0]))
				rows.append(row)
			panel(silk,rows,true,s>0)
			roundel(edge,Vector3(s*.037,1.518,offset+.121),Vector3(.022,.003,.003))
		roundel(silk,Vector3(0,1.518,offset+.117),Vector3(.018,.019,.017))
	else:
		var rows=[]
		var base=[1.122,1.184,1.245][coat]
		for spec in [[base,.0001],[base+.031,.034],[1.29,.027],[1.39,.019],[1.452,.014],[1.49,.011],[1.511 if coat else 1.502,.012]]:
			var row=[]
			for i in 9:
				var q=i*.25-1.
				var p=front(spec[1]*q,spec[0],-.001+.005*(1.-absf(q)))
				p.z=maxf(p.z,.112)
				if coat and spec[0]<base+.04: p.z-=.007
				row.append(p)
			rows.append(row)
		panel(silk,rows)
		if id==5:
			var stripe=cloth("b99a59",.4)
			for y in [1.272,1.338,1.404]:
				var w=.027-(y-1.29)*.07
				var band=[]
				for j in 2:
					var row=[]
					for i in 9:
						var t=i*.25-1.
						row.append(front(t*w,y+.015*t+j*.006,.005+.005*(1.-absf(t))))
					band.append(row)
				panel(stripe,band)
		var knot=[]
		for row in [[1.49,.011],[1.495,.013],[1.528,.024],[1.533,.021],[1.534,.0001]]:
			var loop=[]
			for i in 24:
				var t=i*TAU/24.
				var rise=smoothstep(1.49,1.534,row[0]) if coat else 0.
				var depth=.105-.015*rise+(.001 if row[0]>1.533 else .016-.004*rise)*cos(t)
				loop.append(Vector3(sin(t)*row[1]*(1.-.17*rise),row[0]+(.006+.009*rise if coat else 0.),depth))
			knot.append(loop)
		panel(silk,knot,true)
		if !coat:
			for s in [-1,1]:
				panel(edge,[[Vector3(s*.009,1.507,.105),Vector3(s*.047,1.546,.068)],
					[Vector3(s*.011,1.532,.105),Vector3(s*.044,1.555,.07)]],false,s<0)
	return finish()
