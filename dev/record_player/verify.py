"""Run with Blender --background --factory-startup --python-exit-code 1 --python verify.py."""
import bpy,json,struct
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
def report(collection):
    obs=[o for o in collection if o.type=='MESH']
    vs=[o.matrix_world @ v.co for o in obs for v in o.data.vertices]
    size=[round(1000*(max(v[i] for v in vs)-min(v[i] for v in vs)),2) for i in range(3)]
    return len(obs),size
def maps():
    files=[i for i in bpy.data.images if i.source=='FILE']
    assert all(i.packed_file and min(i.size)>0 for i in files)
    return len(files)
for name in ['Blender','Tripo']:
    path=D/(name+'.glb')
    with path.open('rb') as f:
        header,version,length,size,code=struct.unpack('<4sIII4s',f.read(20))
        assert header==b'glTF' and version==2 and path.stat().st_size==length
        g=json.loads(f.read(size))
    assert all('bufferView' in i for i in g['images'])
    assert all('uri' not in b for b in g['buffers'])
    n=sum(g['accessors'][p['indices']]['count']//3 for m in g['meshes'] for p in m['primitives'])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path),import_pack_images=True)
    bpy.context.view_layer.update()
    count,dims=report(bpy.context.scene.objects)
    assert len(g['meshes'])==count and maps()==len(g['images'])
    assert abs(dims[0]-(458 if name=='Blender' else 1000))<.01
    print('PASS',name,n,'triangles',count,'meshes',maps(),'maps',dims,'mm native')
for name in ['Blender','Compare']:
    bpy.ops.wm.open_mainfile(filepath=str(D/(name+'.blend')),load_ui=False)
    bpy.context.view_layer.update()
    scene=bpy.context.scene
    assert scene.camera
    assert maps()==(7 if name=='Blender' else 10)
    roots=[o for o in scene.objects if o.type=='EMPTY' and o.parent is None]
    assert len(roots)==(1 if name=='Blender' else 2)
    for o in roots:o.rotation_euler.z=0
    bpy.context.view_layer.update()
    for root in roots:
        count,dims=report(root.children_recursive)
        print('PASS',name,root.name,count,dims,'mm',maps(),'packed textures in scene')
        assert abs(dims[0]-458)<.02
    assert not bpy.utils.blend_paths(absolute=True,packed=False)
    assert bpy.data.objects['LP | lift along Z'].parent.name=='Platter | turn Z'
    assert bpy.data.objects['Arm | stylus lift'].parent.name=='Arm | swing Z'
