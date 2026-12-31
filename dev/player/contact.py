"""Measure reach and detect self-intersections in the exported skin during a grip."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import clear, bpy, ART, curl
from mathutils.bvhtree import BVHTree

clear()
bpy.ops.import_scene.gltf(filepath=str(ART/"royale_player.glb"))
rig=next(o for o in bpy.context.scene.objects if o.type=="ARMATURE")
for side in ["Left","Right"]:
    hand=bpy.data.objects[side+"Hand"]
    for sample in range(41):
        step=sample/40
        curl(rig,side,[v*step for v in (2.12,2.49,2.68,2.83,1.04)])
        obj=hand.evaluated_get(bpy.context.evaluated_depsgraph_get())
        mesh=obj.data
        v=[p.co for p in mesh.vertices]
        faces=[tuple(f.vertices) for f in mesh.polygons if f.material_index==0]
        tree=BVHTree.FromPolygons(v,faces,all_triangles=True)
        hits=[(a,b) for a,b in tree.overlap(tree) if a<b and not set(faces[a]).intersection(faces[b])]
        def joint(i):
            vg=max(mesh.vertices[faces[i][0]].groups,key=lambda g:g.weight)
            return hand.vertex_groups[vg.group].name[len(side):]
        assert not hits, (side,step,len(hits),set((joint(a),joint(b)) for a,b in hits))
        if step==0:
            wrist=rig.pose.bones[side+"Wrist"].head
            reach=max((pt-wrist).length for pt in v)
            print(side,"reach (mm)",round(reach*1000,1))
            assert .18<reach<.20
    print(side,"passed 41 poses without hand skin intersections")
