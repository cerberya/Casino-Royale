extends RefCounted
# The display piece, the hand prop and Party visitors use the same miniature.
const Finish=preload("res://scripts/briar.gd")
var game
var body
var gold=Finish.finish("dfa340",.94,.055)
var bright=Finish.finish("ffcf72",.96)
var blue=Finish.finish("233044",.97,.06)
var ink=Finish.finish("090f1a",.28)
var pearl=Finish.finish("ffebbe",.35,.19)
var ruby=Finish.finish("ab1525",.7)

func tri(st,a,b,c,normal):
	for pt in [a,b,c]:
		st.set_normal(normal)
		st.add_vertex(pt*.001)

# Extrude a drawn profile with a narrow cut bevel on both faces.
func plate(points,depth,bevel,material,offset=0.):
	var outline=PackedVector2Array()
	for pt in points: outline.append(Vector2(pt[0],pt[1]))
	if Geometry2D.is_polygon_clockwise(outline): outline.reverse()
	var inner=[]
	var n=outline.size()
	for i in n:
		var before=(outline[i]-outline[i-1]).normalized()
		var after=(outline[(i+1)%n]-outline[i]).normalized()
		inner.append(outline[i]-(before+after).orthogonal()*bevel/maxf(.7,1.+before.dot(after)))
	var idx=Geometry2D.triangulate_polygon(PackedVector2Array(inner))
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var flat=[]
		for p in inner: flat.append(Vector3(p.x,p.y,depth*side+offset))
		for j in range(0,idx.size(),3):
			tri(st,flat[idx[j]],flat[idx[j+1]],flat[idx[j+2]],Vector3.BACK*side)
		for i in n:
			var mid=Vector3(outline[i].x,outline[i].y,offset)
			var last=Vector3(outline[i-1].x,outline[i-1].y,offset)
			var wall=Vector3.BACK*(depth-bevel)*side
			var norm=(mid-last).cross(Vector3.BACK).normalized()
			tri(st,mid,last,mid+wall,norm)
			tri(st,last,last+wall,mid+wall,norm)
			norm=(norm+Vector3.BACK*side).normalized()
			tri(st,last+wall,mid+wall,flat[i],norm)
			tri(st,last+wall,flat[i-1],flat[i],norm)
	game.mesh_obj(body,st.commit(),Vector3.ZERO,material)

func line(a,b,r,m,end=1.,sides=12):
	game.rod(body,a*.001,b*.001,r*.001,m,end,sides)

func stud(x,y,z,r,m):
	game.orb(body,Vector3(x,y,z)*.001,Vector3(r,r,r*.32)*.001,m)

func trim(path,z,r,m):
	for j in range(1,path.size()):
		var a=path[j-1]
		var b=path[j]
		line(Vector3(a[0],a[1],z),Vector3(b[0],b[1],z),r,m)

func drum():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	# Recess the six long channels into the curved surface.
	for section in [[-61,25,0],[-59,27,0],[-55,27,0],[-53,27,.7],[-50,27,1],[-23,27,1],[-20,27,.83],[-18,27,.44],[-17,27,0],[-6,27,0],[-4,25,0]]:
		var ring=[]
		for j in 96:
			var angle=j*TAU/96.
			var radius=section[1]-section[2]*4.*pow(maxf(0.,cos(6.*angle)),.68)
			ring.append(Vector3(section[0],55+sin(angle)*radius,cos(angle)*radius))
		if prev:
			for j in 96:
				var norm=(ring[j]-prev[j]).cross(prev[j]-prev[j-1]).normalized()
				tri(st,prev[j-1],prev[j],ring[j],norm)
				tri(st,prev[j-1],ring[j],ring[j-1],norm)
		prev=ring
	game.mesh_obj(body,st.commit(),Vector3.ZERO,blue)
	for x in [-59,-56,-16,-7]:
		line(Vector3(x,55,0),Vector3(x+1.25,55,0),27.25,bright,1.,48)
	for j in 6:
		var a=TAU*(j+.5)/6.
		var axis=Vector3(0,sin(a),cos(a))
		var p=Vector3(-11,55,0)+axis*27
		line(p,p+axis*1.1,2.8,gold,1.,6)
		line(p+axis,p+axis*1.3,1.45,ink,1.,6)
		var stripe=Vector3(-53,55,0)+axis*26.95
		line(stripe,stripe+Vector3.RIGHT*33,.58,gold)

func build(g,parent):
	game=g
	body=g.group(parent,Vector3.ZERO,"Golden Six")
	# Slim blue barrel, stepped gold muzzle and raised sight.
	line(Vector3(-186,69,0),Vector3(-69,69,0),12.3,blue,1.13,32)
	for band in [[-186,2,12.7],[-181,1,12.76],[-176,2,13],[-93,1,13.9],[-88,2,14],[-82,7,14.35]]:
		var p=Vector3(band[0],69,0)
		line(p,p+Vector3.RIGHT*band[1],band[2],gold,1.,32)
	line(Vector3(-186.4,69,0),Vector3(-186,69,0),9,ink,1,32)
	plate([[-178,80],[-177,89],[-174,90],[-163,83],[-162,80]],3,1,gold)
	line(Vector3(-155,50,0),Vector3(-67,50,0),6.5,blue,1.13,24)
	line(Vector3(-161,50,0),Vector3(-155,50,0),5.6,gold,1.23)
	line(Vector3(-154,50,0),Vector3(-151,50,0),6.9,bright)
	plate([[-82,42],[-78,82],[-8,86],[6,81],[4,77],[-63,77],[-62,36],[8,36],[7,21],[-47,21],[-57,25],[-61,36],[-75,37]],14,2,gold)
	plate([[-5,84],[7,83],[17,72],[22,57],[20,45],[32,30],[23,15],[-9,22],[-9,33],[-4,43]],17,2.2,gold)
	plate([[5,70],[8,87],[14,89],[18,83],[25,84],[35,92],[42,91],[43,87],[28,78],[23,66],[21,54]],6,1.4,blue)
	trim([[26,84],[36,92],[43,91]],0,1.9,bright)
	drum()
	# Oval guard and curved trigger around the original spin pivot.
	var hoop=g.hoop(body,Vector3(-.006,.011,0),.020,.0027,gold)
	hoop.rotation.x=PI/2
	hoop.scale=Vector3(1.25,1.55,.86)
	plate([[-3,27],[5,27],[-3,13],[-3,9],[0,5],[5,3],[-2,3],[-7,7],[-8,13]],4,1,blue)
	plate([[2,30],[17,53],[30,43],[46,21],[49,2],[55,-18],[66,-36],[81,-47],[80,-55],[31,-65],[26,-62],[25,-42],[19,-14],[13,-2],[12,11]],18,2.6,gold)
	for s in [-1,1]:
		plate([[14,29],[21,44],[29,38],[41,18],[45,-1],[50,-20],[59,-36],[74,-50],[33,-59],[31,-55],[30,-41],[25,-15],[18,0]],5,3,ink,17*s)
		plate([[16,29],[22,41],[28,36],[39,17],[43,-1],[48,-21],[57,-37],[70,-49],[35,-56],[33,-41],[27,-14],[20,1]],5.6,3.8,pearl,18*s)
		stud(28,18,23.5*s,3.5,gold)
		trim([[26,17],[30,19]],24.5*s,.6,ink)
		stud(43,-29,23*s,11.4,gold)
		stud(43,-29,25*s,9.7,blue)
		var star=[]
		for j in 10:
			var a=j*TAU/10.
			var r=9 if j%2==0 else 4.
			star.append([43+r*sin(a),-29+r*cos(a)])
		plate(star,1,.46,bright,28*s)
		stud(43,-29,29*s,2.3,ruby)
		trim([[-172,68],[-149,68],[-135,72],[-121,68],[-96,68]],13*s,.68,gold)
		trim([[-160,70],[-148,70],[-135,65],[-122,70],[-110,70]],13*s,.64,bright)
		for x in [-165,-135,-105]:
			plate([[x-5,69],[x,72],[x+5,69],[x,66]],.8,.32,bright,13.4*s)
		for p in [[-71,58,14],[-49,29,14],[6,63,17],[8,36,17]]:
			stud(p[0],p[1],p[2]*s,4.1,blue)
			stud(p[0],p[1],(p[2]+1)*s,2.7,bright)
			trim([[p[0]-1.8,p[1]-1],[p[0]+1.8,p[1]+1]],(p[2]+1.9)*s,.49,ink)
		trim([[-43,25],[-33,28],[-27,28],[-24,26],[-25,24],[-28,24]],14.2*s,.78,ink)
		trim([[-29,28],[-20,26],[-15,26],[-12,29]],14.2*s,.76,ink)
		trim([[4,44],[11,48],[14,54],[11,57],[7,56],[6,53],[9,52]],17.1*s,.98,ink)
	g.batch(body)
	return body
