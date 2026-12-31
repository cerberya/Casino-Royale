"""Generate original watch dial textures from polar geometry and type."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
from math import sin, cos, pi
import numpy as np
out=Path(__file__).resolve().parents[1]/'art'
y,x=np.mgrid[-512:512,-512:512]
a=np.arctan2(y,x)
r=np.hypot(x,y)
gold='#f3c37a'
cream='#fff1cc'
navy='#1a2332'
steel='#d7e8ff'
red='#cb3335'
def pt(phi,r):return (512+r*sin(phi),512-r*cos(phi))
def ring(r,color,w=2):d.ellipse((512-r,512-r,512+r,512+r),outline=color,width=w)
def line(t,r1,r2,c,w):d.line([pt(t,r1),pt(t,r2)],c,w)
def txt(x,y,s,sz,c,face='georgiab'):d.text((x,y),s,c,font=ImageFont.truetype('C:/Windows/Fonts/'+face+'.ttf',sz),anchor='mm')
def star(x,y,rad,color):
    d.polygon([(x+sin(i*pi/4)*(rad if i%2==0 else rad*.23), y+cos(i*pi/4)*(rad if i%2==0 else rad*.23)) for i in range(8)],color)
for k,(base,edge,ink,title,sub) in enumerate([
    ('132c57',steel,'#f5fffa','Mariner','D I V E R    /    2 0 0  M'),
    ('731733',gold,cream,'Riviera','S W I S S   •   1 9 6 6'),
    ('f9e7bc','#865528',navy,'Ambassador','M A N U A L'),
    ('69bdb0','#fff6d5','#102b39','Palm Springs','C A S I N O   R O Y A L E'),
    ('1d1924','#dfa26d','#ffead4','Midnight','A U T O M A T I C'),
    ('eed7a3','#975d29','#35201d','Imperial','P A L A C E    N °   7'),
    ('121634',gold,cream,'Celeste','É T O I L E    •    6 6')],1):
    lum=.89+.17*np.cos(2*a-1.1)+.042*np.cos(391*a)+.04*np.sin(251*a)
    if k in (3,6):lum=1.05-.13*(r/512)**2+.02*np.cos(r*.77+np.sin(31*a)*4)
    if k in (2,5,7):lum+=.083*np.cos(.35*r+np.cos(a*24)*7)
    rgb=[np.clip(lum*int(base[j:j+2],16),0,255) for j in (0,2)]
    rgb.append(np.clip(lum*int(base[4:],16),0,255))
    im=Image.fromarray(np.uint8(np.stack(rgb+[255*(r<512)],axis=-1)))
    d=ImageDraw.Draw(im)
    ring(508,edge,9)
    ring(488,edge)
    ring(431,edge,3)
    ring(425,edge)
    if k==1:
        for i in range(60):
            d.pieslice((19,19,1005,1005),i*6-90,i*6-84,fill=red if i<15 else navy)
        d.ellipse((83,83,941,941),fill='#132947')
    if k==7:
        for j in range(132):
            px,py=pt(j*2.4,72+(j*71)%326)
            star(px,py,4+(j%11==0)*10,gold)
        d.ellipse((438,164,586,312),fill=gold)
        d.ellipse((482,160,591,272),fill='#161832')
    if k in (2,5):
        for j in range(60):
            t=j*pi/30
            line(t,275+(j%5)*17,385,edge,3)
        for radius in [260,269,282]:ring(radius,edge)
    if k==6:
        for j in range(72):
            t=j*pi/36
            line(t,120,194+(j%2)*43,edge,2)
        for radius in [247,253,274]:ring(radius,edge)
    for i in range(60):
        t=i*pi/30
        line(t,444 if not i%5 else 461,478,ink,9 if not i%5 else 4)
        if i%5:continue
        n=i//5 or 12
        xx,yy=pt(t,360)
        if k in (3,6):
            label='XII I II III IV V VI VII VIII IX X XI'.split()[i//5]
            txt(xx,yy,label,74,ink,'timesbd')
        elif k==1:
            if not i: d.polygon([(479,114),(545,114),(512,198)],cream)
            elif i%15: d.ellipse((xx-20,yy-20,xx+20,yy+20),fill=cream,outline=steel,width=5)
            else:line(t,316,404,cream,32)
            if i%10==0:txt(*pt(t,456),str(i or 60),35,steel,'trebucbd')
        elif k in (4,7) and not i%15:txt(xx,yy,str(n),99,ink,'trebucbd' if k==4 else 'georgiab')
        elif k==7:star(xx,yy,34,gold)
        else:
            line(t,302 if i%15 else 285,410,edge,26 if i%15 else 37)
            line(t,317,398,ink,9)
    if k!=7:
        star(512,305,42,edge)
        txt(512,377,title,53,ink,'georgiai')
    else:txt(512,382,title,56,ink,'georgiai')
    txt(512,668,sub,23,ink,'trebucbd')
    if k<6:
        d.rounded_rectangle((688,459,802,565),8,fill=edge)
        d.rounded_rectangle((696,466,794,557),6,fill=cream,outline=navy,width=3)
    im.resize((640,640),Image.Resampling.LANCZOS).save(out/f'timepiece{k}.png')
