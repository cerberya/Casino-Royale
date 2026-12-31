"""Paired character hands. Control cage in mm. +U to fingertips, -V to thumb, +W dorsal."""
import bpy
import bmesh
from mathutils import Vector
from math import sin, pi, exp


def hand(side, point, skin, nail, bone):
    """point maps the local millimetre coordinates to world. bone adds a deform joint."""
    verts, weights, faces, mats = [], [], [], []

    def vertex(p, w):
        verts.append(point(*p))
        weights.append(w)
        return len(verts) - 1

    def face(indices, mat=0):
        faces.append(indices)
        mats.append(mat)

    def bridge(a, b):
        for i in range(len(a)):
            face([a[i-1], a[i], b[i], b[i-1]])

    def joint(label, start, end, parent, up=(0,0,1)):
        bone(side+label, point(*start), point(*end), side+parent, point(*up)-point(0,0,0))

    joint("Wrist", (0,0,0), (28,0,0), "Forearm")
    joint("Palm", (28,0,0), (66,0,0), "Wrist")
    # Across each row, three spans feed each of the four fingers.
    rows = []
    for r, (u, lo, hi, depth, t) in enumerate([
            (-38,-25,25,15,0), (-20,-28,28,18,0), (8,-30,31,19,.1),
            (27,-35,34,19,.55), (46,-39,38,18,1), (63,-42,41,16,1),
            (74,-42,42,14,1), (84,-42,42,12.6,1), (92,-42,42,11.6,1)]):
        top, bottom = [], []
        for i in range(13):
            f = i/12
            v = lo + f*(hi-lo)
            x = u - max(0, (u-52)/40)*(23*(f-.32)**2 + 3*(i%3 == 0))
            dome = 1 - (2*f-1)**2
            h = depth*(.70+.30*dome)
            pad = sin(pi*f*2)**2 * sin(max(0,u)*pi/113)
            z = -3*(1-dome)*t
            w = {"Wrist":1-t, "Palm":t}
            peak = (1 if i%3 else -1)*max(0,1-abs(u-86)/27)
            thenar = max(0,1-abs(u-42)/34)*max(0,1-abs(f-.21)/.27)
            top.append(vertex((x,v,z+h+3.0*peak + (1.65 if i%3==2 else -.55)*exp(-((u-49)/34)**2)),w))
            # Let the fleshy heel turn with the first metacarpal. Fade the
            # motion towards the palm centre instead of hinging on its edge.
            roll=.58*max(0,1-abs(u-47)/35)*max(0,1-f/.32)
            inner={k:val*(1-roll) for k,val in w.items()}
            inner["ThumbBase"]=roll
            bottom.append(vertex((x,v,z-h-5*pad-6*thenar+3*dome*t+1.1*peak),inner))
        mids = {i:vertex((u-(4 if i==0 else 15) if r==8 else u,lo if i==0 else hi,-2*t),
                         {"Wrist":1-t,"Palm":t}) for i in [0,12]}
        if r == 8:
            for i in [3,6,9]:
                mids[i] = vertex((u-5-23*(i/12-.32)**2,lo+(hi-lo)*i/12,0),{"Palm":1})
        if rows:
            a,b,c = rows[-1]
            for i in range(12):
                for p,q in [(a,top),(b,bottom)]:
                    face([p[i],p[i+1],q[i+1],q[i]])
            for i in [0,12]:
                if i==0 and 3<=r<=5:
                    continue  # The thumb grows from this opening in the palm.
                face([a[i],top[i],mids[i],c[i]])
                face([b[i],bottom[i],mids[i],c[i]])
        else:
            face(top + [mids[12]] + bottom[::-1] + [mids[0]])
        rows.append((top,bottom,mids))

    def finger(label, opening, base, start, axis, up, spans, widths):
        origin = Vector(start)
        axis = Vector(axis).normalized()
        lateral = Vector(up).cross(axis).normalized()
        normal = axis.cross(lateral)
        a,b,c = spans
        end = a+b+c

        def center(s):
            return origin + axis*s - normal*(3*(s/end)**2)
        def cross(s, x, z):
            return center(s) + lateral*x + normal*z

        labels = [label+"Base", label+"Proximal"]
        pivots = [Vector(base),origin,center(a)]
        if b:
            labels.append(label+"Middle")
            pivots.append(center(a+b))
        labels.append(label+"Distal")
        pivots.append(center(end))
        for i,name in enumerate(labels):
            joint(name,pivots[i],pivots[i+1],labels[i-1] if i else "Palm",normal)

        # The dorsal row rides over the knuckle. The deep flexor side is
        # fuller between joints, then narrows just before each pad.
        root,pip,dip,tip=widths
        rings=[(0,root,0,.55,1.1,.98), (6,root*.94,1,0,1.02,1.05),
               (a*.43,root*.88,1,0,.94,1.075),
               (a-9,pip*.87,1,0,.98,1.01), (a-5,pip*.93,1,0,1.04,.955),
               (a,pip*(1.04 if b else .996),1,.5,1.11 if b else 1.03,.88),
               (a+5,pip*.90,2,0,1.01,.96)]
        if b:
            rings.extend([(a+.46*b,dip,2,0,.98,1.065),
                          (a+b-4,dip*.96,2,0,.98,.96),
                          (a+b,dip*1.035,2,.5,1.06,.92)])
        n=len(labels)-1
        rings.extend([(end-c+4,tip*1.01,n,0,.95,1.02),
                      (end-c*.53,tip,n,0,.92,1.105),
                      (end-5,tip*.964,n,0,.89,1.055),
                      (end-2.35,tip*.825,n,0,.85,.99),
                      (end-.5,tip*.56,n,0,.76,.79),(end,tip*.31,n,0,.68,.68)])
        loop = opening
        for s,r,i,t,dorsal,pad in rings:
            w = {labels[i]:1-t}
            if t: w[labels[i+1]]=t
            nxt = []
            for x,z in [(-.88,.71),(-.34,1),(.34,1),(.88,.71),(1.05,-.06),
                        (.90,-.72),(.34,-1.02),(-.34,-1.02),(-.90,-.72),(-1.05,-.06)]:
                nxt.append(vertex(cross(s,x*r,z*r*(dorsal if z>0 else pad)),w))
            bridge(loop,nxt)
            loop = nxt
        face(loop)
        # The nail is a shallow curved inlay, entirely weighted to the last joint.
        nail_rows = []
        for d,scale,height in [(c*.827,.42,.82),(c*.777,.84,.97),(c*.625,1,.994),
                               (5,.976,.936),(2.9,.932,.848),(2.15,.745,.738)]:
            strip=[]
            for j in [-1,-.76,0,.76,1]:
                x = j*scale*.736
                strip.append(vertex(cross(end-d,tip*x,tip*(height-.315*x*x)),{labels[-1]:1}))
            if nail_rows:
                prev = nail_rows[-1]
                for i in range(4):
                    face([prev[i],prev[i+1],strip[i+1],strip[i]],1)
            nail_rows.append(strip)
        edge = nail_rows[0] + [line[-1] for line in nail_rows[1:-1]]
        edge += nail_rows[-1][::-1]+[line[0] for line in nail_rows[-2:0:-1]]
        floor = vertex(cross(end-c*.42,0,tip*.49),{labels[-1]:1})
        for i in range(len(edge)):
            face([edge[i-1],edge[i],floor],1)

    for k, (label,x,y,splay,lengths,radii) in enumerate([
            ("Index",102,-32,-.135,(38,23,19),(9.2,8.72,7.32,6.82)),
            ("Middle",105,-10.6,-.025,(41,25,20),(9.61,9.02,7.71,7.03)),
            ("Ring",101,11.2,.081,(39,24,19),(8.97,8.43,7.29,6.61)),
            ("Little",94,32,.206,(33,18,16),(7.96,7.33,6.15,5.72))]):
        i = k*3
        loop = top[i:i+4] + [mids[i+3]] + bottom[i:i+4][::-1] + [mids[i]]
        finger(label,loop,(50,y*.81,0),(x,y,-1.8 if k==3 else 0),
               (1,splay,-.025-.025*k),(0,0,1),lengths,radii)
    loop = [rows[i][0][0] for i in range(2,6)]+[rows[5][2][0]]
    loop += [rows[i][1][0] for i in range(5,1,-1)]+[rows[2][2][0]]
    finger("Thumb",loop,(20,-24,-9),(56,-53,-18),(.86,-.436,-.26),
           (-.16,-.87,.55),(31,0,22),(11.72,10.36,9.25,8.9))
    mesh=bpy.data.meshes.new(side+"Hand")
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(skin)
    mesh.materials.append(nail)
    for poly,m in zip(mesh.polygons,mats):
        poly.material_index=m
        poly.use_smooth=True
    obj=bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(obj)
    for i,d in enumerate(weights):
        for group,w in d.items():
            if w:
                g=obj.vertex_groups.get(side+group) or obj.vertex_groups.new(name=side+group)
                g.add([i], w,"REPLACE")
    bm=bmesh.new()
    bm.from_mesh(mesh)
    assert all(e.is_manifold for e in bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    smooth=obj.modifiers.new("Knuckle loops","SUBSURF")
    smooth.levels=smooth.render_levels=1
    return obj
