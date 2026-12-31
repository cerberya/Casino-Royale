extends Node3D
# A small scene-building vocabulary shared by props, furniture and architecture.
var materials := {}
var models := {}
var gold
var bronze
var ebony
var wine
var marble
var wood
var silk
var neon
var opal
var teal
var ruby
var serif := SystemFont.new()

func _init():
	serif.font_names = PackedStringArray(["Georgia","Times New Roman","Liberation Serif"])
	gold = mat("e4a654",.65,.23)
	bronze = mat("98542d",.58,.32)
	ebony = mat("140f1c",.17,.3)
	wine = mat("861535",.0,.6)
	marble = tex("stone")
	wood = mat("512024",.16,.25)
	silk = mat("ffe4b8",.2,.29)
	neon = mat("ffb15b",0,.35,3.3)
	opal = mat("fff3ce",0,.21,4.0)
	teal = mat("4efde7",0,.25,2.4)
	ruby = mat("ff2157",0,.3,3.0)

func mat(c,metal=0.0,rough=.65,shine=0.0):
	var k = str([c,metal,rough,shine])
	if materials.has(k): return materials[k]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(c)
	if !shine:
		var weave="steel" if metal>.43 else ("oak" if c=="512024" else ("cloth" if rough>.45 else "linen"))
		m.albedo_texture=load("res://art/"+weave+".png")
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.uv1_scale=Vector3(2,2,1)
	m.metallic = metal
	m.roughness = rough
	if shine:
		m.emission_enabled = true
		m.emission = Color(c)
		m.emission_energy_multiplier = shine
	materials[k] = m
	return m

func tex(id,repeat_x=1.0,repeat_y=1.0,light=0.0,alpha=false):
	var k = str([id,repeat_x,repeat_y,light,alpha])
	if materials.has(k): return materials[k]
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://art/"+id+".png")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC if id in ["layout","wheel","blackjack","sign","greek"] or id.begins_with("card") else BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if id in ["layout","wheel","baccarat","slot","olympus"] or id.begins_with("symbol"):
		m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(repeat_x,repeat_y,1)
	m.roughness = .86
	if id.begins_with("card"):
		m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color=Color("f1e8dd")
	if alpha:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold=.4
	if light and !id.begins_with("card"):
		m.emission_enabled=true
		m.emission_texture=m.albedo_texture
		m.emission_energy_multiplier=light
	if id=="stone":
		m.roughness=.3
	materials[k]=m
	return m

func group(parent,pos=Vector3.ZERO,title="Prop"):
	var g=Node3D.new()
	g.name=title
	parent.add_child(g)
	g.position=pos
	return g

func mesh_obj(parent,model,p,material,sz=Vector3.ONE):
	var n=MeshInstance3D.new()
	n.mesh=model
	n.material_override=material
	parent.add_child(n)
	n.position=p
	n.scale=sz
	if material is StandardMaterial3D and material.emission_enabled:
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func box(parent,p,sz,m):
	if !models.has("box"): models.box=BoxMesh.new()
	return mesh_obj(parent,models.box,p,m,sz)

func sheet(parent,p,w,h,m,vertical=false):
	if !models.has("sheet"):
		models.sheet=PlaneMesh.new()
		models.sheet.size=Vector2.ONE
	var n=mesh_obj(parent,models.sheet,p,m,Vector3(w,1,h))
	if vertical: n.rotation.x=PI*.5
	return n

func cyl(parent,p,r,h,m,top=1.0,sides=32):
	var k=str([top,sides])
	if !models.has(k):
		var model=CylinderMesh.new()
		model.bottom_radius=1
		model.top_radius=top
		model.height=1
		model.radial_segments=sides
		model.rings=1
		models[k]=model
	return mesh_obj(parent,models[k],p,m,Vector3(r,h,r))

func orb(parent,p,s,m):
	if !models.has("orb"):
		models.orb=SphereMesh.new()
		models.orb.radial_segments=14
		models.orb.rings=7
	return mesh_obj(parent,models.orb,p,m,s*2)

func hoop(parent,p,r,width,m):
	var k=str(["ring",r,width])
	if !models.has(k):
		var model=TorusMesh.new()
		model.inner_radius=r-width
		model.outer_radius=r+width
		model.rings=64 if r>.3 else 32
		model.ring_segments=7
		models[k]=model
	return mesh_obj(parent,models[k],p,m)

func rod(parent,a,b,r,m,top=1.0,sides=12):
	var axis=b-a
	var n=cyl(parent,(a+b)*.5,r,axis.length(),m,top,sides)
	n.quaternion=Quaternion(Vector3.UP,axis.normalized())
	return n

func label3(parent,p,s,size,color,outline=0,face=true):
	var n=Label3D.new()
	n.text=s
	if face: n.font=serif
	n.font_size=80
	n.pixel_size=size/80.0
	n.modulate=Color(color)
	n.outline_size=outline
	n.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	parent.add_child(n)
	n.position=p
	return n

func bulb(parent,p,color,power,reach,shadows=false):
	var n=OmniLight3D.new()
	n.light_color=Color(color)
	n.light_energy=power
	n.light_specular=.39
	n.omni_range=reach
	n.omni_attenuation=1.35
	n.shadow_enabled=shadows
	n.shadow_bias=.035
	parent.add_child(n)
	n.position=p
	return n

func spot(parent,p,target,color,power,reach,angle,shadow=true):
	var n=SpotLight3D.new()
	n.spot_range=reach
	n.spot_angle=angle
	n.spot_angle_attenuation=.68
	n.light_color=Color(color)
	n.light_energy=power
	n.shadow_enabled=shadow
	n.shadow_bias=.023
	n.shadow_normal_bias=.55
	parent.add_child(n)
	n.position=p
	n.look_at(parent.to_global(target),Vector3.FORWARD if abs(p.x-target.x)+abs(p.z-target.z)<.01 else Vector3.UP)
	return n

