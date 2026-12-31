"""Render the fitted player and both hand poses in one orthographic studio shot."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import bpy, Vector, Matrix, DEV, stage, render, curl
from fit import relax

bpy.ops.wm.open_mainfile(filepath=str(DEV/"royale_player.blend"))
rig=bpy.data.objects["Royale"]
stage()
for piece in rig.children: piece.hide_viewport=False
bpy.context.view_layer.update()
bpy.context.scene.cycles.samples=20
bpy.context.scene.view_settings.exposure=-1.12


def freeze(eye,up,origin,at,mag,pieces,side=1):
    # Transform evaluated geometry, preserving original skinning on the editable file.
    normal=Vector(eye).normalized()
    u=Vector(up).cross(normal).normalized()
    v=normal.cross(u)
    rot=Matrix([u,-normal,v]).to_4x4()
    matrix=Matrix.Translation(Vector(at)) @ rot @ Matrix.Scale(mag,4) @ Matrix.Translation(-Vector(origin))
    graph=bpy.context.evaluated_depsgraph_get()
    for name in pieces:
        base=bpy.data.objects[name]
        data=bpy.data.meshes.new_from_object(base.evaluated_get(graph),depsgraph=graph)
        if mag>2 and name in ("Cuffs","Shirt"):
            import bmesh
            bm=bmesh.new()
            bm.from_mesh(data)
            bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x*side<.48],context="VERTS")
            bm.to_mesh(data)
            bm.free()
        item=bpy.data.objects.new("Review "+name,data)
        bpy.context.collection.objects.link(item)
        item.matrix_world=matrix @ base.matrix_world


freeze((0,-.36,1),(0,1,0),(-.792,.053,1.49),(.761,0,1.415),6.52,["Shirt","Cuffs","RightHand"],-1)
curl(rig,"Left",[1.92,2.26,2.55,2.72,1.])
freeze((.45,-.48,-1),(0,1,0),(.801,.055,1.449),(.748,0,.395),6.74,["Shirt","Cuffs","LeftHand"])
relax(rig)
core=["Face","RightHand","LeftHand"]
freeze((.28,-1,.024),(0,0,1),(0,0,.922),(-1.35,0,.928),1.02,core+["Body","Legs","Feet","Shorts"])
freeze((-.32,-1,.041),(0,0,1),(0,0,.922),(-.631,0,.928),1.02,core+["Neckline","CollarInsert","Shirt","Cuffs","Trousers","Shoes"])
for obj in rig.children:
    obj.hide_render=True
bpy.context.scene.world.node_tree.nodes.get("Background").inputs["Color"].default_value=(.046,.074,.11,1)
render("royale",(.0,0,.925),(0,-1,0),3.51,1616,970)
