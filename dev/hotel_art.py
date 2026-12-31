"""Original lounge textiles, neon marquee, and night panorama for the suite."""
from pathlib import Path
from math import cos, sin, pi, tau
from random import Random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

dest = Path(__file__).resolve().parents[1] / "art"
r = Random(1966)
rng = np.random.default_rng(1966)


def save(pic, name):
    pic.save(dest / f"hotel_{name}.png")


def cloth(pic):
    w, h = pic.size
    grain = rng.normal(0, 6, (h, w, 1))
    grain[:, ::2] -= 6
    grain[::2, :] += 6
    return Image.fromarray(np.uint8((np.asarray(pic) + grain).clip(0, 255)))


def star(draw, x, y, size, color, skinny=.5):
    path = []
    for j in range(8):
        v = (.13 if j % 2 else 1) * size
        path.append((x + v * skinny * sin(j*pi/4), y + v * cos(j*pi/4)))
    draw.polygon(path, color)


def fans():
    pic = Image.new("RGB", (128,128), "#10162b")
    d = ImageDraw.Draw(pic)
    for row in range(-1,5):
        for x in range(32*(row%2)-64,193,64):
            y = row*32
            d.pieslice((x-45,y-45,x+45,y+45),225,315,"#0a4344","#c67a47",2)
            d.arc((x-40,y-40,x+40,y+40),225,315,"#ce8a53")
            for j in range(-5,6):
                a = j * .145
                d.line((x,y,x+36*sin(a),y-36*cos(a)),"#258283")
            d.pieslice((x-23,y-23,x+23,y+23),225,315,"#153637","#c08b4c")
            star(d,x,y-14,6,"#e8b978")
    save(cloth(pic),"plume")


def marquee():
    pic = Image.new("RGB",(960,272),"#10152b")
    lights = Image.new("RGB",pic.size)
    d = ImageDraw.Draw(lights)
    teal = "#26e6cf"
    coral = "#ff5b83"
    ivory = "#ffe8af"
    d.rounded_rectangle((9,10,951,262),94,outline="#ee9c50",width=3)
    d.rounded_rectangle((17,18,943,254),87,outline="#d4693e",width=2)
    for s in [-1,1]:
        x = 480 + 330*s
        d.line([(x-49,92),(x+49,92),(x,142),(x-49,92),(x+49,92)],teal,6)
        d.line([(x,142),(x,193)],teal,5)
        d.line([(x-26,193),(x+26,193)],teal,5)
        d.line([(x+8*s,118),(x+43*s,63)],ivory,3)
        d.ellipse((x+31*s-9,70,x+31*s+9,88),coral)
        star(d,x-50*s,163,21,ivory)
        star(d,x+60*s,139,10,teal)
    def txt(x,y,s,size,f,c):
        font = ImageFont.truetype(f"C:/Windows/Fonts/{f}.ttf",size)
        d.text((x,y),s,c,font,anchor="mm")
    txt(480,114,"The Vesper",91,"segoescb",coral)
    txt(480,211,"C O C K T A I L     L O U N G E",23,"trebucbd",ivory)
    glow = lights.filter(ImageFilter.GaussianBlur(6))
    halo = lights.filter(ImageFilter.GaussianBlur(19))
    img = np.asarray(pic,dtype=float)+np.asarray(lights)+.6*np.asarray(glow)+1.65*np.asarray(halo)
    save(Image.fromarray(np.uint8(img.clip(0,255))),"vesper")


def print_art():
    pic = Image.new("RGB",(240,320),"#e9ad72")
    d = ImageDraw.Draw(pic)
    d.ellipse((30,31,187,188),"#cf4e35")
    for j in range(9):
        y = 101+j*9
        d.line((0,y,240,y),"#e9ad72",j//2+1)
    d.polygon([(0,186),(40,147),(150,200),(210,140),(240,165),(240,320),(0,320)],"#862d41")
    d.polygon([(0,193),(40,206),(159,160),(240,197),(240,320),(0,320)],"#094752")
    for j in range(90):
        x = r.randrange(240)
        y = r.randrange(210,320)
        d.line((x,y,x+r.randrange(3,41),y),"#23736c",r.randrange(1,3))
    d.polygon([(0,275),(58,248),(150,286),(240,296),(240,320),(0,320)],"#122939")
    for x,y,size in [(15,260,189),(62,263,111),(222,311,142)]:
        ink = "#13182b"
        d.polygon([(x-size*.045,y),(x+size*.046,y),(x+size*.2,y-size)],ink)
        for j in range(12):
            phi = j*pi/6
            a,b = x+size*.19,y-size
            d.polygon([(a,b),(a+size*.19*cos(phi+.23),b+size*.19*sin(phi+.23)),
                       (a+size*.39*cos(phi),b+size*(.39*sin(phi)+.22)),
                       (a+size*.19*cos(phi-.23),b+size*.19*sin(phi-.23))],ink)
    save(cloth(pic),"print")


def panorama():
    w,h = 3072,1536
    y,x = np.ogrid[:h,:w]
    shade = np.exp(-abs(y-h//2+10)/80)
    moon_r = np.hypot(x-1728,y-670)
    sky = np.array([6,8,28]) + np.array([47,27,78])*shade[:,:,None]
    sky = sky + np.array([187,63,12])*shade[:,:,None]**4
    sky = sky + np.array([76,107,143])*np.exp(-moon_r[:,:,None]/42)
    sky[moon_r<22] = (246,240,207)
    pic = Image.fromarray(np.uint8(sky.clip(0,255)))
    d = ImageDraw.Draw(pic)
    colors=["#ffbd67","#b9dcff","#fda7c2","#ffe3a3","#97e4ff","#ffe8cf"]
    for j in range(5000):
        x=r.randrange(w)
        y=r.randrange(735)
        if (x-1728)**2 + (y-670)**2 < 23**2: continue
        if j%61: d.point((x,y),r.choice(colors))
        else: star(d,x,y,r.choice([2,3,5]),r.choice(colors))
    for level, tone in [(0,"#623352"),(1,"#372042"),(2,"#1b1731")]:
        peaks = []
        for x in range(0,w+5,4):
            y=740+16*level+12*sin(tau*7*x/w)+5*sin(tau*17*x/w)+4*sin(tau*41*x/w)
            peaks.append((x,round(y+r.randint(0,4))))
        d.polygon([(0,h)]+peaks+[(w,h)],tone)
    for i in range(3):
        x=0
        while x<w:
            y=764+i*18
            a,b=r.randint(5,19),r.randint(3,30)+r.choice([0,0,0,0,32])
            d.rectangle((x,y-b,x+a,y),r.choice(["#221733","#110e21","#151531","#131227"]))
            lit=r.choice(colors)
            for p in range(x+1,x+a-1,3):
                for q in range(y-b+2,y,3):
                    if r.random()<.48:
                        d.point((p,q),lit)
            if r.random()<.19:
                d.line((x,y-b,x+a,y-b),r.choice(["#ff337c","#3ce9dc","#ea9c70"]))
            x+=a+r.randint(0,4)
    for j in range(46000):
        x,y=r.randrange(w),r.randint(786,1070)
        c=r.choice(colors+["#be354c","#1d2238","#584049","#271936"]*4)
        d.line((x,y,x+(y-790)//66,y),c)
    save(pic,"night")


def tower():
    pic=Image.new("RGB",(128,256),"#171127")
    d=ImageDraw.Draw(pic)
    for j in range(32):
        d.rectangle((0,j*8,127,j*8+1),"#342a39")
        for i in range(16):
            x,y=i*8,j*8+2
            c=r.choice(["#ffc177","#ffe1ac","#d1cdcc","#ffe6bf","#ffaf65","#aeedff"])
            off=r.random()<.53
            d.rectangle((x+1,y,x+6,y+4),"#28233b" if off else c)
            d.line((x+4,y,x+4,y+4),"#171127" if off else "#644054")
    save(pic,"windows")


if __name__=="__main__":
    fans()
    marquee()
    print_art()
    panorama()
    tower()
