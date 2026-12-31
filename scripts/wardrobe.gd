extends RefCounted
const Look=preload("res://scripts/appearance.gd")
const Tailor=preload("res://scripts/tailoring.gd")
const Eyewear=preload("res://scripts/eyewear.gd")
const Hats=preload("res://scripts/millinery.gd")
const Cloth=preload("res://scripts/wardrobe.gdshader")
const Grooming=preload("res://art/player/grooming.glb")
const Fibre=preload("res://scripts/fibre.gdshader")
# Geometry can be shared. Each guest has their own materials and worn items.
static var patterns={}
static var pieces={}
static var drawn_back={}
static var styles={}
var hair:MeshInstance3D
var beard:MeshInstance3D
var shirt:ShaderMaterial
var pants:ShaderMaterial
var sleeves:MeshInstance3D
var wool:ShaderMaterial
var sleeve_meshes=[]
var jacket:MeshInstance3D
var shirtfront:MeshInstance3D
var linen:ShaderMaterial
var shades:MeshInstance3D
var hat:MeshInstance3D
var tie:MeshInstance3D

func fit(obj,kind):
	var mat=ShaderMaterial.new()
	mat.shader=Cloth
	mat.set_shader_parameter("garment",kind)
	var original=obj.get_active_material(0)
	if kind!=3:
		mat.set_shader_parameter("cloth_atlas",original.albedo_texture)
		mat.set_shader_parameter("folds",original.normal_texture)
	# Preserve the GLB's skinned vertices, indices, weights and UVs. Supply
	# extra bind coordinates so the woven patterns move with the fabric.
	if !patterns.has(kind):
		var data=obj.mesh.surface_get_arrays(0)
		var uv=PackedVector2Array()
		var colors=PackedColorArray()
		for p in data[Mesh.ARRAY_VERTEX]:
			uv.append(Vector2(p.x,p.y))
			# Wrap the stripe pattern around the bent sleeve, in rest space.
			var center=lerpf(.043,.073,smoothstep(.19,.43,absf(p.x)))
			var angle=atan2(absf(p.z+center),p.y-1.484)/PI
			colors.append(Color(p.z+.5,angle,0.))
		data[Mesh.ARRAY_TEX_UV2]=uv
		data[Mesh.ARRAY_COLOR]=colors
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		patterns[kind]=mesh
	obj.mesh=patterns[kind]
	obj.material_override=mat
	return mat

func mount(parent,label,offset=Vector3.ZERO):
	var piece=MeshInstance3D.new()
	piece.name=label
	parent.add_child(piece)
	piece.position=offset
	piece.hide()
	return piece

func install(player):
	shirt=fit(player.sections.Shirt,1)
	pants=fit(player.sections.Trousers,2)
	sleeves=player.sections.SuitSleeves
	wool=fit(sleeves,3)
	for part in [player.sections.Shirt,sleeves,player.sections.Cuffs]:
		sleeve_meshes.append([part,part.mesh])
	var chest=player.slots[&"Tailoring"]
	var origin=player.skeleton.get_bone_global_rest(player.limbs["Chest"]).origin
	jacket=mount(chest,"Jacket",-origin)
	shirtfront=mount(chest,"Fitted shirt",-origin)
	linen=ShaderMaterial.new()
	linen.shader=Cloth
	linen.set_shader_parameter("garment",4)
	tie=mount(chest,"Neckwear",-origin)
	shades=mount(player.slots[&"Eyewear"],"Sunglasses",-player.skeleton.get_bone_global_rest(player.limbs["Head"]).origin)
	hat=mount(player.slots[&"Hat"],"Headwear")
	if styles.is_empty():
		var collection=Grooming.instantiate()
		for part in collection.find_children("*","MeshInstance3D",true,false):
			styles[String(part.name)]=part.mesh
		collection.free()
	hair=mount(player.slots[&"Hair"],"Haircut")
	beard=mount(player.slots[&"FacialHair"],"Beard")
	for part in [hair,beard]:
		var mat=ShaderMaterial.new()
		mat.shader=Fibre
		mat.set_shader_parameter("facial",part==beard)
		part.material_override=mat
		part.lod_bias=2.

func groom(values):
	var color=Color(Look.DYES[values[Look.HAIR_COLOR]])
	var cut=values[Look.HAIR]
	var whiskers=values[Look.BEARD]
	hair.visible=cut!=0
	beard.visible=whiskers!=0
	var connected=cut!=0 and whiskers in [1,4,5,7]
	for section in [hair,beard]:
		if !section.visible: continue
		var mat=section.material_override
		mat.set_shader_parameter("tint",color)
		mat.set_shader_parameter("skin",Look.complexion(values))
		mat.set_shader_parameter("connected",connected)
		mat.set_shader_parameter("stubble",whiskers==1)
	if cut:
		hair.mesh=styles["Cut%d"%cut+("Hat" if values[Look.HAT] else "")]
	if whiskers:
		beard.mesh=styles["Beard%d"%whiskers]

func watch_fit(worn:bool):
	# A rolled sleeve uses the same skin, texture coordinates and cuff buttons.
	# Shift bind vertices on the left arm only and cache the three meshes.
	for row in sleeve_meshes:
		var part:MeshInstance3D=row[0]
		var original:Mesh=row[1]
		if !worn:
			part.mesh=original
			continue
		if !drawn_back.has(original):
			var adjusted=ArrayMesh.new()
			for i in original.get_surface_count():
				var data=original.surface_get_arrays(i)
				var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
				for j in vertices.size():
					var p=vertices[j]
					p.x-=.04*smoothstep(.495,.66,p.x)
					vertices[j]=p
				data[Mesh.ARRAY_VERTEX]=vertices
				adjusted.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
				adjusted.surface_set_material(i,original.surface_get_material(i))
			drawn_back[original]=adjusted
		part.mesh=drawn_back[original]

static func pattern(slot,id,coat=0):
	var key=Vector2i(slot,id+8*coat)
	if !pieces.has(key):
		match slot:
			Look.SHIRT: pieces[key]=Tailor.new().shirtfront(coat==7,id==1)
			Look.JACKET: pieces[key]=Tailor.new().create(id)
			Look.SHADES: pieces[key]=Eyewear.new().create(id)
			Look.HAT: pieces[key]=Hats.new().create(id)
			Look.TIE: pieces[key]=Tailor.new().neckwear(id,coat)
	return pieces[key]

func wear(piece,slot,id,coat=0):
	piece.visible=id!=0
	if id: piece.mesh=pattern(slot,id,coat)

func apply(values):
	groom(values)
	var coat=values[Look.JACKET]
	var trouser=values[Look.PANTS]
	shirt.set_shader_parameter("poplin",Look.shirt(values))
	shirt.set_shader_parameter("bengal",values[Look.SHIRT]==5)
	linen.set_shader_parameter("poplin",Look.shirt(values))
	linen.set_shader_parameter("bengal",values[Look.SHIRT]==5)
	linen.set_shader_parameter("double_breasted",coat==7)
	if coat:
		shirtfront.mesh=pattern(Look.SHIRT,int(values[Look.TIE]!=0),7 if coat==7 else 1)
		shirtfront.set_surface_override_material(0,linen)
	wool.set_shader_parameter("fabric",Color(Look.SUITS[coat]))
	wool.set_shader_parameter("style",coat)
	sleeves.visible=coat!=0
	pants.set_shader_parameter("fabric",Color(Look.SUITS[trouser]))
	pants.set_shader_parameter("style",trouser)
	wear(jacket,Look.JACKET,coat)
	wear(shades,Look.SHADES,values[Look.SHADES] if values[Look.WORN] else 0)
	wear(hat,Look.HAT,values[Look.HAT])
	wear(tie,Look.TIE,values[Look.TIE],2 if coat==7 else int(coat!=0))
