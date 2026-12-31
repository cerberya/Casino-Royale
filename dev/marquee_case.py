"""Blender, factory scene. Backlit cinema case with cast starbursts, fluted
stiles, stepped crown, inset lamps and enamel hardware. Front is -Y."""
import bpy
from math import pi,cos,sin
from pathlib import Path
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.unit_settings.system='METRIC'
def material(name,hexcolor,metal=.55,rough=.28,watts=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    color=tuple((k/255)**2.2 for k in bytes.fromhex(hexcolor))+(1,)
    m.diffuse_color=color
    bs=m.node_tree.nodes.get("Principled BSDF")
    for key,val in [('Base Color',color),('Roughness',rough),('Metallic',metal),('Emission Color',color),('Emission Strength',watts)]:
        bs.inputs[key].default_value=val
    return m
gilt=material('Brushed gilt','edb866',.67,.23,.12)
antique=material('Antique bronze','916034',.69,.32)
obsidian=material('Oxidised bronze','212021',.42,.22)
enamel=material('Lacquer • midnight petrol','0c373d',.28,.18)
lamp=material('Opal glass','ffda89',.06,.26,3.8)
neon=material('Ivory diffuser','fff1bd',0,.28,2.14)
def assign(m,b):
    ob=bpy.context.object
    ob.data.materials.append(m)
    if b:
        mod=ob.modifiers.new("Rolled edge",'BEVEL')
        mod.width=b
        mod.segments=3
        mod.harden_normals=True
        ob.modifiers.new("Weighted normals",'WEIGHTED_NORMAL')
    return ob
def slab(x,z,w,h,front,depth,m,b=.008,rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,depth/2-front,z))
    o=bpy.context.object
    o.dimensions=(w,depth,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.rotation_euler.y=rot
    return assign(m,min(b,.46*min(w,h,depth)))
def stud(x,z,r,front,m,n=16):
    bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=.027,location=(x,-front,z),rotation=(pi/2,0,0))
    assign(m,.004)
def bead(x,z,r,front,m):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=6,radius=r,location=(x,-front,z))
    assign(m,0)
    for p in bpy.context.object.data.polygons:p.use_smooth=True
slab(0,0,2.12,2.987,.064,.164,obsidian,.036)
slab(0,0,2.067,2.928,.088,.052,antique,.021)
slab(0,0,1.959,2.841,.11,.043,enamel)
slab(0,0,1.816,2.686,.12,.029,neon)
for s in (-1,1):
    for x,w,f,m in [(1.032,.046,.133,gilt),(.99,.062,.113,obsidian),(.952,.016,.139,gilt),(.929,.016,.124,antique),(.91,.014,.144,gilt)]:
        slab(x*s,0,w,2.78,f,.072,m)
    for z,h,f,m in [(1.464,.045,.154,gilt),(1.415,.071,.128,enamel),(1.369,.017,.156,gilt),(1.348,.013,.131,antique)]:
        slab(0,s*z,2.09,h,f,.073,m)
    for i in range(-9,10):
        z=.134*i
        stud(s*.99,z,.033,.124,antique)
        bead(s*.99,z,.022,.148,lamp)
    for j in range(-6,7):
        x=j*.124
        stud(x,1.411*s,.026,.136,antique)
        bead(x,1.411*s,.018,.155,lamp)
    for sign in (-1,1):
        x,z=.987*s,1.403*sign
        slab(x,z,.188,.182,.176,.08,gilt,.017)
        slab(x,z,.157,.151,.184,.044,enamel)
        for k in range(4):
            slab(x,z,.016,.137 if k%2==0 else .104,.197,.019,gilt,.004,pi*k/4)
        stud(x,z,.025,.205,lamp,12)
    for i in range(3):
        slab(0,s*(1.512+i*.028),1.7-.373*i,.035,.114-i*.016,.159,gilt if i!=1 else enamel)
    for j in range(-5,6):
        h=.114-.012*abs(j)
        slab(j*.047,s*(1.476+.42*h),.034,h,.184,.046,gilt,.006,.12*j*s)
    stud(0,1.467*s,.049,.205,antique)
    bead(0,1.467*s,.028,.222,lamp)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.convert(target='MESH')
bpy.ops.object.join()
o=bpy.context.object
bpy.ops.object.transform_apply(rotation=True,scale=True,location=True)
o.name='Royale • Illuminated poster case'
bpy.ops.export_scene.gltf(filepath=str(root/'art/cinema/marquee_case.glb'),export_format='GLB',export_animations=False)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'dev/MarqueeCase.blend'))
