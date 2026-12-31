"""Build the two opening scene tracks for their exact local prints."""
from print_stock import SOURCES, atoms, table, requests
from urllib.parse import quote
from pathlib import Path
import struct, sys, subprocess

INTRO={"07":(16,76,193562),"10":(12,88,200817)}

def inspect_audio(key):
    name,file=SOURCES[key]
    url="https://archive.org/download/"+name+"/"+quote(file)
    session=requests.Session()
    session.headers.update({"Accept-Encoding":"identity","User-Agent":"RoyaleFilmCatalog/1.0 (local film player)"})
    def read(start,size):
        nonlocal url
        span=f"{start}-{start+size-1}"
        with session.get(url,headers={"Range":"bytes="+span},stream=True,timeout=40) as r:
            assert r.status_code==206 and r.headers["Content-Range"].startswith("bytes "+span+"/")
            url=r.url
            return r.content
    pos=0
    for _ in range(10):
        size,tag=struct.unpack(">I4s",read(pos,8))
        assert size>=8
        if tag==b"moov":break
        pos+=size
    assert tag==b"moov" and size<20000000
    data=read(pos+8,size-8)
    for tag,track in atoms(data):
        if tag!=b"trak":continue
        mdia=table(track,b"mdia")
        if table(mdia,b"hdlr")[8:12]!=b"soun":continue
        scale,dur=struct.unpack_from(">II",table(mdia,b"mdhd"),12)
        st=dict(atoms(table(mdia,b"minf",b"stbl")))
        times=list(struct.iter_unpack(">II",st[b"stts"][8:]))
        # These two archive prints use constant-duration stereo AAC-LC with
        # no edit list. Refuse to use the table if the cut or codec changes.
        lo,hi,count=INTRO[key]
        if (scale!=44100 or times!=[(count,1024)] or dur!=count*1024
            or b"mp4a" not in st[b"stsd"] or b"\x12\x10" not in st[b"stsd"]
            or b"edts" in dict(atoms(track))):
            raise ValueError("Different edition")
        offsets=[v[0] for v in struct.iter_unpack(">I",st[b"stco"][8:])]
        per_chunk=list(struct.iter_unpack(">III",st[b"stsc"][8:]))
        sizes=[v[0] for v in struct.iter_unpack(">I",st[b"stsz"][12:])]
        start=(lo*scale+1023)//1024
        end=hi*scale//1024
        # Request only complete AAC samples strictly inside the documented
        # nonmusical interval. Neither opening fanfare nor score is requested.
        ranges=[]
        j=k=0
        for i,base in enumerate(offsets,1):
            if j+1<len(per_chunk) and i==per_chunk[j+1][0]: j+=1
            n=per_chunk[j][1]
            a,b=max(k,start),min(k+n,end)
            if b>a:
                first=base+sum(sizes[k:a])
                ranges.append((first,first+sum(sizes[a:b])-1))
            k+=n
            if k>=end:break
        encoded=bytearray()
        for i in range(0,len(ranges),48):
            batch=ranges[i:i+48]
            if len(batch)==1:
                a,b=batch[0]
                encoded.extend(read(a,b-a+1))
                continue
            header="bytes="+",".join("%d-%d"%v for v in batch)
            with session.get(url,headers={"Range":header},timeout=60,stream=True) as r:
                if r.status_code!=206 or not r.headers["Content-Type"].startswith("multipart/byteranges;"):
                    raise ValueError("No multipart support")
                boundary=r.headers["Content-Type"].split("boundary=")[1].encode()
                parts=r.content.split(b"--"+boundary)[1:-1]
                if len(parts)!=len(batch): raise ValueError("Missing ranges")
                for (a,b),part in zip(batch,parts):
                    header,payload=part.split(b"\r\n\r\n",1)
                    if ("bytes %d-%d/"%(a,b)).encode() not in header or len(payload)!=b-a+3:
                        raise ValueError("Unexpected range")
                    encoded.extend(payload[:-2])
        if len(encoded)!=sum(sizes[start:end]): raise ValueError("Incomplete clip")
        # Supply ADTS headers for the selected raw frames.
        aac=bytearray()
        p=0
        for n in sizes[start:end]:
            length=n+7
            aac.extend([255,241,80,128|(length>>11),(length>>3)&255,((length&7)<<5)|31,252])
            aac.extend(encoded[p:p+n])
            p+=n
        ff=next(Path("dev/film_tools/imageio_ffmpeg/binaries").glob("*.exe"))
        dest=Path("release/Films")/(key+".intro.ogg")
        fx=f"afade=t=in:d=0.08,afade=t=out:st={((end-start)*1024/scale)-.14}:d=0.12,adelay={start*1024}S:all=1"
        subprocess.run([str(ff),"-v","error","-xerror","-n","-f","aac","-i","pipe:0","-af",fx,
                        "-c:a","libopus","-b:a","96k",str(dest)],input=aac,check=True)
        print(key,lo,hi,dest.stat().st_size,flush=True)
        return
    raise ValueError("Missing track")

if __name__=="__main__":
    for which in sys.argv[1:]:
        inspect_audio(which)
