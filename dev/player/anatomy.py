"""Build the stylized player's continuous skinned body and separate fitted shorts."""
import bpy, bmesh
from math import exp, cos, sin, pi
from tailor import Fabric, ramp, SIDES
from studio import paint

def proportions(mesh):
    # Deform torso and clothing in the same rest frame. Keep the sleeve ends
    # fixed to preserve wrist, watch and finger coordinates during the reach.
    for v in mesh.vertices:
        p=v.co
        x,z=abs(p.x),p.z
        if z<1.20 or x>.46: continue
        shoulder=ramp(z,1.20,1.46)*(1-ramp(x,.19,.455))
        shift=.028*ramp(x,.065,.192)*shoulder
        p.x-=shift*(1 if p.x>0 else -1)
        outer=ramp(x,.067,.194)*(1-ramp(x,.24,.46))
        p.z-=.017*outer*ramp(z,1.28,1.45)
        p.z-=(z-1.49)*outer*ramp(z,1.36,1.419)*.115
        p.y-=(p.y-.044)*outer*ramp(z,1.34,1.45)*.087
    mesh.update()

def coat(shirt,rig):
    # Tailor two jacket sleeves and a continuous upper back from the shirt's
    # armholes, retaining the shoulder/elbow weights but easing out the folds.
    obj=shirt.copy()
    obj.data=shirt.data.copy()
    obj.name=obj.data.name="SuitSleeves"
    bpy.context.collection.objects.link(obj)
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
        plane_co=(0,0,1.305),plane_no=(0,0,1),clear_inner=True,dist=.000001)
    # Keep the armholes clear of the fitted shirt and collar. The chest
    # panels and roll of the jacket close the seams inside these cuts.
    for s in [-1,1]:
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
            plane_co=(s*.122,0,0),plane_no=(s,0,0),dist=.000001)
    def trim(f):
        p=f.calc_center_median()
        return abs(p.x)<.122 and p.y<.108
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if trim(f)],context='FACES')
    movable=[v for v in bm.verts if not v.is_boundary]
    for _ in range(4):
        bmesh.ops.smooth_vert(bm,verts=movable,factor=.55,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.normal_update()
    offsets=[v.normal.copy()*(.006+.002*ramp(abs(v.co.x),.12,.21)) for v in bm.verts]
    from mathutils import Vector
    frames={}
    for side,s in SIDES:
        a,b,_,_=rig.data[side+"Forearm"]
        axis=(b-a).normalized()
        radial=Vector((0,0,1)).cross(axis).normalized()*s
        frames[s]=(b,axis,radial,axis.cross(radial)*s)
    for v,offset in zip(bm.verts,offsets):
        x=abs(v.co.x)
        v.co+=offset
        # Tuck the inside edge of the shoulder under the fixed upper panel.
        # Make this a broad blend so an arm lift cannot expose the cut edge.
        upper=ramp(v.co.z,1.516,1.546)
        tucked=(1-ramp(x,.122,.171))*(1-ramp(v.co.y,.082,.123))*upper
        v.co.x-=(.025 if v.co.x>0 else -.025)*tucked
        v.co.z-=.017*tucked
        if v.co.y>.065 and x<.2:
            # Blend the lower edge of the back into the jacket body.
            v.co.y-=.023*(1-ramp(v.co.z,1.305,1.392))*(1-ramp(x,.145,.2))
            v.co.y-=.012*ramp(v.co.y,.105,.127)*(1-ramp(x,.11,.165))
            v.co.z-=.016*upper*(1-ramp(x,.115,.166))*ramp(v.co.y,.078,.106)
        # Turn both sleeves onto the same oval axis as their linen cuffs.
        # A constant clearance at the hem survives pronation and watch wear.
        if x>.575:
            wrist,axis,radial,top=frames[1 if v.co.x>0 else -1]
            d=v.co-wrist
            q=Vector((d.dot(radial)/1.15,d.dot(top))).normalized()
            u=x-.676
            radius=.0425-.065*u
            end=wrist+axis*(u-.035)+(1.15*q.x*radial+q.y*top)*radius
            v.co=v.co.lerp(end,ramp(x,.575,.644))
    bm.normal_update()
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.materials.clear()
    obj.data.materials.append(paint("Suit wool",(.034,.054,.096),.71))
    m=obj.modifiers.new("Folded sleeve edges","SOLIDIFY")
    m.use_rim_only=True
    m.thickness=.0035
    return obj

def wrist_lining(rig,skin):
    # The shirt can slide up the arm while the watch stays against the skin.
    cover=Fabric("WristSkin")
    for side,s in SIDES:
        a,b,_,_=rig.data[side+"Forearm"]
        axis=(b-a).normalized()
        from mathutils import Vector
        radial=Vector((0,0,1)).cross(axis).normalized()*s
        top=axis.cross(radial)*s
        rows=[]
        for u,w,h in [(-79,33,25),(-50,30,21),(-33,29,19.6),(-21,28.6,18.5),(-11,26,16)]:
            rows.append([b+.001*(axis*u+radial*w*cos(i*pi/20)+top*h*sin(i*pi/20)) for i in range(40)])
        cover.patch(rows,skin,side+"Forearm",True,True)
    return cover.finish()

def sculpt(skin,weights):
    cage=Fabric("Body")
    # Lofts use millimetres. Blend their junctions once, before skinning.
    def loft(rows,axis="z"):
        cage.rings([[q*.001 for q in ring] for ring in rows],skin,"Hips",axis=axis,n=40)
    loft([(862,0,13,74,74),(900,0,14,146,111),(961,0,16,163,126),
          (1017,0,10,157,110),(1083,0,4,144,99),(1150,0,5,139,96),
          (1215,0,8,148,103),(1310,0,12,174,118),(1370,0,18,190,123),
          (1428,0,21,201,122),(1480,0,25,198,107),(1515,0,24,176,90),
          (1540,0,18,103,69),(1565,0,12,62,60),(1595,0,10,52,56),
          (1635,0,11,50,55),(1660,0,15,46,52)])
    for side,s in SIDES:
        loft([(s*x,y,z,d,h) for x,y,z,d,h in [
            (119,39,1474,73,63),(168,43,1480,85,70),(205,46,1486,78,73),
            (242,50,1488,66,65),(281,56,1485,55,55),(325,59,1479,55,56),
            (376,64,1476,48,49),(429,74,1480,38,38),(466,77,1483,40,39),
            (501,74,1487,45,42),(538,72,1486,47,43),(585,71,1484,41,37),
            (655,68,1488,33,26),(701,68,1491,30,21),(722,67,1492,28,18)]],"x")
        loft([(z,s*x,y,w,d) for z,x,y,w,d in [
            (53,183,66,30,38),(106,182,67,35,41),(149,177,71,30,36),
            (218,171,77,34,44),(306,157,81,49,62),(369,151,75,56,65),
            (432,143,56,48,54),(489,136,38,46,55),(525,135,32,51,59),
            (566,131,33,52,62),(608,128,32,60,72),(683,119,24,70,88),
            (770,112,16,80,97),(850,102,13,86,99),(925,90,12,91,107),
            (982,83,16,82,98),(1020,77,15,67,72)]])
        loft([(y,s*x,z,w,h) for y,x,z,w,h in [
            (-121,187,20,41,14),(-109,191,23,52,21),
            (-87,190,25,52,24),(-40,189,35,44,30),(5,185,45,38,42),
            (51,183,49,36,49),(87,183,42,33,41),(110,183,37,16,25)]],"y")
        for dx,length,r in [(-34,171,15),(-10,168,11.6),(10,159,10),(28,148,9),(43,137,8.4)]:
            x=s*(190+dx)
            loft([(-length,x,16,r*.50,7),(-length+8,x,16,r*.91,r*.91),
                  (-length+22,x,17,r,r),(-96,x,20,r*1.15,r*1.03)],"y")
    body=cage.finish()
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.context.view_layer.objects.active=body
    body.data.remesh_voxel_size=.0046
    body.data.use_remesh_preserve_volume=True
    bpy.ops.object.voxel_remesh()
    body.vertex_groups.clear()
    def apply(kind,**settings):
        m=body.modifiers.new('Sculpt',kind)
        for k,val in settings.items(): setattr(m,k,val)
        bpy.ops.object.modifier_apply(modifier=m.name)
    apply("SMOOTH",factor=.72,iterations=12)
    mesh=body.data
    for vertex in mesh.vertices:
        q=vertex.co
        x,y,z=abs(q.x)*1000,q.y*1000,q.z*1000
        if z<17:
            q.z=max(.001,q.z*.7)
        if 1070<z<1570 and x<182:
            def g(cx,cz,wx,wz):
                return exp(-((x-cx)/wx)**2-((z-cz)/wz)**2)
            # Pectoral planes, abdominal midline and the two collarbones.
            front=ramp(-y,15,61)
            chest=15*g(86,1406,74,58)-4*g(85,1339,68,13)
            chest+=6*g(87,1485+x*.09,83,10)-5*g(0,1477,17,14)
            chest+=5*g(37,1234,37,110)-3*g(0,1250,11,126)
            chest-=5*g(0,1146,8,7)
            for h in [1186,1248,1305]: chest-=2.1*g(40,h,39,10)
            back=5*g(70,1395,68,88)-6*g(0,1315,13,196)
            q.y+=.001*(back*ramp(y,62,98)-front*chest)*ramp(z,1070,1115)*ramp(182-x,0,24)
        if 410<z<660 and y<17:
            q.y-=.007*exp(-((z-516)/29)**2-((x-136)/27)**2)
        if z<880 and z>500 and x>70:
            q.y-=.005*exp(-((z-692)/111)**2-((x-129)/32)**2)
    apply("DECIMATE",ratio=min(1.,25500/sum(len(p.vertices)-2 for p in mesh.polygons)))
    mesh=body.data
    proportions(mesh)
    mesh.materials.clear()
    mesh.materials.append(skin)
    for p in mesh.polygons:
        p.use_smooth=True
    for vertex in mesh.vertices:
        for bone,w in weights(vertex.co).items():
            if w>0:
                g=body.vertex_groups.get(bone) or body.vertex_groups.new(name=bone)
                g.add([vertex.index],w,'REPLACE')
    mesh.update()
    # Trim a separate shell from the finished hip and leg surfaces. The
    # underlying mannequin is complete, with plain, featureless coverage.
    shorts=body.copy()
    shorts.data=mesh.copy()
    shorts.name=shorts.data.name="Shorts"
    bpy.context.collection.objects.link(shorts)
    bm=bmesh.new()
    bm.from_mesh(shorts.data)
    for v in bm.verts: v.co+=v.normal*.005
    for h,s in [(1.063,1),(.793,-1)]:
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=.000001,
            plane_co=(0.,0.,h),plane_no=(0,0,s),clear_outer=True)
    for z in [1.037,1.041,1.046,.808,.813]:
        bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=.000001,
            plane_co=(0,0,z),plane_no=(0,0,1))
    bm.to_mesh(shorts.data)
    bm.free()
    shorts.data.materials.clear()
    for label,col in [('Trunks',(.023,.037,.067)),('Waistband',(.011,.016,.027)),('Piping',(.48,.286,.113))]:
        shorts.data.materials.append(paint(label,col))
    for f in shorts.data.polygons:
        z=f.center.z
        f.material_index=2 if 1.041<z<1.046 or .808<z<.813 else int(z>=1.037 or z<.808)
    m=shorts.modifiers.new("Turned hems","SOLIDIFY")
    m.thickness=.007
    return body,shorts


def zones(body):
    # One sculpt, split at shared vertices so covered regions can be hidden
    # independently. Keep the smooth normals and bone weights at every seam.
    mesh=body.data
    normals=[v.normal[:] for v in mesh.vertices]
    groups=[[],[],[]]
    for poly in mesh.polygons:
        z=poly.center.z
        groups[0 if z>=1.089 else (1 if z>=.097 else 2)].append(poly.vertices[:])
    result=[]
    for name,faces in zip(["Body","Legs","Feet"],groups):
        d=bpy.data.meshes.new(name+" surface")
        ids=sorted({i for f in faces for i in f})
        lookup={i:j for j,i in enumerate(ids)}
        d.from_pydata([mesh.vertices[i].co for i in ids],[],[[lookup[i] for i in f] for f in faces])
        d.materials.append(mesh.materials[0])
        for f in d.polygons: f.use_smooth=True
        d.normals_split_custom_set_from_vertices([normals[i] for i in ids])
        piece=bpy.data.objects.new(name+" region",d)
        bpy.context.collection.objects.link(piece)
        for old in ids:
            for wg in mesh.vertices[old].groups:
                key=body.vertex_groups[wg.group].name
                g=piece.vertex_groups.get(key) or piece.vertex_groups.new(name=key)
                g.add([lookup[old]],wg.weight,'REPLACE')
        result.append(piece)
    bpy.data.objects.remove(body,do_unlink=True)
    for piece,name in zip(result,["Body","Legs","Feet"]): piece.name=name
    return result


def neckline(old,skin,weights):
    # Match the original garment's open V exactly. Blend the insert into the
    # neck under the collar, retaining the new head as a separate object.
    old.name=old.data.name="Neckline"
    mesh=old.data
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
        plane_co=(0,0,1.56),plane_no=(0,0,1),clear_outer=True,dist=.000001)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.clear()
    mesh.materials.append(skin)
    for v in mesh.vertices:
        t=ramp(v.co.z,1.536,1.56)
        v.co.y+=.017*t
        v.co.x*=1.-.19*t
    neck=Fabric('CollarInsert')
    neck.rings([(1.496,0,.016,.042,.043),(1.519,0,.009,.059,.05),
                (1.54,0,.012,.062,.057),(1.568,0,.01,.057,.063),
                (1.61,0,.011,.054,.062),(1.652,0,.011,.055,.062)],skin,weights,n=40)
    return [old,neck.finish(True)]
