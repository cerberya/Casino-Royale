"""Rebuild the PELIDES rooftop's marble emperor, adapted from sculpt.py's
surface-net mesher. The figure is described in centimetres, facing +Z.
"""
from pathlib import Path
from math import sin, cos, pi, sqrt
import numpy as np

step=.82
low=np.array([-85,-12,-43])
high=np.array([72,226,58])
axes=[np.arange(a,b,step,dtype=np.float32) for a,b in zip(low,high)]
shape=tuple(map(len,axes))
field=np.full(shape,80.,np.float32)

def section(a,b,blend,ratio=(1,1,1)):
    start,end=np.array(a[:3]),np.array(b[:3])
    axes_scale=np.array(ratio,dtype='f')
    pad=(max(a[-1],b[-1])+blend+2)*axes_scale
    bounds=[slice(max(0,int((min(p,q)-s-l)/step)),int((max(p,q)+s-l)/step)+1)
            for p,q,l,s in zip(start,end,low,pad)]
    x,y,z=np.ix_(*[(axis[ix]-pt)/scale for axis,ix,pt,scale in zip(axes,bounds,start,axes_scale)])
    v=(end-start)/axes_scale
    t=np.clip((x*v[0]+y*v[1]+z*v[2])/max(.0001,v@v),0,1)
    dist=np.sqrt((x-t*v[0])**2+(y-t*v[1])**2+(z-t*v[2])**2)-a[-1]-(b[-1]-a[-1])*t
    prev=field[tuple(bounds)]
    prev[:]=np.minimum(prev,dist)-np.maximum(blend-abs(prev-dist),0)**2/(4*blend)


def sweep(points, blend=1.65, ratio=(1,1,1)):
    for a,b in zip(points,points[1:]):
        section(a,b,blend,ratio)

def ellipse(x,y,z,w,h,d,blend=1.15):
    p=(x,y,z,min(w,h,d))
    section(p,p,blend,np.array((w,h,d))/p[-1])

# Weight on the right leg, left hip relaxed, heel raised.
for s in (-1,1):
    left=s>0
    x=s*12 if left else s*10.5
    y=2.3 if left else 2.5
    z=-12 if left else 4
    sweep([(x,y,z-3,4.6),(x+s*2,2.6,z+10,5.4),(x+s*4,2.1,z+17,4.5)],1.5,(1,.55,1))
    sweep([(x,y,z-2,4.3),(x,7,z+2,4.),(x+s*2,3.6,z+11,4.2)],1.7)
    for i in range(5):
        offset=i-1.9
        ellipse(x+s*(3+offset*1.94),2.0,z+21-i*.79,1.35-.12*i,1.45,2.3,.34)
    for t in (2,7,13,15):
        for a in range(9):
            b=a*pi/8
            ellipse(x+s*t*.2-5.15*cos(b), (5 if t==2 else 3.2)+sin(b)*(5.6-t*.16),z+t,1.,.95,1.3,.49)
    k=(x+.65,52.4,(3 if left else 5))
    sweep([(x,6,z,4.4),(x,15,z,3.9),(x,32,z+2,6.7),(k[0],42,k[2]-4,6.6),(*k,6.1),
           (s*10,66,2,9.3),(s*8,86,-1,10.7),(s*7,95,0,10.)],2.45,(1,1,1.19))
    ellipse(k[0],52,k[2]+5.6,4.45,4.8,2.6,2.)
    sweep([(x,21,z-1,2.8),(x-s*2,32,z-.6,5.8),(x-s*2,39,k[2]-6,4.9)],2.)
    ellipse(s*8,91,-7.,10.,11.,7.,2.3)
    for yy,rr in [(10,4.85),(12.5,4.78),(42.0,7.8),(44.5,7.42)]:
        ellipse(x,yy,z if yy<24 else k[2]-3,rr,1.,rr*1.15,.53)
    sweep([(x,11,z+3,1.3),(x,35,z+10,2.2),(x+.6,43,k[2]+5.,2.9)],.72)

# Cuirass, fitted lower abdomen and breastplate, carved rib lines.
sweep([(0,94,0,13.9),(-.2,109,0,12),(.3,124,.2,13.5),(1,137,0,14.6),
       (1,146,-1,13.),(.5,151,0,8.)],2.15,(1.42,1,1))
for s in (-1,1):
    sweep([(s*4,145,0,10.8),(s*15,143,0,8.9),(s*21,145,.4,6.1)],3.4)
    ellipse(s*9,137,10.25,10.6,7.8,5.15,2.2)
    sweep([(s*2,142,12.35,1.5),(s*10,146,10.,1.45),(s*18,148,6,1.8)],1.2)
    sweep([(s*9,148,-1,5.3),(s*17,137,-5,6.7),(s*10,120,-4,6.9)],3.2)
    for i in range(3):
        ellipse(4.6*s,124-i*6,12.-.4*i,4.9-.3*i,4.6,3.,1.44)
        sweep([(s*15,128-i*4,7.8,2.54),(s*10,121-i*5,10.7,2.)],.96)
# Emperor's neck, jaw and expression, turned slightly toward the salute.
sweep([(0,149,0,9.),(-.7,155,0,6.8),(-1.5,165,1,7.)],2.6,(1,1,1.15))
ellipse(-1.65,172,1.,9.02,11.55,10.04)
sweep([(-1.9,169,3.72,8.03),(-2.12,163.1,5.5,6.88),(-2.58,159.95,8.8,3.74)],1.84,(1.093,.83,.83))
ellipse(-2.14,174.5,8.2,7.26,5.27,3.45)
for s in (-1,1):
    x=-2.44+3.41*s
    z=10.22+.24*s
    sweep([(-2.13+s*5.8,168,5.84,2.75),(-2.38+s*4.16,166.96,8.31,2.76),
           (-2.22+s*2.29,162,9,2.54)],1.22,(1,1.17,.95))
    # Recess for the lids immediately below the brow.
    u,v,w=np.ix_(*axes)
    socket=np.s_[85:124,214:230,59:75]
    carved=np.sqrt(((u[85:124]-x)/1.66)**2+(v[:,214:230]-169.3)**2+(w[:,:,59:75]-11.7)**2)-1.91
    field[socket]=np.maximum(field[socket],-carved)
    ellipse(x,169.34,z+.04,2.2,.88,1.04,.26)
    sweep([(-2.44+s,171.42,11.24,.96),(x,171.96,z+1.05,1.22),(x+s*2.7,171.54,z-.46,.88)],.72)
    ellipse(-1.35+8.52*s,168.58,2.48+1.82*s,1.46,3.01,1.57,.53)
    sweep([(-1.53+s*6,165,3,1.9),(-.85+s*4.,155,5.4,1.4),(s,149,8.,1.63)],1.02)
sweep([(-2.4,172,10.74,1.17),(-2.61,166.57,13.44,1.23),(-2.78,166.15,13.48,1.13)],.57)
ellipse(-2.68,165.9,12.01,2.12,1.03,1.32,.49)
ellipse(-2.6,163.08,11.37,3.13,.85,1.51,.27)
ellipse(-2.53,161.63,11.26,2.63,.79,1.33,.33)
# Short curls swept up in concentric locks.
rng=np.random.default_rng(19)
ellipse(-1.2,177.1,.65,9.61,6.73,9.96)
for level,count in enumerate((21,19,16,12)):
    for i in range(count):
        a=(i+.3*level)*2*pi/count
        y=167+9*cos(a)+level*(4.42-2.48*cos(a))+rng.uniform(-.6,.5)
        r=9.24-(0,.44,1.57,4.3)[level]
        x=-1.52+r*sin(a)
        z=.84+r*cos(a)
        if level==0 and abs(sin(a))>.902:y+=2
        sweep([(x-2.01,y+2.69,z-1.3,1.73),(x,y+1.,z,rng.uniform(1.68,2.29)),
               (x+.35,y-.49,z+.92,1.02)],.38)
# Laurel wreath.
for side in (-1,1):
    for i in range(14):
        a=(i+.68)*pi/14
        x=-1.35+10.55*side*sin(a)
        z=.1+11.66*cos(a)
        y=175.6+3.33*cos(a)
        for h in (-1,1):
            sweep([(x,y,z,1.1),(x-side*1.3*cos(a),y+h*1.2,z+1.46*sin(a),1.02),
                   (x-side*2.5*cos(a),y+h*2.2,z+2.4*sin(a),.63)],.38)
# Saluting arm with relaxed curved fingers.
sweep([(-17,145,0,8.),(-26,147.1,2,7.92),(-34.9,151.5,3.4,6.65),(-44.4,159.8,4.,4.83),
       (-49.8,166.7,6.94,6.07),(-56.5,179,10.55,3.91),(-59.25,184,11.05,3.14)],1.86)
sweep([(-25,149,5,4.),(-36,155,6.1,4.36),(-42,159.5,6.46,3.3)],1.7)
sweep([(-59,183,11.,3.4),(-60.9,188.9,11.3,4.72),(-61.,192.1,11.8,4.15)],1.1,(1,1,.65))
sweep([(-58,187,12,2.5),(-55.38,190,12.84,1.8),(-53.72,194,13.7,1.35)],.65)
for i in range(4):
    x=-64+i*2.02
    dx=[-3.15,-1.85,.35,2.35][i]
    y=[198.74,201.5,203.1,202.31][i]
    sweep([(x,191,11.95,1.38),(x+.56*dx,195.95,12,1.18),(x+dx,y,13.85+.38*i,1.07)],.37)
# Left hand holds the draped toga.
sweep([(17,144.52,-.68,8.04),(23,142,.2,7.38),(27,130.,1.2,6.89),(32.3,116.,1.3,5.),
       (31.7,111.,6.,5.7),(28.1,104,14,4.71),(25,99.5,19,3.53),(24.4,95.,19.6,4.36)],1.76)
for i in range(4):
    x=21+i*2.18
    sweep([(x,96.5,19.72,1.7),(x,92,20.46,1.47),(x-.52,89.4+.65*i,18.,1.34)],.57)
sweep([(21,98.,19.,2.15),(18.1,95,20,1.72),(17.,92.5,18.4,1.31)],.73)
# Pleated skirt and belt. Each vertical gathers independently under the sash.
for i in range(34):
    t=i*2*pi/34
    x,z=cos(t),sin(t)
    sweep([(x*17.3,103,z*12.78,3.08),(x*19.8,90,z*14.05,3.36),
           (x*22.3,75+5*x,z*16.2,3.07),(x*24.4,68+6*x+2.9*sin(5*t),z*17.9,2.72)],.72)
for y,r in [(105,1.31),(108.,1.16),(109.6,.71)]:
    sweep([(18.35*cos(i*pi/20),y,14.3*sin(i*pi/20),r) for i in range(41)],.6)
# Heavy folds of fabric, anchored over the left shoulder.
for i in range(5):
    x=11.4+i*3.16
    sweep([(x-1,99,14-i,2.8),(x-5+1.46*i,114,14.22-i,3.3),
           (x-1,135,15.6-i,3.75),(x,147,9.5-i*.7,3.9),(x-.9,151.4,1.,3.93),
           (x-3,143,-10.5+i*.2,4.5),(x-4,121,-13.9,4.13),(x-3,97.,-15.,5.24)],.59)
    sweep([(25.9-i,104,14-i*4,4.54),(26-i,85,13.3-i*4,5.03),(31-i,67,13.5-i*4.35,4.68),
           (30-i,47,9-i*4.3,4.52),(34-i,22+4.72*i,6-i*4.1,4.48)],.72)
for i in range(8):
    folds=[]
    for n in range(31):
        a=pi*n/30
        x=-23.5*cos(a)+i*.4
        y=67+i*4.65+15.*(1-cos(a))-(7+i*.55)*sin(a)
        z=(20.6-i*.27)*sin(a)+3.3+1.2*cos(a)+.5*sin(i*2.3)
        folds.append((x,y,z,3.09+.65*cos(i*2.3)))
    sweep(folds,.51)
for i in range(8):
    folds=[]
    for n in range(28):
        a=pi*n/27
        x=-23.5*cos(a)+i*.4
        y=67+i*4.65+15.*(1-cos(a))-(14+i*.29)*sin(a)
        z=-(23.-i*.25)*sin(a)+3.3+1.2*cos(a)+.39*sin(i*2.3)
        folds.append((x,y,z,3.09+.65*cos(i*2.3)))
    sweep(folds,.51)
# Sunburst shoulder clasp.
ellipse(14.6,141.5,17.45,5.54,5.54,1.74,.55)
for i in range(10):
    a=i*pi*.2
    ellipse(14.6+4.7*cos(a),141.5+4.7*sin(a),19.22,1.24,1.24,1.13,.37)
ellipse(14.6,141.5,19.1,2.68,2.68,2.,.39)
# Flatten soles.
field[:]=np.maximum(field,-axes[1][None,:,None])
# One vertex per sign-changing cell, at the centroid of all zero crossings.
inside=field<0
sums=np.zeros(shape+(3,),np.float32)
counts=np.zeros(shape,np.int8)
quads=[]
for axis in range(3):
    left=[slice(None)]*3
    left[axis]=slice(0,-1)
    right=left.copy()
    right[axis]=slice(1,None)
    hits=np.argwhere(inside[tuple(left)]!=inside[tuple(right)])
    v=np.eye(3,dtype=int)[axis]
    f=field[tuple(hits.T)]
    t=f/(f-field[tuple((hits+v).T)])
    intersections=hits+t[:,None]*v
    u=np.roll(v,1)
    w=np.roll(v,2)
    corners=[]
    for move in [u+w,w,0,u]:
        ix=tuple((hits-move).T)
        corners.append(ix)
        sums[ix]+=intersections
        counts[ix]+=1
    quads.append((corners,f<0))

ix=np.where(counts>0)
pos=sums[ix]/counts[ix][:,None]
ids=np.zeros(shape,int)
ids[ix]=np.arange(1,len(pos)+1)
def interpolate(arr,q):
    base=np.floor(q).astype(int)
    frac=q-base
    value=0
    for offset in np.ndindex((2,2,2)):
        weights=np.where(np.array(offset),frac,1-frac)
        value+=arr[tuple((base+offset).T)]*weights.prod(axis=1)
    return value

normal=np.stack([interpolate(g,pos) for g in np.gradient(field)],axis=-1)
normal/=np.linalg.norm(normal,axis=1)[:,None]+1.e-10
ao=np.ones(len(pos))
for distance,weight in [(1.6,.31),(4,.27),(9,.28)]:
    actual=interpolate(field,pos+normal*(distance/step))
    ao-=weight*np.clip(1-actual/distance,0,1)
pos=low+step*pos
# Small shadows painted into the carved eyelids and lip line.
for s in (-1,1):
    ao-=.29*np.exp(-np.sum(((pos-[-2.44+3.41*s,169.36,11.05+.24*s])/[1.9,.8,1.05])**2,axis=1))
ao-=.27*np.exp(-np.sum(((pos-[-2.6,162.39,12.37])/[2.95,.66,1.04])**2,axis=1))

with open(Path(__file__).resolve().parents[1]/'art'/'foyer_caesar.obj','w') as out:
    out.write("o Augustus\n")
    for pt in pos*.01: out.write("v %.5f %.5f %.5f\n"%tuple(pt))
    for a,pt in zip(ao,pos):out.write("vt %.4f %.4f\n"%(a,pt[1]*.00475))
    for n in normal: out.write("vn %.5f %.5f %.5f\n"%tuple(n))
    for corners,flip in quads:
        faces=np.stack([ids[i] for i in corners],axis=1)
        faces[~flip]=faces[~flip,::-1]
        for face in faces:
            out.write("f "+" ".join(f"{n}/{n}/{n}" for n in face)+"\n")
print(len(pos),'vertices')


