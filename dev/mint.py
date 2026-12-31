"""Draw the two embossed medallions, betting cloth, and wall mosaic for the Oracle Room."""
from math import sin,cos,pi
from pathlib import Path
from PIL import Image,ImageFont,ImageDraw
import numpy as np
art=Path(__file__).resolve().parents[1]/'art'
rng=np.random.default_rng(88)
def text(x,y,s,size,c,f='georgiab'):
    font=ImageFont.truetype('C:/Windows/Fonts/'+f+'.ttf',size)
    d.text((x,y),s,c,font,anchor='mm')
def pt(a,r,x=256,y=256):return x+r*sin(a),y-r*cos(a)
def ray(x,y,s,c):
    d.polygon([pt(i*pi/8,s if i%4==0 else (.65*s if i%2==0 else .22*s),x,y) for i in range(16)],c)
def circle(x,y,r,c,w):d.ellipse((x-r,y-r,x+r,y+r),outline=c,width=w)
for idx in range(2):
    im=Image.new('L',(512,512),75)
    d=ImageDraw.Draw(im)
    for r,c,w in [(250,195,10),(231,156,3),(194,110,3),(184,220,5),(174,122,1)]:
        circle(256,256,r,c,w)
    for i in range(64):
        a=i*pi/32
        x,y=pt(a,210)
        circle(x,y,6 if i%4 else 12,203,5)
        d.line((pt(a,230),pt(a,246)),145,4)
    for i in range(12):
        a=i*pi/6
        d.polygon([pt(a-.05,124),pt(a,169),pt(a+.06,124)],133)
    for x in (124,388):ray(x,253,25,229)
    if not idx:
        # Laurel-crowned head in profile
        d.polygon([(171,329),(220,289),(215,261),(184,241),(164,198),(183,158),(221,128),(276,121),(314,138),(328,162),(320,178),(329,199),(326,209),(349,238),(329,242),(332,251),(324,257),(332,266),(323,273),(323,290),(283,293),(286,307),(307,330)],189)
        d.polygon([(166,330),(220,289),(227,253),(185,239),(173,201),(193,174),(222,156),(252,161),(278,188),(263,222),(245,219),(241,243),(259,257),(256,272),(239,293),(221,322)],127)
        d.polygon([(255,264),(266,273),(286,289),(275,301),(282,328),(258,328)],145)
        d.polygon([(305,216),(320,209),(318,218),(312,222)],54)
        d.line([(298,207),(310,199),(322,201)],228,6)
        d.line([(307,253),(322,257),(338,257)],120,4)
        d.line([(246,215),(234,218),(243,240),(252,245)],215,6)
        for x,y in [(191,178),(223,156),(243,141),(275,139),(304,151),(207,231),(194,207),(211,188),(242,168),(263,182)]:
            circle(x,y,15,166,12)
        d.line([(168,243),(204,191),(247,157),(289,141)],95,6)
        for i in range(6):
            x,y=(174+i*18,228-i*25+i*i*1.52)
            for s in [-1,1]:
                d.polygon([(x,y),(x+1+8*s,y-17+7*s),(x+6+s*21,y-31+16*s),(x+11+6*s,y-8+10*s)],238)
        text(256,361,'HEADS',36,245)
    else:
        # Heraldic eagle
        for sign in [-1,1]:
            def wing(poly,c):d.polygon([(256+sign*x,y) for x,y in poly],c)
            wing([(0,235),(40,198),(140,151),(98,251),(46,287),(11,270)],162)
            for i in range(6):
                wing([(31,218+10*i),(132-12*i,158+25*i),(106-11*i,193+24*i),(31,231+i*11)],226)
                wing([(28,298),(28+i*4,266),(52+i*5,291)],153)
            wing([(0,258),(47,318),(0,326)],182)
        d.polygon([(229,201),(255,189),(254,177),(240,172),(263,159),(288,169),(299,184),(280,179),(276,202),(292,219),(281,262),(255,305),(222,245)],232)
        d.polygon([(225,221),(287,221),(275,258),(256,280),(237,258)],88)
        ray(256,244,22,242)
        ray(256,124,26,243)
        text(256,361,'TAILS',36,245)
    arr=np.array(im,dtype=float)
    y,x=np.mgrid[-256:256,-256:256]
    dy,dx=np.gradient(arr)
    v=np.clip((arr/245)**.68+.018*(dy+dx)+.095*np.sin(.023*x-.014*y)+rng.normal(0,.022,arr.shape),0,1)
    pic=np.uint8(np.stack([98+157*v,43+186*v,8+155*v*v,255*(np.hypot(x,y)<255)],axis=-1))
    Image.fromarray(pic).save(art/f'mint{idx}.png')
sz=1024
y,x=np.mgrid[-512:512,-512:512]
r=np.hypot(x,y)
v=np.clip(1-.42*(r/512)**2+.07*np.cos(np.arctan2(y,x)*32)+rng.normal(0,.05,r.shape),0,1)
im=Image.fromarray(np.uint8(np.stack([7+15*v,32+74*v,39+61*v,255*(r<512)],axis=-1)))
d=ImageDraw.Draw(im)
g='#ebbc72'
l='#ffedc0'
for radius,w in [(505,6),(488,2),(470,4),(186,5),(176,2),(156,2)]:circle(512,512,radius,g,w)
for i in range(72):
    a=i*pi/36
    ray(*pt(a,449,512,512),11 if i%3==0 else 5,g)
for i in range(32):
    a=i*pi/16
    d.polygon([pt(a-.054,195,512,512),pt(a,235 if i%2 else 252,512,512),pt(a+.054,195,512,512)],'#a28257')
for x,s in [(179,'HEADS'),(845,'TAILS')]:
    circle(x,512,85,g,4)
    circle(x,512,76,g,2)
    ray(x,469,12,g)
    text(x,510,s,30,l)
    text(x,552,'3 : 1',20,g)
text(512,206,'O R A C L E',54,l)
text(512,261,'•    M C M L X V I    •',22,g)
text(512,786,'COIN TOSS',49,l)
text(512,844,'P A Y S   3   T O   1',21,g)
im.save(art/'oracle.png')
