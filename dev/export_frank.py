"""Build the foyer LOD from Frank.blend, retaining a movable head."""
import bpy
from pathlib import Path
from mathutils import Vector
ctx=bpy.context
rig=next(o for o in ctx.scene.objects if o.type=='ARMATURE')
parts={'Host':[], 'Optics':[]}
for obj in ctx.scene.objects:
    if obj.type!='MESH' or not obj.parent: continue
    parts['Optics' if 'Head' in obj.vertex_groups else 'Host'].append(obj)
    for m in list(obj.modifiers):
        if m.type=='ARMATURE' and 'Head' not in obj.vertex_groups:
            obj.modifiers.remove(m)
        elif m.type=='SUBSURF': m.levels=min(m.levels,1)
        elif m.type=='BEVEL': m.segments=1
for mat in bpy.data.materials:
    if mat.node_tree:
        bs=mat.node_tree.nodes.get('Principled BSDF')
        if bs:
            for link in list(bs.inputs['Normal'].links):mat.node_tree.links.remove(link)
bpy.ops.object.select_all(action='DESELECT')
results=[]
for key,objs in parts.items():
    for o in objs:o.select_set(True)
    ctx.view_layer.objects.active=objs[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    o=ctx.object
    bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
    o.name=key
    if key=='Optics':
        ctx.scene.cursor.location=(0,0,1.77)
        bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    md=o.modifiers.new('Game mesh','DECIMATE')
    md.ratio=.13 if key=='Optics' else .085
    bpy.ops.object.modifier_apply(modifier=md.name)
    o.data.validate(clean_customdata=True)
    o.data.calc_loop_triangles()
    print(key,len(o.data.loop_triangles),o.dimensions)
    if key=='Host':
        o.parent=rig
        o.modifiers.new('Gesture rig','ARMATURE').object=rig
    results.append(o)
    o.select_set(False)
for o in results:o.select_set(True)
rig.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[1]/'art/frank.glb'),use_selection=True,export_animations=False,export_yup=True,export_cameras=False,export_lights=False)

