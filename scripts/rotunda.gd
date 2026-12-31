extends RefCounted

var jade
var gilt
var pearl
var shadow
var brass

func _init(g):
	jade=g.mat("105153",.31,.27,.134)
	gilt=g.mat("e2aa53",.63,.28,.15)
	pearl=g.mat("ffe7bb",.08,.28,1.43)
	shadow=g.mat("101c29",.14,.34,.06)
	brass=g.mat("b77d3e",.52,.29,.044)

func fountain(g,r):
	var basin=g.group(r,Vector3.ZERO,"Artemis • reflecting basin")
	# Overlapping rectangles keep the diagonal approaches open.
	for half in [Vector2(1.79,1.12),Vector2(1.12,1.79),Vector2(1.49,1.49)]:
		g.zone_obstacle(r,Vector2.ZERO,half)
	for band in [[.037,1.659,.074,shadow],[.087,1.632,.03,gilt],[.134,1.603,.07,jade],[.174,1.612,.023,gilt]]:
		g.cyl(basin,Vector3.UP*band[0],band[1],band[2],band[3],1,128)
	var water=ShaderMaterial.new()
	water.shader=preload("res://art/rotunda_water.gdshader")
	g.cyl(basin,Vector3.UP*.187,1.55,.014,water,1,128)
	g.hoop(basin,Vector3.UP*.201,1.563,.067,g.marble)
	g.hoop(basin,Vector3.UP*.204,1.498,.019,gilt)
	g.hoop(basin,Vector3.UP*.213,.936,.021,pearl)
	var spray=stream()
	var glass=ShaderMaterial.new()
	glass.shader=Shader.new()
	glass.shader.code="""
shader_type spatial;
void fragment(){
	float thread=.5+.5*cos(UV.x*6.283185);
	float bead=pow(.5+.5*cos(24.*UV.y-10.*TIME+thread),6.);
	ALBEDO=vec3(.105,.46,.50);
	ROUGHNESS=.14;
	EMISSION=vec3(.46,.82,.91)*(.18+.31*thread+.47*bead);
}
"""
	for j in 12:
		var jet=g.group(basin,Vector3.ZERO,"Spout")
		jet.rotation.y=(j+.5)*TAU/12
		g.cyl(jet,Vector3(0,.244,1.55),.083,.088,brass,1.,12)
		g.orb(jet,Vector3(0,.293,1.55),Vector3(.064,.052,.064),gilt)
		g.mesh_obj(jet,spray,Vector3.ZERO,glass)
		g.hoop(jet,Vector3(0,.196,1.13),.056,.004,g.mat("94dfdc",.18,.25,.34))
		g.box(jet,Vector3(0,.132,1.606),Vector3(.039,.039,.015),gilt).rotation.z=PI*.25

func stream():
	# Constant horizontal speed, with the stream thinning as it falls.
	var tube=SurfaceTool.new()
	tube.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 25:
		var t=j/24.
		var p=Vector3(0,.324+.872*t-1.01*t*t,1.55-.42*t)
		var axis=Vector3(0,.872-2.02*t,-.42).normalized()
		for k in 8:
			var v=Vector3.RIGHT.rotated(axis,k*TAU/8)
			tube.set_normal(v)
			tube.set_uv(Vector2(k/8.,t))
			tube.add_vertex(p+v*(.013-.004*t))
			if j==0: continue
			var b=(j-1)*8+k
			var c=(j-1)*8+(k+1)%8
			for idx in [b,b+8,c,c,b+8,c+8]: tube.add_index(idx)
	return tube.commit()

func fluting(g,p):
	for j in 12:
		var rib=g.group(p)
		rib.rotation.y=TAU*j/12
		for s in [-1,1]:
			var y=2.46+s*1.89
			var h=.32 if j%2 else .527
			var z=.408-s*.016
			g.box(rib,Vector3(0,y-s*h*.5,z),Vector3(.042,h,.028),gilt)
			g.box(rib,Vector3(0,y-s*h,z),Vector3(.084,.084,.028),gilt).rotation.z=PI/4
			g.box(rib,Vector3(0,y-s*h,z+.017),Vector3(.042,.042,.013),pearl).rotation.z=PI/4
		if j%2==0:
			g.rod(rib,Vector3(0,1.12,.432),Vector3(0,3.803,.403),.009,brass,1,6)
	for y in [.618,.696,4.217,4.296]:
		g.hoop(p,Vector3.UP*y,.431 if y<1 else .407,.014,gilt)
	for j in 8:
		var cap=g.group(p)
		cap.rotation.y=TAU*(j+.5)/8
		for k in [-1,0,1]:
			var h=.246 if k else .39
			g.box(cap,Vector3(.094*k,4.823-h*.5,.491),Vector3(.067,h,.077),gilt)
		g.box(cap,Vector3(0,4.493,.501),Vector3(.114,.114,.082),gilt).rotation.z=PI*.25

func lamp(g,parent,x,y,z):
	var mount=g.group(parent,Vector3(x,y,z),"Opaline wall light")
	g.box(mount,Vector3.ZERO,Vector3(.38,1.23,.104),brass)
	g.box(mount,Vector3(0,0,.054),Vector3(.328,1.183,.052),shadow)
	for j in [-1,0,1]:
		var h=1.042-.28*abs(j)
		var p=Vector3(j*.118,0,.144)
		g.cyl(mount,p,.059,h,pearl,1.,12)
		for s in [-1,1]:
			g.cyl(mount,p+Vector3.UP*s*h*.5,.064,.083,gilt,1.,12)
			g.box(mount,Vector3(j*.118,s*(h*.5+.109),.094),Vector3(.048,.197,.049),gilt)

func panel(g,door,id,faces={}):
	var enamel=g.mat({"casino":"104342","bar":"112e42","coin":"114139","restroom":"203449","menu":"532032"}.get(id,"172b39"),.22,.33,.12)
	for s in [-1,1]:
		var leaf=g.group(faces.get(s,door),Vector3(s*.81,1.523,.324),"Inlaid leaf")
		g.box(leaf,Vector3.ZERO,Vector3(1.308,2.359,.009),enamel)
		for j in [-1,1]:
			g.box(leaf,Vector3(j*.608,0,.009),Vector3(.015,2.264,.008),gilt)
			g.box(leaf,Vector3(0,j*1.123,.009),Vector3(1.224,.014,.008),gilt)
			for k in 3:
				var a=Vector3(j*(.321+k*.091),1.12,.012)
				var b=Vector3(j*.608,.833+k*.091,.012)
				g.rod(leaf,a,b,.009,gilt,1,6)
				var u=Vector3(j*.578,-.139-k*.074,.012)
				var v=Vector3(0,-.825-k*.074,.012)
				g.rod(leaf,u,v,.009,gilt,1,6)
			g.box(leaf,Vector3(j*.508,.338,.011),Vector3(.049,.049,.011),gilt).rotation.z=PI/4
		g.box(leaf,Vector3(0,-.648,.012),Vector3(.141,.141,.013),gilt).rotation.z=PI/4
		g.box(leaf,Vector3(0,-.648,.021),Vector3(.086,.086,.009),shadow).rotation.z=PI/4
		g.box(leaf,Vector3(0,-.4,.013),Vector3(.018,.479,.016),gilt)
		for j in [-1,1]:
			g.box(door,Vector3(s*1.917+j*.093,2,.392),Vector3(.024,3.88,.028),brass)
		for y in [.262,3.699]:
			g.box(door,Vector3(s*1.917,y,.409),Vector3(.33,.414,.067),gilt)
			g.box(door,Vector3(s*1.917,y,.448),Vector3(.282,.359,.023),jade)
			g.box(door,Vector3(s*1.917,y,.469),Vector3(.147,.147,.021),gilt).rotation.z=PI/4

func drapes(g,win,w):
	var fabric=g.mat("6d1834",.07,.63,.066)
	var fold=g.mat("952645",.05,.67,.076)
	g.box(win,Vector3(0,-1.648,.139),Vector3(w+.21,.076,.342),g.marble)
	g.box(win,Vector3(0,-1.69,.293),Vector3(w+.236,.037,.042),gilt)
	g.box(win,Vector3(0,1.56,.163),Vector3(w+.19,.192,.313),jade)
	g.box(win,Vector3(0,1.462,.311),Vector3(w+.196,.036,.046),gilt)
	g.box(win,Vector3(0,1.163,.051),Vector3(w,.031,.056),brass)
	for s in [-1,1]:
		for j in 5:
			var middle=Vector3(s*(w*.5-.045*j),-.41,.19+.038*(j%2))
			for h in [-1,1]:
				var tip=Vector3(s*(w*.5-.091*j),1.522 if h>0 else -1.606,.149+.053*(j%2))
				g.rod(win,middle,tip,.057,fold if j%2 else fabric,1.53,12)
				if j==4:
					g.rod(win,middle+Vector3(-s*.047,0,.051),tip+Vector3(-s*.074,0,.049),.012,gilt)
		var tie=g.group(win,Vector3(s*(w*.5-.087),-.41,.281))
		g.box(tie,Vector3.ZERO,Vector3(.357,.093,.065),gilt)
		g.box(tie,Vector3(0,0,.045),Vector3(.109,.109,.025),jade).rotation.z=PI*.25
		g.rod(tie,Vector3.ZERO,Vector3(-.093*s,-.295,.03),.012,gilt)
		g.cyl(tie,Vector3(-.093*s,-.367,.03),.043,.159,gilt,.44,10)
		if w>3: g.box(win,Vector3(s*w*.135,-.224,.048),Vector3(.032,2.778,.046),brass)
		for k in 4:
			var off=.199*k
			g.rod(win,Vector3(s*off,1.48,.064),Vector3(s*(off+.285),1.164,.064),.012,gilt)
			g.rod(win,Vector3(s*off,1.164,.064),Vector3(s*(off+.285),1.48,.064),.012,gilt)

func canopy(g,vault):
	# An enamel annulus set between the fresco and the chandelier.
	g.cyl(vault,Vector3.UP*6.471,3.251,.014,jade,1,128)
	for radius in [2.455,2.534,3.16,3.223]:
		g.hoop(vault,Vector3.UP*6.463,radius,.021,gilt)
	for i in 32:
		var leaf=g.group(vault,Vector3.ZERO,"Starburst")
		leaf.rotation.y=(i+.5)*TAU/32
		for s in [-1,1]:
			var tip=Vector3(.094*s,6.451,2.856)
			for z in [2.561,3.129]:
				g.rod(leaf,tip,Vector3(0,6.451,z),.014,gilt,1,6)
		g.box(leaf,Vector3(0,6.45,2.856),Vector3(.065,.036,.065),pearl).rotation.y=PI/4
