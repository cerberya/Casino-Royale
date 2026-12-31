"""Blender 5.1. Run in background with factory startup. Measurements below are millimetres."""
import bpy, math, sys, os, json
from mathutils import Vector
from math import cos,sin,tau,pi,radians,hypot
from pathlib import Path
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.name="Royale  |  R66"
sc.unit_settings.system='METRIC'
sc.unit_settings.length_unit='MILLIMETERS'
bpy.context.preferences.filepaths.save_version=0
def collection(name,owner=None):
    c=bpy.data.collections.new(name)
    (owner or sc.collection).children.link(c)
    return c
asset=collection('01   ROYALE    /    Blender')
group=collection('Casework',asset)
def vec(p):return Vector(p)*.001
def rgba(h):
    def linear(c):
        x=c/255
        return x/12.92 if x<.04045 else ((x+.055)/1.055)**2.4
    return tuple(linear(c) for c in bytes.fromhex(h))+(1.0,)
def mat(name,color,metal=0,rough=.36,img=None,gloss=None,normal=None,coat=0,glow=0):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    m.diffuse_color=rgba(color)
    n=m.node_tree.nodes
    l=m.node_tree.links
    bs=n.get('Principled BSDF')
    for k,v in [('Base Color',m.diffuse_color),('Metallic',metal),('Roughness',rough),('Coat Weight',coat),
                ('Coat Roughness',.22),('Emission Color',m.diffuse_color if glow else (0,0,0,1)),('Emission Strength',glow)]:
        bs.inputs[k].default_value=v
    def tex(file,y):
        a=n.new('ShaderNodeTexImage')
        a.image=bpy.data.images.load(str(D/'maps'/(file+'.png')),check_existing=True)
        a.location=(-720,y)
        if file!=img:a.image.colorspace_settings.name='Non-Color'
        a.image.pack()
        return a.outputs['Color']
    if img:l.new(tex(img,335),bs.inputs['Base Color'])
    if gloss:l.new(tex(gloss,20),bs.inputs['Roughness'])
    if normal:
        t=n.new('ShaderNodeNormalMap');t.location=(-345,-290)
        l.new(tex(normal,-290),t.inputs['Color'])
        l.new(t.outputs[0],bs.inputs['Normal'])
    return m
wood=mat('Oiled American walnut','81411e',0,.35,'American walnut','Satin finish',coat=.20)
jade=mat('Petrol blue enamel','104543',.32,.31,coat=.24)
badge=mat('R66 | Cloisonne','103735',.18,.34,'Enamel marque',coat=.18)
lp=mat('LP | Concentric cut','161821',.04,.28,'Carbon grooves','Groove gloss','Microcut')
paper=mat('Side A | After the Last Hand','1c746d',0,.58,'Royale Records')
gold=mat('Brass | Turned','e8ba71',.88,.25)
glint=mat('Brass | Highlights','f5d391',.9,.18)
bronze=mat('Brass | Recess','86633c',.84,.34)
silver=mat('Spun aluminium','c2c7ce',.87,.265)
chrome=mat('Polished nickel','e1e7ed',.95,.155)
black=mat('Black anodised alloy','20262b',.64,.285)
ebony=mat('Bakelite','111419',.09,.25,coat=.13)
rubber=mat('Vibration isolation','16161b',0,.58)
ink=mat('Ivory | Dial markings','fbe3b7',.08,.38)
red=mat('Vermilion | Cartridge','c2341c',.08,.26,coat=.32)
amber=mat('Amber | Pilot','fa5c0a',.06,.19,glow=3.5)
def obj(name,data,pos,parent):
    o=bpy.data.objects.new(name,data);group.objects.link(o)
    o.location=vec(pos)
    if parent:
        o.parent=parent
        o.location -= origins[parent]
    return o
origins={}
def pivot(name,pos=(0,0,0),parent=None):
    o=obj(name,None,pos,parent)
    origins[o]=vec(pos)
    o.empty_display_size=.01
    return o
root=pivot("ROYALE   R66")
par=root
def mesh(name,points,faces,material,pos=(0,0,0),smooth=False):
    me=bpy.data.meshes.new(name)
    me.from_pydata([vec(v) for v in points],[],faces)
    me.update()
    o=obj(name,me,pos,par)
    if material:me.materials.append(material)
    if smooth:me.polygons.foreach_set('use_smooth',[True]*len(faces))
    return o
def uvmap(o,fn):
    a=o.data
    uv=a.uv_layers.new(name="Surface")
    for f in a.polygons:
        for k in f.loop_indices:
            i=a.loops[k].vertex_index
            p=a.vertices[i].co*1000
            uv.data[k].uv=fn(p.x,p.y,p.z,f,i)
def bevel(o,b,s=3):
    if b:
        m=o.modifiers.new('Machined edge','BEVEL');m.width=.001*b;m.segments=s
        m.limit_method='ANGLE';m.angle_limit=.57;m.harden_normals=True
        w=o.modifiers.new('Face normals','WEIGHTED_NORMAL')
        w.keep_sharp=True
    return o
def block(name,pos,size,m,b=0,corner=0,angle=0):
    x,y,z=[a*.5 for a in size]
    if corner:
        r=min(corner,x,y)
        xy=[]
        for j,(u,v) in enumerate([(x-r,y-r),(-x+r,y-r),(-x+r,-y+r),(x-r,-y+r)]):
            for k in range(11):
                a=pi*.5*(j+k/10)
                xy.append((u+r*cos(a),v+r*sin(a)))
    else:xy=[(x,y),(-x,y),(-x,-y),(x,-y)]
    n=len(xy)
    points=[(u,v,h) for h in (-z,z) for u,v in xy]
    faces=[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    faces+= [tuple(reversed(range(n))),tuple(range(n,2*n))]
    o=mesh(name,points,faces,m,pos)
    o.rotation_euler.z=angle
    if corner:
        for f in list(o.data.polygons)[:n]:f.use_smooth=True
    if m==wood:
        L=[0]
        for a,c in zip(xy,xy[1:]+xy[:1]):L.append(L[-1]+hypot(c[0]-a[0],c[1]-a[1]))
        def veneer(u,v,h,f,i):
            if f.index>=n:return .5+u/720,.50+v/382
            k=L[n] if i%n==0 and f.index==n-1 else L[i%n]
            return k/L[-1],.5+h/105
        uvmap(o,veneer)
    if m==badge:uvmap(o,lambda u,v,h,f,i:(.5+u/(2*x),.5+h/(2*z)))
    return bevel(o,b)
def lathe(name,pos,profile,m,N=64,axis=None,close=False,ripple=0):
    points=[]
    for r,z in profile:
        points.extend([((r-(i%2)*ripple)*cos(tau*i/N),(r-(i%2)*ripple)*sin(tau*i/N),z) for i in range(N)])
    faces=[];flat=[]
    for k in range(len(profile) if close else len(profile)-1):
        lo=k*N;hi=((k+1)%len(profile))*N
        for i in range(N):
            j=(i+1)%N
            faces.append((lo+i,lo+j,hi+j,hi+i))
            if ripple or abs(profile[k][1]-profile[hi//N][1])<.00001:flat.append(len(faces)-1)
    if not close:
        flat+=[len(faces),len(faces)+1]
        faces+=[tuple(reversed(range(N))),tuple(range(len(points)-N,len(points)))]
    o=mesh(name,points,faces,m,pos,True)
    for i in flat:o.data.polygons[i].use_smooth=False
    if axis is not None:o.rotation_euler=Vector(axis).to_track_quat('Z','Y').to_euler()
    return o
def cyl(name,pos,r,h,m,b=.25,N=48,axis=None):
    d=h/2;b=min(d*.97,r*.8,b)
    profile=[(r-b,-d),(r,-d+b),(r,d-b),(r-b,d)] if b else [(r,-d),(r,d)]
    return lathe(name,pos,profile,m,N,axis)
def ring(name,pos,r,w,h,m,N=96):
    return lathe(name,pos,[(r,-h/2),(r,h/2),(r-w,h/2),(r-w,-h/2)],m,N,close=True)
def rod(name,a,c,r,m,b=.18,N=32):
    v=Vector(c)-Vector(a)
    return cyl(name,(Vector(c)+Vector(a))*.5,r,v.length,m,b,N,v)
def tube(name,pts,r,m,N=16):
    vs=[];fs=[]
    pts=list(map(Vector,pts))
    for k,p in enumerate(pts):
        d=(pts[min(len(pts)-1,k+1)]-pts[max(0,k-1)]).normalized()
        X=d.cross(Vector((0,0,1))).normalized()
        Y=d.cross(X)
        for i in range(N):
            a=tau*i/N
            vs.append(p+r*(X*cos(a)+Y*sin(a)))
            if k:
                a1=(k-1)*N+i;a2=(k-1)*N+(i+1)%N
                fs.append((a1,a2,a2+N,a1+N))
    return mesh(name,vs,fs,m,smooth=True)
def screw(x,y,z,r=2.35,turn=.62):
    cyl("Countersink",(x,y,z+.13),r,.55,silver,.19,20)
    block("Slot",(x,y,z+.415),(r*1.51,r*.24,.055),black,0,angle=turn)
def print_line(label,x,y,z,size,width=1,inkmat=ink):
    data=bpy.data.curves.new("Legend","FONT")
    data.body=label;data.size=size*.001;data.space_character=width
    data.align_x='CENTER';data.align_y='CENTER'
    data.resolution_u=3
    data.materials.append(inkmat)
    o=obj(label,data,(x,y,z),par)
    return o

# Floating plinth and four stepped rubber isolation mounts.
for x in (-188,188):
    for y in (-140,140):
        lathe("Isolator",(x,y,0),[(18,0),(21,2),(21,6),(20,7),(20,10),(22,11),(22,15)],rubber,40)
        cyl('Foot | accent',(x,y,11.8),22.1,1.8,gold,.25,40)
block('Shadow base',(0,0,17),(438,344,8),black,1.7,16)
block('Foot rail',(0,0,21),(449,355,5),ebony,1.4,19)
block('Lower brass inlay',(0,0,23.95),(454,360,2.9),gold,.65,20)
block('Walnut | Wraparound veneer',(0,0,46.5),(458,364,42.8),wood,3.4,21)
block('Deck | Reveal',(0,0,67.95),(438,344,1.6),ebony,.55,14)
block('Deck | Brass pinstripe',(0,0,68.72),(436,342,1.35),glint,.38,13.5)
block('Motor board',(0,0,69.56),(432,338,1.68),jade,.54,12)
for x in (-205,205):
    for y in (-157,157):screw(x,y,70.4,2.6,.029*(x+y))
block('Nameplate | Bezel',(146,-182.49,46.5),(89,2,19.4),gold,.75)
block('Nameplate | Enamel',(146,-183.52,46.5),(85,.41,16.4),badge,.15)
# Recessed rear connectors
block('Rear terminal block',(99,182,46),(143,3.5,29),ebony,1.45)
for x,m in [(60,red),(86,ink)]:
    for y,rad,h,ma in [(184,8.3,2,m),(187,5.95,6,gold),(190.2,4.65,.55,ebony),(190.6,3.2,.57,gold),(191,1.7,.4,black)]:
        cyl('Line output',(x,y,46),rad,h,ma,.19,32,(0,1,0))
rod("Earth terminal",(122,182,46),(122,195,46),3.05,gold)
rod("Earth terminal cap",(122,188,46),(122,194,46),6.75,black)
block("DC input",(151,184,46),(17,3,16),black,1)
rod('DC socket',(151,184,46),(151,186,46),5.7,rubber)
rod('DC pin',(151,184,46),(151,186.5,46),1.3,silver)

# The LP is removable. Its parent axis rotates about the bearing.
group=collection('Drive and record',asset)
X,Y=-48,3
cyl('Bearing well',(X,Y,71.2),157,2.3,ebony,.5,160)
ring('Well | trim',(X,Y,72.4),157,.98,.64,bronze,160)
cyl('Drive boss',(X,Y,73.1),135,4.2,black,.8,128)
par=rotor=pivot('Platter | turn Z',(X,Y,75),root)
lathe('Platter | spun rim',(X,Y,75),[(151,-1),(154,.4),(154,2),(153.5,2.5),(153.5,10),(154,10.5),(154,12),(152.5,13)],silver,192)
cyl('Rim | dark inset',(X,Y,81.25),153.7,5.2,black,.11,192)
ring('Rim | bright cut',(X,Y,81.25),153.85,.4,.8,glint,192)
cyl('Platter mat',(X,Y,89.4),151.2,3,rubber,.5,192)
cyl('Center pin',(X,Y,95),3.55,16,chrome,1,36)
par=disc=pivot('LP | lift along Z',(X,Y,91.9),rotor)
v=lathe('12 inch | 33 rpm',(X,Y,91.9),[(149.6,-1),(150,-.6),(150,.6),(149.6,1),(3.7,1),(3.7,-1)],lp,256,close=True)
def radial(u,v,z,f,i):
    a=math.atan2(v,u)/tau%1
    # UV increases outwards across the bands. Wrap the angular coordinate at one seam.
    return (hypot(u,v)/150,1 if f.index%256==255 and i%256==0 else a)
uvmap(v,radial)
v=ring('Side A',(X,Y,93.036),50,46.35,.26,paper,160)
uvmap(v,lambda u,v,z,f,i:(.5+u/100,.5+v/100))

# Twin brass dials with individual scalloped grips and printed scales.
group=collection("Controls and lettering",asset)
par=root
for x,r,angle,word in [(127,14,0,'S P E E D'),(178,19,.71,'V O L U M E')]:
    y=-117
    cyl("Bakelite bezel",(x,y,71.7),r+2.2,2.6,ebony,.57,64)
    ring("Witness ring",(x,y,73),r+1.25,.83,.9,gold,80)
    cyl("Recess",(x,y,73.7),r-1.2,2.2,bronze,.23,64)
    par=pivot('Dial | '+word.replace(' ',''),(x,y,74),root)
    lathe("Knurled grip",(x,y,74),[(r-.8,0),(r,1.15),(r,13.3),(r-.65,14.35)],gold,144,ripple=.49)
    cyl("Turned brass face",(x,y,88.3),r-.6,1.25,glint,.56,72)
    cyl("Brushed insert",(x,y,89),r-2,.45,gold,.18,72)
    block('Dial pointer',(x-sin(angle)*(r-5),y+cos(angle)*(r-5),89.28),(1.25,7,.15),black,.04,angle=angle)
    par=root
    print_line(word,x,y-29,70.52,4.5,1.05)
    if r==14:
        for a,num in [(.89,'OFF'),(0,'33'),(-.89,'45')]:
            print_line(num,x-23*sin(a),y+23*cos(a),70.52,5.3,1.1)
    else:
        for k in range(-10,11):
            a=k*.224
            h=3.4 if k%5==0 else 1.6
            block('Index',(x-24*sin(a),y+24*cos(a),70.5),(.62,h,.12),ink,angle=a)
# Separate start control
x,y=-184,-132
cyl('Start bezel',(x,y,71.4),13,2.3,ebony,.46,64)
ring('Start | rim',(x,y,72.6),12,1.3,1.26,gold,64)
cyl('Start | plunger',(x,y,73.85),10,3.9,silver,.96,64)
cyl('Start | cap',(x,y,75.7),8.5,.62,black,.25,48)
ring('Run light | collar',(x,y+20,71.15),3.1,.8,1.9,gold,36)
cyl('Run light',(x,y+20,71.6),2.24,2.3,amber,.91,32)
print_line('START   /   STOP',x,y-19.5,70.53,3.7,1.15)

# Pickup assembly. The gimbal turns horizontally and the wand lifts on its axle.
group=collection("Tonearm and cartridge",asset)
A=Vector((152,94,117))
d=Vector((.47,.88266,0)).normalized()
e=Vector((d.y,-d.x,0))
def on(t):return A+t*d
def axial(name,t,r,h,m,b=.4,N=48):
    return cyl(name,on(t),r,h,m,b,N,d)
for z,r,h,m in [(71.7,36,3,ebony),(73.8,34.8,1.9,gold),(77.5,32.5,6,black),
                  (81,30.1,2,silver),(85,23,7,ebony),(88.5,22.9,1,gold),(95,19,12,black)]:
    cyl('Pillar | mount',(A.x,A.y,z),r,h,m,.6,72)
for i in range(3):
    a=2*pi*i/3
    screw(A.x+26.8*sin(a),A.y+26.8*cos(a),82,2.15,a)
par=pan=pivot('Arm | swing Z',A,root)
cyl('Yoke base',(152,94,101),17,7,silver,.7,56)
for side in [-1,1]:
    center=A+e*15.6*side
    block('Gimbal | fork',(center.x,center.y,112.5),(5.8,17.5,25.4),black,1.8,angle=-.49)
    cyl('Gimbal | bearing',center,9.95,6.2,black,.72,56,e)
    cyl('Gimbal | brass washer',A+e*18.8*side,7.85,1.5,gold,.47,48,e)
    cyl('Gimbal | pivot',A+e*19.72*side,5.15,1.8,silver,.46,48,e)
    cyl('Gimbal | hex socket',A+e*20.67*side,2.53,.25,black,0,6,e)
par=lift=pivot('Arm | stylus lift',A,pan)
cyl("Azimuth axle",A,4.85,31,chrome,.45,48,e)
axial('Bearing block',0,11.27,30,black,1)
axial('Nose cap',-14.5,10.8,4,gold)
axial('Arm ferrule',-19,7.8,6,silver)
axial('Wand seal',-22,6.28,2,black)
axial('Tracking shaft',35,6.4,47,chrome)
axial("Balance | scale",28.3,17,9,ebony,.6,72)
axial('Balance | trim',32.75,17.45,1.5,glint,.3,72)
axial('Balance | steel',45.3,17.6,24,silver,1.1,72)
axial('Balance | end',57.6,15.9,1.8,ebony,.62)
axial('Balance | cap',58.4,7.55,2.1,gold)
for t in (37.4,39.2,51.6,53.4):
    axial("Balance | grooves",t,17.68,.56,black,.12,64)
# markings are flush with the calibration drum
for i in range(32):
    a=tau*i/32
    v=e*cos(a)+Vector((0,0,sin(a)))
    p=on(24.5)+17.06*v
    rod('Balance | witness',p,p+d*(5.7 if i%4==0 else 2.65),.33,ink,.05,6)
F=Vector((69,-47,114))
f=Vector((.79,.613,0)).normalized();g=Vector((f.y,-f.x,0))
p0=on(-18);p1=p0-71*d;p2=F+59*f
def bez(t):
    b=1-t
    return b**3*p0+3*b*b*t*p1+3*b*t*t*p2+t**3*F
tube('J arm | nickel',[bez(i/48) for i in range(49)],4.68,silver,32)
for off,r,h,m in [(6,5.48,5,chrome),(1,6.18,7,ebony),(-2,6.27,1.5,glint),(-7,5.87,8,black)]:
    cyl('Bayonet',F+off*f,r,h,m,.21,48,f)
def shellpt(s,x,z):
    p=F-s*f+x*g
    return Vector((p.x,p.y,z))
def shell(name,t,x,z,sz,m,b):
    return block(name,shellpt(t,x,z),sz,m,b,angle=-math.atan2(f.x,f.y))
shell("Headshell",25,0,114,(18,34,6),ebony,1.65)
shell("Pickup | brass rail",24,0,110.4,(16.6,32,1.8),gold,.5)
shell("Moving magnet",27,0,105.5,(15,25,9),black,1.45)
shell("Stylus | vermilion",32,0,100,(13,16,4.4),red,.87)
shell("Cantilever seat",30,0,97.5,(8,6,2.2),ebony,.5)
rod("Needle",shellpt(31,0,97),shellpt(38,0,93.60),.61,silver,.096,12)
rod("Diamond",shellpt(38,0,93.7),shellpt(38,0,92.93),.28,chrome,.08,8)
for sign in [-1,1]:
    p=shellpt(27,sign*5,117)
    screw(p.x,p.y,p.z,1.85,-.91)
for t in (16,20,24,28,32,36):shell('Headshell | flute',t,0,117.03,(2,.8,.17),black,.055)
tube('Finger lift',[shellpt(18,5,113),shellpt(18,11,114),shellpt(17,15,116),
                    shellpt(13,20,126),shellpt(10,23,128),shellpt(6,27,128)],1.19,chrome)
rod('Finger lift | grip',shellpt(10,23,128),shellpt(-1,34,128),1.82,ebony,.62)
par=root
# Cue lever, height adjuster and V rest for the arm
for z,r,h,m in [(71.7,11.6,3,black),(74,9,2,gold),(84.1,5.3,19,silver),(95,6.3,5,ebony)]:
    cyl("Cue pedestal",(184,43,z),r,h,m,.54)
rod('Cue lever',(184,43,96),(188,15,105),1.52,chrome)
rod('Cue knob',(187.2,21,103),(189,9,107),2.61,ebony,.9)
print_line('C U E',184,24,70.51,4.4,1.2)
for z,r,h,m in [(71,10,2,black),(72.6,8.9,1.6,gold),(76,7.5,6,ebony),(92,3.6,27,chrome),(105,5.5,7.2,black)]:
    cyl("Arm rest",(152,-34,z),r,h,m,.43,36)
block('Arm rest | cradle',(152,-34,109),(21,6.5,5.5),ebony,1.53)
for side in (-1,1):block('Arm rest | horn',(152+8.3*side,-34,114.5),(4.5,6.5,12.2),ebony,1.56)
rod('Latch',(160.5,-34,118),(160.5,-34,125),1.62,silver)
rod('Latch | catch',(161,-34,125),(148,-34,125),1.58,silver)
# Convert ink on the control board to outlines for interchange.
bpy.context.view_layer.update()
bpy.ops.object.select_all(action='DESELECT')
for o in list(asset.all_objects):
    if o.type=='FONT':
        o.select_set(True)
        bpy.context.view_layer.objects.active=o
bpy.ops.object.convert(target='MESH')
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=None
for o in asset.all_objects:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(D/'Blender.glb'),export_format='GLB',use_selection=True,
                          export_apply=True,export_yup=True,export_animations=False,export_image_format='AUTO')
bpy.ops.object.select_all(action='DESELECT')

def studio(center=(0,0,0),double=False):
    global group,par
    par=None
    group=collection('03   Photography   /   F12')
    world=bpy.data.worlds.new('Soft grey studio')
    sc.world=world
    world.use_nodes=True
    world.node_tree.nodes['Background'].inputs[0].default_value=(.49,.56,.63,1)
    world.node_tree.nodes['Background'].inputs[1].default_value=.46
    matte=mat('Seamless','cecac2',0,.83)
    block("Sweep",(0,0,-7),(20000,20000,14),matte)
    def light(name,p,aim,area,power,col):
        data=bpy.data.lights.new(name,'AREA')
        o=obj(name,data,p,None)
        data.shape='RECTANGLE'
        data.size=area[0]*.001;data.size_y=area[1]*.001
        data.energy=power
        data.color=col
        o.rotation_euler=(vec(aim)-o.location).to_track_quat('-Z','Y').to_euler()
    light('01 Key',(-530,-475,970),(0,0,0),(780,570),17,(1,.89,.75))
    light('02 Rim',(440,620,820),(0,0,0),(175,780),13,(.78,.90,1))
    light('03 Glint',(-650,542,487),(0,0,55),(76,540),3.2,(1,.92,.82))
    light('04 Fill',(900,-520,401),(0,0,46),(250,760),7,(.8,.89,1))
    light('06 Edge',(125,395,1070),(0,0,50),(610,64),4,(1.,.96,.91))
    light('05 Silk',(-960,203,421),(0,0,45),(110,710),6,(1,.81,.62))
    def camera(name,angle,elevation,scale,h):
        data=bpy.data.cameras.new(name)
        a=radians(angle);b=radians(elevation)
        look=Vector((cos(b)*sin(a),-cos(b)*cos(a),sin(b)))
        cam=obj(name,data,Vector((0,0,h))+1700*look,None)
        cam.rotation_euler=(look*-1).to_track_quat('-Z','Y').to_euler()
        data.type='PERSP'
        data.lens=95
        data.ortho_scale=scale*.001
        return cam
    sc.camera=camera('Listening position',0 if double else 26,36,1250 if double else 635,53)
    sc.render.engine='CYCLES'
    sc.cycles.samples=64;sc.cycles.use_denoising=True
    sc.cycles.max_bounces=7;sc.cycles.sample_clamp_indirect=8
    sc.render.resolution_x,sc.render.resolution_y= (2800,1160) if double else (1800,1360)
    sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG'
    sc.render.image_settings.color_mode='RGB'
    sc.view_settings.view_transform='AgX'
    sc.view_settings.look='AgX - Medium High Contrast'
    sc.view_settings.exposure=-.24
    # Keep lights and floor out of the modelling view, available in renders.
    bpy.context.view_layer.update()
    for ob in group.objects: ob.hide_set(True)
    return sc.camera
def setup_view(double):
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type!='VIEW_3D':continue
            sp=area.spaces.active
            sp.clip_start=.001
            if screen.name.startswith('Layout'):
                sp.overlay.show_overlays=False
                sp.shading.type='MATERIAL'
                sp.shading.studio_light='studio.exr'
                sp.shading.studiolight_background_alpha=0
                sp.shading.studiolight_rotate_z=.57
            r=sp.region_3d
            r.view_rotation=sc.camera.rotation_euler.to_quaternion()
            r.view_location=(0,0,.055)
            r.view_distance=1.02 if double else .554
            r.view_perspective='ORTHO'
def gpu():
    try:
        prefs=bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type='OPTIX'
        devices=prefs.get_devices_for_type('OPTIX')
        for d in devices:d.use=d.type=='OPTIX'
        if any(d.use for d in devices):sc.cycles.device='GPU'
    except Exception as e:print('CPU rendering',e)
def render(name,width,height,samples=52):
    sc.render.resolution_x=width;sc.render.resolution_y=height
    sc.cycles.samples=samples
    sc.render.filepath=str(D/(name+'.png'))
    bpy.ops.render.render(write_still=True)
def save(name):
    bpy.context.view_layer.update()
    bpy.ops.wm.save_as_mainfile(filepath=str(D/(name+'.blend')),compress=True)
cam=studio()
setup_view(False)
save('Blender')
gpu()
test='test' in sys.argv
def single(name):
    if test:render(name+'_test',1100,820,16)
    else:render(name,2048,1536,72)
single('Blender')
# Only a uniform scale and translation are applied to the Tripo source.
tripo=collection('02   STUDIO    /    Tripo H3.5')
group=tripo
par=None
tripo_root=pivot('TRIPO   H3.5')
before=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(D/'Tripo.glb'),import_pack_images=True)
imported=set(bpy.data.objects)-before
for ob in imported:
    for owner in list(ob.users_collection):owner.objects.unlink(ob)
    tripo.objects.link(ob)
    if ob.parent is None:ob.parent=tripo_root
    if ob.type=='MESH':ob.name='Record player | Tripo'
bpy.context.view_layer.update()
coords=[o.matrix_world @ Vector(v) for o in imported if o.type=='MESH' for v in o.bound_box]
w=max(p.x for p in coords)-min(p.x for p in coords)
factor=.458/w
tripo_root.scale=(factor,)*3
tripo_root.location=Vector((0,0,-min(p.z for p in coords)*factor))
print('Tripo scale',factor, list(tripo_root.location))
asset.hide_render=True
single('Tripo')
asset.hide_render=False
if not test:
    # Equivalent plan views from above with matched lighting.
    cam.data.type='ORTHO';cam.data.ortho_scale=.55
    cam.location=(0,0,1.6);cam.rotation_euler=(0,0,0)
    tripo.hide_render=True
    render('Blender_top',1920,1536,48)
    tripo.hide_render=False
    asset.hide_render=True
    render('Tripo_top',1920,1536,48)
    asset.hide_render=False
    for name,deg,el,scale,elev in [('front',0,10,.55,.1),('back',-153,19,.637,.070)]:
        phi,theta=radians(deg),radians(el)
        v=Vector((sin(phi)*cos(theta),-cos(phi)*cos(theta),sin(theta)))
        cam.location=Vector((0,0,elev))+1.7*v
        cam.rotation_euler=(-v).to_track_quat('-Z','Y').to_euler()
        cam.data.ortho_scale=scale
        tripo.hide_render=True
        render('Blender_'+name,1920,1200,44)
        tripo.hide_render=False
        asset.hide_render=True
        render('Tripo_'+name,1920,1200,44)
        asset.hide_render=False
# One stage with both models. Leave real mesh hierarchies editable.
root.location.x=-.309;tripo_root.location.x=.309
for ob in [root,tripo_root]:ob.rotation_euler.z=-radians(26)
cam.data.type='ORTHO';cam.data.ortho_scale=1.24
cam.location=(0,-1.3,1.03)
cam.rotation_euler=(Vector((0,0,.063))-cam.location).to_track_quat('-Z','Y').to_euler()
sc.name='A – Blender      B – Tripo'
sc.render.resolution_x=2880;sc.render.resolution_y=1230
sc.render.filepath='//Both.png'
sc.cycles.samples=64
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=None
setup_view(True)
for i in bpy.data.images:
    if i.source=='FILE' and not i.packed_file:i.pack()
save('Compare')
if test:render('pair_test',1500,640,10)
else:render('Compare',2700,1152,68)
