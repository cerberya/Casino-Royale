"""Level 3 • Penthouse furnishings.
Blender 5.1 --background --factory-startup --python dev/penthouse.py
Workshop coordinates in metres: horizontal, forward (toward guest), height.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from interior_mesh import *

def shade_lamp(x,d,z):
    turn((x,d,z),[(0,.174),(.03,.178),(.056,.142),(.08,.094),(.13,.132),(.26,.15),(.33,.101),(.4,.059)],green)
    for h,r in [(.035,.175),(.135,.138),(.347,.097),(.394,.07)]:ring((x,d,z+h),r,.011,gold)
    pipe([(x,d,z+.39),(x,d,z+.97)],.024,gold)
    loft([[(x+r*(1+.025*(-1)**i)*cos(tau*i/96),d+r*(1+.025*(-1)**i)*sin(tau*i/96),z+h)
          for i in range(96)] for h,r in [(.545,.329),(.96,.231)]],glow,False)
    for h,r in [(.545,.338),(.572,.33),(.936,.243),(.96,.24)]:ring((x,d,z+h),r,.008,brass)
    dot((x,d,z+.989),.042,gold)
def sunbed():
    workshop('01  •  The king suite',(-5.81,1.08,0),pi/2)
    start('Sunburst • upholstered shell')
    # Scalloped, radially fluted upholstery with thin metal dividers.
    for r,y,m in [(1.64,.004,brass),(1.611,.038,gold),(1.579,.057,dark)]:
        outline=[(-r,.06),(-r,1.49)]+[(r*sin(i*pi/64),1.49+.79*r*cos(i*pi/64)) for i in range(-31,32)]+[(r,1.49),(r,.06)]
        loft([[(x,d,z) for x,z in outline] for d in (-.135,y)],m,False)
    for i in range(17):
        rows=[]
        for j in range(8):
            t=j/7
            row=[]
            for k in range(9):
                u=(i+k/8)/17
                a=(u-.5)*pi
                x=1.56*((2*u-1)*(1-t)+sin(a)*t)
                z=.48+(1.01+1.23*cos(a))*t
                y=.065+.085*sin(k*pi/8)**.59*(.55+.45*sin(t*pi))+.019*sin(t*pi)
                row.append((x,y,z))
            rows.append(row)
        sheet(rows,green)
        if i:pipe([r[0] for r in rows],.007,gold)
    for r,y,w,ma in [(1.61,.077,.025,gold),(1.561,.093,.012,glint),(1.712,.003,.012,glint)]:
        path=[(-r,y,.05)]+[(r*sin(i*pi/64),y,1.49+.79*r*cos(i*pi/64)) for i in range(-32,33)]+[(r,y,.05)]
        pipe(path,w,ma,9)
    for x in [-1.575,1.575]:
        pipe([(x,.114,.1),(x,.114,1.55)],.029,gold)
        dot((x,.114,1.575),.05,glint)
    finish()
    start('King • floating walnut platform')
    for z,a,w,h,r,m in [(.113,2.65,2.88,.204,.19,black),(.203,2.98,3.15,.053,.15,gold),
                         (.323,2.98,3.14,.208,.15,walnut),(.413,2.96,3.13,.04,.16,gold),
                         (.57,2.88,3.01,.29,.165,silk)]:
        slab((0,1.665,z),(a,w,h),r,m,min(.057,h*.16))
    for z in [.261,.29]:piping((0,1.665,z),(1.492,1.572),.15,.005,brass)
    finish()
    start('Ivory duvet • piped return')
    # Rounded corners and relaxed folds over the mattress edge.
    def bed(u,v):
        x=u*1.46;d=.22+v*2.979
        z=.815+.027*cos(2*u)+.008*sin(8*u+2*v)+.009*sin(14*v+u)
        sides=max(0,abs(u)-.95)*20;end=max(0,v-.973)*37.037
        z-=.061*(sides**2+end**2)
        return x,d,z
    rows=[[bed(i/42,j/58) for i in range(-42,43)] for j in range(59)]
    sheet(rows,ivory)
    edge=[row[0] for row in rows]+rows[-1][1:-1]+[row[-1] for row in rows[::-1]]
    def drop(pt,t):
        x,d,z=pt
        dx=sp(x/1.46,28);dd=((d-.22)/2.979)**32
        f=.04*sin(t*pi*.65)+.061*(1-exp(-t*14))+.014*sin(22*(x+d)+4*t)*t
        return x+dx*f,d+dd*f,z*(1-t)+(.328+.021*sin(7*x+5*d)+.01*cos(x*24+d*13))*t
    sheet([[drop(p,j/12) for p in edge] for j in range(13)],ivory)
    for t,w,m in [(.89,.006,oyster),(.94,.009,oyster),(1,.009,silk)]:pipe([drop(p,t) for p in edge],w,m,6)
    slab((0,1.132,.851),(3.032,.41,.107),.051,silk,.049)
    for d in [1.262,1.295]:line(-1.485,d,.904,1.485,d,.904,.005,honey)
    finish()
    start('King • layered pillows')
    for s in [-1,1]:
        soft((s*.74,.489,1.155),(.701,.222,.422),ivory,.53,.3,s*.035,silk)
        soft((s*.67,.775,1.044),(.613,.19,.319),silk,.52,.39,-s*.061,ivory)
        soft((s*.894,.997,1.092),(.281,.112,.274),wine,.55,.29,s*.13,honey)
        dot((s*.894,1.11,1.092),.022,gold)
    soft((0,1.145,1.064),(.576,.132,.168),green,.45,.24,0,honey)
    for j in range(-4,5):
        diamond(j*.107,1.28,1.064,.038,.072,honey)
        diamond(j*.107,1.289,1.064,.022,.045,dark)
    finish()
    start('Peacock throw • woven diamonds')
    def runner(u,v):
        x,d,z=bed(max(-1,min(1,u)),.638+v*.262)
        if abs(u)>1:
            t=(abs(u)-1)*4.2
            x,d,z=drop((x,d,z),t)
            x+=.037*sp(u,0)
        return x,d+.01*cos(6*u+v),z+.027+.009*sin(16*u+v)
    us=[i/50 for i in range(-63,64)]
    sheet([[runner(u,j/20) for u in us] for j in range(21)],green)
    for v,w in [(0,.012),(.07,.007),(.119,.004),(.88,.004),(.93,.007),(1,.012)]:
        pipe([runner(u,v) for u in us],w,honey,6)
    for i in range(-7,8):
        for radius,ma in [(.085,honey),(.064,moss)]:
            pipe([runner(.167*i+radius*sp(cos(j*pi/16),.99),.5+radius*4.45*sp(sin(j*pi/16),.99))
                  for j in range(33)],.005,ma,5)
    finish()
    for s in [-1,1]:
        start('Nightstand • '+('telephone' if s<0 else 'accessories'),(s*2.096,.93,0))
        slab((0,0,.119),(.742,.673,.207),.086,black)
        slab((0,0,.477),(.936,.897,.623),.106,walnut)
        for z in [.181,.776]:piping((0,0,z),(.472,.451),.102,.014,gold)
        for z in [.331,.626]:
            slab((0,.442,z),(.81,.046,.272),.019,black)
            slab((0,.472,z),(.778,.025,.242),.011,walnut)
            for x in [-.091,.091]:pipe([(x,.476,z),(x,.523,z)],.013,gold)
            line(-.136,.521,z,.136,.521,z,.019,gold)
        slab((0,0,.806),(.98,.962,.066),.117,silk,.017)
        shade_lamp(0,-.242,.84)
        finish()


def salon():
    workshop('02  •  Cocktail lounge',(5.319,1.072,0),-pi/2)
    start('Curved velvet sofa')
    for s in [-1,1]:
        for d in [-.327,.36]:
            turn((s*1.107,d,0),[(.022,.044),(.048,.055),(.198,.069)],brass,14)
            ring((s*1.107,d,.042),.051,.006,glint,n=16)
    slab((0,0,.274),(2.817,1.1,.258),.256,dark,.066)
    piping((0,0,.22),(1.406,.548),.254,.016,gold)
    slab((0,.124,.459),(2.465,.955,.258),.252,green,.105)
    piping((0,.124,.482),(1.232,.48),.254,.008,moss)
    # Wrap the fluted back around the arms, dropping the backrest into a scroll.
    def sofa(u):
        a=u*pi*.607
        return 1.274*sin(a),.223-.676*cos(a),1.414-.507*abs(u)**2.5
    for j in range(-13,14):
        x,d,h=sofa(j/13)
        soft((x,d,(h+.27)*.5),(.17,.169,(h-.27)*.5),green,.39,n=16,h=10)
    for off,r,m in [(.001,.018,gold),(.018,.006,glint)]:
        pipe([(x,d,z+off) for x,d,z in (sofa(j/64) for j in range(-64,65))],r,m)
    for s in [-1,1]:
        soft((s*.864,.016,.891),(.302,.149,.311),oyster,.55,.35,s*.24,honey)
        soft((s*.67,.222,.806),(.25,.127,.257),wine,.54,.32,-s*.2,honey)
        dot((s*.67,.35,.817),.019,gold)
    finish()
    start('Oval cocktail table • scalloped pedestal',(0,1.392,0))
    turn(zero,[(.001,.38),(.048,.415),(.09,.401),(.137,.253),(.188,.16),(.548,.154),(.619,.282)],black,48,.79)
    for i in range(20):
        a=i*tau/20
        line(.172*cos(a),.127*sin(a),.16,.172*cos(a),.127*sin(a),.57,.015,brass)
    for z,r in [(.065,.41),(.165,.197),(.531,.189),(.587,.236)]:ring((0,0,z),r,.014,gold,.79)
    turn(zero,[(.608,.637),(.64,.742),(.656,.757),(.692,.757),(.704,.74)],gold,64,.671)
    turn(zero,[(.703,.737),(.72,.741),(.729,.724)],dark,64,.671)
    for r in [.612,.664]:ring((0,0,.729),r,.005,glint,.671)
    for j,(m,h) in enumerate([(walnut,.031),(green,.046),(sable,.024)]):
        z=.729+[0,.031,.077][j]
        x=-.229+.025*sin(j*4)
        slab((x,.047,z+h/2),(.413-.03*j,.265,h),.009,m,.003)
        slab((x,.054,z+h/2),(.397-.03*j,.257,h*.61),.005,oyster,.002)
    for i in range(2):
        x=.297+.121*i;d=.171-.172*i;z=.729
        turn((x,d,z),[(0,.071),(.012,.078),(.049,.077)],brass,24)
        turn((x,d,z),[(.048,.069),(.092+.049*i,.069)],glow,24)
        ring((x,d,z+.092+.049*i),.07,.005,gold,n=24)
    turn((.072,-.119,.729),[(0,.088),(.061,.132),(.177,.124),(.25,.052),(.277,.057)],gold)
    rng=Random(9)
    for j in range(10):
        a=j*2.4;r=.157*sqrt(j/10)
        top=V((.072+r*cos(a),-.119+r*sin(a),1.298-.098*(j/10)+rng.random()*.04))
        pipe([(.072,-.119,.991),top],.006,leaf)
        for i in range(6):
            t=tau*i/6
            soft(top+V((.039*sin(t),.039*cos(t),.01)),(.046,.041,.048),cherry if j%3 else silk,.81,n=8,h=6)
        dot(top+V((0,0,.044)),.03,wine if j%3 else oyster)
    finish()

def curtain():
    workshop('03  •  Skyline loggia')
    for s in [-1,1]:
        start('Velvet • swept drapery',(0,-2.808,0))
        def fold(u,t):
            x=3.41+2.49*u
            cinch=exp(-((t-.396)/(.241 if t<.396 else .313))**2)
            x+=cinch*(1.277-1.458*u)+.03*sin(10*t+u)
            d=.011+.13*sin(16*pi*u+.49*sin(9*t))*(1-.6*cinch)+.084*sin(pi*t)+.035*cos(8*pi*u)
            return (s*x,d,.034+3.301*t+.021*cos(18*pi*u)*(1-t)**10)
        sheet([[fold(i/108,j/45) for i in range(109)] for j in range(46)],wine)
        for u,r in [(.001,.016),(.017,.009),(.046,.005),(.983,.012)]:
            pipe([fold(u,j/62) for j in range(63)],r,honey)
        for j in range(2):
            pipe([fold(i/120,.013+j*.016) for i in range(121)],.008,honey)
        for j in range(3):
            path=[(s*(4.665+t*1.11),.115+.117*sin(pi*t),1.398+.036*j-.17*sin(pi*t)) for t in [i/32 for i in range(33)]]
            pipe(path,.025,gold)
        for j in range(2):
            x=s*(4.86+.159*j)
            h=.993-.125*j
            pipe([(x,.233,1.337),(x-s*.07,.29,h)],.013,gold)
            turn((x-s*.07,.29,h),[(-.21,.07),(-.028,.044),(0,.022),(.023,.049),(.071,.023)],honey,16)
            ring((x-s*.07,.29,h-.047),.044,.009,brass,n=16)
        finish()
        start('Terrace • chaise longue',(4.735*s,-4.885,0),pi-s*.24)
        for side in [-1,1]:
            x=.41*side
            pipe([(x,-.841,.023),(x,-.624,.318),(x,.72,.318),(x,.879,.023)],.034,brass,10)
            pipe([(x,-1.076,1.076),(x,-.31,.365),(x,.9,.365)],.031,gold,10)
        slab((0,0,.329),(.981,1.919,.113),.122,walnut,.037)
        slab((0,.292,.456),(.938,1.336,.174),.092,silk,.065)
        soft((0,-.688,.762),(.473,.1,.54),silk,.29,.786,0,honey)
        soft((0,-.792,.99),(.399,.078,.164),green,.43,.786,0,honey)
        slab((0,.526,.56),(.947,.51,.064),.069,green,.026)
        for j in [-1,1]:
            for k in [0,.034]:
                line(-.435,.526+j*(.198-k),.594,.435,.526+j*(.198-k),.594,.006,honey)
        finish()
def plant(x,d,label,size,seed):
    rng=Random(seed)
    start(label,(x,d,0))
    turn(zero,[(.001,.263),(.062,.303),(.121,.274),(.555,.355),(.623,.345),(.648,.364)],black)
    for j in range(26):
        a=tau*j/26
        pipe([(.281*cos(a),.281*sin(a),.137),(.353*cos(a),.353*sin(a),.561)],.012,brass,6)
    for z,r in [(.068,.297),(.143,.293),(.557,.36),(.62,.351),(.648,.37)]:ring((0,0,z),r,.014,gold)
    for j in range(13):
        a=tau*j*.382+seed
        direct=V((cos(a),sin(a),0))
        side=V((-sin(a),cos(a),0))
        h=1.25+j*.107+rng.random()*.151
        spread=(1.128-.052*j)*(.94+rng.random()*.1)
        def mid(t):
            return direct*(.062+spread*(t**1.45))+Z*(.57+(h-.57)*t+(.49-.015*j)*sin(pi*t))
        pipe([mid(i/17) for i in range(18)],[.021-.018*i/17 for i in range(18)],shade,5)
        for k in range(12):
            t=.364+.05*k
            for s in [-1,1]:
                length=.29*sin((t-.28)*pi/.74)**.65+.041
                rows=[]
                for i in range(6):
                    u=i/5
                    p=mid(t)+length*u*(side*s+direct*.68+Z*(.28-.85*u))
                    w=.051*sin(pi*(.022+.97*u))**.7
                    rows.append([p+direct*w*v-Z*(.018*abs(v)*sin(pi*u)) for v in [-1,0,1]])
                sheet(rows,rng.choice([shade,leaf,leaf,sprout] if j<9 else [sprout,leaf]),smooth=False)
    finish().scale=V((size,size,size))

def chandelier():
    workshop('04  •  Deco lighting')
    start('Orion • flush mount',(0,1.35,0))
    for z,r,h,m in [(3.569,1.29,.039,black),(3.54,1.202,.03,gold),(3.506,1.167,.04,dark),(3.455,.8,.09,brass),
                     (3.36,.715,.125,glow),(3.178,.534,.09,opal),(3.047,.349,.084,glow),(2.976,.215,.061,gold)]:
        turn(zero,[(z-h*.5,r*.969),(z-h*.39,r),(z+h*.5,r)],m,72)
    for r in [1.127,1.088,.825]:
        ring((0,0,3.478),r,.012,glint,1,72)
    for j in range(36):
        a=tau*j/36
        line(.838*cos(a),.838*sin(a),3.473,1.076*cos(a),1.076*sin(a),3.473,.009,gold)
    for k,(r,n,z,h) in enumerate([(.734,56,3.416,.221),(.566,44,3.244,.191),(.389,32,3.105,.162)]):
        ring((0,0,z),r,.024,gold,n=72)
        ring((0,0,z-h),r*.975,.018,gold,n=72)
        for j in range(n):
            a=j*tau/n
            x=r*cos(a);d=r*sin(a)
            turn((x,d,z),[(-h,.027),(-h*.89,.043),(-.027,.043),(0,.034)],glow if j%2 else opal,7)
            if j%4==0:line(x*1.053,d*1.053,z,x*1.053,d*1.053,z-h,.009,gold)
    soft((0,0,2.95),(.186,.186,.088),opal,.88)
    dot((0,0,2.851),.04,gold)
    finish()
    for s in [-1,1]:
        start('Wall torch • alabaster',(5.817,1.072+s*1.72,2.123),-pi/2)
        soft((0,0,0),(.15,.066,.58),black,.38)
        for j in range(-2,3):
            x=j*.061
            h=.373-.063*abs(j)
            turn((x,.104,0),[(-h,.035),(h,.035)],glow,12)
            for m in [-1,1]:
                turn((x,.104,h*m),[(-.036,.043),(.036,.043)],gold,12)
        for z in [-.126,.126]:slab((0,.146,z),(.345,.053,.03),.021,gold)
        finish()

sunbed()
salon()
curtain()
plant(-5.375,-2.085,'West kentia',.888,6)
plant(5.372,-2.008,'East kentia',1.,14)
chandelier()
bpy.context.view_layer.update()
path=root/'art/penthouse.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_yup=True,export_animations=False,export_lights=False,export_cameras=False)
print(sum(len(o.data.loop_triangles) for o in sc.objects),'triangles')
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.color_type='MATERIAL'
            space.shading.show_cavity=True
            space.overlay.show_overlays=False
            space.region_3d.view_location=(0,0,1)
            space.region_3d.view_rotation=Q((1,0,0),1.14)
            space.region_3d.view_distance=14
sc.world=bpy.data.worlds.new('Gallery')
sc.world.color=(.31,.31,.34)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'dev/Penthouse.blend'),compress=True)

