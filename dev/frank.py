"""Frank | Casino Royale. Run in Blender with --background --factory-startup.
Construction dimensions are in cm. All geometry and bones are stored in meters.
"""
import bpy, math, sys
from pathlib import Path
from mathutils import Vector as V, Quaternion
from math import sin, cos, pi, exp, radians as rad
root=Path(__file__).resolve().parents[1]
test='test' in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
sc.name='FRANK  /  Casino Royale'
sc.unit_settings.system='METRIC'
def coll(name,parent=None):
    c=bpy.data.collections.new(name)
    (parent or sc.collection).children.link(c)
    return c
hero=coll('FRANK   |   Automaton host')
rigcol=coll('00   •   Pose controls',hero)
head=coll('01   •   Head & optics',hero)
body=coll('02   •   Shirt & waistcoat',hero)
coat=coll('03   •   Dinner jacket',hero)
arms=coll('04   •   Sleeves & cuffs',hero)
hands=coll('05   •   Articulated hands',hero)
legs=coll('06   •   Trousers',hero)
feet=coll('07   •   Oxfords',hero)
stage=coll('STUDIO   |   Lighting & cameras')
def linear(h):
    return tuple(((a/255+.055)/1.055)**2.4 if a>10 else a/3294.6 for a in bytes.fromhex(h))+(1,)
def mat(name,h,metal=0,rough=.4,glow=0,cloth=False,grain=0):
    m=bpy.data.materials.new(name); m.use_nodes=True
    m.diffuse_color=linear(h); m.metallic=metal; m.roughness=rough
    N=m.node_tree.nodes; L=m.node_tree.links
    bs=N.get('Principled BSDF')
    for k,a in [('Base Color',linear(h)),('Metallic',metal),('Roughness',rough),('Emission Color',linear(h)),('Emission Strength',glow)]:
        bs.inputs[k].default_value=a
    if cloth:
        bs.inputs['Sheen Weight'].default_value=.17
        bs.inputs['Sheen Tint'].default_value=linear(h)
    if grain or cloth:
        tc=N.new('ShaderNodeTexCoord'); tc.location=(-720,0)
        noise=N.new('ShaderNodeTexNoise');noise.location=(-490,0)
        L.new(tc.outputs['Object'],noise.inputs[0])
        noise.inputs['Scale'].default_value=1550 if cloth else 620
        noise.inputs['Detail'].default_value=2
        b=N.new('ShaderNodeBump'); b.location=(-220,0)
        b.inputs['Strength'].default_value=grain or .18
        b.inputs['Distance'].default_value=.00027
        L.new(noise.outputs[0],b.inputs['Height']);L.new(b.outputs[0],bs.inputs['Normal'])
    return m
iv=mat('Parchment  /  ivory barathea','F2D9B4',0,.55,cloth=True)
lap=mat('Champagne  /  silk faille','E7BF94',.09,.36,cloth=True)
edge=mat('Buff  /  edge thread','986744',0,.49)
white=mat('Linen  /  dress shirt','FFF6E4',0,.5,cloth=True)
tr=mat('Ink  /  worsted wool','20202A',0,.56,cloth=True)
vest=mat('Noir  /  brocade','292531',0,.46,cloth=True)
silk=mat('Jet  /  silk satin','15141F',.12,.32,cloth=True)
black=mat('Ebony  /  hard rubber','100E14',.09,.42)
boot=mat('Black  /  patent calf','16131A',.21,.22,grain=.09)
laces=mat('Waxed silk','373038',.05,.42)
red=mat('Oxblood  /  pocket silk','A30923',.13,.39,cloth=True)
red2=mat('Garnet  /  silk reverse','700E21',.05,.37,cloth=True)
brass=mat('18k  /  polished trim','F2B462',.91,.21)
rose=mat('Cognac  /  antique brass','A55F36',.86,.29,grain=.12)
chrome=mat('Pale gold  /  spun shell','E4C19C',.76,.305,grain=.15)
pale=mat('Porcelain  /  baked enamel','F7DBB4',.38,.24,grain=.06)
gun=mat('Blued steel  /  actuators','34313B',.81,.245)
visor=mat('Obsidian  /  glass','100F19',.42,.185)
light=mat('Amber  /  tungsten','FF6911',.12,.24,2.2)
core=mat('Honey  /  luminous opal','FFB740',.05,.28,4.1)
Z=V((0,0,1)); X=V((1,0,0));Y=V((0,1,0))
def unit(v):return V(v).normalized()
def mix(a,b,t):return a*(1-t)+b*t
def smooth(t):
    t=min(1,max(0,t));return t*t*(3-2*t)
def lookup(rows,z):
    if z<=rows[0][0]:return rows[0][1:]
    for a,b in zip(rows,rows[1:]):
        if z<=b[0]:return [mix(x,y,(z-a[0])/(b[0]-a[0])) for x,y in zip(a[1:],b[1:])]
    return rows[-1][1:]
def span(n):return [i/n for i in range(n+1)]
def circle(n):return [i*2*pi/n for i in range(n)]
def add(n,d,c=None):
    o=bpy.data.objects.new(n,d)
    (c or group).objects.link(o)
    return o
bones={}; bound=[]; target='Chest'
def bone(n,a,b,parent=None):
    bones[n]=(V(a)*.01,V(b)*.01,parent)
    return n
bone('Root',(0,0,0),(0,-20,0))
bone('Pelvis',(0,0,101),(0,0,121),'Root')
bone('Chest',(0,0,121),(0,0,169),'Pelvis')
bone('Neck',(0,0,169),(0,0,177),'Chest')
bone('Head',(0,0,177),(0,0,198),'Neck')
def mesh(n,vs,fs,m,sub=0,th=0,bev=0,sm=True):
    d=bpy.data.meshes.new(n)
    d.from_pydata([V(p)*.01 for p in vs],[],fs);d.update()
    o=add(n,d)
    if m:d.materials.append(m)
    if sm:d.polygons.foreach_set('use_smooth',[True]*len(fs))
    if sub:
        md=o.modifiers.new('Dress form','SUBSURF');md.levels=sub;md.render_levels=sub
    if th:
        md=o.modifiers.new('Facing','SOLIDIFY');md.thickness=abs(th)*.01;md.offset=0
    if bev:
        md=o.modifiers.new('Rolled edge','BEVEL');md.width=bev*.01;md.segments=3;md.harden_normals=True
        o.modifiers.new('Polish','WEIGHTED_NORMAL')
    if target:bound.append((o,target))
    return o
def grid(n,rows,m,loop=False,cap=False,flip=False,**kw):
    w=len(rows[0]);h=len(rows)
    fs=[]
    for j in range(h-1):
        for i in range(w if loop else w-1):
            a=j*w+i;b=j*w+(i+1)%w;fs.append((a,b,b+w,a+w))
    if cap:fs.extend([tuple(reversed(range(w))),tuple(range((h-1)*w,w*h))])
    return mesh(n,[p for r in rows for p in r],[f[::-1] for f in fs] if flip else fs,m,**kw)
def basis(d,ref=X):
    d=unit(d)
    if abs(d.dot(ref))>.98:ref=Y
    a=unit(ref-d*d.dot(ref));return a,d.cross(a)
def turn(n,p,d,prof,m,N=48,**kw):
    a,b=basis(d);p=V(p);d=unit(d)
    return grid(n,[[p+d*z+r*(a*cos(t)+b*sin(t)) for t in circle(N)] for z,r in prof],m,True,True,**kw)
def disk(n,p,d,r,h,m,b=.07,N=48):
    return turn(n,p,d,[(-h/2,r),(h/2,r)],m,N,bev=min(b,h*.41),sm=False if N<12 else True)
def ball(n,p,r,m,d=Z,ref=X,N=32):
    a,b=basis(d,ref);d=unit(d);p=V(p)
    x,y,z=r if hasattr(r,'__len__') else [r]*3
    return grid(n,[[p+z*sin(u)*d+cos(u)*(a*x*cos(t)+b*y*sin(t)) for t in circle(N)] for u in [pi*(f-.5)*.9998 for f in span(N//2)]],m,True,True)
def pipe(n,pts,r,m,N=8,closed=False):
    P=list(map(V,pts)); rows=[]; a=None
    for i,p in enumerate(P):
        d=unit(P[(i+1)%len(P) if closed else min(i+1,len(P)-1)]-P[i-1 if closed or i else 0])
        a,b=basis(d,a if a is not None and abs(a.dot(d))<.98 else (X if abs(d.x)<.95 else Y))
        rows.append([p+r*(a*cos(t)+b*sin(t)) for t in circle(N)])
    return grid(n,rows+rows[:1] if closed else rows,m,True,not closed)
def ring(n,p,d,r,w,m,N=64):
    a,b=basis(d);d=unit(d)
    return grid(n,[[V(p)+(r+w*cos(u))*(a*cos(t)+b*sin(t))+w*sin(u)*d for t in circle(N)] for u in circle(10)+[2*pi]],m,True)
def signpow(a,e):return math.copysign(abs(a)**e,a)
def loft(n,rows,m,N=48,pow=1,sub=1,**kw):
    return grid(n,[[(x+w*signpow(sin(t),pow),y-h*signpow(cos(t),pow),z) for t in circle(N)] for z,w,h,x,y in rows],m,True,True,sub=sub,**kw)

data=bpy.data.armatures.new('Frank  /  Skeleton')
rig=add('FRANK   •   Pose',data,rigcol)
for side in ['.L','.R']:
    prop='Wink'+side
    rig[prop]=0.
    rig.id_properties_ui(prop).update(min=0.,max=1.,description='Close this optic into a smiling arc')
# The shell wraps around a separate visor. The lower casting has vertical facets.
group=head;target='Neck'
turn('Floating neck • brass ram',(0,0,0),Z,[(166,6.3),(170,6.3),(170,5.45),(178,5.45),(178,6)],gun,bev=.11)
disk('Throat mirror',(0,0,174.4),Z,5.55,4.25,chrome)
for z in [171.9,172.45,176.15]:ring('Neck ferrule',(0,0,z),Z,5.53,.13,brass)
target='Head'
C=V((0,-.25,186.35));R=11.58
def sphere(t,u,r=R):
    return C+r*V((sin(t)*cos(u),-cos(t)*cos(u),sin(u)))
def top(t):return .245+.197*cos(t)-.34*smooth((-cos(t)-.05)/.62)
def low(t):return -.23+.065*cos(t)-.072*smooth((-cos(t)-.05)/.62)
def dome(t,f):return sphere(t,mix(top(t),pi/2-.0001,f))
grid('01   •   Crown',[[dome(t,f) for t in circle(112)] for f in span(24)],pale,True,th=.22,bev=.055)
grid('02   •   Black glass wrap',[[sphere(t,mix(low(t)-.018,top(t)+.01,f),R-.1) for t in circle(128)] for f in span(24)],visor,True,th=.21)
def chin(t,f):
    u=low(t)
    r=mix(R*cos(u),7.35,f)+.24*sin(pi*f)
    return C+V((r*sin(t),-r*cos(t),mix(R*sin(u),-9.74,f)))
jaw=grid('03   •   Fluted champagne mask',[[chin(t,f) for t in circle(40)] for f in span(8)],chrome,True,flip=True,th=.29,bev=.055,sm=False)
# Alternate brushed metal panels catch the light at slightly different angles.
for hue,rough in [('D9AE88',.335),('E9C9A6',.30)]:
    jaw.data.materials.append(mat('Champagne  /  '+hue,hue,.775,rough,grain=.19))
for poly in jaw.data.polygons:
    poly.material_index=[0,2,0,1,0,2,1,0][poly.index%8]
for pts,w,m in [([dome(t,0) for t in circle(112)],.132,brass),([chin(t,0) for t in circle(80)],.115,brass),([chin(t,1) for t in circle(80)],.11,brass)]:
    pipe('Rolled bezel',pts,w,m,10,True)
turn('04   •   Chin socket',C,Z,[(-11,5.5),(-10.87,6.43),(-10.27,7.35),(-9.65,7.38),(-9.48,6.9)],gun,80,bev=.08)
ring('Socket pinstripe',C-10.52*Z,Z,7.02,.093,rose)
for s,side in [(1,'.L'),(-1,'.R')]:
    d=X*s;P=C-Z*.96
    for i,(x,r,h,m) in enumerate([(11.1,4.02,1.17,black),(11.66,3.84,1.09,rose),(12.19,3.6,1.05,chrome),(12.75,3.23,.24,brass),(12.89,2.96,.2,gun),(13.02,2.23,.32,rose),(13.24,1.88,.4,brass),(13.42,1.48,.16,black),(13.52,1.10,.24,chrome)]):
        disk('Receiver %02d'%i+side,P+x*d,d,r,h,m,.115,64)
    for a in circle(6):
        disk('Receiver rivet'+side,P+d*13+2.64*(Y*cos(a)+Z*sin(a)),d,.115,.115,brass,.03,12)
    # Every part of the optic follows a single independent wink control.
    D=unit((s*.431,-.891,.137)); B=unit(Z-D*D.z);A=B.cross(D)
    for n,profile,m in [('Gasket',[(10.91,2.54),(11.31,2.54),(11.55,2.39)],black),('Gold rim',[(11.34,2.4),(11.57,2.38),(11.72,2.19)],brass),('Amber rim',[(11.68,2.14),(11.81,2.08),(11.86,1.93)],light),('Opal',[(11.85,1.89),(11.98,1.64),(12.09,1.21),(12.15,.65),(12.17,.01)],core)]:
        def optic(k):
            return [[C+D*(z-k*.022*(x*x+y*y))+A*x+B*(y*(1-.864*k)+k*(.55-.27*x*x)) for a in circle(64) for x,y in [(r*cos(a),r*sin(a))]] for z,r in profile]
        ob=grid(n+side,optic(0),m,True,True)
        ob.shape_key_add(name='Round')
        key=ob.shape_key_add(name='Wink')
        for v,p in zip(key.data,[p for row in optic(1) for p in row]):v.co=p*.01
        fc=key.driver_add('value');dv=fc.driver;dv.type='AVERAGE'
        va=dv.variables.new();va.name='wink';va.targets[0].id_type='OBJECT';va.targets[0].id=rig
        prop='Wink'+side
        va.targets[0].data_path='["'+prop+'"]'
for s in [-1,1]:
    t=pi+.395*s;d=unit(sphere(t,.44)-C)
    disk('Service fastener',C+11.64*d,d,.44,.145,rose)
    disk('Hex recess',C+11.72*d,d,.226,.05,gun,.02,6)


# Access panel under the crown
def rear(u,v,radial=11.73):
    return sphere(pi+u,v,radial)
grid('Rear • oval service hatch',[[rear(.464*cos(t)*r,.29+.46*sin(t)*r) for t in circle(72)] for r in [.0001,.24,.5,.72,.96,1]],chrome,True,flip=True,th=.11,bev=.043)
pipe('Rear • service hatch gasket',[rear(.469*cos(t),.29+.464*sin(t)) for t in circle(72)],.062,rose,8,True)
for s in [-1,1]:
    d=unit(rear(.357*s,.28)-C)
    disk('Rear • catch',C+d*11.82,d,.29,.137,brass,.04,24)
    disk('Rear • key',C+d*11.904,d,.15,.045,black,.01,6)
d=unit(rear(0,.34)-C)
disk('Service • keyhole',C+d*11.81,d,1.18,.19,rose)
disk('Service • inset',C+d*11.93,d,.91,.12,gun)
disk('Service • hex',C+d*11.997,d,.59,.12,brass,.04,6)

# Tailoring. The front patterns are cut along the respective dress forms.
group=body;target='Chest'
torso=[(117,17.3,11.7,0,0),(121,17.2,11.95,0,0),(130,15.65,11.3,0,0),(135,16,11.63,0,0),(143,18.23,12.35,0,-.35),(151,21.36,13.72,0,-.6),(156,22.82,13.35,0,-.48),(161,23,11.93,0,0),(164,20.83,10.2,0,.2),(168,9,8,0,0),(170,7.82,7.57,0,0)]
def front(rows,x,z,e=.86):
    w,h,xc,y=lookup(rows,z)
    return y-h*max(.001,1-abs((x-xc)/w)**(2/e))**(e/2)
def vf(x,z,o=0):return V((x,front(torso,x,z)-o,z))
def patch(n,func,rows,m,off,th=.25,b=.075,N=16,sg=1,sub=0):
    return grid(n,[[func(sg*mix(l,r,t),z,off) for t in span(N)] for z,l,r in rows],m,flip=sg<0,th=th,bev=b,sub=sub)
def trim(n,func,pts,m,off,r=.04):
    P=[]
    for (x,z),(u,w) in zip(pts,pts[1:]):
        for t in span(int(math.hypot(x-u,z-w)/.45)+1)[:-1]:P.append(func(mix(x,u,t),mix(z,w,t),off))
    pipe(n,P+[func(*pts[-1],off)],r,m)
vr=[]
for i,(z,w,h,x,y) in enumerate(torso):
    row=[]
    for t in circle(80):
        a=w*signpow(sin(t),.86)
        row.append((a,y-h*signpow(cos(t),.86),z+([3.55,-.1][i] if i<2 else 0)*(1-2*exp(-((abs(a)-5)/3.9)**2)*max(0,cos(t)))))
    vr.append([(a,y-.61*max(0,(126-z)/9),zz-.95*max(0,(126-z)/9)) for a,y,zz in row])
grid('Double dart • evening waistcoat',vr,vest,True,True,sub=2)
bib=[(144,0,.07),(146,-1.15,1.15),(151,-3.65,3.65),(156,-5.2,5.2),(161,-6.52,6.52),(165,-7.42,7.42),(168,-6.5,6.5),(170,-5,5)]
patch('Pleated bib',vf,bib,white,.39)
for s in [1,-1]:
    for j in range(4):
        a=s*(1.22+j*.75)
        trim('Knife pleat',vf,[(a,146+j*1.52),(a,151),(a,156),(a,161),(a,165)],lap,.56,.055)
    roll=[(144,.04,.24),(146,1.1,2.11),(151,3.56,5.43),(156,5.1,7.66),(161,6.39,8.53),(165,7.3,8.19)]
    patch('Satin waistcoat roll',vf,roll,silk,.64,sg=s)
    trim('Vest braid',vf,[(s*r,z) for z,l,r in roll],laces,.79,.06)
    trim('Welt pocket',vf,[(s*5,127.2),(s*12,128.5)],silk,.21,.32)
trim('Overlap',vf,[(-1.55,119),(-1.55,130),(-1.55,138),(1.09,146)],silk,.245,.115)
for z in [122.8,128.7,134.6,140.5,149,154,159]:
    r=.84 if z<145 else .46
    p=vf(0,z,.51 if z<145 else .84)
    disk('Smoked pearl stud',p,-Y,r,.35,gun if z<145 else brass)
    ring('Stud rim',p-Y*.17,Y,r*.823,.049,rose if z<145 else chrome,28)
    disk('Onyx insert',p-Y*.2,-Y,.61*r,.11,boot if z<145 else pale,.035,28)
loft('Starched stand',[(164,8.5,8.5,0,-.32),(167,8.59,8.37,0,-.1),(171.95,7.53,7.23,0,0),(172.11,7.38,7.17,0,0)],white)
for s in [-1,1]:
    rows=[]
    for t in span(16):
        a=mix(0,1.75,t)
        tip=exp(-((t-.41)/.245)**2)
        base=V((s*9.4*sin(a),-11.93*cos(a)-1.4,165.9-5.41*tip+1*t))
        up=V((s*7.88*sin(a),-8.86*cos(a)-.22,171.72+.34*t))
        rows.append([mix(up,base,l)-Y*(sin(pi*l)*.65) for l in span(8)])
    grid('Spread collar',rows,white,flip=s<0,th=.38,bev=.13)
    # Bow wings with folded valleys
    rows=[]
    for f in span(22):
        w=1.84+2.74*f
        rows.append([(s*(.78+7.07*f+.44*f*f*abs(sin(a))**3),-13.78+f*1.32-(1.28+.65*f)*cos(a)+.77*sin(f*pi)*cos(3*a),164.55+w*sin(a)+.61*f) for a in circle(32)])
    grid('Hand-tied silk • wing',rows,silk,True,True,flip=s>0,sub=2)
loft('Bow • wrapped knot',[(162.45,1.59,1.23,0,-14),(162.62,1.94,1.55,0,-14),(164.1,1.57,1.6,0,-14.24),(166.44,1.94,1.52,0,-14),(166.65,1.55,1.22,0,-14)],silk,32,.57,2)
group=coat
# width, depth, centre, opening at each station
J=[(104,21.38,13.34,0,.57,17.1),(106,21.2,13.42,0,.54,15.36),(110,20.8,13.54,0,.43,12.72),(117,19.55,13.65,0,.14,10.51),(121,18.83,13.25,0,0,9.66),(126,17.74,12.92,0,0,9.05),(131,17.47,12.77,0,0,8.8),(135,17.82,13.2,0,0,8.89),(143,20.39,14.26,0,-.41,9.19),(151,23.22,15.13,0,-.59,9.35),(156,24.69,14.84,0,-.37,9.09),(161,25.23,13.48,0,.13,8.26),(164,24.22,11.52,0,.16,7.82),(165.5,22.46,10.45,0,.25,7.4),(167,17.48,9.47,0,.2,7.02),(169,10,8.92,0,0,6.17),(170,8.33,8.4,0,0,5.5)]
def jf(x,z,o=0):
    return V((x,front([row[:5] for row in J],x,z,.81)-o,z))
for s in [-1,1]:
    rows=[]
    for z,w,h,_,y,g in J:
        row=[]
        for k in span(54):
            t=mix(math.asin((g/w)**(1/.81)),pi,k)
            x=w*signpow(sin(t),.81)
            vent=max(0,1-(z-104)/17)
            x+=.87*vent**2*max(0,-cos(t))**15
            zz=z+(2.4*exp(-k*12)-.88*sin(pi*k))*max(0,(110-z)/6)
            ease=.26*exp(-((z-134)/13)**2)*sin(t*7+z*.38)+.19*exp(-((z-151)/12)**2)*cos(t*8-z*.24)
            row.append(V((s*(x+ease*sin(t)),y-(h+ease)*signpow(cos(t),.81),zz)))
        rows.append(row)
    grid('Ivory cutaway • front & back',rows,iv,flip=s<0,sub=1,th=.54,bev=.09)
    if s>0:
        pipe('Centre back seam',[V((0,r[-1].y+.267,r[-1].z)) for r in rows if r[-1].z>=121],.068,edge)
    pipe('Centre vent',[r[-1] for r in rows if r[-1].z<=121],.087,edge)
    pipe('Back dart',[r[-11]+Y*.266 for r in rows[1:-5]],.052,edge)
    pipe('Hem stitch',rows[0],.071,edge)
    pipe('Cutaway binding',[r[0] for r in rows],.235,lap)
    # Notch, broad roll and the long fold down to the button line
    face=[(122,9.66,9.7),(126,8.45,10.49),(131,7.92,11.48),(135,7.37,12.32),(143,6.74,14.8),(151,6.15,17.07),(156,5.95,18.47),(159.42,5.87,19.19),(160,5.82,15.7),(160.34,5.78,13.64),(161,5.79,14.62),(162.14,5.81,16.16),(164,5.82,13.54),(165.5,5.84,11.77),(167,5.89,9.91),(169,6.0,8.15),(170,6.06,7.48)]
    def lf(x,z,o=0):
        l,r=lookup(face,z);u=(abs(x)-l)/max(.01,r-l)
        return jf(x,z,o+.42*(1-u)+.64*sin(pi*u)*smooth((z-122)/16))
    patch('Silk notch lapel',lf,face,lap,.68,.46,.126,22,s)
    trim('Lapel pick stitch',lf,[(s*(r-.22),z) for z,l,r in face[1:13]],edge,.989,.059)
    trim('Gorge seam',lf,[(s*13.66,160.34),(s*8.78,162.25),(s*6.17,163.4)],edge,.93,.064)
    trim('Front dart',jf,[(s*14.59,141),(s*13.52,133),(s*13.75,125),(s*14.11,119)],edge,.43,.036)
    def pocket(label,x1,x2,z,h,dy):
        P=[[jf(s*mix(x1,x2,u),z+dy*u-h*t,.51+.22*t) for u in span(24)] for t in [0,.14,.87,1]]
        grid(label,P,iv,flip=s>0,th=.32,bev=.112)
        pipe('Pocket braid',P[0],.085,edge)
    pocket('Jetted flap',11.49,18.88,119.51,3.5,1.13)
    if s==1:
        pocket('Breast welt',15.78,21.36,148.9,1.7,.62)
        for j,(l,r,x,z) in enumerate([(16.32,19.82,16.87,153.27),(17,20.76,19.17,154.15),(18.46,21.06,20.97,152.7)]):
            P=[]
            for u in span(8):
                P.append([jf(mix(mix(l,r,t),x,.98*u),mix(148.7+t*.52,z,u),.39+j*.11+(.15+.27*sin(2*pi*t))*sin(pi*u)) for t in span(12)])
            grid('Three-point fold',P,red if j!=1 else red2,th=.12,bev=.04)
        trim('Lapel buttonhole',lf,[(14,157.58),(16.69,158.32)],edge,.965,.103)
    else:
        for z in [124.45,132.21]:
            d=unit((-.43,-1,0));p=jf(-10.7,z,1.36)
            disk('Mother of pearl',p,d,1.04,.4,chrome)
            disk('Pearl inset',p+d*.239,d,.768,.115,pale)
            for k in [-1,1]:disk('Button thread',p+d*.31+Z*k*.239,d,.095,.07,rose,.02,12)
loft('Rear stand',[(166,11,9.43,0,1),(169,9.6,8.93,0,.63),(170.4,8.84,8.6,0,.34),(170.56,8.5,8.35,0,.42)],iv)


def finish():
    global group,target
    group=stage;target=None
    sc.render.engine='CYCLES'
    sc.cycles.samples=12 if test else 52
    sc.cycles.max_bounces=6;sc.cycles.use_denoising=True
    try:
        p=bpy.context.preferences.addons['cycles'].preferences
        p.compute_device_type='OPTIX';p.get_devices()
        for dev in p.devices:dev.use=dev.type=='OPTIX'
        if any(d.use for d in p.devices):sc.cycles.device='GPU'
    except Exception as e:print(e)
    sc.view_settings.view_transform='AgX'
    sc.view_settings.exposure=-.68;sc.view_settings.look='AgX - Medium High Contrast'
    sc.world=bpy.data.worlds.new('Salon');sc.world.use_nodes=True
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.245,.19,.169,1)
    sc.world.node_tree.nodes.get('Background').inputs[1].default_value=.53
    def aim(o,p,q):
        o.location=V(p)*.01;o.rotation_euler=(V(q)-V(p)).to_track_quat('-Z','Y').to_euler()
        return o
    def camera(n,p,q,size,ortho=False):
        d=bpy.data.cameras.new(n);d.sensor_fit='VERTICAL';d.sensor_height=36
        if ortho:d.type='ORTHO';d.ortho_scale=size*.01
        else:d.lens=size
        d.passepartout_alpha=1.
        return aim(add(n,d),p,q)
    full=camera('01  /  Welcome',(139,-588,137),(15,-2,101),96)
    detail=camera('02  /  Portrait',(-70,-185,164),(0,0,173),122)
    back=camera('03  /  Tailoring',(-84,195,123),(10,0,101),35)
    frontcam=camera('04  /  Elevation',(10,-500,100),(10,0,100),220,True)
    def area(n,p,q,en,col,w,h):
        d=bpy.data.lights.new(n,'AREA');d.shape='RECTANGLE';d.size=w*.01;d.size_y=h*.01
        d.energy=en;d.color=linear(col)[:3]
        aim(add(n,d),p,q)
    area('Key  /  overhead silk',(-155,-210,304),(0,0,130),155,'FFE7CE',152,178)
    area('Fill  /  long silk',(180,-126,190),(0,0,124),87,'D7E3FF',71,198)
    area('Rim  /  honey',(-105,99,232),(0,0,157),197,'FFAA53',55,175)
    area('Rim  /  shell',(89,94,255),(0,0,163),133,'FFE5B4',48,124)
    area('Toe light',(-126,-69,66),(0,0,34),30,'FFE6CE',32,94)
    area('Shirt bounce',(0,-210,107),(0,0,152),20,'FFDCB5',94,127)
    bg=mat('Salon  /  cyclorama','21171B',.0,.87)
    N=bg.node_tree.nodes;L=bg.node_tree.links
    geo=N.new('ShaderNodeNewGeometry');geo.location=(-800,0)
    dist=N.new('ShaderNodeVectorMath');dist.operation='DISTANCE';dist.location=(-600,0)
    L.new(geo.outputs[0],dist.inputs[0]);dist.inputs[1].default_value=(-.25,2.2,1.36)
    mul=N.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.location=(-420,0);mul.inputs[1].default_value=.398;L.new(dist.outputs['Value'],mul.inputs[0])
    ramp=N.new('ShaderNodeValToRGB');ramp.location=(-245,-150)
    cr=ramp.color_ramp;cr.elements[0].color=linear('9B5335');cr.elements[1].color=linear('120E16')
    cr.elements.new(.565).color=linear('452129');cr.interpolation='EASE'
    L.new(mul.outputs[0],ramp.inputs[0])
    bs=N.get('Principled BSDF');L.new(ramp.outputs[0],bs.inputs['Emission Color']);bs.inputs['Emission Strength'].default_value=.68
    grid('Seamless sweep',[[(-1500,y,z),(1500,y,z)] for y,z in [(-1000,-.045),(148,-.045)]+[(148+72*sin(t*pi/2),72-72*cos(t*pi/2)) for t in span(32)[1:]]+[(220,1100)]],bg)
    sc.use_nodes=True
    tree=bpy.data.node_groups.new('Tungsten halation','CompositorNodeTree');sc.compositing_node_group=tree
    tree.interface.new_socket(name='Image',in_out='OUTPUT',socket_type='NodeSocketColor')
    rl=tree.nodes.new('CompositorNodeRLayers');gl=tree.nodes.new('CompositorNodeGlare');gl.inputs['Type'].default_value='Fog Glow';gl.inputs['Quality'].default_value='High'
    gl.inputs['Threshold'].default_value=1.55;gl.inputs['Size'].default_value=.28;gl.inputs['Strength'].default_value=.56
    out=tree.nodes.new('NodeGroupOutput');rl.location=(-300,0);out.location=(300,0)
    tree.links.new(rl.outputs[0],gl.inputs[0]);tree.links.new(gl.outputs[0],out.inputs[0])
    for o in stage.objects:o.hide_set(True)
    for a in bpy.context.screen.areas:
        if a.type=='VIEW_3D':
            v=a.spaces.active;v.overlay.show_overlays=False;v.shading.color_type='MATERIAL';v.shading.studio_light='paint.sl'
            v.shading.show_cavity=True;v.shading.cavity_type='WORLD';v.shading.curvature_ridge_factor=1.3
            v.region_3d.view_rotation=full.rotation_euler.to_quaternion();v.region_3d.view_distance=3.17;v.region_3d.view_location=(.11,0,1.04)
            v.region_3d.view_perspective='ORTHO'
    sc.render.resolution_percentage=100
    sc.render.image_settings.file_format='PNG';sc.render.use_file_extension=True
    def render(cam,n,w,h):
        sc.camera=cam;sc.render.resolution_x=w;sc.render.resolution_y=h
        sc.render.filepath='//../previews/'+n+'.png'
        if not test and cam==full:
            bpy.context.preferences.filepaths.save_version=0
            bpy.ops.wm.save_as_mainfile(filepath=str(root/'dev/Frank.blend'),compress=True)
        if test:sc.render.filepath=str(root/'dev'/(n+'_check.png'))
        bpy.ops.render.render(write_still=True)
    if test:
        if 'wink' not in sys.argv:render(full,'Frank',714,1050)
        if 'quick' not in sys.argv:render(detail,'Frank_Portrait',768,832)
        if 'back' in sys.argv:render(back,'Frank_Back',660,970)
    else:
        render(full,'Frank',1650,2400)
        rig['Wink.R']=1.
        rig.update_tag()
        sc.frame_set(1)
        render(detail,'Frank_Portrait',1650,1800)





# Sleeves follow a circular elbow fillet. The skin weights track the bend.
def swept(n,P,m,ref,expo=1,sub=1,N=32):
    rows=[]
    for p,d,w,h in P:
        a,b=basis(d,ref)
        rows.append([p+a*w*signpow(cos(t),expo)+b*h*signpow(sin(t),expo) for t in circle(N)])
    return grid(n,rows,m,True,True,sub=sub)
def weightblend(a,b,f):
    t=smooth(f)
    return {a:1-t,b:t}
for s,side in [(1,'.L'),(-1,'.R')]:
    group=arms
    S=V((s*21.16,.2,157.2))
    E=V((31,.8,128)) if s>0 else V((-26,1,128))
    W=V((52,-18.75,140.2)) if s>0 else V((-25.52,-10.45,100))
    u=unit(E-S);v=unit(W-E)
    hi=bone('Upper arm'+side,S,E,'Chest');lo=bone('Forearm'+side,E,W,hi)
    rad1=(E-S).length;rad2=(W-E).length
    axis=unit(u.cross(v));bend=u.angle(v)
    l=11 if s==1 else 4.5
    Rb=l/math.tan(bend/2)
    center=E-u*l+axis.cross(u)*Rb
    def along(i):
        if i<-l:return E+i*u,u
        if i>l:return E+i*v,v
        d=Quaternion(axis,bend*(i+l)/(2*l))@u
        return center-axis.cross(d)*Rb,d
    def elbow(p,E=E,u=u,v=v,hi=hi,lo=lo):
        t=(p-E).dot(unit(u+v))
        return weightblend(hi,lo,.5+t/19)
    target=elbow
    P=[(-rad1-7.93,.63),(-rad1-7.55,3.44),(-rad1-6.3,5.86),(-rad1-4.25,7.34),(-rad1-1,7.95),(-rad1+3.1,7.79),(-rad1+9.6,7.25),(-14,6.55),(-11,6.29),(-8.1,6.25),(-6,6.69),(-4.6,6.04),(-3.25,6.25),(-1,6.67),(1,6.52),(3,6.14),(4,5.85),(5,6.42),(7.5,6.47),(10,6.37),(15,5.92),(rad2-7,5.66),(rad2-4.1,5.57),(rad2-3.9,5.54),(rad2-3.89,5.07),(rad2-5.32,4.88)]
    rows=[]
    for i,r in P:
        p,d=along(i); a=axis;b=d.cross(a)
        row=[]
        for t in circle(40):
            folds=exp(-((i+1)/8.4)**2)
            dr=folds*(1.17*sin(1.05*i+cos(t)*3.2)*max(0,-sin(t))+.51*cos(2*t+.41*i))
            rr=(r+dr)*(1+.015*cos(5*t+i*.067))
            row.append(p+a*rr*cos(t)+b*rr*sin(t)+d*(1.08*cos(t+.37*i)*folds))
        rows.append(row)
    grid('Soft shoulder • shaped sleeve'+side,rows,iv,True,True,sub=2)
    target=lo
    disk('French cuff'+side,W-4.1*v,v,4.7,4.86,white,.18)
    ring('Folded cuff edge',W-1.98*v,v,4.63,.074,lap)
    A,B=basis(v,X*s if s<0 else -Y)
    for k in range(3):
        p=W-v*(6.14+2.07*k)+A*(5.54+.08*k)
        disk('Sleeve button'+side,p,A,.795,.29,chrome)
        disk('Corozo inset'+side,p+A*.159,A,.61,.113,pale)
        for a in [-1,1]:disk('Thread',p+A*.232+B*a*.17,A,.082,.08,rose,.02,12)
    disk('Cufflink'+side,W-v*2.66+A*4.74,A,.754,.48,brass)
    disk('Jet cufflink'+side,W-v*2.66+A*5,A,.515,.095,visor)
    group=hands
    disk('Wrist • spindle'+side,W-v*1.55,v,3.1,4.27,gun)
    ring('Wrist • band',W-v*1.2,v,3.05,.22,brass)
    ball('Wrist • gimbal'+side,W,2.8,rose)
    D=unit((.897,-.25,.30)) if s>0 else unit((.029,-.245,-1))
    U=unit((-.34,-.86,1)) if s>0 else unit((1,-.32,0))
    G=s*unit(U.cross(D));U=s*D.cross(G)
    hand=bone('Hand'+side,W,W+9*D,lo)
    target=hand
    def handpt(x,y,z):return W+G*x+U*y+D*z
    def palmprof(dat):return [(handpt(0,k,i),D,w,h) for i,k,w,h in dat]
    swept('Palm • chassis'+side,palmprof([(0,0,2.26,1.63),(2,0,3.29,2),(5,0,4.25,2),(8,0,4.58,1.5),(9.7,0,4.31,1.15),(9.88,0,4,1.03)]),gun,G,.65,2)
    swept('Metacarpal shell'+side,palmprof([(.92,-.1,2.9,2.02),(1.14,-.1,3.44,2.28),(4.46,-.08,4.47,2.32),(8.33,-.1,4.56,1.74),(8.96,-.1,4.41,1.55),(9.24,-.1,4.33,1.44)]),chrome,G,.59,2)
    ball('Thenar guard'+side,handpt(2.36,1.17,4.39),(2.26,1.35,3.39),pale,unit(D+.28*G),G)
    for i in [-1,1]:
        disk('Hand pivot',handpt(i*4.12,0,4.9),G*i,1.38,.73,rose)
        disk('Hand pivot • cap',handpt(i*4.51,0,4.9),G*i,.944,.22,brass)
    for j in range(5):
        thumb=j==4
        f=['Index','Middle','Ring','Little','Thumb'][j]
        w=[1.01,1.045,.985,.891,1.17][j]
        x=[3.27,1.076,-1.12,-3.21,3.52][j]
        p=handpt(x,.08 if not thumb else 1.52,[9.39,9.75,9.43,8.79,4.29][j])
        lengths=[4.14,2.72,2.25] if not thumb else [2.85,3.16,2.73]
        mult=[.976,1.032,.94,.806,1][j]
        parent=hand
        for k,L in enumerate(lengths):
            if thumb:
                vec=unit(D*[.42,.73,.9][k]+U*[.55,.7,.5][k]+G*[.69,.16,-.21][k])
            else:
                angle=rad(([3,15,32][k]+[0,-4,-6,-8][j]) if s>0 else ([9,43,75][k]+j*4))
                vec=unit(D*cos(angle)+U*sin(angle)+G*(1.52-j)*(.071 if s>0 else .033))
            q=p+vec*L*mult
            target=bone(f+'.0'+str(k+1)+side,p,q,parent)
            parent=target
            ax=unit(G-vec*G.dot(vec))
            ball('Knuckle • '+f+side,p,w*.979,gun,N=16)
            for a in [-1,1]:
                disk('Hinge • '+f+side,p+a*ax*w*.91,ax*a,w*.542,.2,brass,.047,16)
            delta=.87 if k<2 else .995
            prof=[(.094,.78),(.15,.99),(.32,1),(.74,.92),(delta,.854),(delta+.04,.62 if k==2 else .804)]
            swept(f+' • link '+str(k+1)+side,[(mix(p,q,t),vec,w*r,w*r*.94) for t,r in prof],pale if k!=1 else chrome,ax,.56,2,16)
            p=q


group=legs;target='Pelvis'

for s,side in [(1,'.L'),(-1,'.R')]:
    group=legs
    shift=2 if s>0 else -2.4
    H=V((9.14*s,0,109));K=V((12.47*s,-1.85+shift*.46,57));F=V((15*s,shift,9))
    fore=unit((s*(.42 if s>0 else .28),-1,0));across=Z.cross(fore)
    thigh=bone('Thigh'+side,H,K,'Pelvis')
    shin=bone('Shin'+side,K,F,thigh)
    foot=bone('Foot'+side,F,F+fore*16-Z*5,shin)
    def knee(p,thigh=thigh,shin=shin):
        if p.z>105:return weightblend(thigh,'Pelvis',(p.z-105)/12)
        return weightblend(shin,thigh,(p.z-47)/20)
    target=knee
    LP=[(8.41,6.41,7.86,15,-.76),(8.87,6.48,7.94,15,-.68),(13.16,6.41,7.51,15,-.31),(15.32,6.1,7.33,14.92,0),(17.61,6.18,7.41,14.77,-.16),(19.04,6.77,7.73,14.72,-.24),(21.61,6.36,7.33,14.55,-.36),(26,6.49,7.44,14.38,.07),(39,6.62,7.73,13.55,-.29),(48,6.78,7.54,13,-1.14),(52,6.59,7.8,12.81,-1.44),(55,6.95,7.77,12.57,-1.69),(57,6.92,7.96,12.45,-1.81),(61,7.12,8.19,12.25,-1.95),(68,7.52,8.64,11.66,-1.83),(83,8.28,9.58,10.68,-1.15),(95,8.94,10.63,9.94,-.52),(99,9.17,10.82,9.59,-.3),(103,9.56,11.76,9.03,.1),(107,9.5,12.21,8.6,.44),(112,9.15,12.29,8.29,.48),(118,8.51,11.62,8.19,.5),(122,8,10.98,8.11,.32)]
    rows=[]
    for z,w,h,x,y in LP:
        row=[]
        for t in circle(48):
            a=t+s*max(0,(100-z)/100)*.15
            fold=exp(-((z-16)/6.56)**2)
            kneecrease=exp(-((z-55)/5.52)**2)
            r=1+.106*abs(cos(t))**60+.08*fold*cos(z*.8+s*sin(t)*3.9)+.044*kneecrease*sin(z*.92+3*cos(t))*max(.1,-cos(t))
            r+=.048*exp(-((z-100)/6.72)**2)*cos(z*.78+5.5*sin(t))
            zz=z+sin(t)*fold*1.23*s+1.34*max(0,cos(t))*max(0,(14-z)/4)
            row.append(V((s*x+w*sin(a)*r,y-h*cos(a)*r+shift*(1-z/114),zz)))
        if z>=95:
            amt=smooth((z-94)/13)
            
            for j,p in enumerate(row):
                t=((j*s+12)%48)/48
                a=max(0,min(1,(t-.04)/.9))*pi
                r=1+.037*abs(cos(a*4))**32
                w2,h2=lookup([(95,18.55,11.32),(103,18.66,11.85),(109,18.13,12.07),(116,17.41,11.62),(122,16.25,11.11)],z)
                xx=s*(w2*signpow(sin(a),.85)-.057)
                yy=-h2*signpow(cos(a),.88)*r+.27
                if t==0:xx=-s*.065;yy=.27
                row[j]=mix(p,V((xx,yy,z)),amt)
                if t<.04 or t>.94:row[j].x=mix(p.x,xx,smooth((z-94)/6))
        rows.append(row)
    grid('Worsted • pressed leg'+side,rows,tr,True,True,sub=2)
    stripe=[]
    for row in rows[:-5]:
        q=row[s*12];d=unit(row[s*12+1]-row[s*12-1])
        stripe.append([q+X*s*.038+d*x for x in [-.71,-.64,0,.64,.71]])
    grid('Satin braid'+side,stripe,silk,sub=1,th=.075)
    group=feet;target=foot
    def shoe(x,y,z):return F+across*x+fore*y+Z*(z-9)
    # Section sweeps follow a bespoke last from the heel to the toe
    last=[(-7.53,.31,8.47),(-7.23,2.89,10.51),(-6.06,4.48,12.42),(-3.5,5.17,13.18),(0,5.44,13.79),(4.5,5.29,13.1),(7.1,5.2,11.65),(9.9,5.35,9.68),(13.1,5.82,7.54),(15.28,5.91,6.92),(18.3,5.63,6.26),(20.6,5.18,6.02),(22.52,4.29,5.48),(23.63,2.86,4.88),(24.16,.43,3.19)]
    def upper(y,t,extra=0):
        w,h=lookup(last,y)
        return shoe((w+extra)*sin(t)-.51*s*max(0,y/24),y,2.01+(h-2.01+extra)*max(0,cos(t))**.82)
    def sole(n,profile,m):
        rows=[]
        for y,w,_ in last:
            rows.append([shoe((w+add)*d-.51*s*max(0,y/24),y,z+.53*max(0,(y-19)/5)**2) for z,add,d in profile])
        grid(n+side,rows,m,True,True,sub=2)
    sole('Oak sole',[(.01,.29,-1),(.01,.29,1),(.18,.47,1),(1.59,.5,1),(2.12,.37,1),(2.12,.37,-1),(1.59,.5,-1),(.18,.47,-1)],black)
    sole('Leather welt',[(1.54,.54,-1),(1.54,.54,1),(1.66,.57,1),(1.94,.53,1),(1.94,.53,-1),(1.66,.57,-1)],laces)
    grid('Oxford • vamp'+side,[[upper(y,pi*(t-.5)) for t in span(26)] for y,w,h in last],boot,flip=True,sub=2,th=.137)
    for y in [15.36,15.68]:
        pipe('Toe cap seam',[upper(y+.66*cos(t*pi),pi*(t-.5),.053) for t in span(36)],.054,laces)
    for j in range(5):
        y=5.49+j*1.06
        for sign in [-1,1]:
            p=upper(y,sign*.388,.085)
            disk('Eyelet',p,Z,.265,.133,gun,.035,16)
        pipe('Oxford lace',[upper(y+.13*sin(pi*t),.8*(t-.5),.285) for t in span(12)],.116,laces)
    for a in [-1,1]:
        pipe('Quarter seam',[upper(11.37-13*t*t,a*(.31+1.25*t),.09) for t in span(27)],.063,laces)
    disk('Sock',F+Z*3,Z,4.98,8,tr)
# FK rig. Only the cloth around the elbows, knees and hips blends weights.

rig.show_in_front=True;data.display_type='STICK'
bpy.context.view_layer.objects.active=rig;rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
for n,(a,b,par) in bones.items():
    bn=data.edit_bones.new(n);bn.head=a;bn.tail=b
    if par:bn.parent=data.edit_bones[par]
bpy.ops.object.mode_set(mode='OBJECT')
for o,b in bound:
    o.parent=rig
    if callable(b):
        groups={}
        for vert in o.data.vertices:
            for n,w in b(vert.co*100).items():
                if w<=0:continue
                if n not in groups:groups[n]=o.vertex_groups.new(name=n)
                groups[n].add([vert.index],w,'REPLACE')
    else:
        g=o.vertex_groups.new(name=b);g.add(list(range(len(o.data.vertices))),1.,'REPLACE')
    mod=o.modifiers.new('Frank • pose','ARMATURE');mod.object=rig;mod.use_deform_preserve_volume=True
    o.modifiers.move(len(o.modifiers)-1,0)
def pose(n,axis,deg):
    p=rig.pose.bones[n]
    p.rotation_quaternion=Quaternion(p.bone.matrix_local.to_3x3().inverted()@axis,rad(deg))@p.rotation_quaternion
pose('Head',Z,8)
pose('Head',Y,5)
pose('Head',X,-3)
bpy.context.view_layer.update()
# Keep all expression controls portable when appending the character collection.
if 'wink' in sys.argv:
    rig['Wink.R']=1.
    rig.update_tag()
    sc.frame_set(1)
    bpy.context.view_layer.update()
    print('Wink',bpy.data.objects['Opal.R'].data.shape_keys.key_blocks['Wink'].value)
ref=Path.home()/'Pictures/Frank_ Casino Royale Automaton Character Sheet.png'
if ref.exists():
    source=bpy.data.images.load(str(ref))
    source.name='Frank  /  Original character sheet'
    source.pack()
    source.use_fake_user=True
guide=bpy.data.texts.new('READ ME   |   Frank')
guide.write("""FRANK     /     CASINO ROYALE
The greeting pose

Select FRANK • Pose in 00 • Pose controls. Use Object Properties > Custom Properties
to adjust Wink.L and Wink.R from 0 (open) to 1 (smiling arc).

Enable overlays with Shift Alt Z, then Ctrl Tab into Pose Mode with the
armature selected. Rotate Head, Neck, arm and finger bones to pose Frank.
The rig uses forward kinematics. The tailored layers are separate parts,
so check for intersections in large changes of pose.

Camera 01 frames the host. Camera 02 is the portrait. Press F12 to render.
All lighting, cameras and the floor live in the separate STUDIO collection.
The reference is packed in the Image Editor as Frank / Original character sheet.
""")
bpy.context.view_layer.update()
finish()








