"""Solve a precision pinch on the right temple in mm, using Royale's bind mesh."""
from fit_grips import np, frame, kinematics, norm, rotate, P, C, D, parent, names, parts, radius, pair, inner, HERE
import json

def solve(residual,x,lo,hi,iterations=52):
    damping=.03
    for _ in range(iterations):
        probe=residual(np.vstack([x,x+np.eye(len(x))*1e-5]))
        e=probe[0]
        jac=(probe[1:]-e).T*1e5
        a=jac.T@jac
        step=np.linalg.solve(a+damping*np.diag(np.diag(a)+1e-5),-jac.T@e)
        trial=np.clip(x+step,lo,hi)
        nxt=residual(trial[None])[0]
        if nxt@nxt<e@e:
            x=trial
            damping=max(1.e-6,damping*.48)
            if abs(e@e-nxt@nxt)<.00001: break
        else: damping*=4
    return x

def skin(x,m):
    base,w,frm,thumb,lines,_,_=kinematics(x[None],m)
    mats=np.broadcast_to(np.eye(3),(21,3,3)).copy()
    points=P.copy()
    for i,first in enumerate([3,7,11,15,18]):
        mats[first:first+3]=(frm[0,i] if i<4 else thumb[0])@D[first:first+3].transpose(0,2,1)
        points[first:first+3]=lines[0,i,:3]
    pos,_,j,weights,_,_=parts[0]
    v=((rotate(mats[j],pos[:,None]-P[j])+points[j])*weights[:,:,None]).sum(axis=1)
    r=mats.copy()
    r[1:]=mats[parent[1:]].transpose(0,2,1)@mats[1:]
    return v@w[0].T+base[0],base[0],w[0]@C.T,C@r@C.T

def fit(wire):
    # +X outwards, +Z back towards the ear. Origin at the rivet.
    m=frame([-.3,.86,.39],[.24,.06,-1.])
    fingers=[[-.04,.91,.9,.45],[-.02,1.,1.00,.61],[.02,1.06,1.02,.68],[.06,1.11,1.02,.68]]
    x0=np.r_[[52,-23,-36],[0.]*3,np.ravel(fingers),[-.52,.88,.38,.25,2.53,.37]]
    lo=np.r_[[-50,-85,-78],[-1.,-1.,-1.4],np.tile([-.32,-.12,.08,.02],4),[-1.14,.20,-1.21,-.45,.22,-.13]]
    hi=np.r_[[88,50,80],[1.,1.,1.4],np.tile([.33,1.44,1.66,.93],4),[-.08,1.43,1.18,1.33,3.12,1.17]]
    # Avoid collapsing the middle finger's inside crease.
    hi[12]=1.04
    hi[11]=1.24
    k=np.r_[[.06]*3,[4.,4.,4.],np.tile([14,4,4,4],4),[6,6,5,5,3,4]]
    pad=np.array([[2.,8.69 if wire else 10.06,7.],[3.05 if wire else 4.45,-11.06 if wire else -15.27,6. if wire else 8.15]])
    def cost(x):
        base,w,frm,th,lines,local,p=kinematics(x,m)
        err=[(x-x0)*k]
        def add(a):err.append(a.reshape(len(x),-1))
        add((base-[83,-107,-58])*.09)
        add((p[:,[0,4],-1]-pad)*4.)
        add((rotate(w,th[:,2,:,2])-[0,-1,0])*5)
        add((rotate(w,frm[:,0,2,:,2])-[0,1,0])*5)
        add((th[:,1,:,0]-th[:,0,:,0])*6.)
        add((x[:,9:22:4]-.62*x[:,8:22:4])*6)
        # Capsule exclusions for neighbouring fingers, palm, glasses, face.
        a,b=pair
        cloud=local.reshape(len(x),45,3)
        add(np.minimum(norm(cloud[:,a]-cloud[:,b])-radius.ravel()[a]-radius.ravel()[b]-.84,0)*4.)
        tips=local[:,:,5:,:].reshape(len(x),-1,3)
        add(np.minimum(norm(tips[:,:,None]-inner)-radius[:,5:].reshape(-1,1)-9.5,0)*2.)
        add(np.minimum(norm(p+[73,5,-89])-radius-88.,0.)*4.)
        add(np.minimum(p[:,0,:7,0]-np.array([23,21,17,13,11,8,5]),0)*4.)
        add(np.minimum(p[:,1:4,:,0]-radius[1:4]-6,0.)*3.)
        arm=np.clip(p[...,2],-4,64)
        axis=np.stack([arm*.22,-arm*(.04 if wire else .12),arm],axis=-1)
        add(np.minimum(norm(p-axis)-radius-(1.52 if wire else 3.7),0)*4.)
        add(np.minimum(norm(p)-radius-2.6,0.)*4.)
        return np.concatenate(err,axis=1)
    x=solve(cost,x0,lo,hi)
    p=kinematics(x[None],m)[-1][0]
    out,base,w,r=skin(x,m)
    j,weights=parts[0][2:4]
    bone=j[np.arange(len(j)),weights.argmax(axis=1)]
    h=0 if wire else 3
    dist=norm(out)-2.6
    for a,b in zip([[-7,0,-4],[-3,0,-4],[0,0,0],[5,-h,16]],[[-3,0,-4],[0,0,0],[5,-h,16],[9,-1-h,40]]):
        d=np.array(b)-a
        diff=out-a
        z=np.clip(diff@d/(d@d),0,1)
        residual=diff-d*z[:,None]
        if not wire: residual[:,1]*=.65
        dist=np.minimum(dist,norm(residual)-(1.55 if wire else 2.6))
    for k in ((bone>=3)&(bone<=5),bone>=18):
        i=np.argmin(np.where(k,dist,500))
        print(names[bone[i]],'temple',out[i].round(2),round(dist[i],2))
    opened=x.copy()
    opened[7:10]-=[.11,.175,.067]
    opened[22]-=.14
    opened[24]-=.29
    opened[23]+=.019
    opened[25]+=.01
    opened[11:14]-=[.08,.09,.09]
    opened[15:18]-=[.06,.08,.08]
    opened[19:22]-=[.04,.06,.06]
    opened_cloud,_,_,ro=skin(opened,m)
    print('open tips',kinematics(opened[None],m)[-1][0,[0,4],-1].round(1))
    np.savez(HERE/('wire.npz' if wire else 'classic.npz'),pos=out,opened=opened_cloud,faces=parts[0][4].reshape(-1,3))
    return base*.001,w,r,ro

def vector(v):
    return "Vector3("+",".join(str(round(float(a),8)) for a in v)+")"
def basis(m):
    return "Basis("+",".join(vector(c) for c in m.T)+")"
def quaternion(m):
    # Extract the unit quaternion as the principal eigenvector.
    a,b,c=m
    k=np.array([[a[0]-b[1]-c[2],b[0]+a[1],c[0]+a[2],c[1]-b[2]],
        [0,b[1]-a[0]-c[2],c[1]+b[2],a[2]-c[0]],
        [0,0,c[2]-a[0]-b[1],b[0]-a[1]],[0,0,0,np.trace(m)]])
    q=np.linalg.eigh(k,UPLO="U")[1][:,-1]
    return "Quaternion("+",".join(str(round(float(n),8)) for n in q*np.sign(q[3]))+")"
if __name__=='__main__':
    text='extends RefCounted\n# Generated by dev/player/fit_shades.py. Poses are relative to the hinge.\n'
    for wire,style in [(True,'PILOT'),(False,'CLASSIC')]:
        wrist,w,closed,opened=fit(wire)
        text+='const '+style+'=[Transform3D('+basis(w)+','+vector(wrist)+'),[\n'
        for i in range(2,len(names)):
            if i not in [2,6,10,14]:
                text+='\t["'+names[i]+'",'+quaternion(closed[i])+','+quaternion(opened[i])+'],\n'
        text+=']]\n'
    (HERE.parents[1]/'scripts'/'shade_grip.gd').write_text(text)
