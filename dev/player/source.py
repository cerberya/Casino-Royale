"""Inspect and normalize the Tripo Studio source. The untouched GLB stays outside Godot import."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import clear, stage, render, ART, DEV, bpy, Vector, Matrix
import numpy as np
from math import pi

SOURCE = ART/"source"/"tripo_studio.glb"
HEIGHT = 1.835

def coordinates(mesh):
    pts=np.empty(3*len(mesh.vertices),dtype=np.float32)
    mesh.vertices.foreach_get("co",pts)
    return pts.reshape(-1,3)


def source():
    clear()
    bpy.ops.import_scene.gltf(filepath=str(SOURCE),merge_vertices=True)
    parts=[o for o in bpy.context.scene.objects if o.type=="MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts:
        o.select_set(True)
    obj=max(parts,key=lambda o:len(o.data.polygons))
    bpy.context.view_layer.objects.active=obj
    if len(parts)>1:
        bpy.ops.object.join()
    mat=obj.matrix_world.copy()
    obj.parent=None
    obj.matrix_world=Matrix.Identity(4)
    data=obj.data
    data.transform(mat)
    p=coordinates(data)
    print('Native bounds',p.min(0),p.max(0),'vertices / faces', len(p), len(data.polygons))
    print('Textures',[(i.name,list(i.size)) for i in bpy.data.images])
    print('Materials',[m.name for m in data.materials])
    width=np.ptp(p,axis=0)
    assert width[2]>.3*max(width)
    center=(p.min(0)+p.max(0))/2
    center[2]=p[:,2].min()
    data.transform(Matrix.Scale(HEIGHT/width[2],4) @ Matrix.Translation(Vector(-center)))
    if width[1]>width[0]:
        data.transform(Matrix.Rotation(-pi/2,4,'Z'))
    p=coordinates(data)
    foot=p[p[:,2]<.08]
    chest=p[(p[:,2]>1.1)&(p[:,2]<1.3)&(abs(p[:,0])<.2)]
    if foot[:,1].mean()>chest[:,1].mean():
        data.transform(Matrix.Rotation(pi,4,'Z'))
    p=coordinates(data)
    hips=p[(p[:,2]>.90)&(p[:,2]<1.04)]
    mid=(hips.max(0)+hips.min(0))/2
    data.transform(Matrix.Translation(Vector((-mid[0],-mid[1],0))))
    bpy.context.view_layer.update()
    return obj


def measure(obj):
    p=coordinates(obj.data)*1000
    def span(label,pts):
        if len(pts)>0:
            print(label,len(pts),np.round(pts.min(0),1),np.round(pts.max(0),1))
    span("full",p)
    for z in [50,100,130,250,500,825,930,960,990,1010,1030,1050,1090,
              1300,1430,1500,1520,1540,1560,1580,1600,1620,1640,1680,1730,1800]:
        span("Z"+str(z),p[(abs(p[:,2]-z)<6)&(abs(p[:,0])<260)])
    for s in [-1,1]:
        for x in [260,470,560,620,650,670,680,690,700,710,720,730,740,750,760,780,800,855]:
            span("X"+str(x*s),p[(abs(p[:,0]-s*x)<5)&(p[:,2]>1000)])
    for m in obj.data.materials:
        print([(n.name,n.type) for n in m.node_tree.nodes])
    stage()
    render("source",(0,0,.93),(.015,-1,.01),2.14,950,920)
    render("source_head",(0,0,1.628),(.18,-1,.04),.52,700,710)
    render("source_hand",(.757,0,1.45),(.04,-.65,1),.44,740,600,(0,1,0))


if __name__=="__main__":
    measure(source())
