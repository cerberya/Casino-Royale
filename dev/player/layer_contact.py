"""Check Godot garment meshes for intersections in Blender, after cloth_probe.gd."""
from mathutils.bvhtree import BVHTree
from pathlib import Path
import struct

meshes={}
poses=set()
with (Path(__file__).parent/"layer-test.dat").open("rb") as f:
    def count():
        return struct.unpack("<I",f.read(4))[0]
    while True:
        name=f.read(count()).decode()
        if name=="end": break
        if "/" in name: poses.add(name.split("/")[0])
        points,faces=[],[]
        for i in range(count()):
            base=len(points)
            points.extend(struct.iter_unpack("<fff",f.read(12*count())))
            for a,b,c in struct.iter_unpack("<III",f.read(4*count())):
                faces.append((a+base,b+base,c+base))
        meshes[name]=BVHTree.FromPolygons(points,faces,all_triangles=True)
assert len(poses)==143
problems=[]
checks=0
def check(a,b):
    global checks
    checks+=1
    hits=meshes[a].overlap(meshes[b])
    if hits: problems.append((a,b,len(hits)))

for kind in range(1,8):
    for tie in (0,4):
        check(f"Front{7 if kind==7 else 1}-{tie}",f"Jacket{kind}")
for pose in sorted(poses):
    cuffs=pose+"/Cuffs"
    wool=pose+"/SuitSleeves"
    check(cuffs,wool)
    for kind in (1,7):
        for tie in (0,4):
            front=f"Front{kind}-{tie}"
            check(front,wool)
            check(front,cuffs)
    for kind in range(1,8):
        check(cuffs,f"Jacket{kind}")
print(checks,"layer comparisons in",len(poses),"poses with",len(problems),"intersections")
assert not problems,problems[:15]
