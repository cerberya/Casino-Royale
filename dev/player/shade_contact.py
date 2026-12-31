"""Run in Blender after fit_shades.py and the headless Godot shade_check.gd."""
from pathlib import Path
import sys, numpy as np, collections
from mathutils.bvhtree import BVHTree
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here))
from hand_asset import names,parts
j,w=parts[0][2:4]
bone=j[np.arange(len(j)),w.argmax(axis=1)]
for i,label in [(1,"wire"),(5,"classic")]:
    with (here/("temple%d.dat"%i)).open("rb") as f:
        n=int.from_bytes(f.read(4),"little")
        xyz=np.fromfile(f,"<f",n*3).reshape(-1,3)
        faces=np.fromfile(f,"<i4").reshape(-1,3)
    frames=BVHTree.FromPolygons(xyz.tolist(),faces.tolist(),all_triangles=True)
    skin=np.load(here/(label+".npz"))
    tris=skin['faces'].tolist()
    for pose in ["pos","opened"]:
        pts=skin[pose]
        hand=BVHTree.FromPolygons(pts.tolist(),tris,all_triangles=True)
        hits=[(a,b) for a,b in hand.overlap(hand) if a<b and not set(tris[a]).intersection(tris[b])]
        assert not hits,(label,pose,'Hand self-intersection')
        pair=collections.Counter((names[bone[tris[a][0]]],names[bone[tris[b][0]]]) for a,b in hits)
        touch=collections.Counter(names[bone[tris[a][0]]] for a,b in hand.overlap(frames))
        print(label,pose,"self",len(hits),pair.most_common(3),"frame",touch)
        assert set(touch)==({'ThumbDistal','IndexDistal'} if pose=='pos' else set()),(label,pose,touch)
        # Signed distances use the hand normals (the frame has open tube ends).
        values=[]
        for v in xyz[(xyz[:,0]>-12)&(xyz[:,2]<38)]:
            p,normal,triangle,d=hand.find_nearest(v)
            values.append([d if np.dot(normal,v-p)>0 else -d,bone[tris[triangle][0]],v])
        for k in [5,20]:
            near=min((frames.find_nearest(p)[3] for p in pts[bone==k]))
            if pose=='pos':
                gap=min(v[0] for v in values if v[1]==k)
                assert gap>-.3 and near<.15,(label,names[k],gap,near)
            else:
                assert near>4.
            print(names[k],round(near,3),"mm from nearest pad vertex")
