"""Sculpt interchangeable hair and facial hair on the exact portrait profile.
Run with Blender from the project root. Coordinates are millimetres.
"""
import sys,random
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from studio import clear,ART,DEV,bpy,paint
from portrait import profile,depth
from math import sin,cos,pi,sqrt,exp,atan2
from mathutils import Vector

clear()
hair=paint("Fibre",(1,1,1),.74)

def smooth(a,b,x):
    u=min(1.,max(0.,(x-a)/(b-a)))
    return u*u*(3.-2.*u)

def mix(a,b,t): return a+(b-a)*t

def gauss(u): return exp(-u*u)

def curve(keys,x):
    for (a,u),(b,v) in zip(keys,keys[1:]):
        if x<=b: return mix(u,v,smooth(a,b,x))
    return keys[-1][1]

class Style:
    def __init__(self,name):
        self.name=name
        self.detail=random.Random(618+sum(map(ord,name)))
        self.p=[]
        self.c=[]
        self.uv=[]
        self.directions=[]
        self.f=[]
        self.anchor=Vector((0,-12,1759) if name.startswith("Cut") else (0,-99,1615))

    def grid(self,n,m,fn,closed=False):
        start=len(self.p)
        w=n if closed else n+1
        for j in range(m+1):
            for i in range(w):
                p,c,uv,*direction=fn(i/n,j/m)
                self.directions.append(direction[0] if direction else None)
                self.p.append((p-self.anchor)*.001)
                self.c.append((*c,1.))
                self.uv.append(uv)
                if j and (i or closed):
                    b=start+j*w+i
                    a=b-1 if i else b+w-1
                    self.f.append((a-w,b-w,b,a))

    def lock(self,guide,width,rise,shade,steps=12,tail=0.,sides=7,coil=False):
        """Split each swept guide into fine, lapped sections with staggered tips."""
        rng=self.detail
        face=self.name.startswith("Beard")
        count=1 if coil or face else max(1,min(5,round(width/2.9)))
        # Reuse the moving frame so neighboring strands keep a shared flow.
        path=[guide(j/steps) for j in range(steps+1)]
        frames=[]
        for j,(p,n) in enumerate(path):
            tangent=(path[min(steps,j+1)][0]-path[max(0,j-1)][0]).normalized()
            across=tangent.cross(n).normalized()
            frames.append((p,n,across,tangent))
        for i in range(count):
            offset=(2*(i+.5)/count-1)*.90
            w=width/count*(1.18 if count>1 else 1.)*rng.uniform(.83,1.06)
            skew=rng.uniform(-.14,.14) if count>1 else 0.
            phase=rng.uniform(0,2*pi)
            tone=shade*rng.uniform(.92,1.08)
            amp=rng.uniform(.82,1.00)
            band=[]
            for j,(p,n,across,tangent) in enumerate(frames):
                t=j/steps
                shape=sin(pi*max(.001,min(.999,t)))
                weight=shape**(.77 if coil else .81)
                drift=offset+skew*sin(t*5.+phase)
                lateral=width*drift*shape**.58*(1.04-.17*t)
                crown=rise*weight*(1+.1*cos(pi*t))*(amp-.29*drift*drift)
                if not face:
                    # Clippers follow the curve over the ear and the nape.
                    side=smooth(47,68,abs(p.x))*smooth(78,54,-p.y)
                    taper=side*(1.-smooth(1732,1782,p.z))
                    crown*=1.-.86*taper
                h=min(crown*.71+.14*weight, w*(.43 if coil else .27)*weight)
                along=cos(phase)*min(width*.35,2.2)*(2.*t-1.)
                mid=p+n*(crown-h-(2.5 if not face else 1.2)*(1.-weight)+tail*.62*t**4)
                mid+=across*lateral+tangent*along
                band.append((mid,n,across,h,w*shape**.65*(1.08-.28*t)))
            def section(q,t):
                j=round(t*steps)
                p,n,across,h,span=band[j]
                a=2*pi*q
                point=p+n*(h*cos(a))+across*(span*sin(a))
                c=tone*(.92+.08*cos(a))*(.85+.15*sin(t*pi))
                u=w*sin(a)+.12*sin(t*6.+phase)+phase
                return point,(c,1.,.5),(u,t),n
            self.grid(min(7,sides) if count==1 else 6,steps,section,True)

    def finish(self):
        assert all(abs(p.x)<.16 and abs(p.y)<.22 and abs(p.z)<.19 for p in self.p),self.name
        data=bpy.data.meshes.new(self.name)
        data.from_pydata(self.p,[],self.f)
        data.materials.append(hair)
        for p in data.polygons: p.use_smooth=True
        # A sheet of adjacent hairs catches a single broad highlight.
        # Let the guide soften the individual ridges without losing their relief.
        if any(self.directions):
            normals=[]
            for v,normal in zip(data.vertices,self.directions):
                n=v.normal
                if normal is not None and n.dot(normal)>-.35:
                    n=n.lerp(normal,.56).normalized()
                normals.append(n)
            data.normals_split_custom_set_from_vertices(normals)
        cols=data.color_attributes.new(name="Shade",type="BYTE_COLOR",domain="POINT")
        cols.data.foreach_set("color",[v for c in self.c for v in c])
        data.color_attributes.active_color=cols
        flow=data.uv_layers.new(name="Grain")
        flow.data.foreach_set("uv",[v for loop in data.loops for v in self.uv[loop.vertex_index]])
        obj=bpy.data.objects.new(self.name,data)
        bpy.context.collection.objects.link(obj)
        obj.select_set(True)

def skull(a,z):
    w,f,b=profile(z)
    x=w*sin(a)
    d=depth(x,z) if cos(a)>0 else (f+b)/2+(f-b)*cos(a)/2
    return Vector((x,-d,z))

def hairline(a,style):
    k=abs(a)
    high=1773+6*gauss((k-.54)/.21)+1.24*sin(a*11+.62)+.68*sin(27*a-.4)
    if style==2: high+=4*sin(3*a)-14*gauss((a-.425)/.245)
    if style==3: high+=3*cos(5*a)
    if style==7: high+=2*gauss(k/.22)-11*gauss((k-.57)/.35)
    if style==5: high-=15+1.6*cos(a*18)
    if style==6: high-=16
    # A broad taper overlaps the cheek from 1697 to 1724 mm, ahead of the ear.
    base=curve([(0,high),(.65,high),(.90,1750),(1.045,1740),(1.125,1717),
                (1.17,1698),(1.25,1695),(1.335,1699),(1.405,1724),
                (1.59,1734),(1.84,1722),(2.02,1670),(2.35,1654),(pi,1648)],k)
    if style==7: base-=18*smooth(1.7,2.5,k)
    if style in [1,3,5]: base+=7*smooth(1.9,2.35,k)
    return base+.65*sin(31*a)+.4*sin(49*a)

def cut(style,hat=False):
    item=Style("Cut%d%s"%(style,"Hat" if hat else ""))
    rng=random.Random(301+style)
    random_range=rng.uniform
    def surface(a,z):
        k=abs(a)
        p=skull(a,z)
        x,d=p.x,-p.y
        width=max(.02,profile(z)[0]/77)
        normal=Vector((width*sin(a),-width*cos(a),max(0.,(z-1738)/87.))).normalized()
        top=smooth(1738,1822,z)
        front=smooth(-42,70,d)
        side=smooth(1.06,1.33,k)*(1-smooth(1762,1826,z))
        high=smooth(1731,1795,z)
        bulk=2.7+5.5*top
        shade=.63
        if style==1:
            bulk=1.35+2.1*top
        if style==2:
            part=x-32-.15*d
            bulk+=high*(front*6-5*gauss(part/5)*smooth(-33,53,d))
            shade-=.36*gauss(part/6)*smooth(-40,42,d)
        if style==3:
            bulk+=high*(2+12*front)*gauss((x+8)/57)
        if style==4:
            bulk+=top*3.8
        if style==7:
            part=x+1.5
            bulk+=high*(7+front*5-9*gauss(part/7)*smooth(-49,25,d))+side*4
            shade-=.34*gauss(part/7)*smooth(-45,26,d)
        if style in (5,6):
            wave=sin(.29*x+.5*sin(.3*d))+cos(.27*z+.21*d)+.61*cos(.38*d-.14*x)
            bulk+=high*((9 if style==5 else 28)+wave*1.7)
            if style==6: bulk+=smooth(1714,1758,z)*(8+5*side)
        if style!=1: bulk+=high*(.82*sin(x*.14+d*.06)+.39*cos(x*.31-d*.18))
        if hat: bulk=mix(bulk,1.35,smooth(1712,1740,z))
        undercut=smooth(.79,1.19,k)*(1.-smooth(1.85,2.6,k))
        bulk=mix(bulk,.78,undercut*(1.-smooth(1724,1783,z)))
        return p,normal,bulk,shade

    def scalp(t,u):
        a=(t*2-1)*pi
        k=abs(a)
        base=hairline(a,style)
        z=mix(base,1834.98,sin(u*pi*.5))
        p,n,bulk,shade=surface(a,z)
        edge=z-base
        temple=smooth(.81,1.14,k)*(1.-smooth(1.36,1.63,k))
        fade=1.-smooth(1727,1776,z)
        bulk=mix(bulk,.72,temple*fade)
        # Shorter roots roll into the skin instead of ending in a lip.
        boundary=smooth(0,12 if k<1.0 else 16,edge)
        lift=mix(-.72,bulk,smooth(0.,6.,edge))
        lift=mix(lift,min(lift,1.25)+(max(0,bulk-1.25))*boundary,smooth(2,5,edge))
        density=.15+.85*smooth(1,10+9*temple,edge)
        if style in (1,3,5,6):
            density*=1.-.12*fade*smooth(.9,1.2,k)
        if style==1: density*=.96
        return p+n*lift,(shade,density,1. if style==1 else 0.),(a*80,z*.01)

    n=144 if not hat else 108
    item.grid(n,50 if not hat else 34,scalp,True)
    item.f.append(tuple(range(len(item.p)-n,len(item.p))))
    if hat or style==1:
        item.finish()
        return

    # Draw curved guides on a polar chart of the cranium. Crossing the
    # crown is continuous and the roots always follow the portrait.
    def chart(x,d):
        r=sqrt(x*x+d*d)
        a=atan2(x,d)
        # Limit the drop of the ends at the temples and nape.
        floor=1755-5*smooth(.55,1.03,abs(a))-29*smooth(1.72,2.58,abs(a))
        if style==7: floor-=9
        if style==2: floor+=4+6*smooth(.22,.68,a)+10*gauss((a-.43)/.20)
        if style==4: floor+=7
        if style==6: floor+=8
        if style in (5,6): floor=max(floor,hairline(a,style)+4)
        delta=1834.98-96*r*r-floor
        z=min(1834.98,floor+.5*(delta+sqrt(delta*delta+21)))
        p,n,bulk,_=surface(a,z)
        if r<.08:
            p.x*=r/.08
            p.y=mix(-10,p.y,r/.08)
        edge=.18+.82*smooth(-6,17,z-hairline(a,style))
        if style in (5,6): edge=.58+.42*smooth(1,15,z-hairline(a,style))
        return p+n*(bulk*edge),n

    def sweep(keys,width,rise,shade,steps=15,tail=0.,sides=10):
        def guide(t):
            a,b,c,d=keys
            mix0=(1.-t)**3
            mix1=3*t*(1.-t)**2
            mix2=3*t*t*(1.-t)
            mix3=t**3
            x,y=[a[i]*mix0+b[i]*mix1+c[i]*mix2+d[i]*mix3 for i in range(2)]
            return chart(x,y)
        item.lock(guide,width,rise,shade,steps,tail,sides)

    if style in [2,3,4,7]:
        # Lay small secondary sections from the temple behind the ear.
        for side in [-1,1]:
            for j in range(12):
                q=j/11
                start=.99-.35*q
                end=1.53+.96*q
                h=1754+q*47
                dz=random_range(-3,3)
                def behind(t):
                    a=side*mix(start,end,t)
                    z=mix(h,1742-19*q,t)+dz+9*sin(pi*t)
                    p,n,bulk,_=surface(a,z)
                    return p+n*(bulk*.55),n
                item.lock(behind,random_range(3.1,6.7),random_range(1.2,2.1),random_range(.58,.83),11)
        # Follow the crown into the nape. Sink the last part of each fine
        # strand into the shorter undercoat before the fade begins.
        for j in range(35):
            angle=1.88+(2*pi-3.76)*(j+.5)/35
            start=1810+7*sin(3.7*angle)
            bottom=1705+10*sin(3*angle)+3*cos(14*angle)
            if style==7: bottom-=9
            def nape(t):
                a=angle+.126*sin(pi*t)*sin(2.2*angle+1.)+.12*(1.-t)
                z=mix(start,bottom,t)
                p,n,bulk,_=surface(a,z)
                return p+n*(bulk*mix(.93,.32,t)),n
            item.lock(nape,5.2,5.5+sin(j*7.),.73+.09*sin(j*3.74),13)
    if style==2:
        # Short part, longer waves sweeping across the forehead.
        for side in [-1,1]:
            for j in reversed(range(15)):
                q=j/14
                d=.663-1.37*q
                x=.317+.063*d
                end=side*(.92+.13*sin(q*pi)-.16*q*q)
                drift=random_range(-.033,.033)
                if side<0:
                    path=[(x,d), (x-.23,d+.14*(1-q)+drift),
                          (end*.68,d-.015-.19*q+drift),(end,d-.48+drift)]
                else:
                    path=[(x,d), (x+.17,d-.055+drift),(end*.92,d-.21+drift),(end,d-.39+drift)]
                sweep(path,random_range(11,17) if side<0 else random_range(9,14),
                      random_range(5.,8.)*(1. if side<0 else .72),random_range(.62,.94),18)
        for j in range(4):
            t=j*.043
            sweep([(.348,.649-t),(.02,.945-t*.98),(-.52,.91-t*.94),(-.86-t*.64,.32-t)],
                  7.9+j*.94,7+j*1.38,.72+j*.048,21,1.)
        for j in range(3):
            t=j*.032
            sweep([(.33,.646-t),(-.01,.96-t),(-.52,.78-t),(-.62-t,.64-t)],
                  2.85+j*.74,6.15+j*.74,.86,16,1.)
    if style in [3,4]:
        for j in range(19):
            x=(j-9)/11.+random_range(-.015,.015)
            front=.8-.53*x*x+random_range(-.031,.025)
            swing=(-.24+.06*sin(8*x)) if style==3 else .104*sin(5*x+.48)
            side=x*.18+random_range(-.032,.032)
            length=random_range(.72,1.06)
            path=[(x,front),(x+swing+side,front-.32),(x+swing+.12+side,-.36),(x*.91+side,-length+.28*x*x)]
            sweep(path,random_range(9,16),random_range(3.3,6.4),random_range(.62,.93),20)
        if style==4:
            for j in range(11):
                x=(j-5)*.115+.02
                f=.826-.52*x*x+random_range(-.025,.016)
                sweep([(x,f),(x+.18,f-.22),(x+.14,-.04),(x-.022,-.33)],
                      random_range(3.,7.3),random_range(5.3,8.),random_range(.68,.88),17)
        if style==3:
            # The quiff has a lifted crest with a few shorter broken tips.
            for j in range(15):
                x=(j-7)/11+random_range(-.013,.013)
                d=.82-.35*x*x+random_range(-.03,.03)
                sweep([(x,d),(x-.19,d+.025),(x-.39,.54),(x-.17+random_range(-.12,.09),random_range(-.12,.24))],
                      random_range(8,14),random_range(9,17)*(1-.55*x*x),random_range(.66,.97),15,4)
    if style==7:
        for side in (-1,1):
            for j in reversed(range(17)):
                t=j/16
                d=.8-1.46*t
                x=side*(.95+.08*sin(t*pi))
                path=[(.003*side,d),(.34*side,d+.17-.2*t),(x,d+.17-.41*t),(1.06*x,d-.53+random_range(-.1,.12))]
                sweep(path,random_range(12,15),random_range(6,12),random_range(.65,.97),16)
            for j in range(6):
                q=j/5.
                sweep([(side*.04,.72-q*.18),(side*.23,1.016-q*.24),(side*.72,.915-q*.21),
                       (side*(.81+.16*q),.62-q*.43)],random_range(5.4,10),9+5*q,random_range(.7,.95),17,4)

    if style in [5,6]:
        # Curl groups run in alternating arcs. Jitter breaks the outline
        # without relying on a repeating bump pattern across the scalp.
        for j in range(13):
            r=(j+.3)/12.92
            count=max(3,int(55*r))
            for i in range(count):
                a=(i+random_range(-.32,.32)+.43*(j%2))*2*pi/count
                radius=r+random_range(-.047,.047)
                if 1835-96*radius**2 < hairline(a,style)+1: continue
                x,d=radius*sin(a),radius*cos(a)
                turn=a+random_range(-1.6,1.6)
                w=random_range(.042,.077) if style==5 else random_range(.028,.046)
                def ring(t):
                    h=turn+t*curl_angle
                    return chart(x+w*sin(h),d+w*cos(h))
                curl_angle=random_range(3.7,5.3)
                item.lock(ring,random_range(2.7,5.4) if style==5 else random_range(3.5,5.8),
                          random_range(3.4,7.1) if style==5 else random_range(2.5,5.4),
                          random_range(.61,.96),10,0.,6,coil=True)
    item.finish()

def beard(style):
    item=Style("Beard%d"%style)
    rng=random.Random(511+style)
    stubble=style==1
    if style in (1,3,4,5,7):
        # Front, chin, jaw and sideburns form one curved sheet that returns
        # under the jaw. Heights are sampled on the face, before adding bulk.
        def jaw(t,u):
            a=(t*2-1)*(.61 if style==3 else 1.41)
            k=abs(a)
            upper=curve([(0,1629),(.32,1623),(.47,1622),(.62,1647),(.96,1657),
                (1.05,1673),(1.12,1708),(1.164,1723),(1.28,1726),(1.36,1717),(1.41,1680)],k)
            if style==3: upper=curve([(0,1630),(.32,1624),(.46,1628),(.57,1648),(.64,1644)],k)
            if style==7: upper-=13*smooth(.12,.65,k)*(1-smooth(1.18,1.34,k))
            if style==5: upper+=6*smooth(.61,.86,k)*(1-smooth(1.16,1.39,k))
            lower=1597+6*smooth(.25,.76,k)+16*smooth(.69,1.26,k)+50*smooth(1.255,1.41,k)
            if style==3: lower+=14*smooth(.38,.64,k)
            r=max(0.,(u-.19)/.81)
            z=mix(lower,upper,r)
            p=skull(a,z)
            rim=smooth(.0,.05,u)*smooth(1.,.936,u)*smooth(1.,.965,abs(t*2-1))
            # A full beard has a wider, lower silhouette than a boxed cut.
            length={1:1.8,3:9.,4:5.8,5:19.,7:4.5}[style]
            plump=length*(.29+.71*gauss((z-1608)/32))
            plump=mix(plump,.74,smooth(1654,1702,z))
            if stubble: plump=.69
            groove=sin(a*109+4*u+1.3*sin(23*a+3*u))
            normal=Vector((sin(a),-cos(a),-.52*gauss((z-1600)/10)))
            p+=normal*mix(-1.2,plump*(1.+.032*groove),rim)
            if u<.19:
                turn=1.-u/.19
                p.y+=turn*34*(1.-smooth(.71,1.40,k))*(smooth(1.,.60,k/.61) if style==3 else 1.)
                p.z-=sin(turn*pi)*length*.47
            if style==5:
                p.z-=rim*(16.-7.*smooth(.17,.88,k))*gauss((z-1599)/15)
                p.x+=sin(a)*11*gauss((z-1597)/10)*rim
            shade=(.5+.5*rng.random()) if stubble else .75+.12*groove+.09*rng.random()
            density=smooth(.99,.86,u)*.54+.46
            density*=.33+.67*smooth(1.,.922,k/(.61 if style==3 else 1.41))
            return p,(shade*(.74+.26*rim),density,.5),(a*62+3.*u+sin(19*a+u),u)
        item.grid(116,31,jaw)
        if not stubble:
            # Small tufts follow the jaw toward the chin. The outer ones
            # start in the shared sideburn zone and narrow toward the ear.
            count=51 if style==3 else 97
            for j in range(count):
                s=.053+.894*(j+.52+rng.uniform(-.22,.22))/count
                side=2*s-1
                start=rng.uniform(.79,.955)
                end=rng.uniform(.19,.41)
                def tuft(t):
                    progress=mix(start,end,t)
                    v=s-.039*side*t+.012*sin(t*4+13*s)*t
                    angle=(v*2-1)*(.61 if style==3 else 1.41)
                    p,_,_=jaw(v,progress)
                    return p,Vector((sin(angle),-cos(angle),-.5*smooth(.45,.12,progress))).normalized()
                item.lock(tuft,rng.uniform(.93,2.05),rng.uniform(.82,1.77) if style==5 else rng.uniform(.49,.98),
                          rng.uniform(.63,.95),10,0.,7)
        if style in [4,5,7]:
            # Sweep a few tapered fibers across both surfaces at the join.
            # They stay rooted within the beard even when the head is shaved.
            for sign in (-1,1):
                for j in range(15):
                    a0=1.163+.0121*j
                    top=1718+rng.uniform(-4,2)
                    base=1663+rng.uniform(-7,5)
                    def bridge(t):
                        a=sign*(a0-.031*t-.052*t*t+.012*sin(5*t+.28*j))
                        z=mix(top,base,t)
                        n=Vector((sin(a),-cos(a),0.))
                        bulk=mix(.7,5.45 if style==5 else 1.46,smooth(1697,1650,z))
                        return skull(a,z)+n*bulk,n
                    item.lock(bridge,rng.uniform(.46,.94),rng.uniform(.26,.58),
                              rng.uniform(.61,.86),11,0.,7)
    if style not in [7]:
        # Each half grows from the philtrum, arches over the lip and
        # narrows toward the corner. Leave the vermilion visible.
        for side in [-1,1]:
            def moustache(t,u):
                length={1:32,2:34,3:34,4:36,5:37,6:48}[style]
                x=length*t
                a=x/34
                upper=1658.8-11.2*a**2-2.4*gauss(x/4)
                lower=1647.7-5.9*a**2+2.4*gauss(x/5)
                if style in (3,4,5): lower-=9*smooth(.68,1.,a)
                if style==6:
                    upper+=22*smooth(.78,1.44,a)
                    lower+=14*smooth(.78,1.44,a)
                z=mix(lower,upper,u)
                x+=1.75*(1-u)*sin(t*pi)
                p=skull(0,z)
                p.x=x*side
                p.y=-depth(p.x,z)
                q=sin(u*pi)**.6
                fade=smooth(0.,.08,t)*smooth(1.,.84,t)
                h=1.4 if stubble else (7.4 if style==6 else 5.4)
                p.y-=mix(-1.3,h*(.6+.4*fade),q)+.35*sin(65*t+3*u)
                if style==6:
                    p.y-=9*smooth(.62,1.,t)
                    p.z=mix(p.z,1659.+3.*q,smooth(.84,1.,t))
                    p.y+=q*5*smooth(.89,1.,t)
                p.y+=3*smooth(.94,1,t) if style!=6 else 0.
                return p,(.65+.18*q+.07*sin(72*t+u*3),.55+.45*q,.5),(12*u-x*.35,t)
            item.grid(45,12,moustache)
    item.finish()

for i in range(1,8):
    cut(i)
    cut(i,True)
    beard(i)

bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(DEV/"barber.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(ART/"grooming.glb"),export_format="GLB",
    use_selection=True,export_animations=False,export_yup=True,export_vertex_color="ACTIVE")
