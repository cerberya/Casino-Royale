"""Blender --background --factory-startup --python dev/projection_assets.py
Modular 35 mm lamphouse, stitched belt, rotating feed and take-up, archive tin.
Blender +Y is the projection axis. Tin lid faces -Y.
"""
import bpy as b
from math import pi, tau, sin, cos
from mathutils import Vector
from pathlib import Path

root=Path(__file__).resolve().parents[1]
b.ops.wm.read_factory_settings(use_empty=True)
scene=b.context.scene
scene.unit_settings.system='METRIC'
def metal(name,rgb,m=.6,r=.29):
    ma=b.data.materials.new(name)
    ma.use_nodes=True
    bs=ma.node_tree.nodes.get("Principled BSDF")
    color=tuple((k/255)**2.2 for k in bytes.fromhex(rgb))+(1,)
    ma.diffuse_color=color
    for key,v in [('Base Color',color),('Metallic',m),('Roughness',r)]:
        bs.inputs[key].default_value=v
    return ma
enamel=metal('Petrol enamel','295056',.38,.22)
ink=metal('Bakelite','16191d',.14,.32)
brass=metal('Turned brass','eeb363',.65,.23)
satin=metal('Anodised aluminium','bec3bd',.64,.37)
copper=metal('Oxidised copper','a0633b')
glass=metal('Coated optic','428fa3',.33,.1)
wine=metal('Safety red','bc3425',.2)
cream=metal('Ivory','ffdf98',.1)
parts=[]
def finish(m,bevel=0):
    o=b.context.object
    o.data.materials.append(m)
    if bevel:
        mod=o.modifiers.new("Machined edge",'BEVEL')
        mod.width=bevel
        mod.segments=3
        mod.harden_normals=True
        o.modifiers.new("Normals",'WEIGHTED_NORMAL')
    parts.append(o)
    return o
def box(p,d,m,bevel=.005,rot=0):
    b.ops.mesh.primitive_cube_add(size=1,location=p)
    o=b.context.object
    o.dimensions=d
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.rotation_euler.x=rot
    return finish(m,min(bevel,min(d)*.44))
def cyl(p,r,h,m,axis='x',bevel=.0015,n=40):
    b.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=h,location=p,rotation={'x':(0,pi/2,0),'y':(pi/2,0,0),'z':(0,0,0)}[axis])
    return finish(m,bevel)
def hoop(p,r,w,m,axis='x'):
    b.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=72,minor_segments=8,location=p,rotation=(0,pi/2,0) if axis=='x' else (pi/2,0,0))
    for f in b.context.object.data.polygons:f.use_smooth=True
    return finish(m)
def strap(a,c,w,m,th=.012):
    a,c=Vector(a),Vector(c)
    obj=box((a+c)/2,(w,th,(a-c).length),m,.002)
    obj.rotation_euler=(c-a).to_track_quat('Z','X').to_euler()
def join(name,p):
    b.ops.object.select_all(action='DESELECT')
    for ob in parts:ob.select_set(True)
    b.context.view_layer.objects.active=parts[0]
    b.ops.object.convert(target='MESH')
    b.ops.object.join()
    obj=b.context.object
    scene.cursor.location=p
    b.ops.object.origin_set(type='ORIGIN_CURSOR')
    b.ops.object.transform_apply(location=False,rotation=True,scale=True)
    obj.name=name
    obj.data.name=name
    parts.clear()
    return obj
def output(name,objects):
    b.ops.object.select_all(action='DESELECT')
    for ob in objects:ob.select_set(True)
    b.ops.export_scene.gltf(filepath=str(root/'art'/'cinema'/(name+'.glb')),use_selection=True,export_format='GLB',export_yup=True,export_cameras=False,export_animations=False)
for z,w,l,h,m in [(.03,.47,.84,.06,ink),(.07,.45,.81,.024,brass),(.109,.43,.79,.065,enamel),(.17,.27,.52,.09,ink),(.22,.31,.59,.027,copper)]:
    box((0,0,z),(w,l,h),m,.027)
box((0,-.13,.44),(.36,.6,.45),enamel,.056)
box((0,.226,.46),(.304,.243,.48),ink,.035)
box((0,.232,.46),(.319,.204,.442),enamel,.026)
box((0,-.15,.668),(.29,.408,.034),brass,.01)
for s in (-1,1):
    box((s*.18,-.13,.45),(.017,.505,.34),brass)
    box((s*.19,-.13,.45),(.017,.489,.32),ink)
    for i in range(11):
        box((s*.204,-.314+i*.037,.46),(.022,.016,.23),enamel,.007,.15)
    for y in (-.354,.094):
        for z in (.32,.58):cyl((s*.205,y,z),.009,.017,satin,n=12)
    for y,z,r in [(.14,.59,.046),(.24,.39,.068),(.20,.24,.035)]:
        cyl((s*.18,y,z),r,.093,brass)
        cyl((s*.231,y,z),r*.8,.022,ink)
        cyl((s*.245,y,z),r*.35,.01,satin)
    for y in [-.34,.34]:
        strap((-.082*s,0,.56),(-.082*s,y,.99),.029,enamel,.063)
for j in range(7):
    box((0,-.439,.328+j*.04),(.243,.023,.018),ink)
box((0,-.449,.58),(.218,.018,.063),brass)
for i in range(3):cyl(((i-1)*.061,-.462,.58),.016,.021,[wine,cream,glass][i],'y')
for y,r,l,m in [(.37,.153,.065,brass),(.465,.117,.144,ink),(.55,.123,.043,copper),(.65,.103,.183,enamel),(.74,.137,.068,brass),(.78,.115,.031,ink),(.797,.098,.01,glass)]:
    cyl((0,y,.46),r,l,m,'y',.005,64)
for i in range(6):hoop((0,.414+i*.021,.46),.116,.004,satin,'y')
hoop((0,.801,.46),.09,.006,brass,'y')
for j in [-1,1]:
    for k in [-1,1]:
        cyl((.139*j,.37,.46+.171*k),.015,.042,brass,'y',n=12)
for y,z in [(-.31,.99),(.34,.99)]:cyl((0,y,z),.031,.24,satin)
path=[(-.31,.81),(-.094,.77),(.085,.748),(.136,.595),(.209,.541),(.312,.573),(.387,.746),(.34,.85)]
for a,d in zip(path,path[1:]):strap((.195,*a),(.195,*d),.027,ink,.005)
for y,z in path[1:-1]:
    cyl((.099,y,z),.018,.205,satin)
    cyl((.195,y,z),.03,.037,copper)
    cyl((.22,y,z),.017,.016,brass)
body=join('Royale 35 • Arc lamp',(0,0,0))
objects=[body]
for name,y,r in [('Takeup',-.31,.19),('Feed',.34,.141)]:
    z=.99
    cyl((0,y,z),r,.066,ink,n=72)
    for s in [-1,1]:
        x=.044*s
        for rad,width,m in [(.298,.013,brass),(.276,.012,enamel),(.259,.006,brass),(.09,.011,brass)]:
            hoop((x,y,z),rad,width,m)
        for i in range(8):
            a=tau*i/8
            box((x,y-.159*sin(a),z+.159*cos(a)),(.014,.044,.225),enamel,.006,a)
            cyl((x+s*.009,y-.241*sin(a),z+.241*cos(a)),.008,.008,brass,n=12)
        cyl((x,y,z),.083,.022,enamel)
        cyl((x+.016*s,y,z),.055,.029,brass)
        cyl((x+.039*s,y,z),.031,.033,ink,n=8)
        cyl((x+.06*s,y,z),.013,.032,satin,n=12)
    objects.append(join(name,(0,y,z)))
output("arc35",objects)
for y,r,h,m in [(.022,.294,.077,satin),(.052,.302,.014,brass),(-.008,.3,.01,ink),(-.029,.303,.036,enamel),(-.045,.3,.011,satin),(-.052,.248,.006,enamel),(-.056,.198,.006,cream)]:
    cyl((0,y,0),r,h,m,'y',.004,80)
for y,r,w,m in [(-.047,.293,.008,brass),(-.052,.271,.005,satin),(-.053,.249,.005,brass),(-.055,.21,.005,copper),(-.058,.186,.002,wine),(.052,.3,.005,satin)]:
    hoop((0,y,0),r,w,m,'y')
for j in range(12):
    a=tau*j/12
    cyl((.229*sin(a),-.056,.229*cos(a)),.007,.008,brass,'y',n=12)
for s in [-1,1]:
    box((s*.297,0,0),(.02,.092,.072),brass)
    box((s*.309,.004,0),(.009,.056,.046),copper)
tin=join('Royale • 35 mm transport can',(0,0,0))
output("archive_tin",[tin])
tin.location=(.65,0,.31)
b.ops.wm.save_as_mainfile(filepath=str(root/'dev'/'ProjectionRoom.blend'))
