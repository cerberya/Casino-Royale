"""Build a silent MP4 from *only* the AVC picture samples at the source.
Reads ISO BMFF sample tables and requests only their video byte ranges.
Requires Python requests and FFmpeg. No soundtrack is read or written.
"""
from pathlib import Path
from urllib.parse import quote
import struct, sys, time, subprocess, concurrent.futures
sys.path.insert(0, str(Path(__file__).resolve().parent / "film_tools"))
import requests

SOURCES={
'07':('house-on-haunted-hill','HouseOnHauntedHill.mp4'),
'10':('carnival-of-souls-1962_202609','Carnival_of_Souls_(1962).mp4')}
def atoms(data):
    p=0
    while p<len(data):
        sz,tag=struct.unpack_from('>I4s',data,p)
        assert sz>=8 and p+sz<=len(data)
        yield tag,data[p+8:p+sz]
        p+=sz
def table(data,*path):
    for key in path:data=dict(atoms(data))[key]
    return data
def inspect(key,download):
    name,f=SOURCES[key]
    url='https://archive.org/download/'+name+'/'+quote(f)
    session=requests.Session()
    session.headers.update({'User-Agent':'RoyaleFilmCatalog/1.0 (local film player)','Accept-Encoding':'identity'})
    def span(start,size):
        nonlocal url
        with session.get(url,headers={'Range':'bytes=%d-%d'%(start,start+size-1)},timeout=60,stream=True) as r:
            r.raise_for_status()
            assert r.status_code==206 and r.headers['Content-Range'].startswith('bytes %d-%d/'%(start,start+size-1))
            url=r.url
            return r.content
    pos=0
    for i in range(12):
        sz,tag=struct.unpack('>I4s',span(pos,8))
        if tag==b'moov':break
        assert sz>=8
        pos+=sz
    assert tag==b'moov' and sz<30000000
    moov=span(pos,sz)
    chunks=[]
    others=[]
    picture_metadata = bytearray(moov[:8])
    for tag,data in atoms(moov[8:]):
        # Keep the sample offsets intact and remove empty audio track descriptions.
        skip = tag==b'trak' and table(data,b'mdia',b'hdlr')[8:12]!=b'vide'
        picture_metadata.extend(struct.pack('>I4s',8+len(data),b'free' if skip else tag))
        picture_metadata.extend(bytes(len(data)) if skip else data)
        if tag!=b'trak':continue
        kind=table(data,b'mdia',b'hdlr')[8:12]
        tabs=dict(atoms(table(data,b'mdia',b'minf',b'stbl')))
        offsets=[i[0] for i in struct.iter_unpack('>I',tabs[b'stco'][8:])]
        if kind!=b'vide':
            others.extend(offsets)
            continue
        assert b'avc1' in tabs[b'stsd'] and not chunks
        runs=list(struct.iter_unpack('>III',tabs[b'stsc'][8:]))
        sizes=[i[0] for i in struct.iter_unpack('>I',tabs[b'stsz'][12:])]
        j=k=0
        for ix,ofs in enumerate(offsets,1):
            if j+1<len(runs) and runs[j+1][0]==ix:j+=1
            n=runs[j][1]
            length=sum(sizes[k:k+n])
            assert length>0
            if chunks and chunks[-1][1]+1==ofs:chunks[-1]=(chunks[-1][0],ofs+length-1)
            else:chunks.append((ofs,ofs+length-1))
            k+=n
        assert k==len(sizes)
    import bisect
    others.sort()
    for start,end in chunks:
        ix=bisect.bisect_left(others,start)
        assert ix==len(others) or others[ix]>end
    print(name,f,len(chunks),sum(b-a+1 for a,b in chunks),flush=True)
    if not download:return
    assert len(chunks)<25000 and len(chunks)>0
    raw=Path('dev')/(key+'-picture.mov')
    mark=raw.with_suffix('.progress')
    start=int(mark.read_text()) if raw.exists() and mark.exists() else 0
    if start and (start>len(chunks) or raw.stat().st_size<=chunks[start-1][1]):
        raise ValueError('The temporary picture and progress files do not match.')
    step=76
    with raw.open('r+b' if start else 'wb') as out:
        out.seek(pos)
        out.write(picture_metadata)
        def fetch(i):
            batch=chunks[i:i+step]
            header='bytes='+','.join('%d-%d'%pair for pair in batch)
            for attempt in range(5):
                try:
                    with requests.get(url,headers={**session.headers,'Range':header},timeout=90,stream=True) as res:
                        res.raise_for_status()
                        assert res.status_code==206
                        if len(batch)==1:
                            assert res.headers['Content-Range'].startswith('bytes %d-%d/'%batch[0])
                            samples=[res.content]
                        else:
                            assert res.headers['Content-Type'].startswith('multipart/byteranges;')
                            boundary=res.headers['Content-Type'].split('boundary=')[1].encode()
                            samples=[]
                            for part,limits in zip(res.content.split(b'--'+boundary)[1:-1],batch):
                                h,s=part.split(b'\r\n\r\n',1)
                                assert ('bytes %d-%d/'%limits).encode() in h and s.endswith(b'\r\n')
                                samples.append(s[:-2])
                        assert len(batch)==len(samples)
                        for (a,b),sample in zip(batch,samples):
                            assert len(sample)==b-a+1
                        return i,batch,samples
                except requests.RequestException:
                    if attempt==4:raise
                    time.sleep(4*(attempt+1))
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            for i,batch,samples in pool.map(fetch,range(start,len(chunks),step)):
                for (a,b),sample in zip(batch,samples):
                    out.seek(a)
                    out.write(sample)
                out.flush()
                mark.write_text(str(i+len(batch)))
                print(key,i+len(batch),'/',len(chunks),flush=True)
    # Supply top-level ftyp and mdat box headers in their original positions.
    with raw.open('r+b') as out:
        cursor=0
        while cursor<max(pos,chunks[-1][1]):
            head=span(cursor,8)
            length,tag=struct.unpack('>I4s',head)
            if tag==b'ftyp':head=span(cursor,length)
            out.seek(cursor)
            out.write(head)
            assert length>=8
            cursor+=length
        out.truncate(cursor)
    ff=next(Path("dev/film_tools/imageio_ffmpeg/binaries").glob("*.exe"))
    Path('release/Films').mkdir(exist_ok=True)
    dest=Path('release/Films')/(key+'.mp4')
    if dest.exists():
        raise FileExistsError(f'{dest} already exists. Back up the existing edition before rebuilding.')
    temp=raw.with_suffix('.mp4')
    subprocess.run([str(ff),'-loglevel','error','-y','-i',str(raw),'-map','0:v:0','-c:v','copy','-movflags','+faststart',str(temp)],check=True)
    temp.rename(dest)
if __name__=='__main__':
    for key in sys.argv[2:]:
        try:inspect(key,sys.argv[1]=='get')
        except Exception as exc:
            if sys.argv[1]=='get':raise
            print(key,repr(exc))
