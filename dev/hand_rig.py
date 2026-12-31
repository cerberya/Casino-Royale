"""Create a skinned GLB from the same centre lines used for the surface net."""
import json
import struct
from pathlib import Path
import numpy as np

# Local wrist pivot in each sculpt (mm). Wrist and palm are the two common parents.
WRIST = dict(grip=(118,-74,31), tap=(0,63,52), wrist=(0,64,53),
             coin_hand=(74,-46,83), pocket_hold=(-65,-82,-4),
             glass_hold=(108,-45,77), stem_hold=(77,-45,77))

def export(output, digits, pos, normals, ao, nail, quads, ids):
    name=Path(output).stem
    wrist=np.array(WRIST.get(name,(94,-59,49)),dtype=float)
    palm=np.mean([d[0,:3] for d in digits[:4]],axis=0)
    palm=.71*palm+.29*wrist
    joints=[]
    scores=[]
    def joint(label, parent, start, end, radius):
        # Blend influences around a capsule, with a small falloff around each pivot.
        axis=end-start
        along=np.clip(((pos-start)@axis)/max(axis@axis,.001),0,1)
        delta=pos-start-along[:,None]*axis
        scores.append(-np.sum(delta**2,axis=1)/(2*radius**2))
        joints.append((label,parent,start))
        return len(joints)-1
    joint("Wrist",-1,wrist,2*wrist-palm,13)
    joint("Palm",0,palm,wrist*.72+palm*.28,10)
    for n,d in enumerate(digits):
        digit=["Index","Middle","Ring","Little","Thumb"][n]
        # Place hinge pivots on the sculpt curve, including long curled poses.
        length=np.r_[0,np.cumsum(np.linalg.norm(np.diff(d[:,:3],axis=0),axis=1))]
        hinges=[.0,.42,.73,1.] if n==4 else [.0,.205,.545,.795,1.]
        pts=np.stack([np.interp(np.array(hinges)*length[-1],length,col) for col in d.T],axis=1)
        parts=["Base","Proximal","Middle","Distal"] if n!=4 else ["Base","Proximal","Distal"]
        parent=1
        for i,label in enumerate(parts):
            parent=joint(digit+label,parent,pts[i,:3],pts[i+1,:3],pts[i,3]*.45)
    scores=np.stack(scores,axis=1)
    bones=np.argsort(-scores,axis=1)[:,:4]
    weights=np.take_along_axis(scores,bones,axis=1)
    weights=np.exp(weights-weights[:,:1])
    weights/=weights.sum(axis=1,keepdims=True)
    assert np.isfinite(weights).all() and (np.bincount(bones[:,0],minlength=21)>0).all()
    faces=[]
    for corners,flip in quads:
        f=np.stack([ids[i] for i in corners],axis=1)-1
        f[~flip]=f[~flip,::-1]
        faces.extend([f[:,[0,1,2]],f[:,[0,2,3]]])
    tris=np.concatenate(faces)
    a,b,c=pos[tris].transpose(1,0,2)
    if np.mean(np.sum(np.cross(b-a,c-a)*normals[tris[:,0]],axis=1))<0:
        tris=tris[:,::-1]
    doc={"asset":{"version":"2.0","generator":"Royale hand sculpt"},"scene":0,
         "scenes":[{"nodes":[0,len(joints)]}],"nodes":[],"bufferViews":[],"accessors":[]}
    data=bytearray()
    def attr(arr,shape,code=5126,bounds=False):
        arr=np.ascontiguousarray(arr,dtype={5126:"<f4",5123:"<u2",5125:"<u4"}[code])
        view={"buffer":0,"byteOffset":len(data),"byteLength":arr.nbytes}
        entry={"bufferView":len(doc["bufferViews"]),"componentType":code,"count":len(arr),"type":shape}
        if bounds:
            entry.update(min=arr.min(axis=0).tolist(),max=arr.max(axis=0).tolist())
        doc["bufferViews"].append(view)
        doc["accessors"].append(entry)
        data.extend(arr.tobytes())
        data.extend(bytes(-len(data)%4))
        return len(doc["accessors"])-1
    attrs={"POSITION":attr(pos*.001,"VEC3",bounds=True),"NORMAL":attr(normals,"VEC3"),
           "TEXCOORD_0":attr(np.stack([ao,nail],axis=1),"VEC2"),
           "JOINTS_0":attr(bones,"VEC4",5123),"WEIGHTS_0":attr(weights,"VEC4")}
    doc["meshes"]=[{"name":name,"primitives":[{"attributes":attrs,"indices":attr(tris.ravel(),"SCALAR",5125)}]}]
    bind=[]
    for i,(label,parent,start) in enumerate(joints):
        local=start if parent<0 else start-joints[parent][2]
        node={"name":label,"translation":(local*.001).tolist()}
        if parent>=0: doc["nodes"][parent].setdefault("children",[]).append(i)
        doc["nodes"].append(node)
        mat=np.eye(4)
        mat[3,:3]=-start*.001
        bind.append(mat)
    doc["nodes"].append({"name":"HandSurface","skin":0,"mesh":0})
    doc["skins"]=[{"joints":list(range(len(joints))),"skeleton":0,"inverseBindMatrices":attr(bind,"MAT4")}]
    doc["buffers"]=[{"byteLength":len(data)}]
    meta=json.dumps(doc,separators=(",",":")).encode()
    meta+=b" "*(-len(meta)%4)
    path=Path(__file__).resolve().parents[1]/"art"/(name+".glb")
    with path.open("wb") as f:
        f.write(struct.pack("<4sII",b"glTF",2,28+len(meta)+len(data)))
        f.write(struct.pack("<I4s",len(meta),b"JSON")+meta)
        f.write(struct.pack("<I4s",len(data),b"BIN\0")+data)
    print(name,len(joints),"bones,",len(pos),"vertices")
