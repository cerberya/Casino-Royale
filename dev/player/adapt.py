"""Rebuild the rigged Godot player starting with the original Tripo Studio export."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from source import source, coordinates
from studio import ART, DEV, paint, export, clear, bpy, Vector, stage, render, curl
from tailor import attach_hands, skeleton, ramp, blend, trunk
from fit import relax
import bmesh
import numpy as np

SHOULDER=(.169,.044,1.473)
ELBOW=(.467,.078,1.484)
WRIST=(.729,.067,1.492)
HIP=(.093,0.,.963)
KNEE=(.136,.036,.518)
ANKLE=(.183,.067,.096)
HEAD=(0,-.018,1.588)
CROWN=(0,-.012,1.835)
HAIR=(0,-.012,1.759)
CHIN=(0,-.099,1.615)


def fit_body(obj):
    mesh=obj.data
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    if len(mesh.polygons)>49500:
        mod=obj.modifiers.new("Game mesh","DECIMATE")
        mod.ratio=49500/len(mesh.polygons)
        bpy.ops.object.modifier_apply(modifier=mod.name)
    mesh=obj.data
    # Keep the skull and jaw proportions intact at approximately 7.2 heads high.
    for vert in mesh.vertices:
        p=vert.co
        t=ramp(p.z,1.488,1.552)*(1-ramp(abs(p.x),.102,.158))
        p.x*=1.-.13*t
        p.y=(p.y+.016)*(1.-.13*t)-.016
        p.z=(1.-t)*p.z*1.026+t*(1.835-(1.835-p.z)*.87)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    for s in [-1,1]:
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
            dist=.000001,plane_co=(s*(WRIST[0]-.025),0.,0.),plane_no=(s,0,0),clear_outer=True)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    print("Reduced body",len(obj.data.polygons))


def weights(p):
    x,y,z=p
    side="Left" if x>0 else "Right"
    x=abs(x)
    if z<1.08:
        if z>.65:
            return blend(side+"Thigh","Hips",ramp(z,HIP[2]-.13,HIP[2]+.05))
        if z<.25:
            return blend(side+"Foot",side+"Shin",ramp(z,.064,.165))
        return blend(side+"Shin",side+"Thigh",ramp(z,KNEE[2]-.072,KNEE[2]+.073))
    if x<.085 and z>SHOULDER[2]:
        if z<HEAD[2]-.024:
            return blend("Chest","Neck",ramp(z,SHOULDER[2]+.035,HEAD[2]-.024))
        return blend("Neck","Head",ramp(z,HEAD[2]-.024,HEAD[2]+.022))
    # Rotate the shoulder cap more than the armpit. Blend support through the collar.
    u=ramp(z,SHOULDER[2]-.145,SHOULDER[2]+.055)
    cut=SHOULDER[0]+.041-.095*u
    if x<cut-.028 or z<SHOULDER[2]-.19:
        return trunk(p)
    if x<cut+.095:
        t=ramp(x,cut-.028,cut+.095)
        collar=.27*4*t*(1-t)
        neck=ramp(z,1.508,1.564)*(1-ramp(x,.085,.135))
        chest=(1-t)*(1-collar)
        return {"Chest":chest*(1-neck),"Neck":chest*neck,side+"Shoulder":collar,side+"UpperArm":t*(1-collar)}
    return blend(side+"UpperArm",side+"Forearm",ramp(x,ELBOW[0]-.075,ELBOW[0]+.075))


def finish_sleeves(mesh):
    # The new cuffs sit over a tapered end to the original sleeves.
    bm=bmesh.new()
    bm.from_mesh(mesh)
    for s in (-1,1):
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
            dist=.000001,plane_co=(s*(WRIST[0]-.053),0.,0.),plane_no=(s,0,0),clear_outer=True)
    bm.to_mesh(mesh)
    bm.free()
    for v in mesh.vertices:
        x,y,z=v.co
        end=ramp(abs(x),.632,.676)
        if not end:
            continue
        v.co.y=y+end*(.068+(y-.069)*.9-y)
        v.co.z=z+end*(1.49+(z-1.49)*.79-z)
    mesh.update()


def tag_materials(mesh):
    # Read the atlas at triangle centres to follow the open collar and waistband.
    atlas=next(i for i in bpy.data.images if "basecolor" in i.name)
    pixels=np.empty(atlas.size[0]*atlas.size[1]*4,dtype=np.float32)
    atlas.pixels.foreach_get(pixels)
    pixels=pixels.reshape(atlas.size[1],atlas.size[0],4)
    uv=mesh.uv_layers.active.data
    for f in mesh.polygons:
        x,y,z=f.center
        f.use_smooth=True
        if z>1.602:
            f.material_index=1
        elif z<.102:
            f.material_index=3
        elif z<1.068:
            f.material_index=2
        else:
            f.material_index=0
        if (z>1.445 and z<=1.602 and abs(x)<.118) or 1.068<=z<=1.137:
            u,v=np.mean([uv[i].uv[:] for i in f.loop_indices],axis=0)%1.
            r,g,b=pixels[int(v*atlas.size[1]),int(u*atlas.size[0]),:3]
            if z>1.445:
                f.material_index=int(r>g*1.24 and r>b*1.4)
            else:
                f.material_index=2 if max(r,g,b)<.42 else 0
    # Remove isolated slivers where a triangle straddles the colour boundary.
    bm=bmesh.new()
    bm.from_mesh(mesh)
    for _ in range(3):
        for f in bm.faces:
            adj=[q.material_index for e in f.edges for q in e.link_faces if q!=f]
            if len(adj)==3 and adj[0]==adj[1]==adj[2]:
                f.material_index=adj[0]
    bm.to_mesh(mesh)
    bm.free()


def layers(obj):
    mesh=obj.data
    finish_sleeves(mesh)
    from anatomy import proportions
    proportions(mesh)
    for vert in mesh.vertices:
        for name,w in weights(vert.co).items():
            if w>0:
                group=obj.vertex_groups.get(name) or obj.vertex_groups.new(name=name)
                group.add([vert.index],w,"REPLACE")
    material=mesh.materials[0]
    parts=["Shirt","Face","Trousers","Shoes"]
    for name in parts[1:]:
        mesh.materials.append(material)
    tag_materials(mesh)
    # Match skin weights at both sides of each boundary.
    output=[]
    for i,name in enumerate(parts):
        clone=obj.copy()
        clone.data=mesh.copy()
        bpy.context.collection.objects.link(clone)
        clone.name=name
        clone.data.name=name
        bm=bmesh.new()
        bm.from_mesh(clone.data)
        bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.material_index!=i],context="FACES")
        for f in bm.faces:
            f.material_index=0
        bm.to_mesh(clone.data)
        bm.free()
        clone.data.materials.clear()
        clone.data.materials.append(material)
        if name=="Shirt":
            # Fold the cut edge of the old collar inside the new neck. The
            # front points stay in place for the open shirt and neckwear.
            for v in clone.data.vertices:
                p=v.co
                if p.z<1.543 or abs(p.x)>.102: continue
                back=ramp(p.y,-.068,-.008)
                u=ramp(p.z,1.547,1.589)*back
                p.x*=1.-.36*u
                p.y=.01+(p.y-.01)*(1.-.42*u)
                p.z-=max(0,p.z-1.552)*.68*back
            clone.data.update()
        output.append(clone)
    bpy.data.objects.remove(obj,do_unlink=True)
    return output


def build():
    cache=DEV/"reduced.blend"
    if "--cached" in sys.argv and cache.exists():
        bpy.ops.wm.open_mainfile(filepath=str(cache))
        obj=bpy.data.objects["FittedBody"]
    else:
        obj=source()
        fit_body(obj)
        obj.name="FittedBody"
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(cache))
    from anatomy import sculpt, zones, neckline, coat, wrist_lining
    from portrait import face, shade_eyes
    shirt,old,legs,shoes=layers(obj)
    rig=skeleton(SHOULDER,ELBOW,WRIST,HIP,KNEE,ANKLE,HEAD,CROWN,HAIR,CHIN)
    skin=paint("Skin",(.447,.183,.088),.61)
    nail=paint("Nails",(.557,.252,.166),.39)
    insert=neckline(old,skin,weights)
    head=face(skin)
    body,shorts=sculpt(skin,weights)
    left,right,cuffs=attach_hands(rig,skin,nail)
    regions=zones(body)
    base=regions+[shorts,head,left,right]
    outer=coat(shirt,rig)
    clothes=[shirt,legs,shoes,cuffs,wrist_lining(rig,skin),outer]+insert
    actor=rig.bind(base+clothes)
    export(actor,ART/"royale_player.glb",base,vertex_color="ACTIVE")
    export(actor,ART/"royale_clothes.glb",clothes)
    shade_eyes(head)
    bpy.context.preferences.filepaths.save_version=0
    actor.data.display_type="STICK"
    bpy.ops.object.select_all(action="DESELECT")
    for name,items in [("Base",base),("Clothing",clothes)]:
        collection=bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(collection)
        for piece in items:
            for old in list(piece.users_collection): old.objects.unlink(piece)
            collection.objects.link(piece)
    def dress(on):
        for item in clothes: item.hide_viewport=item.hide_render=not on
        for item in regions+[shorts]: item.hide_viewport=item.hide_render=on
        outer.hide_viewport=outer.hide_render=True
    dress(False)
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=str(DEV/"royale_player.blend"),compress=True)
    if "--fast" in sys.argv: return
    stage()
    render("open",(0,0,.935),(.04,-1,.025),2.14,990,960)
    render("cuff",(.797,.047,WRIST[2]),(.12,-.54,.96),.328,900,620,(0,1,0))
    curl(actor,"Right",[2.12,2.49,2.68,2.83,1.04])
    render("grip",(-.796,.046,WRIST[2]-.043),(-.48,-.3,-1),.295,900,620,(0,1,0))
    relax(actor)
    render("fit",(0,0,.935),(.27,-1,.07),2.08,590,936)
    render("head",(.0,-.008,1.665),(.31,-1,.04),.426,610,680)
    dress(True)
    render("tailored",(0,0,.935),(.27,-1,.07),2.08,590,936)

if __name__=="__main__":
    build()
