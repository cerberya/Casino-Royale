"""Build the 48 Chronos series dials and their corresponding Godot catalogue."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from functools import lru_cache
import json, numpy as np
from math import pi, sin, cos
root=Path(__file__).resolve().parents[1]
names="""Laguna|Bel Air|Corsair|Mercury|Sorrento|Fremont|Monaco|Astral
Mirage|Commodore|Nautilus|Alpine|Cannes|Broadway|Long Beach|Polaris
Sahara|Regent|Navigator|Aviator|Portofino|Soho|Daybreak|Luna
Sonora|Vendôme|Clipper|Summit|Florence|Savoy|Grand Prix|Eclipse
Borealis|Sovereign|Odyssey|Da Vinci|Arcadia|Ritz|Union Pacific|Orion
Aurora|Versailles|Poseidon|Galileo|Olympia|Metropolis|Silver Arrow|Andromeda""".replace('\n','|').split('|')
metals=[('Steel','8397a7','edfaff','3e4953'),('Champagne','c88b42','ffe298','533121'),('Rose gold','d68b77','ffceac','57282b'),('Gunmetal','454858','d3d9ea','151525'),('Platinum','b1bbca','ffffff','596576'),('Gold','e6ab44','fff2ad','663912')]
straps=[('Oxblood','641821'),('Pine','10372f'),('Tan','c88543'),('Navy','142840'),('Espresso','482423'),('Ivory','eddbb7'),('Onyx','181621'),('Saddle','995538')]
motifs=['Sunray','Roman enamel','Dive bezel','Pilot dial','Guilloché','Art Deco','Racing dial','Star chart']
palettes=['11556a 351e4d 1a3853 292f32 721c2f 18243f 804424 141c41',
          'b34327 15514c 482144 153834 52547a 2f413b 21222a 351936',
          '673e31 582137 194046 182334 174533 552332 214b5d 36284a',
          '145849 1b3756 0e293d 66503b 7e3957 172c41 841f33 123456',
          '3b3871 19412c 1c3e55 671e29 655435 2d3853 463038 121831',
          '235747 562b35 235369 312648 325164 712e39 243253 241d54']
lights=['e3eee6','f6e4b6','c7ddea','ede1d2','e7c3b0','bcddd7','faf0d9','cddbee']
prices=[800,1700,2300,3200,4050,5500,7100,8900,11000,13800,14900,17500,21000,26000,34000,45000]
y,x=np.mgrid[-512:512,-512:512]
a=np.arctan2(y,x)
r=np.hypot(x,y)
def pt(t,l): return (512+sin(t)*l,512-cos(t)*l)
def ring(l,col,w=2): d.ellipse((512-l,512-l,512+l,512+l),outline=col,width=w)
def stroke(t,l,h,c,w):d.line((pt(t,l),pt(t,h)),fill=c,width=w)
@lru_cache(None)
def font(face,sz):return ImageFont.truetype('C:/Windows/Fonts/'+face+'.ttf',sz)
def text(x,y,s,sz,c,face='georgiab'): d.text((x,y),s,fill=c,font=font(face,sz),anchor='mm')
def star(u,v,rad,c):d.polygon([(u+sin(j*pi/4)*rad*(.23 if j%2 else 1),v+cos(j*pi/4)*rad*(.23 if j%2 else 1)) for j in range(8)],c)
rows=[]
for n,name in enumerate(names):
    series=n//8
    style=n%8
    family=n//16
    metal,case,trim,band=metals[(style+series*2)%6]
    kind=metal+(' links' if n%3 else ' bracelet')
    if family==1:
        strap,band=straps[(style+3*series)%8]
        kind=strap+' leather'
    if family==2: kind=metal+' pocket watch'
    pale=style not in [2,7] and (series+style)%3==1
    base=lights[(style+series)%8] if pale else palettes[series].split()[style]
    ink='#202537' if pale else '#fff4da'
    edge='#863e23' if pale else '#'+trim
    accent=['#eb692f','#df344a','#3bd2c5','#ffba34','#ff7271','#60bdd4'][series]
    cost=prices[n%16]+[0,350,3200][family]+(10000 if n>=42 else 0)
    rows.append([name,kind,motifs[style],cost,case,trim,band,pale])
    lum=1-.14*(r/512)**2+.018*np.sin(6*r)
    if style in (0,2,6):
        lum+=.23*np.cos(2*a-series*.6)+.075*np.cos(a*414)+.08*np.sin(a*100)
    elif style in (1,4): lum+=.067*np.sin(r*.23+np.cos((17+series)*a)*9)
    elif style==5: lum+=.091*np.cos(x*.173)*np.sin(y*.095)
    elif style==3:lum+=.045*np.cos(y*.51)
    rgb=[np.clip(lum*int(base[j:j+2],16),0,255) for j in (0,2,4)]
    im=Image.fromarray(np.uint8(np.stack(rgb+[255*(r<512)],axis=-1)))
    d=ImageDraw.Draw(im)
    if style==7:
        spots=[]
        for j in range(123):
            u,v=pt((j+series)*2.4,47+(j*59)%373)
            if j%17==0:spots.append((u,v))
            star(u,v,13 if j%17==0 else 5,edge)
        d.line(spots,edge,2)
        d.ellipse((463,207,561,305),fill=edge)
        d.ellipse((489+series*5,192,587+series*5,290),fill='#'+base)
    if style==5:
        for j in range(-8,9):
            l=200-13*abs(j)
            d.line((512+j*24,512-l,512+j*24,512+l),edge,3)
        for l in [277,287]:d.regular_polygon((512,512,l),8,rotation=22.5,outline=edge,width=4)
    if style==4:
        for j in range(40):
            u,v=pt(j*pi/20,135)
            d.ellipse((u-134,v-134,u+134,v+134),outline=edge,width=2)
    if style in [0,1,3,4,6]:
        for l in [273,281]:ring(l,edge,2)
    if style==2:
        d.pieslice((8,8,1016,1016),-90,0,fill=accent)
        d.ellipse((86,86,938,938),fill='#'+base)
    for l,w in [(505,9),(489,2),(430,4),(423,2)]:ring(l,edge,w)
    if style==6:
        for j in range(60):
            d.pieslice((26,26,998,998),j*6-90,j*6-84,fill=accent if j%2 else ink)
        d.ellipse((70,70,954,954),fill='#'+base)
        ring(431,edge,4)
        ring(258,edge,3)
    for j in range(60):
        t=j*pi/30
        if style==6:stroke(t,446,477,'#22121a',3)
        elif style in (2,3) and j%5==0:text(*pt(t,461),str(j or 60),34,ink,'trebucbd')
        else:stroke(t,442 if not j%5 else 455,481,ink,9 if j%5==0 else 4)
        if j%5:continue
        h=j//5
        u,v=pt(t,353)
        if style==6 and not h%3:text(u,v,str(h or 12),88,ink,'trebucbd')
        elif style==1:text(u,v,'XII I II III IV V VI VII VIII IX X XI'.split()[h],70,ink,'timesbd')
        elif style==2:
            if not h:d.polygon([(475,108),(549,108),(512,192)],ink)
            elif h%3:d.ellipse((u-21,v-21,u+21,v+21),fill=ink)
            else:stroke(t,316,407,ink,32)
        elif style==3 or (style in (0,5,7) and h%3==0):text(u,v,str(h or 12),79 if style==3 else 91,ink,'trebucbd' if style!=7 else 'georgiab')
        elif style==7:star(u,v,31,edge)
        elif style==4:d.polygon([pt(t,293),pt(t-.055,358),pt(t,411),pt(t+.055,358)],ink)
        else:
            stroke(t,301 if h%3 else 289,408,edge,32 if style==5 or h%3==0 else 18)
            stroke(t,317,395,ink,8)
    if style in [4,5,7]:
        d.rounded_rectangle((337,301,687,383),16,fill='#'+base,outline=edge,width=2)
        d.rounded_rectangle((391,636,633,685),10,fill='#'+base)
    if style not in (4,5,7):star(512,299,31,edge)
    text(512,345 if style in [4,5,7] else 368,name,46 if len(name)<10 else 39,ink,'georgiai')
    text(512,664,['V E G A S','G E N È V E','2 0 0  M','F L I G H T','R O Y A L E','M C M L X V I','S P O R T','É T O I L E'][style],25,ink,'trebucbd')
    if family!=2:
        d.rounded_rectangle((688,459,802,565),8,fill=edge)
        d.rounded_rectangle((696,466,794,557),6,fill='#fff1cc',outline='#17172b',width=3)
    im.resize((512,512),Image.Resampling.LANCZOS).save(root/'art'/f'timepiece{8+n}.png')
(root/'scripts'/'editions.gd').write_text('# Generated by dev/editions.py. Append new IDs to preserve existing saves.\nextends RefCounted\nconst SERIES=[\n'+',\n'.join('    '+json.dumps(row,ensure_ascii=False) for row in rows)+'\n]\n',encoding='utf8')
print('Created',len(rows),'unique Chronos dials.')
