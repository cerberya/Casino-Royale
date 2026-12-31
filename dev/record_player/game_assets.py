"""Export the R66 and three independent pressings from Blender 5.1 for Godot."""
import bpy,math
from math import sin,cos,tau
from mathutils import Matrix,Vector
from pathlib import Path
D=Path(__file__).resolve().parent
OUT=D.parents[1]/'art'/'records'
OUT.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.open_mainfile(filepath=str(D/'Blender.blend'))
bpy.context.preferences.filepaths.save_version=0
def export(name,items):
    bpy.ops.object.select_all(action='DESELECT')
    for ob in items:ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),use_selection=True,export_format='GLB',
      export_apply=True,export_animations=False,export_yup=True,export_image_format='AUTO')
O=bpy.data.objects
base=O['ROYALE   R66']
pan=O['Arm | swing Z']
tilt=O['Arm | stylus lift']
spin=O['Platter | turn Z']
disc=O['LP | lift along Z']
# Combine parts rigidly attached to each pivot, retaining the moving hierarchy.
batches=[('Chassis',base,[]),('Platter',spin,[]),('Tonearm',pan,[]),('Pickup',tilt,[])]
for ob in base.children_recursive:
    if ob.type!='MESH' or ob.parent==disc:continue
    if ob.name.startswith('Latch'):continue
    if ob.name.startswith('Arm rest'):ob.location.x+=.0196
    owner=next((group for group in batches if group[1]==ob.parent),batches[0])
    owner[2].append(ob)
bpy.context.view_layer.update()
out=[]
for name,anchor,items in batches:
    origin=anchor.matrix_world.translation.copy()
    bpy.ops.object.select_all(action='DESELECT')
    for o in items:o.select_set(True)
    bpy.context.view_layer.objects.active=items[0]
    bpy.ops.object.convert(target='MESH')
    # The type and cylinders add their own blank UVMap. Keep the veneer and badge
    # artwork on UV0 when Blender merges all of the plinth's meshes.
    for part in bpy.context.selected_objects:
        for layer in list(part.data.uv_layers):
            if layer.name!='Surface':part.data.uv_layers.remove(layer)
    bpy.ops.object.join()
    joined=bpy.context.object
    joined.name=name
    joined.data.name=name
    joined.data.transform(Matrix.Translation(-origin)@joined.matrix_world)
    joined.parent=None
    joined.matrix_world=Matrix.Translation(origin)
    out.append(joined)
out[3].parent=out[2]
out[3].location=(0,0,0)
bpy.context.view_layer.update()
export('royale_r66',out)

bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.name='Royale Records'
sc.unit_settings.system='METRIC'
sc.unit_settings.length_unit='MILLIMETERS'
def material(name,color,rough=.44,texture=None,metal=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    b=m.node_tree.nodes.get('Principled BSDF')
    m.diffuse_color=(*color,1)
    b.inputs['Base Color'].default_value=m.diffuse_color
    b.inputs['Metallic'].default_value=metal
    b.inputs['Roughness'].default_value=rough
    if texture:
        t=m.node_tree.nodes.new('ShaderNodeTexImage')
        t.location=(-460,270)
        t.image=bpy.data.images.load(str(D/'maps'/(texture+'.png')))
        t.image.pack()
        m.node_tree.links.new(t.outputs[0],b.inputs['Base Color'])
    return m
def mesh(name,V,F,slots,indices,UV):
    m=bpy.data.meshes.new(name)
    m.from_pydata([Vector(p)*.001 for p in V],[],F)
    for s in slots:m.materials.append(s)
    m.polygons.foreach_set('material_index',indices)
    tex=m.uv_layers.new(name='UVMap')
    tex.data.foreach_set('uv',[a for pair in UV for a in pair])
    m.update()
    ob=bpy.data.objects.new(name,m)
    group.objects.link(ob)
    return ob
def pressing(i,bands):
    # The revolved section includes the ridge, lead-in, separate track bands,
    # runout, paper recess and a 7.4 mm spindle hole. All pairs are concentric.
    V=[];F=[];UV=[];idx=[]
    seg=160
    profile=[(3.7,-1),(52,-1),(148,-1),(149.5,-1),(150,-.58),(150,.58),
             (149.5,1.05),(148.2,1.05),(147,.93)]
    mids=[3,0,1,1,1,1,1,0]
    for a in bands:
        profile.extend([(a+.6,.93),(a,.89),(a-.6,.93)])
        mids.extend([0,2,2])
    profile.extend([(58,.93),(57,.87),(53,.87),(52,1.08),(3.7,1.08)])
    mids.extend([0,2,2,1,3,1])
    for r,z in profile:
        V.extend([(r*cos(tau*j/seg),r*sin(tau*j/seg),z) for j in range(seg)])
    for n,id in enumerate(mids):
        k=n*seg
        l=(n+1)%len(profile)*seg
        for j in range(seg):
            j2=(j+1)%seg
            face=(k+j,k+j2,l+j2,l+j)
            F.append(face);idx.append(id)
            for p in face:
                x,y,z=V[p]
                UV.append((.5+x/104,.5+y/104) if id==3 else (math.hypot(x,y)/150,1 if j==seg-1 and p%seg==0 else (p%seg)/seg))
    vinyl=material('Grooved vinyl '+str(i+1),(.01,.01,.012),.325,'Carbon grooves',.14)
    edge=material('Edge '+str(i+1),[(.008,.036,.042),(.077,.018,.006),(.056,.009,.038)][i],.22,metal=.24)
    paper=material('Royale '+str(i+1),(.2,.18,.16),.57,'label_'+str(i))
    return mesh('Vinyl',V,F,[vinyl,edge,dead,paper],idx,UV)
def jacket(i):
    # Front and back stock, satin printed faces, bound spine, open left edge.
    V=[];F=[];uv=[];idx=[]
    def leaf(x,y,z,w,h,t,ink):
        start=len(V)
        V.extend([(x+sx*w/2,y+sy*t/2,z+sz*h/2) for sy in [-1,1] for sx,sz in [(-1,-1),(1,-1),(1,1),(-1,1)]])
        faces=[(0,1,2,3),(5,4,7,6),(4,5,1,0),(1,5,6,2),(2,6,7,3),(3,7,4,0)]
        for j,q in enumerate(faces):
            F.append(tuple(start+p for p in q))
            idx.append(0 if j==ink else 1)
            uv.extend([(0,0),(1,0),(1,1),(0,1)])
    leaf(0,-3,0,318,318,1.4,0)
    leaf(0,3,0,318,318,1.4,1)
    leaf(157.5,0,0,3,318,4.6,-1)
    for z in [-157.5,157.5]:leaf(0,0,z,318,3,4.6,-1)
    cover=material('Sleeve '+str(i+1),(.4,.3,.2),.62,'jacket_'+str(i))
    ob=mesh('Sleeve',V,F,[cover,stock],idx,uv)
    b=ob.modifiers.new('Fold','BEVEL');b.width=.00034;b.segments=2
    return ob
dead=material('Runout',(.027,.023,.032),.19,metal=.32)
stock=material('Heavy stock',(.119,.066,.038),.71)
for i,(title,bands) in enumerate([('After the Last Hand',[129,108,87,69]),('Ipanema Terrace',[125,99,76]),('The Velvet Strut',[132,118,102,86,70])]):
    group=bpy.data.collections.new(title)
    sc.collection.children.link(group)
    lp=pressing(i,bands);sleeve=jacket(i)
    lp.name='LP_'+str(i);sleeve.name='Cover_'+str(i)
    export('lp_'+str(i),[lp])
    export('sleeve_'+str(i),[sleeve])
    lp.location=((i-1)*.35,-.18,0)
    sleeve.location=((i-1)*.35,.18,0)
    sleeve.rotation_euler.x=-math.pi/2
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active
            sp.clip_start=.001
            sp.overlay.show_overlays=False
            sp.shading.type='MATERIAL'
            r=sp.region_3d
            r.view_perspective='ORTHO'
            r.view_rotation=(1,0,0,0)
            r.view_location=(0,0,0)
            r.view_distance=.96
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Records.blend'),compress=True)
