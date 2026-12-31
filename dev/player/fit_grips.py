"""Fit the 21 player joints to prop-local contact surfaces. Units are mm.
Run with Python, NumPy and SciPy. No solver or mesh duplication at runtime.
"""
import sys, os
from pathlib import Path
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE/'.deps'))
os.environ['OPENBLAS_NUM_THREADS']='1'
from hand_asset import ART,P,C,D,parent,names,parts,unit,write
import json,numpy as np

def rot(i,t):
    t=np.asarray(t)
    a=np.zeros(t.shape+(3,3))
    j=(i+1)%3;k=(i+2)%3
    a[...,i,i]=1
    a[...,j,j]=a[...,k,k]=np.cos(t)
    a[...,k,j]=np.sin(t)
    a[...,j,k]=-np.sin(t)
    return a
def norm(a): return np.sqrt((a*a).sum(axis=-1)+1e-9)
def rotate(m,p): return np.einsum('...ij,...j->...i',m,p)
def frame(u,v=(0,-1,0),left=False):
    u=unit(np.asarray(u,dtype=float))
    w=unit(np.cross(u,v))
    return np.stack([u,np.cross(w,u),w if left else -w],axis=1)
def box(half,at=(0,0,0),rounding=0):
    def dist(p):
        d=abs(p-at)-half+rounding
        return norm(np.maximum(d,0))+np.minimum(d.max(axis=-1),0)-rounding
    return dist
def cylinder(r,lo=-90,hi=90,x=0,z=0,taper=0):
    def dist(p):
        h=p[...,1]
        a=np.sqrt((p[...,0]-x)**2+(p[...,2]-z)**2+1e-8)-r-taper*np.clip(h,lo,hi)
        b=np.maximum(lo-h,h-hi)
        return np.sqrt(np.maximum(a,0)**2+np.maximum(b,0)**2+1e-8)+np.minimum(np.maximum(a,b),0)
    return dist
def union(*fn): return lambda p: np.minimum.reduce([f(p) for f in fn])
def shaft(pivot,axis,r,start,end):
    axis=unit(np.array(axis,dtype=float))
    def dist(p):
        d=p-pivot
        return norm(d-np.clip(d@axis,start,end)[...,None]*axis)-r
    return dist
FINGERS=np.array([3,7,11,15])
LEN=np.stack([norm(P[FINGERS+1]-P[FINGERS]),norm(P[FINGERS+2]-P[FINGERS+1]),[19,20,19,16]],axis=1)
TLEN=np.array([norm(P[19]-P[18]),norm(P[20]-P[19]),22])
# Capsule samples go from MCP to the fleshy center of the pad.
t=np.array([0.,.30,.63,1,.39,.7,1,.32,.60])
segment=np.array([0,0,0,0,1,1,1,2,2])
radius=np.array([[9.2,8.65,8.15,8.52,7.53,7.44,7.24,7.,6.58],
                 [9.55,8.9,8.6,8.89,7.95,7.84,7.6,7.3,6.8],
                 [8.94,8.55,8.17,8.34,7.49,7.36,7.22,6.8,6.46],
                 [8.,7.53,7.09,7.20,6.42,6.31,6.07,5.7,5.46],
                 [10.5,11.7,12.2,11.70,10.64,10.05,10.24,9.53,9.]])
palm=np.array([[u,v,w] for u in (25,45,65,80,88) for v in (-30,-15,0,15,30)
        for w in [-14 if u<65 else -11, 10]],float)
palm_r=np.where(palm[:,0]<65,4.,2.9)
pair=np.array([(i,j) for i in range(45) for j in range(i+1,45) if i//9!=j//9]).T
# Thumb and curled fingertips must clear the inside of the palm.
inner=np.array([[u,v,-8] for u in (24,43,60,77) for v in (-28,-10,10,28)],float)
def kinematics(x,m):
    n=len(x)
    origin=x[:,:3]
    wrist=m@rot(2,x[:,3])@rot(1,x[:,4])@rot(0,x[:,5])
    base=origin-wrist[:,:,0]*100
    f=x[:,6:22].reshape(n,4,4)
    angles=np.cumsum(f[:,:,1:],axis=2)
    frm=rot(2,f[:,:,:1])@rot(1,angles)
    seg=frm[:,:,:, :,0]*LEN[None,:,:,None]
    kn=np.concatenate([np.broadcast_to(P[FINGERS][None,:,None,:],(n,4,1,3)),seg],axis=2).cumsum(axis=2)
    a,b,c,d,e,h=x[:,22:].T
    thumb1=rot(2,a)@rot(1,b)@rot(0,e*.53)
    thumb2=rot(2,c)@rot(1,d)@rot(0,e)
    thumb3=thumb2@rot(1,h)
    thumb=np.stack([thumb1,thumb2,thumb3],axis=1)
    ts=thumb[:,:,:,0]*TLEN[None,:,None]
    tk=np.concatenate([np.broadcast_to(P[18],(n,1,3)),ts],axis=1).cumsum(axis=1)
    lines=np.concatenate([kn,tk[:,None]],axis=1)
    samples=lines[:,:,segment]+(lines[:,:,segment+1]-lines[:,:,segment])*t[None,None,:,None]
    world=samples.reshape(n,-1,3)@wrist.transpose(0,2,1)+base[:,None,:]
    return base,wrist,frm,thumb,lines,samples,world.reshape(n,5,9,3)

def bind(x,m):
    from scipy.spatial.transform import Rotation
    base,w,frm,thumb,lines,_,_=kinematics(x[None],m)
    matrices=np.broadcast_to(np.eye(3),(21,3,3)).copy()
    points=P.copy()
    for i,first in enumerate([3,7,11,15,18]):
        matrices[first:first+3]=(frm[0,i] if i<4 else thumb[0])@D[first:first+3].transpose(0,2,1)
        points[first:first+3]=lines[0,i,:3]
    def skin(part):
        pos,_,idx,weights,_,_=part
        offset=pos[:,None,:]-P[idx]
        deformed=((rotate(matrices[idx],offset)+points[idx])*weights[:,:,None]).sum(axis=1)
        return deformed@w[0].T+base[0]
    # Keep the Godot hand root in prop space. Global transforms become parent-local rotations.
    r=matrices.copy()
    r[1:]=matrices[parent[1:]].transpose(0,2,1)@matrices[1:]
    quat=Rotation.from_matrix(C@r@C.T).as_quat()
    axes=-(D[:,:,1]@C.T)
    return base[0],w[0]@C.T,quat,axes,skin

def spec(name,anchor,u,targets,sdf=None,angle=(.88,.86,.58),thumb=(-.31,.90,.21,.51,2.21,.38),
         v=(0,-1,0),left=False,contacts=(0,1,2,3,4),fan=(-.018,-.006,.015,.046),
         wrist=None,pin=False,normal=(0,0,1),dual=None,extra=None):
    from scipy.optimize import least_squares
    m=frame(u,v,left)
    digits=np.column_stack([fan,np.broadcast_to(angle,(4,3))]).ravel()
    x0=np.r_[anchor,[0]*3,digits,thumb]
    lo=np.r_[np.array(anchor)-[40,26,36],[-.38,-.47,-.28],np.tile([-.40,-.15,.01,.005],4),[-1.14,.22,-1.2,-.49,.18,-.14]]
    hi=np.r_[np.array(anchor)+[40,26,36],[.38,.47,.28],np.tile([.40,1.42,1.04,.82],4),[-.08,1.43,1.18,1.33,3.25,1.17]]
    if name in ('tap','watch','coin'):
        hi[22]=-.58
        hi[24]=-.17
        lo[23]=.35
    if name=='cigarette': hi[22]=-.26
    if name=='pocket': lo[18]=-.04
    x0=np.clip(x0,lo,hi)
    stiffness=np.r_[[.205,.21,.18],[14,10,14],np.tile([24,5,5,5],4),[7,8,5,6,4,5]]
    tg=np.array(targets,dtype=float)
    if dual:
        pivot,direction,_=dual
        paper=shaft(pivot,direction,5.5,-24,87)
    def losses(x):
        base,w,frm,th,lines,local,pts=kinematics(x,m)
        result=[(x-x0)*stiffness]
        def add(a): result.append(a.reshape(len(x),-1))
        if wrist is not None: add((base-wrist)*(4. if name in ('tap','watch') else .105))
        if name in ('tap','watch'): add(x[:,3:6]*75.)
        # Contact targets specify pad centers rather than the end of a distal bone.
        miss=pts[:,:,-1]-np.nan_to_num(tg)
        add(miss*np.isfinite(tg)*np.array([.79,.4,.79])*(1.65 if pin else .79))
        add((x[:,9:22:4]-.62*x[:,8:22:4])*5.)
        add((th[:,1,:,0]-th[:,0,:,0])*3.)
        add((rotate(w,th[:,2,:,2])-normal)*4.)
        # Avoid folding neighbouring fingers into each other or the palm.
        pts1=local.reshape(len(x),45,3)
        rad=radius.ravel()
        a,b=pair
        margin=1.27 if name=='dual_stem' else .57
        add(np.minimum(norm(pts1[:,a]-pts1[:,b])-rad[a]-rad[b]-margin,0)*(8. if name=='dual_stem' else 3.6))
        pad=local[:,:,5:,:].reshape(len(x),-1,3)
        add(np.minimum(norm(pad[:,:,None]-inner)-radius[:,5:].reshape(-1,1)-9.5,0)*2.)
        if sdf is not None:
            clearance=sdf(pts)-radius
            add(np.minimum(clearance-.4,0.)*4.8)
            add((np.min(clearance[:,contacts,3:],axis=2)+.13)*4.6)
            add(np.minimum(sdf(palm@w.transpose(0,2,1)+base[:,None,:])-palm_r-.55,0)*3.)
        if extra: add(extra(pts,w))
        if dual:
            gap=paper(pts)-radius
            add((x-dual[2])*stiffness*1.6)
            add(np.minimum(gap-.45,0)*5)
            add(gap[:,:2,5:].min(axis=2)*4.5)
            add((pts[:,:2,-1,1]-pivot[1]-[13.6,-13.6])*2)
        return np.concatenate(result,axis=1)
    step=np.eye(len(x0))*1.e-5
    def jac(x):
        probe=losses(np.vstack([x,x+step]))
        return ((probe[1:]-probe[0])*1.e5).T
    initial=dual[2] if dual else x0
    res=least_squares(lambda x:losses(x[None])[0],initial,jac=jac,bounds=(lo,hi),max_nfev=45,ftol=1e-5)
    x=res.x
    base,basis,q,axes,skin=bind(x,m)
    out=skin(parts[0])
    if name=='coin':
        under=norm(out[:,[0,2]]-[0,-9])<24
        shift=3.9-out[under,1].max()
        base[1]+=shift
        out[:,1]+=shift
    np.savez(HERE/(name+'.npz'),pos=out,faces=parts[0][4].reshape(-1,3))
    pts=kinematics(x[None],m)[-1][0]
    if name=='coin': pts[:,:,1]+=shift
    report=''
    if sdf:
        ids=np.argmax(parts[0][3],axis=1)
        k=parts[0][2][np.arange(len(ids)),ids]
        code=np.select([k<2,k<6,k<10,k<14,k<18],[-1,0,1,2,3],4)
        dist=sdf(out)
        report='skin gap mm (palm, I M R L T) '+str([round(float(dist[code==i].min()),1) for i in range(-1,5)])
    print('%-13s'%name,'wrist',base.round().astype(int),report,flush=True)
    if '--detail' in sys.argv:
        print('axis',np.round((basis@C)[:,0],2),'tips',pts[:,-1].round(1),'angles',x[6:22].reshape(-1,4).round(2),'thumb',x[22:].round(2))
    record={'wrist':base*.001,'basis':basis.T,'rotation':q,'pads':pts[:,-1]*.001}
    if name=='lighter':
        # Freeze wrist and supporting fingers. Fit the thumb over the exposed
        # striker and trace a short stroke around the wheel in lighter space.
        scale=np.array([.82,.91,.83])
        wheel=shaft([11,26,0],[0,0,1],6,-4,4)
        obstacle=union(box([24,27,9],[0,-10,0],4),box([9,8,6.5],[-5,24.5,0]),wheel)
        keyframes=[]
        last=x[22:]
        lower=lo[22:].copy()
        lower[1]=.57 # Keep the thumb web open as the pad reaches over the rim.
        for goal in [[16,31,19],[18,38,8.5],[24,28,5.5]]:
            def strike(v):
                state=np.r_[x[:22],v]
                *_,cloud=kinematics(state[None],m)
                p=cloud[0,4]*scale
                return np.r_[(p[-1]-goal)*3.,np.minimum(obstacle(p)-radius[4]*.86,0)*5.,
                             (v-x[22:])*[4,4,3,4,4,3],(v-last)*2.]
            last=least_squares(strike,last,bounds=(lower,hi[22:]),max_nfev=65).x
            state=np.r_[x[:22],last]
            keyframes.append(bind(state,m)[2][-3:])
            print('Striker', (kinematics(state[None],m)[-1][0,4,-1]*scale).round(2))
        record['strike']=np.asarray(keyframes)
    if dual:
        print('  filter',[(paper(out)[code==i]).min().round(2) for i in (0,1)])
        record.update(filter=np.array(pivot)*.001,direction=unit(np.array(direction)))
    return record,axes,x

def lists(value):
    return {k:lists(v) for k,v in value.items()} if isinstance(value,dict) else value.round(7).tolist()
def run():
    result={}
    def pose(name,*args,**kwargs):
        if '--only' in sys.argv and name not in sys.argv: return
        entry,axes,initial=spec(name,*args,**kwargs)
        result[name]=entry
        if name in ('rocks','tall','shot','stem'):
            h={'rocks':41,'tall':38,'shot':38,'stem':6}[name]
            pin=([-30,23,-2],[-1,.07,.55]) if name=='stem' else ([-31,18,-h],[-1,.14,.62])
            result['dual_'+name]=spec('dual_'+name,*args,dual=(*pin,initial),**kwargs)[0]
        result['axes']=axes
        result['names']=names
    # Negate the long axis because the source is the character's right hand.
    poses(pose)
    result['thumb_axis']=-D[18,:,0]@C.T
    if '--only' not in sys.argv:
        write()
        with open(ART/'grips.json','w') as f:
            f.write('{\n'+',\n'.join(json.dumps(k)+':'+json.dumps(v if k=='names' else lists(v),separators=(',',':')) for k,v in result.items())+'\n}\n')

def poses(pose):
    # Most glasses taper toward the foot. Grip height and profile are from service.gd.
    for label,r,taper,lo,hi in [('rocks',40.8,.03,-41,44),('tall',37.4,.039,-61,88),('shot',35.9,.135,-52,59)]:
        pose(label,[r+12,0,-16],[-.39,0,-1],
             [[-31,31,-r+8],[-34,10,-r+12],[-28,-11,-r+7],[-16,-31,-r-3],[-6,25,r+10]],
             cylinder(r,lo,hi,taper=taper),angle=(.78,.63,.4),wrist=[111,-40,78])
    pose('stem',[31,-1,-11],[-.33,0,-1],
         [[-13,20,-6],[-12,0,1],[-11,-18,4],[-5,-35,-12],[-2,23,15]],
         union(cylinder(5.7,-40,45),cylinder(43,-43,-33),cylinder(9,39,100,taper=0)),angle=(.95,1.25,.85),
         contacts=(0,1,2,4),wrist=[77,-45,77])
    pose('bowl',[38,-9,-12],[-.4,0,-1],
         [[-31,16,-14],[-34,-4,-6],[-21,-21,6],[-5,-36,9],[1,13,39]],
         cylinder(27,-19,41,-3,2),contacts=(0,1,2,4),wrist=[94,-59,49])
    for name,width,thick,ht,y in [('lighter',29,11.4,27,-10),('packet',32,12.8,36,-12),('flask',42.5,17.,52,-5),('case',42,10,52,-6)]:
        dy=[27,7,-13,-32]
        pose(name,[width+13,y,-7],[-.31,0,-1],
             [[-18,dy[0]+y,-thick-8],[-24,dy[1]+y,-thick-8],[-16,dy[2]+y,-thick-8],
              [-4,dy[3]+y,-thick-7],[width-22,(13 if name=='lighter' else 24)+y,thick+10]],
             box([width,ht,thick],[0,y if name in ['packet','lighter'] else 0,0],min(thick-1,6)),
             contacts=(0,1,2,4),angle=(1.08,.51,.32),wrist=[103,-52,66])
    for name,thick in [('cards',12),('packet_half',6)]:
        pose(name,[67,-4,-8],[-.33,0,-1],
             [[21,22,-thick-8],[17,3,-thick-8],[19,-16,-thick-8],[24,-33,-thick-6],[29,17,thick+10]],
             box([43.5,30.5,thick]),angle=(.95,.72,.49),contacts=(0,1,2,4),
             wrist=[124,-42,58],pin=True)
    pose('match',[35,-18,-12],[-.6,0,-1],
         [[-25,11,-4],[np.nan]*3,[np.nan]*3,[np.nan]*3,[-26,11,16]],
         shaft([-26,11,5],[-1,-.24,0],2.25,-15,73),angle=[[.91,.82,.48],[1.1,1.44,.88],[1.2,1.49,1.],[1.23,1.51,1.]],
         contacts=(0,4),wrist=[94,-59,49],pin=True)
    pose('cigarette',[54,-21,0],[-.96,0,-.3],
         [[-10,16,-4],[-17,-10,-15],[19,-32,24],[38,-49,28],[34,-22,43]],
         shaft([0,0,0],[-76,22,-69],5.5,-24,87),angle=[[.2,.19,.12],[.25,.18,.17],[.76,1.47,1.04],[.96,1.56,1.04]],
         contacts=(0,1),wrist=[118,-74,31],pin=True)
    pose('watch',[0,62,-47],[0,0,-1],[[np.nan]*3]*4+[[56,26,-90]],
         angle=(.45,1.1,.66),thumb=(-.5,.59,.08,.43,1.05,.39),v=(-1,0,0),left=True,wrist=[0,64,53],normal=(1,0,0))
    pose('tap',[0,44,-48],[0,-.19,-1],
         [[31,8,-122],[9,8.5,-130],[-12,10,-66],[-30,11,-58],[49,17,-89]],
         lambda p:p[...,1],angle=[[.1,.19,.09],[.12,.21,.11],[.52,1.64,1.15],[.68,1.61,1.13]],v=(-1,0,0),left=True,
         thumb=(-.5,.6,.04,.4,1.05,.4),contacts=(0,1),wrist=[0,64,53],normal=(1,0,0))
    pose('coin',[0,-19,-25],[-.43,.11,-1],
         [[29,17,-89],[6,24,-96],[-13,19,-91],[-28,11,-71],[81,21,-41]],
         lambda p:cylinder(24,3.6,8.4,z=-9)(p),
         contacts=(),extra=lambda p,w: (p[:,1:3,0,1]+19)*.6,
         angle=(.17,.51,.46),thumb=(-.73,.31,-.45,.28,1.,.13),v=(-1,0,.4),wrist=[74,-46,83],normal=(1,0,0))
    pose('pocket',[10,-14,-29],[1,.5,-.2],
         [[27,23,2],[37,3,2],[33,-15,1],[21,-30,0],[-34,12,8]],
         lambda p:cylinder(30,-10,12)(p[...,[0,2,1]]),angle=(.57,.85,.72),left=True,wrist=[-65,-82,-4])
    pose('prize',[38,-16,-32],[-.3,0,-1],
         [[-44,19,-20],[-31,-8,-32],[-24,-27,-32],[-15,-45,-29],[-10,10,11]],
         box([17,31,24],[-5,-21,-22],8),angle=(.83,.88,.6),contacts=(1,2,4),wrist=[94,-59,49],pin=True)
    for name,r in [('chess',20),('rook',25),('checker',33)]:
        def piece(p,r=r,name=name):
            d=p[...,[1,0,2]]
            return cylinder(r,-12,11)(d) if name=='checker' else cylinder(r,-25,21)(d)
        pose(name,[40,-21,-10],[-.58,0,-1],
            [[0,1,-r-8],[1,-20,-r-4],[14,-36,-r+1],[21,-54,-r+8],[0,0,r+10]],
            piece,contacts=(0,4),angle=(.92,.96,.45),pin=True,wrist=[94,-59,49],
            extra=lambda p,w:np.minimum(p[:,:,:,0]+(3 if name=='checker' else 19),0)*3.)
    for name,r in [('vinyl',4),('stylus',23),('jacket',9.4)]:
        pose(name,[52,-17,-10],[-.55,0,-1],
            [[0,0,-r-8],[13,-24,-r-3],[23,-42,1],[34,-58,6],[0,0,r+11]],
            box([37,25,r],[-27,0,0]),contacts=(0,4),angle=(1.03,1.11,.54),pin=True,wrist=[94,-59,49])

if __name__=='__main__': run()
