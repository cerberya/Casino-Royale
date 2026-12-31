"""Render original stone inlays and the zodiac fresco. Re-run using Pillow + NumPy."""
from math import pi, sin, cos
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np
rng=np.random.default_rng(66)
art=Path(__file__).resolve().parents[1]/'art'
size=2048
M=size/2
black='#2d2028'; obsidian='#1c1620'; wine='#693e3d'; rose='#a76c4d'
cream='#f6e4c5'; darkgold='#9c6432'; gold='#ebba71'; white='#fff5d8'
blue='#2a3b50'; green='#325058'
def polar(a,r,x=M,y=M):
    return (x+r*sin(a),y-r*cos(a))
def circle(r,fill,x=M,y=M):
    d.ellipse((x-r,y-r,x+r,y+r),fill)
def star(x,y,r,n=8,offset=0,first=gold,second=cream):
    for i in range(n):
        a=offset+2*pi*i/n
        p=polar(a,r*(.69 if i%2 else 1),x,y)
        for s in (-1,1):
            q=polar(a+s*pi/n,.33*r,x,y)
            d.polygon([(x,y),p,q],first if s==-1 else second)
def wreath(cx,cy,r,h,n,fg=gold,bg=cream):
    for i in range(n):
        t=2*i*pi/n
        for s in (-1,1):
            leaf=[]
            for j in range(16):
                a=2*pi*j/16.
                b=t+(1.3*cos(a)+.3)*pi/n
                leaf.append(polar(b,r+s*(cos(a)*.4+.49+sin(a)*.31)*h,cx,cy))
            d.polygon(leaf,fg if s==1 else bg)
def surface(im,name,res):
    # Banded calcite, coarse stone grain and hairline mineral veins.
    a=np.asarray(im.resize((res,res),Image.Resampling.LANCZOS)).astype('f')
    y,x=np.mgrid[:res,:res]/res
    def noise(n):
        coarse=Image.fromarray(rng.standard_normal((n,n),dtype=np.float32))
        return np.asarray(coarse.resize((res,res),Image.Resampling.BICUBIC))
    band=(8*noise(11)+4*noise(27)+2*noise(55)+noise(100)+.46*noise(190)+.24*noise(450))
    vein=np.cos(.28*band+x*46-y*93)
    v=(1+.032*noise(340)+.006*band-.17*np.maximum(0,vein)**43)
    a=np.clip(a*v[:,:,None],0,255).astype('uint8')
    Image.fromarray(a).save(art/('foyer_'+name+'.png'))
im=Image.new('RGB',(size,size),cream)
d=ImageDraw.Draw(im)
# Outer diamond tiles and black lozenges.
for i in range(-8,9):
    for j in range(-8,9):
        x=M+136*i
        y=M+136*j
        if (i+j)%2:continue
        for r,c in [(136,rose),(133,white),(116,gold),(112,cream),(104,'#e5c6a2'),(96,cream)]:
            d.polygon([(x+r,y),(x,y+r),(x-r,y),(x,y-r)],c)
        for r,c in [(35,black),(29,gold),(26,green)]:
            d.polygon([(x+r,y),(x,y+r),(x-r,y),(x,y-r)],c)
        star(x,y,18,8)
for r,c in [(877,black),(861,cream),(858,gold),(852,black),(829,white),(822,rose),(817,black),
            (805,cream),(795,rose),(791,black),(750,cream),(739,darkgold),(735,cream),
            (731,black),(726,cream),(686,rose),(677,gold),(673,black),(668,cream)]:
    circle(r,c)
wreath(M,M,769,20,80)
for i in range(104):
    t=2*pi*i/104
    for a,b in ((676,690),(720,747),(803,855)):
        d.line([polar(t,a),polar(t,b)],black,2)
    for r,w,col in [(709,12,gold),(708,7,black)]:
        circle(w,col,*polar(t,r))
for i in range(16):
    t=2*pi*i/16
    x,y=polar(t,573)
    for r,c in [(102,black),(94,rose),(91,white),(85,black),(82,green if i%2 else wine),
                (78,black),(63,gold),(62,cream),(52,rose),(49,white)]:
        circle(r,c,x,y)
    wreath(x,y,71,7.3,30,cream,gold)
    star(x,y,53,16,t,black,rose)
    star(x,y,28,8,t+pi/8,darkgold,gold)
    for s in (-1,1):
        a=t+pi/16
        d.polygon([polar(a,467),polar(a+s*.056,558),polar(a,652)],rose if s>0 else black)
for r,c in [(493,black),(482,cream),(479,darkgold),(475,cream),(469,black),(453,white),(445,black),
            (438,rose),(434,black),(415,gold),(413,cream),(385,black),(380,white),(375,wine),(331,black),
            (325,gold),(320,cream),(317,black),(305,white),(301,gold),(298,black),(294,cream)]:
    circle(r,c)
wreath(M,M,353,21,56)
for i in range(48):
    a=i*2*pi/48
    d.polygon([polar(a,386),polar(a+.05,399),polar(a,412),polar(a-.05,399)],wine)
    for s in (-1,1):
        d.polygon([polar(a,295),polar(a+s*.0654,291),polar(a,150)],rose if s<0 else black)
        d.line([polar(a,445),polar(a,471)],gold,2)
for r,c in [(182,black),(170,white),(164,darkgold),(161,black),(148,green)]:
    circle(r,c)
star(M,M,154,24,pi/12,cream,gold)
surface(im,'floor',1536)

# Painted sky with gold sun, twelve zodiac cameos and paired acanthus leaves.
im=Image.new('RGB',(size,size),black)
d=ImageDraw.Draw(im)
for r,c in [(1020,rose),(1000,cream),(985,darkgold),(963,blue),(942,gold),(937,black),(908,gold),
            (903,darkgold),(894,wine),(889,blue),(562,wine),(556,darkgold),(551,gold),(545,black),
            (515,cream),(503,darkgold),(495,cream),(484,wine),(474,darkgold)]:
    circle(r,c)
wreath(M,M,924,14,96)
wreath(M,M,530,14,64)
for i in range(1300):
    t=rng.uniform(0,2*pi)
    r=rng.uniform(560,893)
    star(*polar(t,r),rng.uniform(1,9),4)
for i in range(12):
    t=i*2*pi/12
    for s in (-1,1):
        d.polygon([polar(t+pi/12,555),polar(t+pi/12+s*.05,733),polar(t+pi/12,892)],
                  gold if s<0 else rose)
        for h in (-1,1):
            # Spiral of gilt leaves flanking the medallion.
            x,y=polar(t+s*.178,728+h*94)
            for j in range(19):
                dt=j*pi*2/18
                px,py=polar(t+s*dt,6+j*2.9,x,y)
                verts=[polar(t+s*(dt+v),w,px,py) for v,w in [(1.,0),(1.01,22),(1.57,31),(1.92,20)]]
                d.polygon(verts,rose if j%2 else gold)
    x,y=polar(t,727)
    colors=(wine,green,'#1f2c5d','#7c4c2a')
    for r,c in [(145,wine),(139,gold),(131,darkgold),(120,black),(115,gold),(112,colors[i%4])]:
        circle(r,c,x,y)
    wreath(x,y,126,10,34,white,gold)
    f=ImageFont.truetype('C:/Windows/Fonts/seguisym.ttf',167)
    tile=Image.new('RGBA',(228,228))
    td=ImageDraw.Draw(tile)
    for off,c in [(4,black),(0,gold),(-2,cream)]:
        td.text((114+off,114+off),chr(0x2648+i),fill=c,font=f,anchor='mm')
    # The underside of a plane reverses one axis.
    tile=tile.transpose(Image.Transpose.FLIP_TOP_BOTTOM).rotate(-i*30)
    im.paste(tile,(round(x-114),round(y-114)),tile)
    star(*polar(t+pi/12,728),39,8,t,white,darkgold)
star(M,M,487,48,pi/12,white,gold)
surface(im,'fresco',1024)

