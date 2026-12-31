"""Create the UV maps for the Royale R66 from mathematical patterns and type."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
P = ROOT / 'maps'
P.mkdir(exist_ok=True)
rng = np.random.default_rng(66)
def save(name,a):
    Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(P/(name+'.png'))
def field(w,h,sx,sy):
    a = rng.standard_normal((sy,sx),dtype=np.float32)
    return np.asarray(Image.fromarray(a).resize((w,h),Image.Resampling.BICUBIC))
def wood():
    w,h=3072,1024
    y,x=np.mgrid[0:h,0:w].astype('f')
    wander = 24*field(w,h,12,5) + 7*field(w,h,25,14)+1.7*field(w,h,65,33)
    warp = y+wander*.6+10*np.sin(.011*y+x*.025)+17*np.sin(.009*y-x*.009)
    curl=np.zeros_like(y)
    for cx,cy,rx,ry in [(1760,411,124,132),(620,554,68,109),(2220,682,183,85),(2550,403,52,82),(181,348,170,108),(343,688,82,88),(949,397,103,154),(1312,686,90,122)]:
        X=(x-cx)/rx
        Y=(y-cy)/ry
        t=X*X+Y*Y
        warp+=Y*ry*1.7*np.exp(-1.7*t)
        curl+=8.5*np.sin(np.sqrt(t)*26+np.sin(.08*x))*np.exp(-2*t)-67*np.exp(-t*21)
    # bookmatched flowing growth bands and fine vessel detail
    grains = field(w,h,25,72)
    fine = field(w,h,86,491)
    dark = field(w,h,181,703)
    broad = field(w,h,11,22)
    j = np.clip(warp,0,h-2).astype(int)
    t = np.clip(warp-j,0,1)
    i = x.astype(int)
    def sample(A): return A[j,i]*(1-t)+A[j+1,i]*t
    k = warp*.335 + sample(grains)*.9 + field(w,h,7,20)*1.5 + 0.21*field(w,h,55,280)
    lines = (np.sin(k)*.5+.5)**7
    fibers = sample(fine)*5 + field(w,h,230,h)*2.1
    pores=np.maximum(0,sample(dark)-.93)*21
    heat=sample(broad)*10+sample(grains)*8 + fibers - lines*13-pores+field(w,h,4,7)*6
    heat=heat*1.19+curl+sample(field(w,h,166,190))*3.9
    save("American walnut",np.stack((108+heat,59+heat*.76,33+heat*.48),2))
    save("Satin finish",np.stack([np.clip(102+heat*.22+pores*.94,78,140)]*3,2))
wood()
# Vinyl bands are sampled across the radius using one UV coordinate.
r=np.linspace(0,150,4096,dtype='f')[None,:]
music=np.zeros_like(r)
for lo,hi in [(57,72.1),(73.2,89.3),(90.6,110.1),(111.3,128.4),(129.5,146.7)]:
    music+=((r>lo)&(r<hi))
g=np.sin(r*16.1 + .26*np.sin(r*1.29))
m=music*(.64+g*.21+.1*np.sin(r*.67)+.075*np.sin(r*2.2))
noise=rng.standard_normal(r.shape)
v=(8 + m*10 + noise*.65).repeat(8,axis=0)
save("Carbon grooves",np.stack([v*.82,v*.90,v+3],axis=2))
mic=(39+music*(24+5*np.sin(r*1.32)+12*g+noise*2)).repeat(8,axis=0)
save("Groove gloss",np.stack([mic]*3,2))
s=(music*(g*.072+noise*.012)).repeat(8,axis=0)
save("Microcut",np.stack([127.5+s*127.5,s*0+127.5,255-64*s*s],2))

def typeface(name,size):
    return ImageFont.truetype("C:/Windows/Fonts/"+name+".ttf",int(size))
cream='#fae7b9'
green='#075958'
night='#092f33'
coral='#e85d38'
gold='#dfaf60'
def lettering(draw,x,y,txt,size,font='arialbd',ink=cream,space=0):
    f=typeface(font,size)
    if not space:
        draw.text((x,y),txt,ink,font=f,anchor='mm')
        return
    x -= (sum(f.getlength(c) for c in txt)+(len(txt)-1)*space)*.5
    for c in txt:
        draw.text((x,y),c,ink,font=f,anchor='lm')
        x+=f.getlength(c)+space
def circle(d,x,y,r,fill=None,stroke=None,width=1):
    d.ellipse((x-r,y-r,x+r,y+r),fill=fill,outline=stroke,width=width)
def star(d,x,y,z,c):
    d.polygon([(x,y-z),(x+z*.14,y-z*.16),(x+.73*z,y),(x+z*.14,y+z*.16),
               (x,y+z),(x-z*.14,y+z*.16),(x-.73*z,y),(x-z*.14,y-z*.16)],fill=c)
def label():
    im=Image.new('RGB',(1536,1536),green)
    d=ImageDraw.Draw(im)
    circle(d,768,768,762,cream)
    circle(d,768,768,738,green)
    circle(d,768,768,715,None,cream,3)
    # A half-sun and a set of engraved, overlapping record arcs.
    circle(d,768,375,230,coral)
    for y in range(340,611,23):
        d.rectangle((510,y,1026,y+int((y-310)*.08)),green)
    for x in [300,1236]:
        for rad in range(285,515,24):
            d.arc((x-rad,440-rad,x+rad,440+rad),257 if x==300 else 138,404 if x==300 else 284,cream,5)
    d.rectangle((0,424,1536,807),green)
    circle(d,768,768,738,None,cream,4)
    circle(d,768,768,715,None,cream,3)
    lettering(d,768,514,'ROYALE',147,'georgiab',cream,13)
    lettering(d,768,637,'H I G H   F I D E L I T Y',32,'arialbd',cream,3)
    for x in (249,1287):
        d.line((x-135,701,x+135,701),cream,3)
        d.line((x-135,834,x+135,834),cream,3)
    lettering(d,249,772,'SIDE  A',49,space=3)
    lettering(d,1287,772,'33 ⅓',50,'segoeuib',space=2)
    circle(d,768,768,75,None,cream,3)
    circle(d,768,768,95,None,cream,2)
    star(d,768,279,88,cream)
    lettering(d,768,974,'After the Last Hand',90,'georgiai')
    lettering(d,768,1083,'THE TERRACE TRIO',43,'arialbd',space=6)
    lettering(d,768,1183,'RLP   062     /     STEREO',30,'arial',cream,3)
    d.line((524,1246,1012,1246),cream,3)
    for x in [700,768,836]:star(d,x,1308,41 if x==768 else 25,coral if x==768 else cream)
    # trim the circular border
    for r1,r2,col in [(768,739,cream),(738,735,green),(734,727,cream),(726,719,green),(718,715,cream)]:
        circle(d,768,768,r1,None,col,r1-r2+1)
    save('Royale Records',np.asarray(im).astype('f')+rng.normal(0,3.1,(1536,1536,1)))
label()
def plaque():
    im=Image.new('RGB',(1600,320),night)
    d=ImageDraw.Draw(im)
    star(d,157,160,115,gold)
    lettering(d,708,159,'ROYALE',149,'georgiab',cream,29)
    d.line((1210,62,1210,258),gold,5)
    lettering(d,1389,125,'R  66',80,'arialbd',cream,4)
    lettering(d,1389,218,'STEREO',36,'arial',cream,8)
    im.save(P/'Enamel marque.png')
plaque()
