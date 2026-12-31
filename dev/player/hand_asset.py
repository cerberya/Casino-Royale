"""Extract only the player's skinned right hand, rigidly rebase to the wrist.
The left hand is its mirror. The numeric fit uses (long, little, dorsal) mm.
The GLB uses (little, dorsal, -long) metres, with Godot-style bone names.
"""
import json, struct
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/"art"/"player"
C=np.array([[0,1,0],[0,0,1],[-1,0,0]],float)
with open(ART/"royale_player.glb","rb") as f:
    f.seek(12)
    size,code=struct.unpack('<II',f.read(8))
    src=json.loads(f.read(size))
    f.read(8)
    data=f.read()
def read(idx):
    a=src['accessors'][idx]
    view=src['bufferViews'][a['bufferView']]
    width={'SCALAR':1,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    dtype={5121:'u1',5123:'<u2',5125:'<u4',5126:'<f'}[a['componentType']]
    return np.frombuffer(data,dtype=dtype,count=width*a['count'],
        offset=view.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,width)
node=next(n for n in src['nodes'] if n['name']=='RightHand')
skin=src['skins'][node['skin']]
ids=skin['joints']
bind=np.linalg.inv(read(skin['inverseBindMatrices']).astype(float).reshape(-1,4,4).transpose(0,2,1))
first=ids.index(next(i for i in ids if src['nodes'][i]['name']=='RightWrist'))
joints=ids[first:first+21]
names=[src['nodes'][i]['name'].removeprefix('Right') for i in joints]
assert names[:2]==['Wrist','Palm'] and names[-1]=='ThumbDistal'
parent=[next((k for k in range(i) if j in src['nodes'][joints[k]].get('children',[])),-1) for i,j in enumerate(joints)]
origin=bind[first,:3,3]
B=bind[first,:3,:3][:,[1,0,2]]
def unit(v): return v/np.linalg.norm(v,axis=-1,keepdims=True)
def local(x): return ((x-origin)@B)*1000.
P=local(bind[first:first+21,:3,3])
rest=bind[first:first+21,:3,:3]
D=np.stack([rest[:,:,1]@B,rest[:,:,0]@B,rest[:,:,2]@B],axis=2)
assert np.max(abs(P[3]-[102,-32,0]))<.02
parts=[]
for item in src['meshes'][node['mesh']]['primitives']:
    a={k:read(v) for k,v in item['attributes'].items()}
    idx=a['JOINTS_0'].astype(int)-first
    w=a['WEIGHTS_0']
    idx[w==0]=0
    assert idx.min()>=0 and idx.max()<21
    parts.append((local(a['POSITION']),a['NORMAL']@B,idx,w,read(item['indices']),src['materials'][item['material']]))
def pigment(pos,normal,indices,w,nail):
    # Paint in hand rest space, before skinning, so the joint folds stay
    # attached to the same vertices through every gesture.
    rgba=np.zeros((len(pos),4))
    rgba[:,0]=float(nail)
    rgba[:,3]=1.
    if nail: return rgba
    dominant=indices[np.arange(len(w)),w.argmax(axis=1)]
    for first in [3,7,11,15,19]:
        last=first+1 if first==19 else first+2
        ids=(dominant>=first-1)&(dominant<=last)
        for i in range(first,last+1):
            delta=pos[ids]-P[i]
            offset=delta@D[i,:,0]
            dorsal=normal[ids]@D[i,:,2]
            pad=np.clip(-dorsal,0,1)
            crease=np.exp(-((offset-1.1)/2.2)**2)*(.35+.65*pad)
            rgba[ids,1]=np.maximum(rgba[ids,1],crease)
            blush=np.exp(-(offset/7.)**2)*np.maximum(dorsal,0)
            if i==last: blush+=np.clip(offset/15.,0,1)
            rgba[ids,2]=np.maximum(rgba[ids,2],blush)
    return rgba.clip(0,1)

def write():
    doc={'asset':{'version':'2.0','generator':'Royale player hand extraction'},'scene':0,'scenes':[{'nodes':[0,21]}],
        'nodes':[],'bufferViews':[],'accessors':[],'materials':[],'meshes':[{'name':'PlayerHand','primitives':[]}]}
    buf=bytearray()
    def attr(a,kind,dtype=5126):
        a=np.ascontiguousarray(a,dtype={5126:'<f',5123:'<u2'}[dtype])
        entry={'bufferView':len(doc['bufferViews']),'type':kind,'componentType':dtype,'count':len(a)}
        if kind=='VEC3': entry.update(min=a.min(axis=0).tolist(),max=a.max(axis=0).tolist())
        doc['accessors'].append(entry)
        doc['bufferViews'].append({'buffer':0,'byteOffset':len(buf),'byteLength':a.nbytes})
        buf.extend(a.tobytes())
        buf.extend(bytes(-len(buf)%4))
        return len(doc['accessors'])-1
    for pos,normal,j,w,tris,material in parts:
        mask=pigment(pos,normal,j,w,material['name']=='Nails')
        attrs={'POSITION':attr(pos@C.T*.001,'VEC3'),'NORMAL':attr(unit(normal@C.T),'VEC3'),
               'COLOR_0':attr(mask,'VEC4'),
               'JOINTS_0':attr(j,'VEC4',5123),'WEIGHTS_0':attr(w,'VEC4')}
        doc['meshes'][0]['primitives'].append({'attributes':attrs,'indices':attr(tris,'SCALAR',5123),'material':len(doc['materials'])})
        doc['materials'].append(material)
    bind_mats=[]
    for i,name in enumerate(names):
        k=parent[i]
        pt=C@P[i]*.001
        doc['nodes'].append({'name':name,'translation':(pt-C@P[k]*.001 if k>=0 else pt).tolist()})
        if k>=0: doc['nodes'][k].setdefault('children',[]).append(i)
        mat=np.eye(4)
        mat[3,:3]=-pt
        bind_mats.append(mat)
    doc['nodes'].append({'name':'RoyalHand','skin':0,'mesh':0})
    doc['skins']=[{'joints':list(range(21)),'skeleton':0,'inverseBindMatrices':attr(bind_mats,'MAT4')}]
    doc['buffers']=[{'byteLength':len(buf)}]
    meta=json.dumps(doc,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    with (ART/'royale_hand.glb').open('wb') as f:
        f.write(struct.pack('<4sII',b'glTF',2,28+len(meta)+len(buf)))
        f.write(struct.pack('<I4s',len(meta),b'JSON')+meta)
        f.write(struct.pack('<I4s',len(buf),b'BIN\0')+buf)
    print('RightHand',len(names),'bones',sum(len(m[0]) for m in parts),'vertices',len(buf),'bytes')
if __name__=='__main__': write()
