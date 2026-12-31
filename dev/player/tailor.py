"""Build the rig, cuffs and fitting geometry. All lengths in metres, facing -Y."""
import bpy
import bmesh
import math
from math import pi, sin, cos, sqrt
from mathutils import Vector
from studio import Armature, hand, paint

SIDES = (("Left",1), ("Right",-1))


def ramp(t,start,end):
    u = max(0.,min(1.,(t-start)/(end-start)))
    return u*u*(3.-2.*u)


def blend(group,other,t):
    return {group:1-t,other:t}


def trunk(p):
    z=p[2]
    if z < 1.16:
        return blend("Hips","Spine",ramp(z,1.,1.16))
    return blend("Spine","Chest",ramp(z,1.16,1.36))


def skeleton(shoulder,elbow,wrist,hip,knee,ankle,head,scalp,hair,chin):
    rig=Armature()
    rig.add("Root",(0,0,0),(0,0,.2),"",(0,1,0))
    chain=[("Hips",(0,0,hip[2])), ("Spine",(0,0,1.08)), ("Chest",(0,0,1.28)),
           ("Neck",(0,0,shoulder[2]+.055)), ("Head",head)]
    parent="Root"
    for i,(name,pt) in enumerate(chain):
        rig.add(name,pt,chain[i+1][1] if i<4 else scalp,parent,(0,1,0))
        parent=name
    for name,pt in [("Hat",scalp),("Hair",hair),("FacialHair",chin)]:
        rig.add(name,pt,Vector(pt)+Vector((0,0,.025)),"Head",(0,1,0))
    for side,s in SIDES:
        def mirror(p):
            return Vector((s*p[0],p[1],p[2]))
        for name,a,b,parent in [
                ("Shoulder",(.047,0,shoulder[2]),shoulder,"Chest"),
                ("UpperArm",shoulder,elbow,side+"Shoulder"),
                ("Forearm",elbow,wrist,side+"UpperArm"),
                ("Thigh",hip,knee,"Hips"),
                ("Shin",knee,ankle,side+"Thigh"),
                ("Foot",ankle,(ankle[0],-.145,.036),side+"Shin")]:
            normal=(0,0,1) if name not in ("Thigh","Shin") else (0,1,0)
            rig.add(side+name,mirror(a),mirror(b),parent,normal)
    return rig


class Fabric:
    """Profile loops and shaped panels with the same skinning as their garment."""
    def __init__(self,name):
        self.name=name
        self.v,self.w,self.f,self.m,self.materials=[],[],[],[],[]

    def patch(self,rows,material,weight,wrap=False,caps=False):
        if material not in self.materials:
            self.materials.append(material)
        def face(indices):
            self.f.append(indices)
            self.m.append(self.materials.index(material))
        for j,row in enumerate(rows):
            line=[]
            for p in row:
                line.append(len(self.v))
                self.v.append(p)
                self.w.append({weight:1} if isinstance(weight,str) else weight(p))
            if j:
                for i in range(0 if wrap else 1,len(row)):
                    face([prev[i-1],prev[i],line[i],line[i-1]])
            elif caps:
                face(line[::-1])
            prev=line
        if caps:
            face(line)

    def rings(self,characteristics,material,weight,axis="z",n=32):
        contours=[]
        for a,b,c,rb,rc in characteristics:
            row=[]
            for i in range(n):
                angle=2*pi*i/n
                u,v=b+rb*sin(angle),c-rc*cos(angle)
                row.append((u,v,a) if axis=="z" else ((a,u,v) if axis=="x" else (u,a,v)))
            contours.append(row)
        self.patch(contours,material,weight,True,True)

    def dot(self,center,size,material,weight,n=12):
        x,y,z=center
        w,d,h=size
        self.rings([(z+h*sin(a),x,y,w*cos(a),d*cos(a))
                   for a in [-1.52,-1.12,-.6,0,.6,1.12,1.52]],material,weight,n=n)

    def finish(self,subd=False):
        data=bpy.data.meshes.new(self.name)
        data.from_pydata(self.v,[],self.f)
        for mat in self.materials:
            data.materials.append(mat)
        obj=bpy.data.objects.new(self.name,data)
        bpy.context.collection.objects.link(obj)
        for poly,m in zip(data.polygons,self.m):
            poly.material_index=m
            poly.use_smooth=True
        for i,weights in enumerate(self.w):
            for group,w in weights.items():
                if w>0:
                    g=obj.vertex_groups.get(group) or obj.vertex_groups.new(name=group)
                    g.add([i],w,"REPLACE")
        bm=bmesh.new()
        bm.from_mesh(data)
        if self.name=="Trousers":
            bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00001)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(data)
        bm.free()
        if subd:
            smooth=obj.modifiers.new("Soft edges","SUBSURF")
            smooth.levels=smooth.render_levels=1
        return obj


def attach_hands(rig,skin,nails,scale=1.,add_cuffs=True):
    items=[]
    cuff=Fabric("Cuffs")
    ivory=paint("Ivory poplin",(.84,.797,.711),.68)
    satin=paint("Champagne satin",(.62,.472,.277),.37,.26)
    gold=paint("Brushed gold",(.89,.48,.113),.22,.81)
    onyx=paint("Onyx",(.015,.025,.033),.22,.42)
    for side,s in SIDES:
        a,b,_,_=rig.data[side+"Forearm"]
        axis=(b-a).normalized()
        radial=Vector((0,0,1)).cross(axis).normalized()*s
        top=axis.cross(radial)*s
        def xyz(u,v,w):
            return b+(axis*u+radial*v+top*w)*scale*.001
        items.append(hand(side,xyz,skin,nails,rig.add))
        if not add_cuffs:
            continue
        def ring(profile,mat):
            rows=[]
            for d,r in profile:
                rows.append([xyz(d,1.15*r*cos(i*pi/16),r*sin(i*pi/16)) for i in range(32)])
            cuff.patch(rows,mat,side+"Forearm",True,True)
        ring([(-62,36),(-61,38),(-59,38),(-8,33),(-6,33),(-5,31.5),(-5,30),(-6,29),(-9,28)],ivory)
        for u,r in [(-49,37.2),(-13,33.9)]:
            ring([(u-1,r-.3),(u-.75,r+.46),(u+.75,r+.46),(u+1,r-.4)],satin)
        for off,r,mat in [(0,7.4,gold),(2.3,5.4,onyx),(3.8,2.7,gold)]:
            cuff.dot(xyz(-24,0,34.5+off),(r*.001,r*.001,.0035 if not off else .002),mat,side+"Forearm",16)
    if add_cuffs:
        items.append(cuff.finish())
    return items
