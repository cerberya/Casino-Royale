"""Casino Royale | Staff. Run with Blender 5.1 --background --factory-startup --python dev/staff.py.
Add -- preview to render the two portrait cameras as well.
Coordinates in the workshop are centimetres, ordered right, forward, up.
"""
import bpy, bmesh, math, sys
from pathlib import Path
from mathutils import Vector as V, Quaternion
from math import sin, cos, sqrt, pi, tau
root=Path(__file__).resolve().parents[1]
dest=root/'art/staff'
dest.mkdir(exist_ok=True)
assert bpy.app.background and not bpy.data.filepath, 'Use a fresh background Blender process'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.name='Casino Royale   |   House staff'
sc.unit_settings.system='METRIC'
sc.render.image_settings.file_format='PNG'
sc.render.resolution_percentage=100
sc.render.engine='CYCLES'
sc.cycles.samples=24
sc.cycles.use_denoising=True
sc.cycles.max_bounces=5
sc.view_settings.view_transform='AgX'
sc.view_settings.look='AgX - Medium High Contrast'
sc.world=bpy.data.worlds.new('Salon')
sc.world.color=(.22,.23,.28)
def collection(label,parent=None):
    c=bpy.data.collections.new(label)
    (parent or sc.collection).children.link(c)
    return c
def color(h):
    return tuple(((k/255+.055)/1.055)**2.4 if k>10 else k/3294.6 for k in bytes.fromhex(h))+(1,)
def mat(label,h,metal=0,rough=.4,glow=0):
    m=bpy.data.materials.new(label)
    m.use_nodes=True
    m.diffuse_color=color(h)
    m.metallic=metal
    m.roughness=rough
    shader=m.node_tree.nodes['Principled BSDF']
    for k,val in [('Base Color',color(h)),('Metallic',metal),('Roughness',rough),
                  ('Emission Color',color(h)),('Emission Strength',glow)]:
        shader.inputs[k].default_value=val
    return m
gold=mat('Polished champagne','F8BF65',.76,.24)
bronze=mat('Burnished brass','AD5835',.65,.32)
silver=mat('Moon silver','CEDFEE',.57,.24)
pearl=mat('Porcelain','FFF1D3',.18,.27)
ink=mat('Piano black','161422',.23,.25)
glass=mat('Smoked sapphire','081724',.19,.18)
jade=mat('Kingfisher','085857',.24,.33)
pine=mat('Evergreen','073338',.09,.42)
navy=mat('Midnight barathea','182138',.06,.48)
satin=mat('Blue satin','263655',.23,.33)
wine=mat('Mulberry velvet','631536',.08,.44)
ruby=mat('Garnet','C6163D',.23,.28)
silk=mat('Ivory silk','F6E4C6',.04,.43)
copper=mat('Auburn','AB401D',.36,.32)
claret=mat('Oxblood','670D24',.23,.33)
violet=mat('Aubergine','391C48',.14,.31)
lilac=mat('Wisteria','AC7AB7',.18,.28)
mint=mat('Mint opal','47FFF0',.1,.23,2.1)
amber=mat('Honey opal','FFAC3D',.05,.25,2.4)
rose=mat('Rose opal','FF729A',.05,.25,1.8)
white=mat('Porcelain glint','FFF9DF',0,.25,2.8)
def xyz(p):
    return V((p[0],-p[1],p[2]))*.01
O=(0,0,0)
Z=V((0,0,1))
def part(name,p=O,parent=None,empty=False):
    global obj,verts,faces,styles
    data=None if empty else bpy.data.meshes.new(name)
    obj=bpy.data.objects.new(name,data)
    coll.objects.link(obj)
    obj.parent=parent
    obj.location=xyz(p)
    obj.empty_display_size=.11
    verts=[]; faces=[]; styles=[]
    return obj
def finish():
    mesh=obj.data
    mesh.from_pydata(verts,[],faces)
    materials=list(dict.fromkeys(m for m,s in styles))
    for m in materials:mesh.materials.append(m)
    for f,(m,smooth) in zip(mesh.polygons,styles):
        f.material_index=materials.index(m)
        f.use_smooth=smooth
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh);bm.free()
    mesh.update()
    return obj
def strip(rows,m,smooth=True):
    n=len(rows[0])
    a=len(verts)
    for row in rows:
        verts.extend(xyz(p) for p in row)
    for j in range(len(rows)-1):
        b=a+j*n
        for i in range(n):
            c=b+(i+1)%n
            faces.append((b+i,c,c+n,b+i+n))
            styles.append((m,smooth))
    b=a+(len(rows)-1)*n
    faces.extend([tuple(range(a,a+n)),tuple(range(b,b+n))])
    styles.extend([(m,False)]*2)
def pw(x,k):
    return math.copysign(abs(x)**k,x)
def lathe(p,profile,m,n=32,depth=1,k=1,axis=Z,smooth=True):
    q=Z.rotation_difference(V(axis).normalized())
    rows=[]
    for z,r in profile:
        rows.append([V(p)+q@V((r*pw(cos(i*tau/n),k),depth*r*pw(sin(i*tau/n),k),z)) for i in range(n)])
    strip(rows,m,smooth)
def orb(p,r,m,n=20,h=12,k=1,roll=0):
    if isinstance(r,(int,float)): r=(r,r,r)
    q=Quaternion((0,1,0),-roll)
    rows=[]
    for j in range(h+1):
        a=(j/h-.5)*(pi-.018)
        rows.append([V(p)+q@V((r[0]*pw(cos(a)*cos(i*tau/n),k),
                               r[1]*pw(cos(a)*sin(i*tau/n),k),r[2]*pw(sin(a),k))) for i in range(n)])
    strip(rows,m)
def wire(points,r,m,n=8,flat=1,smooth=True):
    pts=list(map(V,points))
    t=(pts[1]-pts[0]).normalized()
    u=V((0,1,0)) if abs(t.y)<.92 else V((1,0,0))
    rows=[]
    for j,p in enumerate(pts):
        t=(pts[min(len(pts)-1,j+1)]-pts[max(0,j-1)]).normalized()
        v=t.cross(u).normalized()
        u=v.cross(t).normalized()
        rad=r[j] if isinstance(r,(list,tuple)) else r
        rows.append([p+rad*(u*cos(i*tau/n)*flat+v*sin(i*tau/n)) for i in range(n)])
    strip(rows,m,smooth)
def curve(points,r,m,n=8,flat=1,steps=5):
    pts=list(map(V,points))
    radii=r if isinstance(r,(list,tuple)) else [r]*len(pts)
    path=[]; widths=[]
    for j in range(len(pts)-1):
        a,b,c,d=pts[max(j-1,0)],pts[j],pts[j+1],pts[min(j+2,len(pts)-1)]
        for i in range(steps):
            t=i/steps
            path.append(b+.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a))))
            widths.append(radii[j]*(1-t)+radii[j+1]*t)
    wire(path+[pts[-1]],widths+[radii[-1]],m,n,flat)
def ellipse(p,rx,rz,r,m,n=36):
    wire([(p[0]+rx*cos(i*tau/n),p[1],p[2]+rz*sin(i*tau/n)) for i in range(n+1)],r,m)
def panel(points,m,d=.45):
    strip([points,[(x,y+d,z) for x,y,z in points]],m,False)
def jewel(p,r,m):
    x,y,z=p
    for s,dy,ma in [(1,0,gold),(.69,.38,m)]:
        panel([(x+dx*r*s,y+dy,z+dz*r*s) for dx,dz in [(0,1.35),(-1,0),(0,-1.35),(1,0)]],ma)
def band(z,r,m,dep=1,w=.8,k=1):
    lathe(O,[(z-w,r-.25),(z-w*.62,r),(z+w*.62,r),(z+w,r-.25)],m,36,dep,k)
def spindle(a,b,r,m,other=gold):
    length=(V(b)-V(a)).length
    axis=V(b)-V(a)
    for ma,profile in [
        (ink,[(0,.62),(.12,.68),(.36,.85),(.96,.54),(1,.52)]),
        (m,[(.11,.78),(.14,.95),(.22,1),(.44,.96),(.78,.73),(.83,.68)]),
        (other,[(.15,.99),(.19,1.02),(.22,1.01)]),
        (other,[(.77,.75),(.81,.74)]),
        (m,[(.84,.7),(.86,.74),(.96,.71),(.97,.64)])]:
        lathe(a,[(t*length,r*rad) for t,rad in profile],ma,20,axis=axis)
def joint(p,r,m):
    orb(p,r,ink,16,10)
    for s in [-1,1]:
        for ma,prof in [(m,[(.3,.95),(.58,.92),(.78,.83),(.87,.68)]),
                        (gold,[(.85,.7),(.94,.64),(.95,.51)]),
                        (bronze,[(.94,.49),(1.03,.42)]),
                        (m,[(1,.29),(1.09,.24)])]:
            lathe(p,[(d*r,a*r) for d,a in prof],ma,20,axis=(s,0,0))
def badge(label,x,y,z):
    w=8.5 if label=='VIVIENNE' else 6.9
    orb((x,y,z),(w,1,2.42),gold,24,10,.32)
    orb((x,y+.45,z),(w-.43,.74,2.04),ink,24,10,.32)
    font=bpy.data.curves.new('Engraving','FONT')
    font.body=label; font.align_x='CENTER';font.align_y='CENTER'
    font.space_character=1.11
    font.extrude=.022; font.resolution_u=4
    text=bpy.data.objects.new('Badge',font)
    coll.objects.link(text)
    bpy.context.view_layer.update()
    scale=min((2*w-2)/text.dimensions.x,2.68/text.dimensions.y)
    evaluated=text.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh=evaluated.to_mesh()
    a=len(verts)
    for v in mesh.vertices:
        u,vv,h=v.co*scale
        verts.append(xyz((x+u,y+1.26+h,z+vv)))
    for poly in mesh.polygons:
        faces.append(tuple(a+i for i in poly.vertices))
        styles.append((pearl,False))
    evaluated.to_mesh_clear()
    bpy.data.objects.remove(text,do_unlink=True)
    bpy.data.curves.remove(font)


def jacket():
    # Turned floor shoe and fluted column. The poker station has a flared skirt.
    lathe(O,[(0,29),(.8,31),(3,31),(4,30),(6,27),(9,26),(11,24),(13,18),(17,16),
             (19,13),(85,13),(88,14),(99,14)],ink,40,.78)
    for z,r in [(4,30),(10,25.5),(17,16.8),(23,13.8),(79,13.8),(84,14.5)]:
        band(z,r,gold,.78)
    for i in range(24):
        a=tau*i/24
        wire([(13*cos(a),10.1*sin(a),z) for z in [24,27,75,78]],[.3,.95,.95,.3],bronze)
    if isla:
        lathe(O,[(7,31),(9,32),(15,30),(46,23),(77,19),(90,20),(93,15)],pine,48,.72)
        for z,r in [(10,32),(14,30.8),(91,20.6)]:band(z,r,gold,.72)
    lathe(O,[(85,14),(86,15),(90,17),(93,17),(95,16)],bronze,32,.762)
    band(92.5,19.24,gold,.693,.82,.87)
    # A fitted shell with curved shirtfront and piped peak lapels.
    prof=[(92,18),(94,20),(99,20.3),(107,18.9),(114,18),(121,19.5),(136,25),
          (143,27),(148,26),(151,23),(154,17),(155,11)]
    lathe(O,prof,coat,48,.664,.87)
    for z,r,w,ma in [(100,20.5,.65,gold),(103,20.1,1.1,ink),(105,19.9,.55,gold)]:
        band(z,r,ma,.664,w,.87)
    def surface(x,z):
        for (a,r),(b,s) in zip(prof,prof[1:]):
            if a<=z<=b:
                radius=r+(s-r)*(z-a)/(b-a)
                return .664*radius*max(.03,1-(abs(x)/radius)**(2/.87))**(.87/2)
        return 10
    def facing(rows,side,m,offset):
        # Subdivide in both directions to follow the cloth.
        last=None
        for (a,l,r),(b,u,v) in zip(rows,rows[1:]):
            count=math.ceil(abs(b-a)/2)
            for i in range(count+1):
                if last and i==0:continue
                t=i/count
                z=a+(b-a)*t
                line=[]
                for j in range(9):
                    x=side*((l*(1-t)+u*t)*(1-j/8)+(r*(1-t)+v*t)*j/8)
                    line.append((x,surface(x,z)+offset,z))
                k=len(verts)
                verts.extend(xyz(p) for p in line)
                if last:
                    for j in range(8):
                        ix=k+j
                        quad=(ix-9,ix-8,ix+1,ix)
                        faces.append(quad if side==1 else quad[::-1])
                        styles.append((m,True))
                last=line
    facing([(120,-.6,.6),(136,-6,6),(149,-11,11),(154,-9,9)],1,silk,.42)
    for s in [-1,1]:
        facing([(114,.1,.45),(128,2.6,9),(141,6.4,20),(143,7.5,16),(149,9.1,19),(154,8.6,11)],s,lapel,.99)
        for rows in [[(114,.45),(128,9),(141,20),(143,16),(149,19),(154,11)],
                     [(115,.2),(128,2.6),(141,6.4),(149,9.1),(154,8.6)]]:
            pts=[]
            for (a,l),(b,r) in zip(rows,rows[1:]):
                for i in range(6):
                    x=s*(l+(r-l)*i/6);z=a+(b-a)*i/6
                    pts.append((x,surface(x,z)+1.1,z))
            wire(pts,.245,gold,6)
        for j in (1,2):
            x=s*j*1.63
            wire([(x,surface(x,z)+.53,z) for z in range(126+4*j,150,2)],.14,pearl,6)
        panel([(s*x,y,z) for x,y,z in [(0,15,150),(7,19,141),(12,14,151),(8,10,156)]],pearl)
        if not (isla or viv or iris):
            wire([(s*x,y,z) for x,y,z in [(1,19,149),(4,19.5,149.5),(8,19.8,150),(10.2,19.5,150.4),(10.6,19.4,150.4)]],
                 [2.3,2.9,4.4,4.9,4.35],tie,16,.55)
        for z in [108,113,118]:
            orb((s*4.2,surface(4.2,z)+.36,z),(1.15,.64,1.15),gold,12,8)
    for z in [124,131,138]:
        orb((0,surface(0,z)+.68,z),(1,.68,1),ink,12,8)
    if viv or iris or isla:
        for s in [-1,1]:
            curve([(s*10,9,154),(s*6,17.5,150),(0,20,147)],1.8,tie,12)
        jewel((0,21,147),3.3,ruby if not iris else mint)
    else:orb((0,20,149),(3.4,3,3.65),tie,20,12,.62)
    if isla:
        # Bias-cut tartan sash.
        def sash(x,z):
            a=-(z-130)*.78+x
            return (a,surface(a,z)+2.3,z)
        for j in range(48):
            for k in range(8):
                z=106+j
                x=(k-4)*1.34
                ma=wine
                if j%9<3 or k in (1,2,6):ma=pine
                if j%9==1 or k==5:ma=ruby
                panel([sash(x,z),sash(x+1.34,z),sash(x+1.34,z+1),sash(x,z+1)],ma,.22)
        for x in [-5.36,-2.7,2.7,5.36]:
            wire([V(sash(x,z))+V((0,.3,0)) for z in range(106,155)],.18,gold,6)
        for z in range(108,154,9):
            wire([V(sash(i,z))+V((0,.31,0)) for i in range(-5,6)],.16,gold,6)
    orb((13.7,14,135.3),(5,4.6,1.71),ink,16,8,.64)
    badge(display,13.7,17.9,135.3)
    lathe(O,[(152,10),(155,11),(157,10),(158,7),(178,7)],ink,24)
    for z in range(158,175,3):band(z,7.8,metal,1,.73)
    band(155,11.3,gold,1,1)
def dealing_arm(s):
    a=V((s*28,0,146))
    b=V((s*(42 if rene else 38),11,114))
    joint(a,9.5,metal)
    spindle(a,b,8.1,sleeve)
    joint(b,7.3,metal)
    return b
def palm(s):
    p=V((s*(6 if rene else -5),40,-1))
    spindle(O,p,6.98,sleeve)
    lathe(O,[(29,5.7),(30,6.32),(36,6.16),(36.5,5.71)],silk if rene else ink,24,axis=p)
    lathe(O,[(34.5,6.27),(35.4,6.26)],gold,24,axis=p)
    orb(p,(7.4,8.1,4.3),metal)
    jewel((p.x,p.y+7.2,p.z),1.1,tie)
    for j in range(4):
        x=(j-1.5)*3.36
        a=p+V((x,4,0))
        b=a+V((-.96*s,7.3-abs(j-1.4)*.92,-.22))
        c=b+V((-1.2*s,3.5,-2.3))
        for d,e,ma in [(a,b,metal),(b,c,gold)]:
            wire([d,d.lerp(e,.19),d.lerp(e,.82),e],[1.28,1.53,1.45,1.18],ma,10)
        orb(b,1.55,ink,10,6);orb(c,1.18,metal,10,6)
    curve([p+V((-s*x,y,z)) for x,y,z in [(4,0,0),(7,2,-1),(9,6,-2),(8.8,8,-2.5)]],[2.5,2.2,1.9,1],metal,10)
def mixer_arms():
    shaker=part(tag+'Shaker',(-32,36.5,134.7),base)
    shaker.rotation_euler.y=-.82
    lathe(O,[(-12.7,4.6),(-12.4,5),(-11,5.1),(6,6.8),(7.4,6.8),(8,6.55),(9,6.52),
             (10,6.1),(11.8,3.55),(12.6,2.7),(14.5,2.9)],silver,36)
    for z,r,w in [(-12,5.17,.46),(-9,5.5,.21),(6.4,7,.32),(8,6.93,.36),(13.55,3.1,1.32),(15,2.75,.22)]:
        band(z,r,gold,1,w)
    band(-1,6.42,ink,1,1.32)
    jewel((0,6.5,-1),1.4,accent)
    finish()
    for s,side in sides:
        grip=part(tag+'Grip'+side,(s*6.7,0,-s*6.4),shaker)
        orb(O,(3.5,5.55,5.35),bronze,16,10,.78)
        for j in range(-1,3):
            z=(j-.5)*2.42
            curve([(s*x,y,z) for x,y in [(1,1),(.1,3.9),(-2,5.69),(-4.6,6.62),(-6.5,6.62)]],
                  [1.36,1.28,1.19,1.08,.72],metal,9,1,3)
            orb((-s*2,5.69,z),1.22,gold,10,6)
        curve([(s,-1,1),(0,-4,3),(-s*3,-5,4)], [2.55,1.85,1.2],metal)
        finish()
        start=V((s*29.9,0,148))
        wrist=V((-32,36.5,134.7))+Quaternion((0,1,0),-.82)@V((s*6.7,0,-s*6.4))
        elbow=(start+wrist)*.5+V((s*16.4,-4,-21.5))
        part(tag+'Elbow'+side,elbow,base)
        joint(O,7.2,metal)
        finish()
        for a,b,name in [(start,elbow,'Sleeve'),(elbow,wrist,'Arm')]:
            seg=part(tag+name+side,(a+b)*.5,base)
            seg.rotation_mode='QUATERNION'
            seg.rotation_quaternion=Z.rotation_difference(xyz(b-a).normalized())
            seg.scale.z=xyz(b-a).length
            upper=name=='Sleeve'
            spindle((0,0,-50),(0,0,50),8.1 if upper else 6.3,sleeve if upper else metal)
            if not upper:
                band(30,6.15,coat,1,9)
                for z in (22,36):band(z,6.35,gold,1,1.35)
            finish()


def ear(s,r):
    p=(s*(R-2),0,0)
    for ma,prof in [(ink,[(-3,.96),(2,1)]),(gold,[(1,1.02),(2,1.07),(3,1.04),(4,.93)]),
                    (metal,[(4,.91),(5,.85),(5.6,.77)]),(bronze,[(5.6,.66),(6,.63)]),
                    (ink,[(6,.51),(6.26,.5)]),(accent,[(6.27,.34),(6.6,.29)])]:
        lathe(p,[(z,r*a) for z,a in prof],ma,24,axis=(s,0,0))
    for j in range(6):
        a=j*tau/6
        orb((s*(R+3.6),.76*r*cos(a),.76*r*sin(a)),.55,gold,8,6)
def hat():
    if rene:
        band(18,19.8,bronze,.9,.6)
        lathe(O,[(22,8),(24,7),(25,4.8),(26,4.5),(29,3),(31,3)],bronze,28)
        band(25,6,gold);band(29,3.8,gold)
        orb((0,0,32.8),3.5,mint)
        for s in [-1,1]:
            for j in range(3):
                curve([(s*(8+2*j),18,13+j*2),(s*(12+2*j),10,20.4-j*1.65),(s*(13+2*j),0,20.8-j*1.7),
                       (s*(12+2*j),-11,17-j*1.2)],.35,bronze)
    if viv:
        # Peaked cap, gilded piping and a winged lozenge.
        lathe(O,[(15.6,26),(17,28),(24,29),(28,32),(30,34),(33,33),(36,30),(38,23),(39,10)],navy,44,.93)
        orb((0,19.5,16.4),(28,18,2.2),ink,40,12)
        for z,r in [(17,28.5),(24,29.5),(30,34.2)]:band(z,r,gold if z<25 else ink,.93,.54)
        for s in [-1,1]:
            for j in range(3):
                curve([(s*2,27,20+j*1.4),(s*7,26,20.8+j*1.7),(s*(10+2*j),24,22+j*2)],
                    [.59,.57,.12],gold)
        jewel((0,27.55,22),4.1,ruby)
    if felix:
        lathe(O,[(14.4,19),(15,20.5),(22,18.7),(23,17.8),(25,13),(26,6)],pine,40,.91)
        for z,r,w,ma in [(15,21,.7,gold),(17,20.3,.27,mint),(22.1,19,.58,gold),(26,5,.9,gold)]:
            band(z,r,ma,.91,w)
        jewel((0,18.6,19.1),2.7,amber)
    if lou:
        lathe(O,[(15,24),(17,25),(24,23),(27,23),(29,21),(29.6,18),(28,14),(27,6)],wine,40,.89)
        lathe(O,[(13.6,22),(14.8,29),(16.8,32),(17.6,32),(16.8,28),(16.4,23)],ink,40,.87)
        band(19,24.88,bronze,.89,2.7)
        band(21.8,24.22,gold,.89,.42)
        for i in range(3):
            curve([(-15,17,18),(-20-i*2,16,24),(-22-i*3,14,30+i*2),(-20-i*3,12,33+i*2)],
                  [.4,1.88,1.33,.1],[ruby,amber,jade][i],10,.45)
        jewel((-16,18,20),2,amber)
def locks():
    hair=copper if isla else claret if viv else violet
    streak=bronze if isla else ruby if viv else lilac
    orb((0,-7,4),(R+3,R*.88,24),hair,32,18)
    if isla:
        orb((0,-7,24),(14,14,13),copper,32,16)
        lathe((0,-7,0),[(21,14.5),(22,15),(24,14.5)],gold)
        for i in range(10):
            a=i*tau/10
            curve([(r*cos(a),-7+r*sin(a),z) for z,r in [(24,14.3),(30,13),(35,8),(37,.45)]],
                  [.35,1.45,1,.2],bronze)
        wire([(-22,-4,21),(18,-4,30)],.57,gold)
        orb((18,-4,30),2.3,ruby)
    for s in [-1,1]:
        if not isla:
            for j in range(9):
                a=-pi/2+j*.292
                path=[]
                for i in range(11):
                    t=i/10
                    u=a+.08*sin(t*6+j)
                    r=R+1+(6 if viv else 2)*t+2.2*sin(t*pi)
                    x=r*cos(u)+(2.4*sin(t*9+1) if viv else -3*t**4)
                    path.append((s*x,r*sin(u)-6-3*t,15-t*((58+5*cos(j*2)) if viv else (32+5*s))))
                curve(path,[4,5,5.4,5.6,5.4,5.2,5,4.8,4.5,3,.35] if viv else [4,5,5,5,5,5,5,5,5,5,3],
                      hair if j%3 else streak,10,1,2)
                curve([(x+s*3.3,y+2.8,z) for x,y,z in path[2:-1]],.28,streak,6,1,2)
        # Curved temple locks and drop earrings.
        curve([(s*(R-5),9,17),(s*R,8,11),(s*(R+1),6,3),(s*(R-1),8,-6)],
              [5.5,4.3,3.4,.22],hair,12)
        x=s*(R+1.5)
        orb((x,9,-4.7),2.25,gold)
        wire([(x,9,-5),(x,10,-13)],.38,gold)
        orb((x,10,-13),(2,2,3.7),ruby if not iris else mint,12,8)
        band_p=(x,10,-10.6)
        lathe(band_p,[(-.6,1.8),(.5,1.4)],gold,12)
    if not viv:
        for i in range(4):
            pts=[(-20+i,8,1+i*1.4),(-17,14,8+i*2),(-11,17.2,10.5+i*2.55),
                 (0,17.6-i*.6,13.2+i*2.65),(10,14-i,18+i*1.92),(13,7,19+i*1.55)]
            curve(pts,[.38,2.63,3.1,3.6,3.52,1.2],hair,12)
            curve([(x,y+2.84,z) for x,y,z in pts[1:-1]],[.05,.36,.41,.08],streak)
        curve([(9,11,18),(15,12,15),(19,10,10),(20,9,3)],[3,4,4,.4],hair,14)
        if iris:
            for i in range(7):
                a=.37*i-.6
                curve([(16,18,12),(16+8*sin(a),17,12+8*cos(a)),(16+15*sin(a),16,12+15*cos(a))],
                      [.86,1.82,.3],gold if i%2==0 else jade,10)
            jewel((16,18.2,12),3.6,mint)
    else:
        for s in [-1,1]:
            curve([(0,21,15),(s*10,20,15),(s*19,16,12),(s*24,12,6)],[1.6,3.5,3.8,.2],ruby,12)
def face():
    global R
    R=[28,24,20,22,25,21][idx]
    depth=R*.88
    shell=gold if rene else silver if viv else bronze if lou else pearl
    height=[25,25,21,20,20,20][idx]
    orb(O,(R,depth,height),shell,40,26,.83 if not lou else .66)
    # The visor is built up in layers with a narrow metal reveal.
    w=R*.932
    h=11.85 if rene else 10.1 if lou else 9.25
    y=depth*.65
    d=depth*.595
    eye_x=R*.395
    front=y+d+1
    # One continuous bezel profile keeps the gilt outline crisp from all angles.
    rows=[]; rings=[]
    for scale,depth_ratio,ma in [(.78,-1,bronze),(.99,-.5,bronze),(1.06,-.1,bronze),
            (1.065,.22,bronze),(1.045,.46,bronze),(1.01,.64,gold),(.963,.733,gold),
            (.94,.766,bronze),(.92,.765,ink),(.882,.797,glass),(.8,.855,glass),
            (.68,.924,glass),(.53,.967,glass),(.36,.99,glass),(.16,1,glass),(.02,1.002,glass)]:
        rows.append([(w*scale*pw(cos(t*tau/56),.76),y+1+d*depth_ratio,2.5+h*scale*pw(sin(t*tau/56),.76)) for t in range(56)])
        if len(rows)>1:rings.extend([(ma,True)]*56)
    pos=len(styles)
    strip(rows,bronze)
    styles[pos:pos+len(rings)]=rings
    styles[-1]=(glass,False)
    for s in [-1,1]:
        ear(s,9.5 if rene else 7.3)
        x=s*eye_x
        if lou:
            ellipse((x,front+.96,2.6),7.64,7.64,.68,gold)
            curve([(s*17,front,3),(s*21,20,4),(s*24,3,5)],.52,gold)
        if not lou:
            lift=1 if s==1 or not rene else -1
            curve([(s*eye_x*.46,front-.4,7.65),(x,front-.96,9.2+lift*.61),(x*1.53,front-2.5,8.4+lift)],
                  [.49,1.02,.13],gold,10)
    if lou:
        curve([(-2.5,front+1,3.5),(0,front+1,4.3),(2.5,front+1,3.5)],.52,gold)
    if rene:
        orb((0,29,-5.4),(4,3,3.6),bronze)
        for s in [-1,1]:
            pts=[(s*x,31,z+s*x*.066) for x,z in [(0,-9),(4,-8.5),(10,-11),(16,-12),(21,-11),(24,-7),(23,-3),(20,-2),(18,-4),(19,-6),(20.5,-5.8)]]
            curve(pts,[2.6,3.95,3.08,2.55,2.13,1.69,1.32,1.05,.82,.6,.08],ink,12,.78)
            curve([(x,y+2.66,z+1) for x,y,z in pts[1:4]],[.12,.21,.08],bronze)
        curve([(-5,20.9,-16),(0,20.5,-17),(5,20.9,-16)],[.3,1,.3],amber)
    elif not isla:
        my=depth*.94
        if viv:
            orb((0,my,-8.3),(2,2,2.8),silver)
            for s in [-1,1]:
                orb((s*2,my-1,-12.1),(3,1.25,1.15),ruby,16,10,1,.18*s)
            orb((0,my-1.4,-13.3),(3.6,1.6,1.1),ruby)
        else:
            curve([(-6,my,-8.4),(-3,my+.12,-10),(0,my+.11,-10.6),(3,my+.12,-10),(6,my,-8.4)],
                  [.28,.76,.94,.76,.28],accent,10)
    if viv or isla or iris:locks()
    hat()
    finish()
    part(tag+'Eyes',(0,front,2.7),head)
    for s in [-1,1]:
        if lou:
            curve([(s*eye_x+x,0,z) for x,z in [(-4,-1.3),(-2,1.53),(0,2.1),(2,1.53),(4,-1.3)]],
                  [.58,1.35,1.55,1.35,.58],accent,10)
        else:
            narrow=viv or iris or isla
            if narrow:
                curve([(s*(eye_x+2),-.36,.3),(s*(eye_x+5),-.96,1.53),(s*(eye_x+8),-2.3,3.9)],
                      [1.4,.96,.09],accent)
            orb((s*eye_x,-.38,0),(4.6 if narrow else 2.91,1.6,2.68 if narrow else 4.96),
                accent,20,12,.83,.215*s if narrow else 0)
            orb((s*eye_x-.86,1,1.06),.76,white,10,6)
    finish()
    if isla:
        part(tag+'Lips',(0,depth*.93,-10.7),head)
        for s in [-1,1]:
            orb((s*2,0,.42),(2.8,1.19,1.05),ruby,16,10,1,.185*s)
        orb((0,-.28,-.58),(3.55,1.3,1.07),ruby)
        orb((0,1,-.16),(3.06,.5,.34),ink)
        finish()


def follow(node,target,amount=1):
    c=node.constraints.new('COPY_LOCATION')
    c.target=target
    c.influence=amount
def bar_controls():
    # Blender studio rig mirrors the game's shoulder-to-grip linkage.
    shaker=bpy.data.objects[tag+'Shaker']
    for s,side in sides:
        shoulder=part(tag+'Socket'+side,(s*29.9,0,148),base,True)
        grip=bpy.data.objects[tag+'Grip'+side]
        mid=part(tag+'Midpoint'+side,O,base,True)
        follow(mid,shoulder)
        follow(mid,grip,.5)
        pivot=part(tag+'Pole'+side,(s*16.4,-4,-21.5),mid,True)
        elbow=bpy.data.objects[tag+'Elbow'+side]
        follow(elbow,pivot)
        for a,b,label in [(shoulder,elbow,'Sleeve'),(elbow,grip,'Arm')]:
            seg=bpy.data.objects[tag+label+side]
            follow(seg,a)
            follow(seg,b,.5)
            c=seg.constraints.new('DAMPED_TRACK')
            c.target=b
            c.track_axis='TRACK_Z'
            driver=seg.driver_add('scale',2).driver
            driver.type='AVERAGE'
            v=driver.variables.new()
            v.type='LOC_DIFF'
            v.targets[0].id=a
            v.targets[1].id=b
    if lou:
        shaker.location=xyz((-19,38,152))
        shaker.rotation_euler.y=-.32
    if iris:
        shaker.location=xyz((22,39,141))
        shaker.rotation_euler.y=.73

sides=[(-1,'L'),(1,'R')]
cast=[
    ('Rene','RENÉ','Blackjack',190.4,navy,satin,gold,navy,ruby,mint),
    ('Vivienne','VIVIENNE','Baccarat',191.7,silver,navy,silver,silver,ink,mint),
    ('Isla','ISLA','Poker',173.2,pine,jade,pearl,pearl,wine,mint),
    ('Felix','FELIX','The Vesper',183.5,pine,silk,silver,silk,ruby,mint),
    ('Lou','LOU','The Break',183.5,wine,ink,bronze,silk,gold,amber),
    ('Iris','IRIS','Nectar',183.5,violet,lilac,pearl,pearl,jade,rose)]
groups=[collection('01   /   Table dealers'),collection('02   /   Mixologists')]
roots=[]
for idx,(tag,display,role,H,coat,lapel,metal,sleeve,tie,accent) in enumerate(cast):
    rene,viv,isla,felix,lou,iris=[idx==i for i in range(6)]
    coll=collection(display+'   /   '+role,groups[idx//3])
    base=part(tag,empty=True)
    roots.append(base)
    part(tag+'Body',O,base)
    jacket()
    elbows={}
    for s,side in sides:
        if idx<3:elbows[side]=dealing_arm(s)
        else:joint((s*29.9,0,148),9.45,sleeve)
    finish()
    if idx<3:
        for s,side in sides:
            part(tag+'Wrist'+side,elbows[side],base)
            palm(s)
            finish()
    else:mixer_arms()
    head=part(tag+'Head',(0,0,H),base)
    face()
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT')
    for o in coll.objects:o.select_set(True)
    bpy.context.view_layer.objects.active=base
    bpy.ops.export_scene.gltf(filepath=str(dest/(tag.lower()+'.glb')),use_selection=True,
        export_animations=False,export_yup=True,export_cameras=False,export_lights=False)
    print(tag,'triangles',sum(len(o.data.loop_triangles) for o in coll.objects if o.data))
    if idx>=3:bar_controls()
    base.location.x=(idx-2.5)*1.11
    base.rotation_euler.z=[.16,-.03,-.21,.34,.04,-.13][idx]
    head.rotation_euler.z=[-.07,.08,.11,-.16,.1,-.03][idx]
    if idx==0:bpy.data.objects['ReneWristR'].rotation_euler.z=-.59
    if idx==1:bpy.data.objects['VivienneWristL'].rotation_euler.z=.23

coll=collection('03   /   Portrait studio')
def link(label,data,p,target):
    o=bpy.data.objects.new(label,data)
    coll.objects.link(o)
    o.location=p
    o.rotation_euler=(V(target)-V(p)).to_track_quat('-Z','Y').to_euler()
    return o
def camera(label,x,z,span,dist=7,lift=.07):
    data=bpy.data.cameras.new(label)
    data.type='ORTHO';data.ortho_scale=span
    data.lens=65
    return link(label,data,(x,-dist,z+lift),(x,0,z))
def softbox(label,p,target,energy,w,h,tint):
    data=bpy.data.lights.new(label,'AREA')
    data.shape='RECTANGLE'; data.size=w;data.size_y=h
    data.color=tint;data.energy=energy
    return link(label,data,p,target)
softbox('Champagne key',(-3.5,-4,5.2),(0,0,1.4),670,4,2,(1,.78,.58))
softbox('Skylight',(4,-3.5,3),(0,0,1.4),430,2,4,(.63,.81,1))
softbox('Overhead rim',(0,.87,3.8),(0,0,1.5),650,7,.45,(1,.68,.42))
softbox('Footlight',(0,-4,.2),(0,0,1.6),210,6,.42,(1,.92,.89))
back=mat('Backdrop • petrol','081E2C',0,.95)
back.node_tree.nodes['Principled BSDF'].inputs['Specular IOR Level'].default_value=.08
lines=mat('Inlay • old gold','775130',.44,.4)
part('Cyclorama')
strip([[(-900,-y,z),(900,-y,z),(900,-y-2,z-2),(-900,-y-2,z-2)] for y,z in [(-700,-.1),(100,-.1),(130,4),(150,20),(160,40),(162,550)]],back,False)
for i in range(6):
    x=(i-2.5)*111
    for r in (50,52):
        wire([(x-r,-159,0)]+[(x-r*cos(t*pi/40),-159,181+r*sin(t*pi/40)) for t in range(41)]+[(x+r,-159,0)],.24,lines,6)
    for s in [-1,1]:
        for j in range(3):
            wire([(x+s*(36+j*4),-159,14),(x+s*(36+j*4),-159,197-j*6)],.2,lines,6)
    jewel((x,-158,224),2.5,lines)
finish()
sc.camera=camera('00   /   The full cast',0,1.17,6.91,lift=.61)
dealers=camera('01   /   Table dealers',-1.665,1.632,3.33,lift=.51)
mixers=camera('02   /   Bar team',1.665,1.605,3.37,lift=.51)
for idx,r in enumerate(roots):
    camera('Portrait   /   '+r.name,r.location.x,1.63,1.27,lift=.2)
sc.render.resolution_x=2960;sc.render.resolution_y=1160
bpy.ops.object.select_all(action='DESELECT')
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.color_type='MATERIAL'
            space.shading.show_cavity=True
            space.overlay.show_overlays=False
            space.region_3d.view_perspective='CAMERA'
            space.region_3d.view_camera_zoom=11
guide=bpy.data.texts.new('House staff   /   Read me')
guide.write("""CASINO ROYALE    /    HOUSE STAFF

Each collection contains one independently poseable automaton. The empty at
floor level moves the whole model. Rotate Head and Wrist objects locally.
Scale Eyes or IslaLips along local Z to change the expression. Bar hands are
parented to the shaker. Move the Shaker object to pose the attached hands
and arms. Adjust Pole objects to redirect the elbow bends if necessary.

The first camera frames all six. The two group cameras use a 2:1 frame.
The six single portraits use a 4:5 frame. The studio is separate from the cast.
Individual game meshes are exported at the origin before the studio poses.
""")
sc.render.filepath='//../previews/staff.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'dev/House Staff.blend'),compress=True)
if 'preview' in sys.argv:
    prefs=bpy.context.preferences.addons['cycles'].preferences
    try:
        prefs.compute_device_type='OPTIX'
        prefs.get_devices()
        if any(d.type=='OPTIX' for d in prefs.devices):
            for d in prefs.devices:d.use=d.type=='OPTIX'
            sc.cycles.device='GPU'
    except Exception as err:print(err)
    for label,cam in [('dealers',dealers),('mixologists',mixers),('staff',sc.camera)]:
        sc.camera=cam
        sc.render.resolution_x,sc.render.resolution_y=(2960,1160) if label=='staff' else (2160,1080)
        if 'draft' in sys.argv:
            sc.render.resolution_percentage=60
            sc.cycles.samples=5
        sc.render.filepath=str(root/('previews/'+label+'.png'))
        bpy.ops.render.render(write_still=True)

