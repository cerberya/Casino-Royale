extends RefCounted
const ORDER=[20,1,18,4,13,6,10,15,2,17,3,19,7,16,8,11,14,9,12,5]
var base
var darts=[]
var scores=[]
var flight=0.
var target
var total=0
var best=0

func build(g,root,p,angle):
	base=g.group(root,p,"Darts")
	base.rotation.y=angle
	var frame=g.group(base)
	g.box(frame,Vector3(0,.28,-.447),Vector3(2.59,3.29,.45),g.wood)
	g.box(frame,Vector3(0,.283,-.208),Vector3(2.28,3.13,.064),g.gold)
	g.box(frame,Vector3(0,.284,-.17),Vector3(2.22,3.074,.049),g.mat("122f32"))
	g.label3(frame,Vector3(0,1.13,-.131),"D A R T S",.287,"ffdd91")
	g.label3(frame,Vector3(0,-.871,-.129),"C A S I N O    R O Y A L E",.113,"ffc678")
	for y in [.93,-.694]: g.box(frame,Vector3(0,y,-.117),Vector3(1.79,.016,.096),g.gold)
	g.cyl(frame,Vector3(0,0,-.076),.6,.142,g.ebony,1,96).rotation.x=PI/2
	g.hoop(frame,Vector3.ZERO,.587,.013,g.gold).rotation.x=PI/2
	var red=g.mat("bd2030",.01,.7,.09)
	var green=g.mat("057958",.01,.7,.11)
	var surfaces=SurfaceTool.new()
	surfaces.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		var mid=i*TAU/20.
		var point=Vector3(sin(mid),cos(mid),0)
		g.label3(frame,point*.521,str(ORDER[i]),.068,"fff7cd",0,false)
		var angle0=mid-PI/20.
		var wire=Vector3(sin(angle0),cos(angle0),0)
		g.rod(frame,wire*.042,wire*.47,.0022,g.marble,1.,6)
		for band in [[.044,.262,false],[.262,.285,true],[.285,.439,false],[.439,.464,true]]:
			var m=(red if i%2==0 else green) if band[2] else (g.ebony if i%2==0 else g.silk)
			surfaces.set_color(m.albedo_color)
			for k in 6:
				var a=angle0+k*PI/60.
				var b=a+PI/60.
				var u=Vector3(sin(a),cos(a),0)
				var v=Vector3(sin(b),cos(b),0)
				for pt in [u*band[0],u*band[1],v*band[1],u*band[0],v*band[1],v*band[0]]: surfaces.add_vertex(pt)
	surfaces.generate_normals()
	var paint=StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo=true
	paint.vertex_color_is_srgb=true
	g.mesh_obj(frame,surfaces.commit(),Vector3.ZERO,paint)
	for r in [.0175,.044,.262,.285,.439,.464]: g.hoop(frame,Vector3(0,0,.002),r,.0019,g.marble).rotation.x=PI/2
	g.cyl(frame,Vector3.ZERO,.044,.002,green).rotation.x=PI/2
	g.cyl(frame,Vector3.ZERO,.0175,.004,red).rotation.x=PI/2
	g.box(frame,Vector3(0,-1.714,2.37),Vector3(1.68,.023,.079),g.gold)
	g.spot(frame,Vector3(0,1.43,1.02),Vector3.ZERO,"ffefce",5,3.28,34,false)
	g.batch(frame)
	for i in 3:
		var dart=g.group(base)
		g.rod(dart,Vector3.ZERO,Vector3(0,0,.158),.003,g.gold,3.)
		g.rod(dart,Vector3(0,0,.113),Vector3(0,0,.244),.006,g.ebony)
		for j in 2: g.box(dart,Vector3(0,0,.239),Vector3(.062,.004,.064),[red,green,g.gold][i]).rotation.z=j*PI/2+.33
		darts.append(dart)
	reset()

func reset():
	scores=[]
	flight=0.
	total=0
	for dart in darts: dart.hide()

func cancel():
	pass

func view(g):
	g.aim_pos=base.to_global(Vector3(0,0,2.37))
	g.aim_rot=Vector3(0,base.global_rotation.y,0)
	g.aim_fov=36

func score(v):
	var r=v.length()
	if r>.464: return 0
	if r<=.0175: return 50
	if r<=.044: return 25
	var sector=ORDER[posmod(roundi(atan2(v.x,v.y)*10./PI),20)]
	return sector*(2 if r>=.439 else (3 if r>=.262 and r<=.285 else 1))

func aim(g,p):
	return p+Vector2(13.*sin(g.clock*3.47),9.*cos(g.clock*4.11))

func click(g,p,pressed):
	if !pressed or flight or (scores.size()==3 and !g.lounge.duels.active(g)): return
	var q=aim(g,p)
	var ray=base.global_basis.inverse()*g.cam.project_ray_normal(q)
	var hit=Plane(Vector3.BACK,0).intersects_ray(base.to_local(g.cam.project_ray_origin(q)),ray)
	if hit==null or hit.length()>.658: return
	g.lounge.games.play(g,Vector2(hit.x,hit.y))

func throw_dart(g,hit):
	target=hit
	flight=.36
	if base.get_parent().visible: g.sfx("card",-14,1.27)

func tick(g,dt):
	if !flight: return
	flight=maxf(0.,flight-dt)
	var t=1.-flight/.36
	var dart=darts[scores.size()]
	dart.show()
	dart.position=Vector3(.29,-.22,1.97).lerp(target,t)+Vector3.UP*(.22*sin(t*PI))
	dart.rotation=Vector3(.254-.46*t,.097,.54*t)
	if !flight:
		var n=score(Vector2(target.x,target.y))
		scores.append(n)
		total+=n
		if scores.size()==3: best=maxi(best,total)
		if base.get_parent().visible: g.sfx("tap",-6,.81)

func draw(h):
	if h.game.lounge.duels.panel(h,self): return
	var g=h.game
	h.plate(28,164,208,175)
	h.type_at(28,189,208,"D A R T S",15,h.HONEY,h.bold)
	h.type_at(28,228,208,str(total)+" points",28,h.IVORY,h.serif)
	for j in 3: h.type_at(45+j*58,266,58,str(scores[j]) if scores.size()>j else "—",20,h.MINT,h.bold)
	h.type_at(28,306,208,"Best round   "+str(best),16,h.IVORY,h.bold)
	h.button(28,351,208,40,"R    New round","rebet",false,!flight,h.PANEL,16)
	h.plate(447,733,546,48)
	h.type_at(447,757,546,"Click to throw    •    Three darts per round" if scores.size()<3 else "Round complete    •    R to play again",18,h.IVORY,h.bold)
	if scores.size()<3 and !flight and !g.transitioning:
		var p=aim(g,h.cursor)
		h.draw_circle(p,10,h.MINT,false,1.9,true)
		h.draw_circle(p,2,h.IVORY)
