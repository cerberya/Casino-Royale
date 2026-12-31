"""Check posed player surfaces for internal collisions, excluding the inlaid nails."""
import bpy, numpy as np
import sys, collections, json
from pathlib import Path
from mathutils.bvhtree import BVHTree
sys.path.insert(0,str(Path(__file__).parent))
from hand_asset import ART,parts,names
_,_,j,w,_,_=parts[0]
dominant=j[np.arange(len(j)),w.argmax(axis=1)]
profiles={k for k,v in json.loads((ART/'grips.json').read_text()).items() if isinstance(v,dict)}
assert profiles, 'No hand profiles found'
failures=[]
for profile in sorted(profiles):
    file=Path(__file__).parent/(profile+'.npz')
    a=np.load(file)
    tris=a['faces'].tolist()
    pos=a['pos']
    tree=BVHTree.FromPolygons(pos.tolist(),tris,all_triangles=True)
    hits=[(i,j) for i,j in tree.overlap(tree) if i<j and not set(tris[i]).intersection(tris[j])]
    if hits:
        failures.append(profile)
        print(file.stem,len(hits),collections.Counter((names[dominant[tris[i][0]]],names[dominant[tris[j][0]]]) for i,j in hits).most_common(4))
    else: print(file.stem,'OK')
assert not failures, 'Hand self-intersections in '+', '.join(failures)
print(len(profiles),'grip surfaces passed')
