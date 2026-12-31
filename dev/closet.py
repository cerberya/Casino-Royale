"""Maison Royale • dressing room. Run in a clean background Blender process:
blender --background --factory-startup --python dev/closet.py
The origin is on the floor at the centre of the interactive mirror.
"""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from interior_mesh import *

sc.name='Maison Royale • Dressing room'
wood=material('Mahogany veneer','683126',.09,.43)
trim=material('Antique brass','C58B46',.58,.31,.045)
cognac=material('Saddle leather','984522',.12,.36)
ink=material('Black calfskin','211B27',.14,.27)
felt=material('Bottle green felt','092A2A',0,.88)
navy=material('Midnight wool','233751',0,.7)
cream=material('Ivory barathea','F8EBCA',0,.57)
claret=material('Bordeaux velvet','821C3D',0,.64)
pine=material('Pine worsted','114D46',0,.59)
camel=material('Camel hair','B58658',0,.64)
slate=material('Dove grey','737380',0,.67)
powder=material('Blue poplin','A9CBE1',0,.69)
rose=material('Tea rose','DC9497',0,.63)
pearl=material('Light silk','FFF2C7',.14,.34)
pellicle=material('Vanity globe','FFDBA6',.01,.27,1.45)
wash=material('Diffuser','FFC77E',0,.36,.82)
SUITS=[navy,claret,camel,cream,ink,pine,slate]
N=24
def box(p,dims,m):
    x,d,z=p;a,b,h=[u*.5 for u in dims]
    loft([[(x+a*i,d+b*j,z+h*k) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for k in [-1,1]],m,False)
def plaque(outline,y,depth,m):
    loft([[(x,y+t,z) for x,z in outline] for t in (0,depth)],m,False)
def frame(x,d,z,w,h,b,m):
    for s in [-1,1]:
        box((x+s*w/2,d,z),(b,b,h+b),m)
        box((x,d,z+s*h/2),(w,b,b),m)
def reeding(x,d,z,w,h,count,m):
    for i in range(count):
        u=x+w*((i+.5)/count-.5)
        turn((u,d,z),[(-h/2,w*.49/count),(h/2,w*.49/count)],m,10,.72)
def drawer(x,z):
    box((x,.284,z),(1.391,.54,.248),walnut)
    box((x,.558,z),(1.331,.032,.207),wood)
    frame(x,.579,z,1.284,.168,.009,trim)
    for s in [-1,1]:
        for j in range(3):
            box((x+s*(.522+j*.038),.584,z),(.012,.01,.117-.029*j),brass)
        soft((x+s*.148,.586,z),(.04,.013,.04),trim,.94,n=12,h=6)
        line(x+s*.148,.59,z,x+s*.148,.634,z,.015,gold)
    line(x-.179,.632,z,x+.179,.632,z,.017,gold)
    line(x-.103,.632,z,x+.103,.632,z,.018,black)
def joinery():
    start('Lacquer • fitted carcass')
    box((0,0,1.741),(4.68,.062,3.48),walnut)
    box((0,.04,1.69),(4.58,.04,3.15),felt)
    box((0,.245,.063),(4.636,.487,.126),black)
    for z,h,m in [(.123,.086,walnut),(.735,.083,walnut),(2.473,.074,walnut),
                  (3.192,.098,walnut),(3.342,.213,dark),(3.488,.087,wood)]:
        box((0,.285,z),(4.68,.591,h),m)
        box((0,.586,z),(4.681,.024,.018),gold)
    for z in [.165,.696,.771,2.442,3.235,3.445,3.534]:
        box((0,.577,z),(4.694,.05,.014),trim)
    for z in [2.427,3.127]:
        box((0,.474,z),(4.566,.059,.023),wash)
    for x in [-2.289,-.763,.763,2.289]:
        box((x,.286,1.794),(.113,.588,3.323),walnut)
        box((x,.583,1.713),(.102,.034,3.103),black)
        reeding(x,.606,1.608,.089,2.829,4,wood)
        for s in [-1,1]:
            box((x+.046*s,.615,1.599),(.01,2*.006,2.911),trim)
        for z in [.212,.698,.789,2.428,2.516,3.083,3.145]:
            box((x,.603,z),(.124,.063,.028),gold)
    for x in [-1.526,0,1.526]:
        for z in [.307,.579]:drawer(x,z)
        for s in [-1,1]:
            box((x+s*.382,.598,3.344),(.589,.018,.009),trim)
            diamond(x+s*.142,.602,3.344,.031,.026,trim)
        diamond(x,.6,3.344,.066,.067,gold)
        diamond(x,.611,3.344,.041,.044,black)
        diamond(x,.621,3.344,.022,.023,glint)
    finish()
def hatbox(x,y,z,m):
    turn((x,y,z),[(0,.231),(.021,.244),(.254,.244),(.266,.251),(.321,.251),(.327,.243)],m,32)
    for r,h in [(.246,.025),(.25,.253),(.252,.312)]:ring((x,y,z+h),r,.006,gold,n=32)
    for s in [-1,1]:
        dot((x+s*.071,y+.238,z+.153),.012,gold)
    pipe([(x-.071,y+.239,z+.153),(x-.045,y+.257,z+.104),(x+.045,y+.257,z+.104),(x+.071,y+.239,z+.153)],.008,cognac)
def case(x,y,z,w,h,m):
    slab((x,y,z+h*.5),(w,.419,h),.043,m,.019)
    piping((x,y,z+h*.66),(w/2+.002,.21),.045,.006,honey)
    for s in [-1,1]:
        u=x+s*w*.312
        slab((u,y,z+h*.5),(.041,.432,h+.008),.014,walnut,.006)
        box((u,y+.219,z+h*.53),(.054,.026,.063),gold)
        box((u,y+.235,z+h*.57),(.034,.012,.041),brass)
        dot((u,y+.245,z+h*.57),.006,black)
    pipe([(x-.091,y+.21,z+h*.5),(x-.084,y+.245,z+h*.44),(x+.084,y+.245,z+h*.44),(x+.091,y+.21,z+h*.5)],.012,ink)
def shoe(x,d,z,m):
    # Toe, waist, heel and stitched vamp follow a single last.
    soft((x,d,z+.02),(.084,.187,.02),black,.45,n=16,h=8)
    rows=[]
    for dz,a,b,dy in [(.027,.081,.181,0),(.05,.083,.179,0),(.078,.079,.166,-.004),
                     (.096,.072,.112,-.045),(.131,.059,.089,-.069),(.146,.054,.081,-.082)]:
        rows.append([(x+a*sp(cos(i*tau/18),.79),d+dy+b*sp(sin(i*tau/18),.79),z+dz) for i in range(18)])
    loft(rows,m)
    soft((x,d-.087,z+.145),(.043,.066,.006),black,.74,n=12,h=6)
    for j in range(3):
        line(x-.043,d+.053-.013*j,z+.102+.009*j,x+.043,d+.053-.013*j,z+.102+.009*j,.004,black)
    pipe([(x-.063,d+.109,z+.069),(x,d+.097,z+.087),(x+.063,d+.109,z+.069)],.003,brass,5)
def accessories(s):
    # Hand luggage, cologne bottles and rolled silk ties in a velvet tray.
    case(-s*.384,.303,.783,.496,.205,cognac if s>0 else wine)
    slab((s*.278,.305,.803),(.758,.408,.045),.041,trim)
    slab((s*.278,.305,.827),(.736,.383,.014),.036,black,.004)
    for j in range(3):
        x=s*(.031+.147*j)
        h=[.172,.248,.197][j]
        d=.265+.072*(j%2)
        slab((x,d,.831+h*.5),(.121,.118,h),.018,[green,cognac,navy][j])
        box((x,d+.06,.84+h*.5),(.081,.007,.089),oyster)
        diamond(x,d+.065,.84+h*.5,.019,.03,ink)
        turn((x,d,.83+h),[(0,.042),(.03,.035),(.038,.049),(.071,.048)],gold,12)
    for j in range(3):
        x=s*.525
        d=.178+.116*j
        line(x-.086,d,.892,x+.086,d,.892,.056,[claret,powder,pine][j])
        line(x-.008,d,.892,x+.008,d,.892,.057,honey)
        line(x-.087,d,.892,x+.087,d,.892,.026,black)
def shirt(x,d,z,m,index):
    slab((x,d,z+.036),(.481,.421,.069),.052,m,.033)
    if index<2:return
    # Placket, buttons and folded collar on the top shirt.
    slab((x,d+.037,z+.071),(.037,.326,.005),.002,m,.001)
    for v in [.004,.081,.152]:dot((x,d+v,z+.076),.006,pearl)
    ring((x,d-.105,z+.102),.083,.023,m,.63,n=20)
    for s in [-1,1]:
        loft([[(x+s*u,d+v,z+h+t) for u,v,h in [(.005,-.076,.107),(.086,-.137,.123),(.103,-.087,.105),(.047,.009,.074)]] for t in [0,.008]],m,False)
def shelves(s,x):
    start('Haberdashery • folded linen & leather',(x,0,0))
    for h in [1.147,1.562,1.988]:
        box((0,.285,h),(1.449,.548,.05),walnut)
        box((0,.56,h),(1.425,.018,.014),gold)
        box((0,.491,h-.029),(1.378,.028,.012),wash)
    accessories(s)
    for j in range(2):
        for i in [-1,1]:
            for k in range(3):
                shirt(.314*i,.306,1.176+.415*j+k*.073,[cream,powder,rose,slate,ivory,navy][(i*s*2+k+j)%6],k)
    for i in [-1,1]:
        case(.333*i,.317,2.016,.578,.253,cognac if s==i else dark)
    finish()


def coat(style,side):
    main=SUITS[style]
    lapel=ink if main in [cream,claret,ink] else main
    bow=claret if main in [cream,ink,camel] else ink
    # The hanger hook sits on the rail, with the collar wrapped over its yoke.
    path=[(.043*cos(a),0,-.012+.046*sin(a)) for a in [pi*1.48-i*.19 for i in range(29)]]
    pipe([(0,0,-.132)]+path,.0065,gold,7)
    pipe([(-.23,0,-.191),(-.087,0,-.128),(0,0,-.115),(.087,0,-.128),(.23,0,-.191)],.017,cognac)
    profile=[(-1.046,.186,.054),(-1.023,.227,.062),(-.815,.223,.063),(-.63,.195,.054),
             (-.439,.217,.062),(-.252,.241,.063),(-.206,.24,.061),(-.17,.182,.057),(-.136,.091,.047)]
    rows=[]
    for z,r,depth in profile:
        rows.append([(r*sp(cos(tau*i/N),.81),depth*sp(sin(tau*i/N),.66)+.005*sin(4*tau*i/N+z*3),z)
                     for i in range(N)])
    loft(rows,main)
    plaque([(-.087,-.132),(.087,-.132),(0,-.534)],.068,.006,ivory)
    for s in [-1,1]:
        sleeve=[(s*x,y,z) for x,y,z in [(.168,.004,-.171),(.223,0,-.202),(.243,0,-.275),(.245,.006,-.53),
                  (.236,.014,-.682),(.24,.035,-.904),(.24,.036,-.924)]]
        pipe(sleeve,[.016,.055,.062,.054,.051,.049,.046],main,12)
        line(.24*s,.036,-.924,.24*s,.036,-.94,.041,ivory)
        for j in range(3):dot((s*.287,.039,-.872+j*.019),.0055,trim)
        plaque([(s*x,z) for x,z in [(.039,-.128),(.151,-.172),(.11,-.225),(.17,-.213),
                (.014,-.555),(-.006,-.567),(.054,-.274)]],.072,.012,lapel)
        plaque([(s*.068,-.124),(s*.005,-.15),(s*.041,-.22),(s*.076,-.148)],.083,.006,ivory)
        soft((s*.036,.095,-.19),(.032,.012,.021),bow,.58,0,s*.2,n=12,h=6)
        line(.065*s,.063,-.755,.175*s,.053,-.746,.009,lapel)
        if style==0:
            for j in range(1,6):
                x=.031*j*s
                line(x,.068-.011*(j/5)**2,-.423,x,.066-.009*(j/5)**2,-1.016,.0019,slate)
    soft((0,.095,-.19),(.016,.016,.016),bow,.6,n=10,h=6)
    for j in range(3):dot((.005,.066,-.562-j*.081),.011,gold if style in (2,5) else ink)
    plaque([(.122,-.352),(.142,-.321),(.155,-.337),(.177,-.317),(.176,-.354)],.062,.005,ivory)
    line(.117,.07,-.358,.181,.066,-.354,.007,lapel)
def jackets(s,x,bay):
    start('Brass valet rail & oxfords',(x,0,0))
    line(-.705,.32,2.304,.705,.32,2.304,.018,gold)
    for sign in [-1,1]:
        line(.62*sign,.32,2.304,.62*sign,.32,2.444,.014,gold)
        dot((.62*sign,.32,2.302),.025,brass)
    if bay:
        accessories(-s)
    else:
        for i in range(3):
            for u in [-1,1]:shoe((i-1)*.42+.094*u,.311,.782,[ink,cognac,walnut][(i+s)%3])
    finish()
    order=([6,5,2,0,3] if s==1 else [4,0,6,2,1]) if bay==0 else ([1,2,3,6,5] if s==1 else [5,6,0,3,4])
    for i,style in enumerate(order):
        u=x+s*(i-2)*.24
        start('Dinner jacket • '+SUITS[style].name,(u,.32,2.304),s*(1.215 if i<4 else .995))
        coat(style,s)
        finish()
def wardrobe(s):
    workshop('01  •  North wardrobe' if s==1 else '02  •  South wardrobe',(s*2.027,2.598,0),-s*pi/2)
    joinery()
    for bay in [-1,0,1]:
        x=bay*1.526
        if bay==s:shelves(s,x)
        else:jackets(s,x,bay)
        start('Millinery • display plinth',(x,0,0))
        for i in [-1,1]:
            if s==i or (bay==0 and s<0):
                turn((i*.326,.318,2.51),[(0,.136),(.022,.14),(.042,.109),(.052,.042),(.068,.02),(.185,.018),(.205,.094),(.224,.087)],trim,20)
                ring((i*.326,.318,2.548),.116,.005,glint,n=20)
            else:hatbox(i*.326,.3,2.519,claret if s<0 else green)
        finish()

def mirror():
    workshop('03  •  The looking glass')
    start('Stepped enamel • lighted frame')
    box((0,-.115,1.801),(4.15,.149,3.602),dark)
    box((0,-.045,1.392),(3.32,.063,2.77),walnut)
    # Keep the full 2.68 × 2.56 metre silvered area free for the live viewport.
    for w,h,r,y,m in [(2.708,2.588,.024,.018,gold),(2.78,2.665,.046,.014,black),
                         (2.859,2.72,.023,.037,trim),(2.949,2.779,.03,.033,gold)]:
        frame(0,y,1.36,w,h,r,m)
    for s in [-1,1]:
        x=1.389*s
        reeding(1.84*s,.007,1.525,.461,3.03,8,wood)
        box((x,.173,1.392),(.101,.308,2.766),black)
        for off in [-.047,.047]:
            line(x+off,.329,.052,x+off,.329,2.739,.006,gold)
        for z in [.041,2.749]:
            box((x,.179,z),(.126,.326,.042),trim)
        for j in range(10):
            z=.193+j*.263
            soft((x,.344,z),(.045,.03,.045),trim,.86,n=16,h=8)
            soft((x,.387,z),(.04,.041,.04),pellicle,1,n=16,h=10)
        for j in range(4):
            x=s*(1.223+j*.062)
            h=2.817+.049*j
            box((x,.009,h),(.046,.062,.105+j*.069),trim)
            box((x,.049,h),(.024,.025,.08+j*.07),glow)
        for j in range(3):
            u=1.296-.047*j
            pipe([(s*u,.018,2.69),(s*u,.038,2.63),(s*1.38,.038,2.63-abs(1.38-u))],.006,gold)
    finish()
    start('Maison Royale • scalloped sunburst')
    # Clipped gold fans over the mirror echo the penthouse headboard.
    for j in range(-8,9):
        a=j*pi/18
        for r,d,m in [(1,.004,trim),(.943,.016,green)]:
            pts=[(0,2.86)]+[(r*1.147*sin(t),2.86+r*.611*cos(t)) for t in (a-.084,a-.042,a,a+.042,a+.084)]
            plaque(pts,d,.009,m)
        line(0,.03,2.86,1.016*sin(a),.03,2.86+.551*cos(a),.0065,gold)
    for r in [.993,1.037]:
        pipe([(1.147*r*sin(j*pi/80),.032,2.86+r*.611*cos(j*pi/80)) for j in range(-40,41)],.008,glint)
    for j in range(3):
        box((0,.052+j*.031,2.858),(2.36-.066*j,.041,.269-.035*j),[gold,black,dark][j])
    diamond(0,.101,3.067,.095,.131,trim)
    diamond(0,.113,3.067,.073,.105,black)
    diamond(0,.122,3.067,.044,.073,glow)
    finish()
def ceiling():
    workshop('04  •  Cornice & opaline lights')
    start('Coved ceiling')
    box((0,2.58,3.645),(4.152,5.68,.09),dark)
    for s in [-1,1]:
        for x,w,z,h,m in [(1.396,.176,3.532,.131,walnut),(1.306,.028,3.493,.036,gold),
                          (1.278,.032,3.515,.024,wash),(1.17,.023,3.589,.018,gold)]:
            box((s*x,2.638,z),(w,5.414,h),m)
        box((0,2.652+s*2.399,3.589),(2.347,.025,.018),gold)
    finish()
    for d in [1.587,3.861]:
        start('Pleated glass • flush mount',(0,d,0))
        turn(zero,[(3.493,.46),(3.528,.566),(3.554,.578),(3.597,.578)],black,48)
        for r,z in [(.566,3.537),(.489,3.514),(.431,3.472),(.366,3.334),(.241,3.261)]:
            ring((0,0,z),r,.012,gold,n=48)
        turn(zero,[(3.238,.198),(3.264,.248),(3.342,.326),(3.392,.392),(3.486,.418)],wash,48)
        for j in range(32):
            a=tau*j/32
            pipe([(r*cos(a),r*sin(a),z) for r,z in [(.425,3.495),(.428,3.451),(.37,3.347)]],.036,pellicle,8)
        dot((0,0,3.232),.043,trim)
        finish()

wardrobe(-1)
wardrobe(1)
mirror()
ceiling()
bpy.context.view_layer.update()
for collection in list(sc.collection.children)[:2]:
    for obj in collection.objects:
        assert min(abs((obj.matrix_world@v.co).x) for v in obj.data.vertices)>1.30, obj.name+' crosses the aisle'
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.color_type='MATERIAL'
            space.shading.show_cavity=True
            space.overlay.show_overlays=False
            space.region_3d.view_location=(0,-2.45,1.727)
            space.region_3d.view_rotation=Q((1,0,0),pi/2-.065)
            space.region_3d.view_distance=6.78
sc.world=bpy.data.worlds.new('Gallery')
sc.world.color=(.31,.31,.34)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'dev/Dressing Room.blend'),compress=True)
# Preserve individual pieces in the source. Batch only the static game meshes
# so both cameras can draw each material once per bank of shelves.
for collection in sc.collection.children:
    bpy.ops.object.select_all(action='DESELECT')
    for obj in collection.objects:obj.select_set(True)
    bpy.context.view_layer.objects.active=collection.objects[0]
    bpy.ops.object.join()
    bpy.context.object.name=collection.name
bpy.ops.export_scene.gltf(filepath=str(root/'art/closet.glb'),export_yup=True,export_animations=False,export_lights=False,export_cameras=False)
print(sum(len(o.data.loop_triangles) for o in sc.objects),'triangles')

