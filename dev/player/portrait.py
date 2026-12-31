"""Royale portrait. Sculpt in millimetres with depth towards the viewer."""
from math import exp, sqrt, cos, sin, pi, atan2
from studio import paint
from tailor import Fabric
from functools import lru_cache

# Height, width radius, front plane, back of the skull.
PROFILES=[
 (1597, 8,78,54),(1600,21,88,31),(1606,35,94,1),
 (1619,50,96,-38),(1635,60,100,-57),(1650,66,102,-74),
 (1676,77,101,-85),(1692,81,100,-89),(1711,79,100,-90),
 (1735,80,105,-91),(1760,81,102,-88),(1788,75,94,-79),
 (1808,63,81,-66),(1824,45,61,-44),(1832,25,39,-23),(1835,5,15,5)]

@lru_cache(None)
def profile(z):
    for i in range(len(PROFILES)-1):
        a,b=PROFILES[i:i+2]
        if z<=b[0]: break
    c,d=PROFILES[max(i-1,0)],PROFILES[min(i+2,len(PROFILES)-1)]
    t=(z-a[0])/(b[0]-a[0])
    def interp(j):
        u=(b[j]-c[j])/(b[0]-c[0])*(b[0]-a[0])
        v=(d[j]-a[j])/(d[0]-a[0])*(b[0]-a[0])
        return a[j]+t*(u+t*(3*(b[j]-a[j])-2*u-v+t*(u+v-2*(b[j]-a[j]))))
    return [interp(j) for j in range(1,4)]

def seam(t):
    # Centre dip, two lip tubercles, soft lift at the commissures.
    return 1639.55+.45*exp(-(t/.19)**2)-.27*exp(-((abs(t)-.38)/.23)**2)+1.72*t*t+.56*t

def mouth(x,z):
    t=x/27.8
    a=max(0.,1.-t*t)
    dz=z-seam(t)
    bow=exp(-((abs(t)-.26)/.17)**2)
    upper=a**1.26*(5.12+1.42*bow)
    lower=a**1.37*6.78
    return dz,upper,lower

@lru_cache(maxsize=80000)
def depth(x,z):
    w,f,b=profile(z)
    signed=x
    x=abs(x)
    r=min(x/w,1.)
    def g(cx,cz,sx,sz):
        return exp(-((x-cx)/sx)**2-((z-cz)/sz)**2)
    flat=.58*exp(-((z-1686)/115)**4)
    y=(b+f)/2+(f-b)/2*sqrt(max(0.,1-r*r))*(1+flat*.46*r*r)
    # Transition from zygoma to cheek, temples, orbital rim and chin.
    y+=5.4*g(46,1685,23,18)-2.15*g(53,1654,17,20)+4.45*g(0,1614,23,12)
    y+=4.36*g(0,1641,38,21)-1.91*g(0,1626,17,5.7)
    y+=5.1*g(30,1730,26,10)-6.4*g(32,1710,22,13)-2.1*g(62,1712,13,18)
    y+=1.3*g(15,1721,10,12)-1.3*g(5,1717,10,9)
    # Radix, bridge, two domes at the tip and a short columella.
    y+=12.1*g(0,1693,11.8,28)+5.8*g(0,1683,9.9,16)
    y+=9.45*g(2.35,1675.7,9.7,9.1)+3.62*g(0,1671,8.4,6.1)+5.28*g(0,1666.9,4.6,5.8)
    # Alar wings turn back into the cheeks around the nostril bowls.
    y+=9.65*g(13.3,1671.5,6.9,6.8)+1.6*g(11.4,1676,5,10)
    y-=2.19*g(9.3,1667.1,4.5,2.36)+1.65*g(20,1671,2.4,5.4)
    y-=1.22*g(11.6,1664.5,7,1.85)+1.18*g(23+(1669-z)*.31,1657,4,11)
    # Philtrum, vermilion planes and corner dimples are part of the skin.
    y+=1.06*g(4.3+(1657-z)*.16,1653,2.65,7.9)-.64*g(0,1655,3.1,7.5)
    if 1623<z<1656 and x<29:
        dz,h,k=mouth(signed,z)
        a=max(0.,1.-(x/27.8)**2)
        y+=a**1.25*(2.89*exp(-((dz-.51*h)/3.1)**2)+3.42*exp(-((dz+.47*k)/3.88)**2)
                    -1.04*exp(-(dz/1.22)**2))
    y-=2.04*g(27.1,1641.5+signed*.024,4.4,4.3)
    return y

def pt(x,d,z): return (x*.001,-d*.001,z*.001)

def face(skin):
    m=Fabric('Face')
    def swatch(label,color,r=.57):
        return paint(label,color,r)
    brown=swatch("Espresso",(.036,.017,.011),.9)
    hair=swatch("Umber",(.075,.033,.018),.87)
    line=swatch("Lash",(.019,.008,.006),.73)
    soft=swatch("Contour",(.252,.083,.042),.72)
    white=swatch("Sclera",(.687,.665,.599),.37)
    iris=swatch("Iris",(.205,.079,.032),.31)
    iris_edge=swatch("Limbus",(.028,.016,.014),.39)
    pupil=swatch("Pupil",(.004,.002,.003),.22)
    light=swatch("Catchlight",(1.,.995,.925),.18)
    upper=swatch("UpperLip",(.338,.104,.065),.65)
    lower=swatch("LowerLip",(.424,.149,.095),.58)
    crease=swatch("LipSeam",(.062,.015,.009),.78)
    def surface(rows,mat,loop=False,cap=False):
        m.patch(rows,mat,"Head",loop,cap)
    def seq(n,a=0.,b=1.): return [a+(b-a)*i/n for i in range(n+1)]
    def sphere(x,y,z,rx,ry,rz,mat,n=14):
        m.dot(pt(x,y,z),(rx*.001,ry*.001,rz*.001),mat,"Head",n)
    # More loops at the mouth, bridge and nose tip than at the back of the head.
    zs=[1597,1598,1600,1603,1606,1610,1614]+list(range(1618,1630,2))+list(range(1630,1681))+list(range(1682,1743,2))+list(range(1746,1827,5))+[1829,1832,1834,1835]
    rings=[]
    for z in zs:
        w,f,b=profile(z)
        row=[]
        for i in range(-56,56):
            # Bias samples to the front, keeping a single smooth shell.
            a=(i/56)*pi
            t=a-.785*sin(a)
            x=w*sin(t)
            d=depth(x,z) if cos(t)>0 else (f+b)/2+(f-b)/2*cos(t)
            row.append(pt(x,d,z))
        rings.append(row)
    surface(rings,skin,True,True)
    # Ribbons on the skin are closed on the back to keep normals consistent.
    def ribbon(path,mat,depth_fn=depth,steps=32):
        rows=[]
        for t in seq(steps):
            x,z,r,h=path(t)
            rows.append([pt(x,depth_fn(x,z+r*sin(a))+h*cos(a),z+r*sin(a)) for a in [i*pi/4 for i in range(8)]])
        surface(rows,mat,True,True)
    tones={}
    for s in [-1,1]:
        # Helix and concha are built into the ear profiles.
        rows=[]
        for r,d in [(.025,-6),(.52,-8),(.92,-3),(1,2),(.98,7),(.86,12),(.74,11),(.61,5),(.39,3),(.08,4)]:
            row=[]
            for i in range(28):
                a=2*pi*i/28
                x=81+r*(17*cos(a)*(1+.17*sin(a))+5*sin(a))
                row.append(pt(s*x,d-.34*(x-81),1692+r*30*sin(a)))
            rows.append(row)
        surface(rows,skin,True,True)
        sphere(s*83,5,1693,6,2,12,soft)
        sphere(s*78,8,1687,5,4.2,7,skin)
        # A convex cornea intersects the two lid margins. Carry the eyelids
        # back onto the socket instead of outlining the eye with a tube.
        inner,span=15.95,32.9
        iris_x,iris_z=31.76,1709.92
        def limits(x):
            t=max(0.,min(1.,(abs(x)-inner)/span))
            a=sin(pi*t)**.85
            z=1708.5+2.07*t-.56*exp(-((t-.06)/.08)**2)
            return z-a*(4.43+.78*t),z+a*(7.26-1.55*t-.19*s)
        def eye(x,z):
            t=max(0.,min(1.,(abs(x)-inner)/span))
            r=sin(pi*t)**1.08
            return depth(x,z)+.42+r*(5.05-.037*(z-1709.4)**2)
        def patch(mat,dx,rx,rz,zc,lift):
            rows=[]
            for u in seq(36,-.9999,.9999):
                x=s*(dx+rx*u)
                a,b=limits(x)
                if mat!=white:
                    h=rz*sqrt(1-u*u)
                    a=max(a,zc-h)
                    b=min(b,zc+h)
                if b<=a: continue
                rows.append([pt(x,eye(x,z)+lift,z) for z in seq(13 if mat==iris else 8,a,b)])
            if s>0: rows.reverse()
            if mat in (iris,white):
                # Color multipliers keep the upper lid shadow and iris detail
                # independent of the player's choice of eye color.
                start=len(m.v)
                for row in rows:
                    for q in row:
                        x,z=q[0]*1000,q[2]*1000
                        lo,hi=limits(x)
                        shade=1.-.48*exp(-max(0,hi-z)/2.35)-.15*exp(-max(0,z-lo)/1.5)
                        if mat==iris:
                            a,b=abs(x)-iris_x,z-iris_z
                            radius=sqrt(a*a+b*b)
                            angle=atan2(b,a)
                            shade*=.64+.26*exp(-((radius-5.1)/1.1)**2)+.067*sin(23*angle)+.03*cos(37*angle)
                            shade*=max(.54,.92-.071*b)
                        else:
                            shade*=.87-.23*((abs(x)-32)/16)**2
                        tones[start]=min(1.,shade)
                        start+=1
            surface(rows,mat)
        patch(white,inner+span*.5,span*.5,0,0,0)
        patch(iris_edge,iris_x,7.36,7.46,iris_z,.16)
        patch(iris,iris_x,6.45,6.61,iris_z,.32)
        patch(pupil,iris_x,3.65,3.82,iris_z,.51)
        for dx,dz,r in [(-2.38,2.48,1.12),(1.94,-1.87,.46)]:
            x=s*iris_x+dx
            z=iris_z+dz
            sphere(x,eye(x,z)+.71,z,r,.55*r,r,light,10)
        for up in [0,1]:
            rows=[]
            sign=2*up-1
            for t in seq(38):
                x=s*(inner+span*t)
                a=sin(pi*t)**.55
                z=limits(x)[up]
                lift=eye(x,z)-depth(x,z)
                row=[]
                for offset,weight,bulge in [(-.46,.68,0),(-.29,1.,.61),(.55,1.,1.13),
                      (1.77,.89,1.34),(3.19,.58,.81),(4.11,.33,.25),
                      (4.86,.19,-.28),(5.54,.16,.35),(7.84,.07,.2),(10.,0.,-.53)]:
                    edge=z+sign*(offset*(1 if up else .79)*(.12+.88*a))
                    if not up:
                        # A gentle roll into the cheeks without a second lash line.
                        weight=max(0.,1.-offset/7.35)**1.55 if offset>0 else weight
                        bulge=.87*exp(-((offset-.52)/2.22)**2)-.27*max(0.,offset-6)
                    d=depth(x,edge)+weight*lift+bulge*a
                    row.append(pt(x,d,edge))
                rows.append(row)
            if sign*s>0: rows.reverse()
            surface(rows,skin)
        def liner(t):
            x=s*(inner+span*t)
            a=sin(pi*t)**.62
            return x,limits(x)[1]-.13,.06+(.37+.54*t)*a,.48+1.05*a
        ribbon(liner,line,eye)
        def fold(t):
            x=s*(inner+span*(.105+.843*t))
            return x,limits(x)[1]+4.86*sin(pi*(.105+.843*t))**.55,.04+.27*sin(t*pi),.18+.69*sin(t*pi)
        ribbon(fold,soft)
        x=s*16.99
        sphere(x,eye(x,1708.1)+.04,1708.1,1.23,.63,.73,soft,12)
        # Flat hair masses conform to the brow ridge, with tapered outer
        # tails, softly feathered fronts, and a small left/right variation.
        def brow(t):
            x=s*(11.7+45.9*t)
            arc=sin(pi*t)
            z=1725.92+3.14*arc-1.01*t+1.05*s*arc+2.36*exp(-((t-.675)/.213)**2)
            thick=.07+min(1.,t*11)**.44*(1-t)**.66*(3.46+1.77*arc)
            return x,z,thick,.19+1.13*(1-t)**.52
        ribbon(brow,brown,steps=42)
        for j in range(15):
            def strand(t):
                u=.006+j*.044+t*(.064+j*.007)
                x,z,w,h=brow(u)
                q=(-.83+1.95*t) if j<5 else (.85-.5*t)
                return x,z+w*q,.025+.093*sin(pi*t),h*sqrt(max(.02,1.-q*q))+.065
            ribbon(strand,hair,steps=6)
        # Recessed underside plane of each nostril with a raised outer rim.
        def nostril(t):
            x=s*(5.15+10.64*t)
            a=sin(pi*t)
            return x,1666.36+1.66*t+.66*a,.04+1.19*a**.74,.17+.52*a
        ribbon(nostril,crease)
    # Thin shaped color patches follow the sculpted vermilion and fade
    # into the corners. The real lip volume is in the main face surface.
    for top,mat in [(1,upper),(-1,lower)]:
        rows=[]
        for t in seq(60,-.999,.999):
            x=27.8*t
            _,h,k=mouth(x,1640)
            row=[]
            for v in seq(9):
                z=seam(t)+v*(h if top==1 else -k)
                row.append(pt(x,depth(x,z)+.24+.15*(1-v),z))
            rows.append(row)
        if top==1: rows.reverse()
        surface(rows,mat)
    def smile(u):
        t=2*u-1
        return t*27.8,seam(t),.08+.65*(1-t*t)**.48,.25+.59*(1-t*t)**.26
    ribbon(smile,crease,steps=56)
    obj=m.finish()
    colors=obj.data.color_attributes.new(name="EyeShade",type="BYTE_COLOR",domain="POINT")
    colors.data.foreach_set("color",[v for i in range(len(m.v)) for v in (tones.get(i,1.),)*3+(1.,)])
    obj.data.color_attributes.active_color=colors
    return obj

def shade_eyes(obj):
    # Blender uses node links for the same tint multiplication that glTF
    # performs with baseColorFactor and the active COLOR_0 attribute.
    for mat in (obj.data.materials["Iris"],obj.data.materials["Sclera"]):
        tree=mat.node_tree
        bsdf=tree.nodes.get("Principled BSDF")
        attr=tree.nodes.new("ShaderNodeVertexColor")
        attr.layer_name="EyeShade"
        attr.location=(-640,290)
        tint=tree.nodes.new("ShaderNodeMixRGB")
        tint.blend_type="MULTIPLY"
        tint.location=(-410,250)
        tint.inputs[0].default_value=1.
        tint.inputs[1].default_value=mat.diffuse_color
        tree.links.new(attr.outputs["Color"],tint.inputs[2])
        tree.links.new(tint.outputs[0],bsdf.inputs["Base Color"])
