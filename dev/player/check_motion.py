"""Reconstruct animated hands with Godot's joint transforms and test all skin triangles."""
from pathlib import Path
import numpy as np
import sys,json,collections
from mathutils.bvhtree import BVHTree
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
from hand_asset import parts,names,C
pos,_,j,w,idx,_=parts[0]
verts=pos@C.T
dominant=j[np.arange(len(j)),w.argmax(axis=1)]
faces=idx.reshape(-1,3).tolist()
groups=collections.defaultdict(list)
seen=set()
count=0
for row in (HERE/'poses.dat').read_text().splitlines():
    kind,profile,frame,mat=json.loads(row)
    count+=1
    if tuple(mat) in seen: continue
    seen.add(tuple(mat))
    m=np.array(mat).reshape(-1,4,3)
    posed=(np.einsum('ni,nkij->nkj',verts,m[:,:3][j])+m[:,3][j])
    out=(posed*w[:,:,None]).sum(axis=1)
    tree=BVHTree.FromPolygons(out.tolist(),faces,all_triangles=True)
    hits=[(a,b) for a,b in tree.overlap(tree) if a<b and not set(faces[a]).intersection(faces[b])]
    if hits:
        a,b=hits[0]
        groups[kind+'/'+profile].append((frame,len(hits),names[dominant[faces[a][0]]],names[dominant[faces[b][0]]]))
print(count,'motion samples,',len(seen),'distinct poses')
for name,events in groups.items():
    print(name,len(events),'frames, worst',max(events,key=lambda e:e[1]))
assert not groups
print("Motion surfaces passed")
