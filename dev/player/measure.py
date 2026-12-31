"""Measure hand-to-prop clearance on the gameplay animation samples."""
from fit_grips import *
import collections
profiles={}
def collect(name,*args,**kwargs):
    profiles[name]=args[3] if len(args)>3 else kwargs.get('sdf')
poses(collect)
pos,_,idx,weight,_,_=parts[0]
verts=pos@C.T
results=collections.defaultdict(list)
deck=iter((HERE/'deck.dat').read_text().splitlines())
bone=idx[np.arange(len(idx)),weight.argmax(axis=1)]
def shuffle_clearance(p,cards):
    # Each card moves individually. Measure the two contact sides against the
    # actual top and bottom of the spread, in the current hand's grip frame.
    m=np.array(cards).reshape(-1,4,3)
    gaps=[]
    for mask,side in [((bone>=2)&(bone<18),-1),(bone>=18,1)]:
        local=(p[mask][None,:,:]-m[:,3:4,:])@m[:,:3,:].transpose(0,2,1)
        gap=np.maximum(np.maximum(abs(local[:,:,0])-43.5,abs(local[:,:,1])-30.5),side*local[:,:,2]-.22)
        gaps.append(round(float(gap.min()),2))
    return gaps
for line in (HERE/'poses.dat').read_text().splitlines():
    group,key,frame,mat=json.loads(line)
    m=np.array(mat).reshape(-1,4,3)
    xyz=np.einsum('ni,nkij->nkj',verts,m[:,:3][idx])+m[:,3][idx]
    p=(xyz*weight[:,:,None]).sum(axis=1)
    if group.startswith('shuffle'):
        gaps=shuffle_clearance(p,json.loads(next(deck)))
        for k,x in zip(('fingers','thumb'),gaps):
            results[(group,k)].append((x,frame))
        if '--detail' in sys.argv: print(group,frame,*gaps)
        continue
    if key=='lighter' and group=='pocket':
        p*=np.array([.82,.91,.83])
        wheel=shaft([11,26,0],[0,0,1],6,-4,4)
        case=box([24,25,9],[0,-8,0],4)
        thumb=p[bone>=18]
        if '--detail' in sys.argv and .18<frame<.41:
            print('wheel',frame,round(wheel(thumb).min(),2),round(case(thumb).min(),2))
        results[(group,key)].append((round(float(case(p).min()),2),frame))
        results[('strike',key)].append((round(float(wheel(thumb).min()),2),frame))
        continue
    f=profiles[key.removeprefix('dual_')]
    if f is None: continue
    results[(group,key)].append((round(float(f(p).min()),2),frame))
assert next(deck,None) is None
for name,a in results.items():
    print(*name,min(a),max(a))
    if name[0].startswith('shuffle'):
        assert -1.5 <= min(a)[0] and max(a)[0] <= 1., (name,min(a),max(a))
    if name==('strike','lighter'):
        assert min(a)[0]>=-1.5 and min(x for x,t in a if .265<t<.304)<=0, 'Missed wheel or excessive overlap'
for side in ['shuffle0','shuffle1']:
    assert len(results[side,'fingers'])>=101 and len(results[side,'thumb'])>=101
