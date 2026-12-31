extends MeshInstance3D
## A tapered sweep starts tangent to the cuff and curves back to the elbow.
## All points are in the prop's frame, even during an ashtray reach.
var start: Vector3
var axis: Vector3
var previous: Vector3
var wool:Material
var linen:Material
var suited:=false
const SIDES=24

func setup(cuff:Vector3, direction:Vector3, elbow:Vector3, cloth:Material, jacket:Material, wearing:bool):
	start=cuff-direction*.001
	axis=direction.normalized()
	linen=cloth
	wool=jacket
	suited=wearing
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extend(elbow,true)

func set_coat(wearing:bool):
	if suited==wearing: return
	suited=wearing
	extend(previous,true)

func extend(elbow:Vector3,force:=false):
	if !force and previous.distance_squared_to(elbow)<.000001: return
	previous=elbow
	var mid=start+axis*minf(.105,start.distance_to(elbow)*.39)
	var vertices=PackedVector3Array()
	var normals=PackedVector3Array()
	var indices=PackedInt32Array()
	var across=axis.cross(Vector3.UP if absf(axis.y)<.93 else Vector3.RIGHT).normalized()
	for row in 17:
		var t=float(row)/16.
		var a=start.lerp(mid,t)
		var b=mid.lerp(elbow,t)
		var center=a.lerp(b,t)
		var z=(b-a).normalized()
		across=across.slide(z).normalized()
		var y=z.cross(across)
		var r=.036+.032*t+.005*smoothstep(.0,.16,t)
		for i in SIDES:
			var f=TAU*i/SIDES
			var radial=cos(f)*across+sin(f)*y
			var fold=sin(6.*f+2.8*t)*minf(.0016,.01*t)
			# The shirt cuff is a separate mesh. Use just one outer surface
			# for the covered forearm, even at a tight bend.
			if suited:
				vertices.append(center+radial*(r+.005+fold*.46)-axis*.014*pow(1.-t,4.))
			else:
				vertices.append(center+radial*(r+fold))
			normals.append((radial-z*.09).normalized())
			if row:
				var j=row*SIDES+i
				var k=row*SIDES+(i+1)%SIDES
				indices.append_array([j-SIDES,j,k,k,k-SIDES,j-SIDES])
	if suited:
		# A 3.5 mm turned edge leaves clearance around the conical cuff.
		var rim=vertices.size()
		for i in SIDES:
			vertices.append(vertices[i]-normals[i]*.0035+axis*.001)
			normals.append(-axis)
			var k=(i+1)%SIDES
			indices.append_array([rim+i,i,k,k,rim+k,rim+i])
		# The inside of the sleeve is visible when the player checks a
		# watch. Return the lining behind the cuff and close it there.
		var lining=vertices.size()
		var end=start+axis*.004
		for i in SIDES:
			var radial=normals[i].slide(axis).normalized()
			vertices.append(end+radial*.04)
			normals.append(-radial)
			var k=(i+1)%SIDES
			indices.append_array([rim+i,rim+k,lining+k,lining+k,lining+i,rim+i])
			indices.append_array([lining+SIDES,lining+i,lining+k])
		vertices.append(end)
		normals.append(-axis)
	var surface=[]
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX]=vertices
	surface[Mesh.ARRAY_NORMAL]=normals
	surface[Mesh.ARRAY_INDEX]=indices
	var sleeve=ArrayMesh.new()
	sleeve.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface)
	material_override=wool if suited else linen
	mesh=sleeve
