"""Screen-print the Royale blackjack baize in table-local millimetres."""
from PIL import Image,ImageFont,ImageDraw
from pathlib import Path
import numpy as np
from math import pi,sin,cos
rng=np.random.default_rng(1966)
w,h=2820,1640
y,x=np.ogrid[-820:820,-1410:1410]
light=np.clip(1.15-.28*(x/1400)**2-.22*(y/820)**2,.64,1.16)
weave=np.sin((x+y)*1.3)*1.3+np.cos((x-y)*1.7)*1.8+rng.normal(0,4.3,(h,w))
im=Image.fromarray(np.clip(np.stack([light*c+weave for c in [5,75,63]],axis=-1),0,255).astype('uint8'))
d=ImageDraw.Draw(im)
gold='#f4c578'
pale='#fff0c6'
ink='#083632'
mint='#61a989'
shadow='#276554'
def p(x,y):return(1410+x,820+y)
def txt(x,y,s,size,c=pale,face='georgiab'):
    f=ImageFont.truetype('C:/Windows/Fonts/'+face+'.ttf',size)
    d.text(p(x,y),s,font=f,anchor='mm',fill=c)
def line(x,y,x1,y1,c=gold,n=3):d.line((p(x,y),p(x1,y1)),fill=c,width=n)
def dot(x,y,r,c):d.ellipse([p(x-r,y-r),p(x+r,y+r)],fill=c)
def ring(x,y,r,c=gold,n=3):d.ellipse([p(x-r,y-r),p(x+r,y+r)],outline=c,width=n)
def diamond(x,y,r,c=gold):d.polygon([p(x-r*.67,y),p(x,y-r),p(x+r*.67,y),p(x,y+r)],c)
def crest(x,y):
    for radius in [94,101]:ring(x,y,radius,gold,3)
    for i in range(24):
        a=i*pi/12
        dot(x+83*sin(a),y+83*cos(a),3,gold)
    txt(x,y+1,'CR',68)
for l,n in [(1340,6),(1325,2),(1295,3)]:
    d.rounded_rectangle([p(-l,570-l),p(l,l-570)],128,outline=gold,width=n)
for side in [-1,1]:
    for i in range(27):
        y=-572+44*i
        diamond(side*1310,y,9)
    for i in range(53):
        diamond((i-26)*44,side*740,8)
    for y in [-1,1]:
        for i in range(13):
            t=i*pi/24
            line(side*(1148+sin(t)*109),y*(576+cos(t)*109),side*(1148+sin(t)*137),y*(576+cos(t)*137),gold,3)
        diamond(side*1154,587*y,32)
    crest(side*1002,2)
    for j in range(3):
        line(side*(477+j*39),-48+j*18,side*(843-j*30),-48+j*18,gold,7-j*2)
    diamond(867*side,-32,24)
    for i in range(4):
        diamond(side*(504+i*58),46,13 if i%2==0 else 9,gold)
    for i in range(2):
        cx=side*592
        cy=398
        ring(cx,cy,124+10*i,gold,4)
    ring(cx,cy,102,mint,3)
    for i in range(32):
        a=i*2*pi/32
        dot(cx+113*sin(a),cy+113*cos(a),3,gold)
    txt(cx,cy,'21',78,gold)
    txt(cx,566,'W A G E R' if side>0 else 'C H I P S',29,gold,'trebucbd')
    for j in range(2):
        d.rounded_rectangle([p(side*98-92-j*5,-406-j*4),p(side*98+92+j*5,-153+j*4)],15,outline=mint,width=2)
        d.rounded_rectangle([p(side*98-92-j*5,266-j*4),p(side*98+92+j*5,521+j*4)],15,outline=mint,width=2)
    for k in range(2):
        line(side*315,-243+k*9,side*563,-243+k*9,mint,2)
    txt(side*433,-278,'D E A L E R',38,mint,'trebucbd')
    for z in (-433,589):
        line(side*22,z,side*198,z,gold,3)
        diamond(0,z,11)
for y in [0,11]:
    d.arc([p(-1211,-568+y),p(1211,176+y)],44,136,gold,width=4 if y==0 else 2)
txt(2,-29,'BLACKJACK',126,ink)
txt(0,-35,'BLACKJACK',126,pale)
txt(0,83,'P A Y S     3   T O   2',54,gold,'trebucbd')
txt(0,650,'D E A L E R   S T A N D S   O N   A L L   1 7 s',34,pale,'trebucbd')
txt(0,-504,'C A S I N O   R O Y A L E',39,gold)
im.resize((2115,1230),Image.Resampling.LANCZOS).save(Path(__file__).resolve().parents[1]/'art'/'baize.png')
