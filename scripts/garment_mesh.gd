extends RefCounted
# Stitch neighboring rows of a pattern. Each panel has its own normals at
# the edges, while the last column of a closed loop shares the first normal.
var mesh=ArrayMesh.new()
var batches={}

static func cloth(tint,rough=.68,metal=0.):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(tint)
	m.roughness=rough
	m.metallic=metal
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

func panel(mat,rows,loop=false,reverse=false):
	if !batches.has(mat):
		batches[mat]=[PackedVector3Array(),PackedVector3Array(),PackedInt32Array()]
	var batch=batches[mat]
	var points=batch[0]
	var normals=batch[1]
	var ids=batch[2]
	var start=points.size()
	var n=rows[0].size()
	for j in rows.size():
		var row=rows[j]
		for i in n:
			var right=row[(i+1)%n if loop else mini(i+1,n-1)]-row[posmod(i-1,n) if loop else maxi(0,i-1)]
			var up=rows[mini(j+1,rows.size()-1)][i]-rows[maxi(0,j-1)][i]
			points.append(row[i])
			normals.append(right.cross(up).normalized()*(-1. if reverse else 1.))
			if j>0 and (loop or i>0):
				var b=start+j*n+i
				var a=b-1 if i else b+n-1
				if reverse: ids.append_array([a-n,b-n,a,b-n,b,a])
				else: ids.append_array([a-n,a,b-n,b-n,a,b])

func roundel(mat,center,size,steps=16):
	var rows=[]
	for j in 9:
		var a=lerpf(-1.569,1.569,j/8.)
		var row=[]
		for i in steps:
			var t=TAU*i/steps
			row.append(center+Vector3(sin(t)*cos(a),sin(a),cos(t)*cos(a))*size)
		rows.append(row)
	panel(mat,rows,true)

func finish():
	for mat in batches:
		var batch=batches[mat]
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=batch[0]
		arrays[Mesh.ARRAY_NORMAL]=batch[1]
		arrays[Mesh.ARRAY_INDEX]=batch[2]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		mesh.surface_set_material(mesh.get_surface_count()-1,mat)
	return mesh
