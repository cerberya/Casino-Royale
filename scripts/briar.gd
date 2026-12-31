extends RefCounted
# A ring sweep follows the curved stem and returns down the inside of the bowl.
var root
var fingers
var coals
var tobacco
var spark

static func finish(hex,polish=.8,grain=0.):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://scripts/heirloom.gdshader")
	mat.set_shader_parameter("tint",Color(hex))
	mat.set_shader_parameter("polish",polish)
	mat.set_shader_parameter("grain",grain)
	return mat

func turned(g,parent,path,m,stem=false):
	var mesh=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for j in path.size():
		var row=path[j]
		var center=Vector3(row[0],row[1],0)
		var across=Vector3.RIGHT
		if stem:
			var lo=path[maxi(0,j-1)]
			var hi=path[mini(j+1,path.size()-1)]
			across=Vector3(hi[1]-lo[1],lo[0]-hi[0],0).normalized()
		var ring=[]
		for k in 32:
			var a=k*TAU/32.
			ring.append((center+across*row[2]*cos(a)+Vector3.BACK*sin(a)*(row[3] if stem else row[2]))*.001)
		if j:
			for k in 32:
				for point in [prev[k-1],prev[k],ring[k],prev[k-1],ring[k],ring[k-1]]:
					mesh.add_vertex(point)
		prev=ring
	mesh.generate_normals()
	mesh.index()
	g.mesh_obj(parent,mesh.commit(),Vector3.ZERO,m)

func setup(g,parent,held=false):
	root=g.group(parent,Vector3.ZERO,"Bent Briar")
	var wood=finish("a4431f",.32,.76)
	var gilt=finish("eea645",.93)
	var black=finish("181425",.56)
	var relief=g.group(root)
	turned(g,relief,[[0,-17,0],[0,-16,11],[0,-12,19],[0,-5,24],[0,5,27],[0,17,27.6],[0,30,26],[0,43,23],[0,46,23.7],[0,48,22],[0,48,17],[0,46,16],[0,38,15]],wood)
	for h in [.038,.041]:
		g.hoop(relief,Vector3.UP*h,.0241 if h<.04 else .0235,.00095 if h<.04 else .00058,gilt)
	g.hoop(relief,Vector3.UP*.0475,.0174,.0012,black)
	var shank=g.group(relief)
	shank.rotation.y=.51
	turned(g,shank,[[-14,1,15,13],[-29,1,11,11],[-42,4,10,10],[-54,9,9,9]],wood,true)
	turned(g,shank,[[-49,7,9,9],[-60,12,8.8,8.8],[-68,17,7,7],[-82,28,5.4,6],[-94,35,4.6,6],[-108,39,3.8,7],[-121,39,3,7],[-129,38,2.6,7],[-132,37,4,7.3],[-134,37,3.8,7.3],[-134.1,37,0,0]],black,true)
	for start in [43,52,57]:
		var a=Vector3(-start,4+(start-42)*.45,0)*.001
		g.rod(shank,a,a+Vector3(-1,.45,0)*(.004 if start==52 else .0015),.0104-(start-43)*.00007,gilt,1,24)
	g.orb(shank,Vector3(-.068,.017,.007),Vector3(.0023,.0023,.0006),gilt)
	g.batch(relief)
	tobacco=g.group(root,Vector3.UP*.042)
	g.cyl(tobacco,Vector3.ZERO,.0168,.003,g.mat("28151b"))
	coals=g.group(tobacco,Vector3.UP*.0018)
	spark=g.mat("982608",0,.72,.45).duplicate()
	spark.emission=Color("ff570e")
	for j in 37:
		var a=j*2.4
		var r=.00226*sqrt(j)
		var pos=Vector3(r*cos(a),.001+cos(j)*.0006,r*sin(a))
		g.orb(tobacco,pos,Vector3(.003,.0017,.0025),g.mat(["5b3222","3d2323","211719"][j%3]))
		if j%3!=1: g.orb(coals,pos,Vector3(.0022,.001,.00136),spark)
	g.batch(coals)
	coals.hide()
	if held:
		var grip=g.group(root,Vector3(.003,.006,-.002),"Bowl grip")
		fingers=g.rig_hand(grip,"bowl")
		g.shirt_arm(fingers,Vector3(.26,-.25,.185))

func burn(on,heat,used):
	coals.visible=on
	spark.emission_energy_multiplier=.42+heat*3.
	tobacco.position.y=.043-.001*used

func origin():
	return tobacco.to_global(Vector3.UP*.006)
