"""Blender factory scene • curved, piped auditorium upholstery."""
import bpy
from math import cos,sin,pi
from pathlib import Path
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
def cloth(name,hexcolor,energy):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    color=tuple((k/255)**2.2 for k in bytes.fromhex(hexcolor))+(1,)
    m.diffuse_color=color
    bs=m.node_tree.nodes.get("Principled BSDF")
    for key,val in [('Base Color',color),('Roughness',.76),('Emission Color',color),('Emission Strength',energy)]:
        bs.inputs[key].default_value=val
    return m
plush=cloth("Ruby velvet","981934",.094)
pipe=cloth("Claret piping","cf3348",.18)
shell=cloth("Oxblood","5a0b21",.074)
def upholstery(name,p,w,h,depth,r,mat,tilt=0):
    # Sixteen-segment curved corners and a padded roll on both faces.
    mesh=bpy.data.meshes.new(name)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.location=p
    obj.rotation_euler.x=-tilt
    verts=[]
    faces=[]
    cross=[(-.5,.038),(-.44,.012),(-.29,.002),(.18,0),(.42,.012),(.5,.038)]
    n=28
    for factor,inset in cross:
        for i in range(4):
            a=i*pi/2
            x=(1 if i in (0,3) else -1)*(w/2-r)
            z=(1 if i<2 else -1)*(h/2-r)
            for k in range(7):
                t=a+k*pi/12
                xx=x+cos(t)*(r-inset)
                zz=z+sin(t)*(r-inset)
                verts.append((xx,depth*factor,zz))
    for j in range(len(cross)-1):
        for k in range(n):
            a,b=j*n+k,j*n+(k+1)%n
            faces.append((a,a+n,b+n,b))
    faces.extend([tuple(range(n)),tuple(reversed(range(len(verts)-n,len(verts))))])
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(mat)
    for f in mesh.polygons:f.use_smooth=len(f.vertices)==4
    return obj
back=upholstery("Carved outer shell",(0,-.307,.968),.862,1.004,.179,.148,shell,.106)
upholstery("Deep button pad",(0,-.238,1.003),.843,.933,.214,.157,plush,.106)
upholstery("Piped back panel",(0,-.381,.979),.823,.953,.071,.148,pipe,.106)
upholstery("Velvet inset",(0,-.389,.979),.793,.919,.071,.131,plush,.106)
upholstery("Seat",(0,.071,.544),.815,.71,.195,.136,plush,pi/2)
for side in [-1,1]:
    upholstery("Armrest",(side*.448,-.01,.766),.114,.749,.103,.053,shell,pi/2)
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active=back
bpy.ops.object.join()
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
bpy.context.object.name="Dress circle"
bpy.ops.export_scene.gltf(filepath=str(root/'art/cinema/velvet.glb'),export_format='GLB',export_animations=False)
