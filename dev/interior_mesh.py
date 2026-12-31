"""Shared Blender workshop for the two adjoining Level 3 interiors.
All dimensions are metres, ordered horizontal, forward, height.
"""
import bpy, bmesh, math
from pathlib import Path
from math import pi,tau,sin,cos,sqrt,exp
from mathutils import Vector as V, Quaternion as Q
from random import Random
assert bpy.app.background and not bpy.data.filepath
bpy.ops.wm.read_factory_settings(use_empty=True)
root=Path(__file__).resolve().parents[1]
sc=bpy.context.scene
sc.name='Royale • Penthouse'
sc.unit_settings.system='METRIC'
def material(name,h,metal=0,rough=.45,lit=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    rgb=tuple(((c/255+.055)/1.055)**2.4 for c in bytes.fromhex(h))+(1,)
    m.diffuse_color=rgb;m.metallic=metal;m.roughness=rough
    shader=m.node_tree.nodes.get('Principled BSDF')
    for s,x in [('Base Color',rgb),('Metallic',metal),('Roughness',rough),('Emission Color',rgb),('Emission Strength',lit)]:
        shader.inputs[s].default_value=x
    return m
gold=material('Gilt • satin','E9B263',.62,.3,.085)
brass=material('Aged bronze','96522E',.52,.38)
glint=material('Champagne inlay','FFDA8B',.42,.33,.22)
walnut=material('Rosewood','482122',.08,.39)
black=material('Black lacquer','1B1420',.21,.28)
green=material('Malachite','095557',.08,.56)
moss=material('Peacock silk','158081',.06,.48)
dark=material('Deep teal','072D35',.03,.56)
wine=material('Garnet velvet','7C1334',.02,.59)
cherry=material('Carmine','B92149',.04,.45)
sable=material('Mulberry','450F29',.03,.53)
ivory=material('Egyptian cotton','FFF1DC',0,.72)
oyster=material('Sateen','E3BB89',.03,.51)
honey=material('Jacquard silk','DAB071',.23,.54)
silk=material('Cream silk','F9DEB5',.04,.52)
glow=material('Fluted opaline','FFCA74',.02,.26,1.88)
opal=material('Milk glass','FFDF9F',.01,.29,2.65)
leaf=material('Kentia • leaf','166045',.02,.51)
sprout=material('Kentia • young leaf','549250',0,.53)
shade=material('Kentia • back','083832',0,.53)
Z=V((0,0,1))
zero=(0,0,0)
def xyz(p):return (p[0],-p[1],p[2])
def workshop(label,p=zero,turn=0):
    global group,origin,angle
    group=bpy.data.collections.new(label)
    sc.collection.children.link(group)
    origin=V(p);angle=turn
def start(label,at=zero,turn=0):
    global vs,fs,ms,node
    vs=[];fs=[];ms=[]
    node=bpy.data.objects.new(label,bpy.data.meshes.new(label))
    group.objects.link(node)
    node.location=V(xyz(origin))+Q(Z,angle)@V(xyz(at))
    node.rotation_euler.z=angle+turn
def finish():
    me=node.data
    me.from_pydata(vs,[],fs)
    mats=list(dict.fromkeys(m for m,s in ms))
    for m in mats:me.materials.append(m)
    for f,(m,s) in zip(me.polygons,ms):
        f.material_index=mats.index(m)
        f.use_smooth=s
    bm=bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(me);bm.free()
    me.update()
    return node
def sheet(rows,m,wrap=False,smooth=True,cap=False):
    n=len(rows[0]);a=len(vs)
    for row in rows:vs.extend(xyz(p) for p in row)
    for j in range(len(rows)-1):
        b=a+j*n
        for i in range(n if wrap else n-1):
            k=b+(i+1)%n
            fs.append((b+i,k,k+n,b+i+n))
            ms.append((m(j,i) if callable(m) else m,smooth))
    if cap:
        b=a+(len(rows)-1)*n
        fs.extend([tuple(range(a,a+n)),tuple(range(b,b+n))])
        ms.extend([(m,False),(m,False)])
def loft(rows,m,smooth=True):sheet(rows,m,True,smooth,True)
def pipe(path,r,m,n=7):
    pts=list(map(V,path))
    t=(pts[1]-pts[0]).normalized()
    u=t.orthogonal().normalized()
    rows=[]
    for j,p in enumerate(pts):
        t=(pts[min(j+1,len(pts)-1)]-pts[max(0,j-1)]).normalized()
        v=t.cross(u).normalized()
        u=v.cross(t).normalized()
        w=r[j] if isinstance(r,(tuple,list)) else r
        rows.append([p+w*(cos(tau*i/n)*u+sin(tau*i/n)*v) for i in range(n)])
    loft(rows,m)
def turn(p,prof,m,n=36,depth=1):
    loft([[(p[0]+r*cos(tau*i/n),p[1]+depth*r*sin(tau*i/n),p[2]+z) for i in range(n)] for z,r in prof],m)
def ring(p,r,t,m,depth=1,n=56):
    pipe([(p[0]+r*cos(tau*i/n),p[1]+r*depth*sin(tau*i/n),p[2]) for i in range(n+1)],t,m)
def rect(x,d,a,b,r,steps=4):
    return [(x+sx*(a-r)+r*cos(pi/2*(q+i/steps)),d+sd*(b-r)+r*sin(pi/2*(q+i/steps)))
        for q,(sx,sd) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for i in range(steps+1)]
def slab(p,sz,r,m,b=.008):
    x,d,z=p;a,w,h=[s*.5 for s in sz]
    b=min(r*.78,h*.81,b)
    loft([[(u,v,z+y) for u,v in rect(x,d,a-inset,w-inset,r-inset)] for y,inset in
          [(-h,b),(-h+b*.3,b*.28),(-h+b,0),(h-b,0),(h-b*.3,b*.28),(h,b)]],m)
def sp(v,k):return math.copysign(abs(v)**k,v)
def soft(p,sz,m,k=.44,tilt=0,roll=0,seam=None,n=32,h=16):
    rot=Q((0,1,0),roll)@Q((1,0,0),tilt)
    a,b,c=sz
    def point(t,v):
        u=sp(cos(t),k)
        return V(p)+rot@V((a*u*sp(cos(v),k),b*sp(sin(t),k),c*u*sp(sin(v),k)))
    loft([[point((j/h-.5)*(pi-.00001),i*tau/n) for i in range(n)] for j in range(h+1)],m)
    if seam:pipe([point(0,i*tau/n) for i in range(n+1)],.006,seam,6)
def dot(p,r,m):soft(p,(r,r,r),m,1,n=12,h=8)
def diamond(x,y,z,w,h,m):
    loft([[(x,y+d,z+h),(x+w,y+d,z),(x,y+d,z-h),(x-w,y+d,z)] for d in (0,.007)],m,False)
def line(x,d,z,xx,dd,zz,r,m):pipe([(x,d,z),(xx,dd,zz)],r,m)
def piping(p,sz,r,w,m):
    pts=[(x,d,p[2]) for x,d in rect(*p[:2],*sz,r,9)]
    pipe(pts+[pts[0]],w,m)
