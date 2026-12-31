"""Build a posed first-person hand as a watertight surface net. Units here are mm."""
from pathlib import Path
import numpy as np
import sys
tap="--tap" in sys.argv
pinch="--match" in sys.argv
pipe="--pipe" in sys.argv
six="--six" in sys.argv
left="--left" in sys.argv
drink="--drink" in sys.argv
stem="--stem" in sys.argv
output='stem_hold.obj' if stem else 'glass_hold.obj' if drink else 'wrist.obj' if left else 'grip.obj'

pocket="--pocket" in sys.argv
prop="--prop" in sys.argv
cards="--cards" in sys.argv
coin="--coin" in sys.argv
step=1.48
low=np.array([-48,-194,-68])
high=np.array([205,60,132])
if tap:
    output="tap.obj"
    low=np.array([-94,-45,-242])
    high=np.array([115,149,178])
if left:
    low=np.array([-75,-5,-203])
    high=np.array([105,129,161])
if drink or stem:
    low=np.array([-90,-142,-100])
    high=np.array([210,110,190])
if pocket:
    output='pocket_hold.obj'
    low=np.array([-170,-200,-110])
    high=np.array([100,90,109])
if prop or cards or pinch or pipe or six:
    output='shuffle.obj' if cards else 'prop_hold.obj'
    if pinch: output="pinch.obj"
    if pipe: output="bowl_hold.obj"
    if six: output="prize_hold.obj"
    low=np.array([-85,-164,-100])
    high=np.array([222,87,140])
if coin:
    output='coin_hand.obj'
    low=np.array([-155,-150,-180])
    high=np.array([170,100,190])
axes=[np.arange(a,b,step,dtype=np.float32) for a,b in zip(low,high)]
shape=tuple(map(len,axes))
field=np.full(shape,80.,np.float32)
# Use elliptical, tapered sections for the palm and rounded joints for each digit.
def section(a,b,blend,ratio=(1,1,1)):
    start,end=np.array(a[:3]),np.array(b[:3])
    axes_scale=np.array(ratio,dtype='f')
    pad=(max(a[-1],b[-1])+blend+14)*axes_scale
    bounds=[slice(max(0,int((min(p,q)-s-l)/step)),int((max(p,q)+s-l)/step)+1)
            for p,q,l,s in zip(start,end,low,pad)]
    x,y,z=np.ix_(*[(axis[ix]-pt)/scale for axis,ix,pt,scale in zip(axes,bounds,start,axes_scale)])
    v=(end-start)/axes_scale
    t=np.clip((x*v[0]+y*v[1]+z*v[2])/max(.0001,v@v),0,1)
    dist=np.sqrt((x-t*v[0])**2+(y-t*v[1])**2+(z-t*v[2])**2)-a[-1]-(b[-1]-a[-1])*t
    prev=field[tuple(bounds)]
    prev[:]=np.minimum(prev,dist)-np.maximum(blend-abs(prev-dist),0)**2/(4*blend)

folds=[]
chains=[]
def digit(seq):
    chains.append(np.array(seq,dtype=float))
    # Slightly tapered phalanges with a broader joint and a soft finger pad.
    for i,(p,q) in enumerate(zip(seq,seq[1:])):
        p,q=np.array(p,dtype=float),np.array(q,dtype=float)
        if i and p[3]<13.5:
            p[3]*=.94
            q[3]*=.94
        if i and i<len(seq)-2:
            axis=q[:3]-np.array(seq[i-1][:3])
            folds.append((p[:3],axis/np.linalg.norm(axis),p[3]))
        if i and np.linalg.norm(q[:3]-p[:3])>13:
            mid=(p+q)/2
            mid[3]*=.91
            section(p,mid,2.0)
            section(mid,q,1.65)
        else:
            section(p,q,5.6 if i==0 else (2.6 if i==1 else 1.4))
if tap:
    # Two extended fingertips rest on the felt. Ring and little fingers tuck under.
    nails=[]
    joints=[]
    section([0,68,71,29],[1,55,-34,35],10,(1.21,.72,1))
    section([-29,46,-71,21],[30,48,-76,20],9,(.98,1.,1.33))
    section([0,51,-27,33],[0,48,-66,32],10,(1.26,.71,1.))
    for i in range(2):
        k=5+i*25
        z=-186+i*7
        digit([(k,47,-72,15),(k,46,-98,12.4),(k+1,31,-131,10.8),
               (k+2,23,z+25,10),(k+3,12,z+10,9),(k+3,8,z,8)])
        nails.append((k+3,18,z+7,5.7,4.8,7.9))
        u=-17-i*20
        digit([(u,44,-69,13),(u,41,-91,11.3),(u+1,31,-123+i*8,10.4),
               (u+3,14,-116+i*8,9.3),(u+5,13,-94+i*8,8)])
    digit([(24,48,-24,17),(43,37,-49,14.7),(55,26,-66,12.3),(57,18,-90,10.3),(54,17,-99,9.1)])
    nails.append((63,21,-92,4.8,5.9,8.2))
elif coin:
    # Supinated right hand with a cupped palm and slightly curled fingers.
    nails=[]
    joints=[]
    section([91,-59,101,31],[29,-28,48,34],10,(1,.74,1))
    section([25,-27,39,33],[-5,-19,-17,38],12,(1.16,.51,.98))
    section([-32,-14,-22,14],[24,-17,-40,14],8)
    for i in range(4):
        k=-30+20*i
        r=[8.4,9.2,9.8,9.6][i]
        z=-27-[0,8,13,10][i]
        digit([(k,-14,z+9,r+4),(k-7,-11,z-17,r+2),(k-14,-5,z-45,r),
               (k-17,5,z-59,r*.91),(k-18,17,z-64,r*.81)])
        joints.extend([(k-7,-11,z-17),(k-17,5,z-59)])
    section([38,-17,18,19],[49,-8,-3,17],9)
    digit([(41,-11,11,18),(56,-4,-9,15),(62,10,-24,13),(60,23,-34,11),(53,31,-41,9)])
    nails=[(62,29,-40,4.5,8,6)]
elif prop or cards or pinch or pipe or six:
    # Right hand wrapped around a small case or the end of a packet of cards.
    joints=[]
    nails=[]
    dx=17 if cards else 0
    section([111+dx,-79,67,29],[78+dx,-47,31,34],13,(1,.96,.8))
    section([71+dx,-37,30,31],[49+dx,-12,-4,32],11,(.79,1.12,1))
    section([51+dx,6,-8,16],[50+dx,-43,-5,14],8)
    for i in range(4):
        y=(17 if cards else 11)-19*i
        r=[9.35,9.9,9.3,8.1][i]
        if pinch:
            if i==0:
                seq=[(48,9,-9,14),(24,16,-16,10.7),(-4,19,-15,9.6),(-20,15,-10,8.8),(-27,12,-4,8.2)]
            else:
                y=[0,-8,-26,-43][i]
                x=[0,-12,-6,5][i]
                seq=[(49,y,-8,r+4),(28,y,-22,r+1),(x+7,y+1,-20,r),(x,y+4,-2,r*.92),(x+12,y+4,11,r*.83)]
                nails.append((x+7,y+4,16,6,4.8,4.6))
        elif pipe:
            y=[12,-7,-24,-39][i]
            seq=[(49,y,-9,r+4),(30,y,-28+i*4,r+1),(4,y,-35+i*5,r),(-21+i*4,y+1,-27+i*4,r*.94),
                 (-35+i*6,y+2,-10+i*2,r*.86),(-34+i*7,y+2,2+i*2,r*.82)]
        elif six:
            x=[-41,-31,-23,-14][i]
            y=[14,-6,-25,-42][i]
            seq=[(50,y,-9,r+4),(23,y,-38,r+1),(x+12,y,-46,r),(x-1,y,-29,r*.96),
                 (x,y,-9,r*.9),(x+8,y,3,r*.83)]
            nails.append((x+4,y,9,5.8,4.8,4.7))
        elif cards:
            seq=[(64,y,-8,r+4),(43,y,-21,r+1),(26+i,y+1,-21,r),(11+3*i,y,-16,r*.94),(8+4*i,y,-10,r*.84)]
        else:
            seq=[(49,y,-8,r+4),(32,y,-24,r+1),(7,y,-25,r),(-16+i*3,y,-21,r*.96),(-32+i*4,y,-12,r*.89),(-33+i*4,y,-4,r*.78)]
        digit(seq)
        joints.extend([seq[1][:3],seq[3][:3]])
    section([77+dx,-30,27,21],[52+dx,-15,24,16],9)
    if pinch:
        digit([(58,-17,24,16),(39,-5,21,14),(18,3,21,12),(-8,10,18,10.7),(-26,11,14,9.7)])
        nails.append((-19,11,25,8.3,6.1,4.6))
    elif pipe:
        digit([(58,-17,24,16),(46,-4,32,14),(31,4,36,12),(18,11,38,10.8),(6,13,37,9.4)])
        nails=[(13,12,47,8.5,6.3,5)]
        section([51,-8,28,16],[32,6,31,11],8)
    elif six:
        digit([(58,-17,24,16),(37,-2,25,14),(19,12,18,12),(-3,16,14,11),(-16,17,14,9.4)])
        nails.append((-10,17,24,8.4,6.4,5))
    elif cards:
        digit([(66,-18,26,17),(53,1,24,14),(44,12,23,12),(30,15,21,10),(20,15,19,9)])
        nails=[(26,15,28,8,6,4)]
    else:
        digit([(58,-17,24,16),(41,-7,22,14),(29,0,23,12),(18,4,24,10),(12,5,23,8)])
        nails=[(18,4,32,8.5,6.4,4.7)]
elif pocket:
    # Left palm behind a 58 mm hunter case, thumb on its left rim.
    nails=[]
    joints=[]
    section([-98,-129,36,32],[-56,-71,-15,31],11,(1.08,.95,.82))
    section([-52,-68,-20,32],[-30,-25,-31,34],12,(1.2,1,.66))
    section([-36,-17,-28,22],[-1,-15,-25,24],10,(1.2,1.37,.72))
    section([-36,-8,-20,18],[-52,-31,-14,19],10)
    digit([(-51,-40,-15,19),(-52,-18,1,15),(-46,1,9,12),(-36,11,10,10),(-31,12,8,9)])
    nails=[(-35,9,17,8.3,6.2,4.5)]
    for i,(y,x) in enumerate([(24,26),(5,36),(-15,32),(-33,20)]):
        r=[10.1,10.3,9.6,8.2][i]
        seq=[(-25,y-19,-28,r+5),(-7,y-10,-23,r+2),(x-12,y-1,-19,r),(x,y,-11,r*.95),(x+1,y,-4,r*.90)]
        digit(seq)
        joints.extend([seq[1][:3],seq[3][:3]])
elif drink or stem:
    # Right hand in the local frame of the glass. +Z is toward the guest.
    joints=[]
    nails=[]
    dx=31 if stem else 0
    section([122-dx,-60,92,30],[82-dx,-16,42,32],10,(1,1.12,.86))
    section([81-dx,-15,42,29],[67-dx,1,-7,35],10,(.71,1.18,.92))
    section([61-dx,27,-13,14],[61-dx,-27,-12,13],7,(1.18,1,1.14))
    for i in range(4):
        y=29-19*i
        r=[10.1,10.2,9.5,8.1][i]
        if stem:
            # Pinch the stem between the index and thumb. The remaining
            # fingers curl underneath and around the stem above the base.
            seq=[(36,y,-6,r+3),(26,y,-24,r+1),(6,y,-30,r),
                 (-10+i*2,y,-22,r*.96),(-13+i*3,y,-8,r*.89),(-9+i*4,y,3,r*.83)]
        else:
            seq=[(62,y,-9,r+3),(48,y,-27,r+1),(25,y,-46,r),
                 (1+i*3,y-1,-51,r*.96),(-19+i*4,y,-46,r*.88),(-32+i*6,y+2,-35-i*3,r*.84)]
        digit(seq)
        joints.extend([seq[1][:3],seq[3][:3]])
    if stem:
        section([56,-7,35,18],[42,21,31,16],10)
        digit([(46,11,30,17),(35,26,24,14),(19,32,20,12),(3,32,18,11),(-8,30,16,10)])
        nails=[(-4,31,25,8,6.5,4)]
    else:
        section([79,-8,38,18],[63,19,34,16],10)
        digit([(72,7,37,16),(54,22,41,15),(34,26,50,13),(13,27,53,11),(-4,28,52,10),(-14,28,48,9)])
        nails=[(-7,29,60,8.7,6.4,4.2)]
        joints.extend([(13,27,53),(34,26,50)])
elif left:
    # Relaxed left-hand pose for inspecting the watch, fingers curving into the palm.
    section([0,64,102,36],[0,64,14,37],10,(1.08,.79,1))
    section([0,64,10,36],[0,61,-66,42],10,(1.13,.658,.87))
    section([33,62,-70,15],[-35,62,-66,15],7,(1,1.39,1.26))
    nails=[]
    joints=[]
    for i in range(4):
        k=34-i*23
        z=-109-[0,6,0,-1][i]+i*2
        radius=[11,11.5,10.8,9.3][i]
        digit([(k,61,-61,14),(k,63,-83,radius+2),(k,56,z,radius),
               (k,44,z-18,radius*.96),(k,29,z-21,radius*.84),
               (k,23,z-10,radius*.79),(k,25,z+5,radius*.75)])
        joints.extend([(k,68,-83),(k,53,z-5)])
    section([32,49,-25,16],[49,44,-57,16],9)
    digit([(39,49,-35,15),(52,46,-63,14),(61,36,-82,13),(61,29,-104,11),(54,27,-114,10)])
else:
    # Width and thickness fall off separately from the heel to the webbing.
    section([149,-110,47,29],[107,-61,24,29],7,(.99,1.10,.72))
    section([110,-62,25,27],[70,-26,12,36],12,(.84,1.15,.56))
    section([82,-40,18,31],[58,-25,10,35],8,(.67,1.05,.52))
    section([55,-2,13,14],[47,-43,9,12],6,(1,1,1.08))
    # Raised forefinger and opposing middle finger meet at the filter.
    digit([(71,-10,12,14),(50,4,10,12),(31,11,9,10.8),(14,12,7,9.1),
           (6,11.7,4,9.4),(-5,12.4,-1,8.5),(-14,14,-4,7.9)])
    digit([(64,-21,9,15),(44,-17,4,12.2),(27,-14,4,10.4),(13,-13,1,9.6),
           (5,-12.9,-1,10),(-12,-9,-9,8.9),(-21,-7,-12,8)])
    # Flex the ring finger and pinky toward the palm.
    digit([(65,-34,6,13),(46,-36,2,11.4),(25,-33,-2,10.3),(13,-30,2,9.6),
           (13,-29,15,8.5),(24,-32,24,8)])
    digit([(75,-51,10,10),(53,-52,2,9.7),(36,-52,0,8.8),(25,-49,7,8.1),
           (30,-46,21,7.4),(42,-43,26,6.7)])
    # Thumb pad curling up across the lower fingers.
    section([97,-59,32,17],[79,-36,35,18],10,(1,1,.76))
    digit([(92,-54,32,17),(72,-43,38,16.5),(57,-32,42,12.2),
           (47,-25,43,11.4),(34,-22,41,10.1)])
    # Label cuticle and knuckle locations for the hand shader.
    nails=[(-10,15.6,3.6,7,5.0,4.5),(-17,-6.2,-4,7,4,4.7),(36,-21,50,8,6.6,4.7)]
    joints=[(31,11,9),(13,12,7),(27,-14,4),(11,-13,1),(47,-25,43),(25,-33,-2),(25,-49,7)]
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
for distance,weight in [(3,.26),(8,.19),(15,.16)]:
    actual=interpolate(field,pos+normal*(distance/step))
    ao-=weight*np.clip(1-actual/distance,0,1)
pos=low+step*pos
for center in joints:
    ao-=.082*np.exp(-np.sum((pos-center)**2,axis=1)/192)
# Bake short curved crease pairs only on the skin around each flexed joint.
for center,direction,radius in folds:
    d=pos-center
    along=d@direction
    across=np.sum(d*d,axis=1)-along**2
    gate=np.exp(-((across-radius**2)/(.6*radius**2))**2)
    seam=along+.011*across
    ao-=gate*(.145*np.exp(-(seam/1.18)**2)+.067*np.exp(-((seam-2.9)/.86)**2))
nail=np.zeros(len(pos))
for x,y,z,a,b,c in nails:
    r=np.sum(np.abs((pos-[x,y,z])/[a,b,c])**2.75,axis=1)
    nail=np.maximum(nail,np.clip((1.26-r)*3.6,0,1))
    ao-=.115*np.exp(-((r-1.24)/.21)**2)
if "--rig" in sys.argv:
    from hand_rig import export
    # Sculpt order differs for the supinated palm, pocket watch and tapping hand.
    order=([2,0,1,3,4] if tap else [3,2,1,0,4] if coin else [1,2,3,4,0] if pocket else range(5))
    export(output, [chains[i] for i in order],pos,normal,ao,nail,quads,ids)
    sys.exit()
with open(Path(__file__).resolve().parents[1]/'art'/output,'w') as out:
    out.write("o Grip\n")
    for pt in pos*.001: out.write("v %.6f %.6f %.6f\n"%tuple(pt))
    for a,b in zip(ao,nail): out.write("vt %.5f %.5f\n"%(a,1-b))
    for n in normal: out.write("vn %.5f %.5f %.5f\n"%tuple(n))
    for corners,flip in quads:
        faces=np.stack([ids[i] for i in corners],axis=1)
        faces[~flip]=faces[~flip,::-1]
        for face in faces:
            out.write("f "+" ".join(f"{n}/{n}/{n}" for n in face)+"\n")
print(len(pos),'vertices')
