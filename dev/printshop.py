"""Generate original surface art for Casino Royale. Python 3, Pillow, NumPy, Windows fonts."""
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from pathlib import Path
import numpy as np, math, random
from functools import lru_cache
from math import sin,cos,pi
R=Path(__file__).resolve().parents[1]/'art'
random.seed(1966)
rng=np.random.default_rng(1966)
gold='#f5cd84'; cream='#fff4d5'; plum='#2d0d26'
def create(w,h,bg):
 global im,d
 im=Image.new('RGBA',(w,h),bg)
 d=ImageDraw.Draw(im)
@lru_cache(None)
def font(f,n):return ImageFont.truetype('C:/Windows/Fonts/'+f+'.ttf',n)
def txt(x,y,s,n,c=cream,f='georgiab'):
 d.text((x,y),str(s),c,font(f,n),anchor='mm')
def save(name,grain=0):
 img=im
 # Author each material on its own deliberately coarse pixel grid.
 size={'carpet':(64,64),'stone':(32,32),'greek':(128,16),'felt':(96,48),'slot':(672,176),'sign':(832,256),'strip':(384,192),'layout':(1804,670),'baccarat':(1280,736),'blackjack':(320,160),'wheel':(1024,1024)}.get(name)
 if name.startswith('card'):size=(64,90)
 if size:img=img.resize(size,Image.Resampling.LANCZOS)
 if grain:
  a=np.array(img)
  a[:,:,:3]=np.clip(a[:,:,:3].astype(float)+rng.normal(0,grain,(a.shape[0],a.shape[1],1)),0,255)
  img=Image.fromarray(a)
 if img.getextrema()[3][0]==255:img=img.convert('RGB')
 img.save(R/(name+'.png'))
def circle(x,y,r,fill=None,col=None,w=1):d.ellipse((x-r,y-r,x+r,y+r),fill,col,w)
def diamond(x,y,r,c,w=3):
 d.line([(x,y-r),(x+r,y),(x,y+r),(x-r,y),(x,y-r)],c,w)
def polar(x,y,a,r):return (x+r*sin(a),y-r*cos(a))
def crest(x,y,r):
 for s in [-1,1]:
  for i in range(11):
   a=s*(pi-.16-i*.193)
   p=polar(x,y,a,r)
   q=polar(x,y,a-s*.31,r)
   d.line([p,q],gold,max(1,int(r*.018)))
   for side in [.8,1.20]:
    d.polygon([p,polar(x,y,a-s*.3,r*side),polar(x,y,a-s*.13,r*(1+(side-1)*.9))],gold)
 txt(x,y,'CR',int(r*.97),gold,'times')
create(256,256,(0,0,0,0))
circle(128,128,127,'#cf2843')
for i in range(8):d.pieslice((2,2,254,254),i*45,i*45+20,cream)
circle(128,128,101,plum,gold,6)
crest(128,124,70)
save('chip')
create(1664,512,'#0b2a2e')
for r in [9,19,33]:d.rounded_rectangle((r,r,1664-r,512-r),55,None,gold,4 if r!=19 else 9)
for s in [130,1534]:
 d.polygon([polar(s,256,i*pi/8,[98,17,58,17][i%4]) for i in range(16)],'#ffb05a')
txt(832,213,'CASINO ROYALE',141,'#ffe6a9','times')
txt(832,366,'L A S    V E G A S      •      1 9 6 6',53,gold,'trebucbd')
save('sign')
create(512,512,'#74122f')
for x in [0,256,512]:
 for y in [0,256,512]:
  for r,col,w in [(174,'#4b1128',17),(162,'#da7b52',3),(153,'#491028',5),(108,'#bb5740',3),(100,'#df9663',2),(92,'#470d26',7),(76,'#310f26',3)]:
   diamond(x,y,r,col,w)
  for n in range(8):
   a=n*pi/4
   p=[polar(x,y,a+t,r) for r,t in [(10,0),(28,-.26),(57,0),(28,.26)]]
   d.polygon(p,'#a7373d','#e59955',width=2)
   circle(*polar(x,y,a+pi/8,47),5,'#d5834a')
  circle(x,y,14,'#701125','#f1a761',3)
for x in (128,384):
 for y in (128,384):
  for r in (91,76,58):diamond(x,y,r,'#dc754b',3)
  for n in range(8):
   a=n*pi/4+pi/8
   d.line([(x,y),polar(x,y,a,36)],'#be4840',5)
   circle(*polar(x,y,a,36),5,'#e58058')
  circle(x,y,19,'#c24b44','#fcac65',4)
save('carpet',13)
create(512,64,'#4e1920')
for y in (2,8,54,60):d.line((0,y,512,y),gold,3)
for x in range(0,512,64):
 d.line([(x-16,32),(x+20,32),(x+20,21),(x+10,21),(x+10,43),(x+40,43),(x+40,20),(x+48,20),(x+48,32)],gold,5)
save('greek')
create(512,512,cream)
a=np.zeros((512,512))
for i in [4,8,16,32,64,128]:
 a+=np.array(Image.fromarray(rng.uniform(-1,1,(i,i)).astype('f')).resize((512,512),Image.Resampling.BICUBIC))*(4/i)**.74
y,x=np.mgrid[:512,:512]
v=abs(np.sin(.023*x+.013*y+a*2.2))
l=np.clip(215+13*a-32*np.exp(-v*7)-45*np.exp(-v*60),100,255)
im=Image.fromarray(np.uint8(np.stack([l,l*.94,l*.88,np.full_like(l,255)],axis=2)))
save('stone',9)
create(1024,512,'#095949')
save('felt',15)
create(1024,512,'#075445')
for inset in (8,16):
 d.rounded_rectangle((inset,inset,1024-inset,512-inset),56,outline=gold,width=3)
txt(512,190,'B L A C K J A C K',56,gold,'times')
txt(512,248,'P A Y S     3    T O    2',24)
for off in (0,8):
 d.arc((124,10,900,312+off),26,154,fill=gold,width=2)
for x in (161,868):
 for y in [104,393]:crest(x,y,47)
for x in (318,706):
 for r in (56,63):circle(x,402,r,None,gold,2)
save('blackjack',13)
reds={1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36}
def numcolor(i):return '#049063' if not i else '#c3263f' if i in reds else '#191222'
create(1400,620,'#064436')
for col in range(12):
 for row in range(3):
  i=3*col+3-row
  x=108+col*99;y=28+row*112
  d.rectangle((x,y,x+99,y+112),outline=cream,width=3)
  circle(x+49,y+56,42,numcolor(i))
  txt(x+49,y+55,i,57,cream,'trebucbd')
d.polygon([(107,28),(107,364),(18,295),(18,110)],numcolor(0),outline=cream,width=4)
txt(65,196,'0',54)
for i in range(3):
 d.rectangle((1296,28+i*112,1375,140+i*112),outline=cream,width=3)
 txt(1336,82+i*112,'2:1',32)
for i,s in enumerate(['1st 12','2nd 12','3rd 12']):
 x=108+396*i
 d.rectangle((x,364,x+396,469),outline=cream,width=3)
 txt(x+198,416,s,46)
for i,s in enumerate(['1–18','EVEN','RED','BLACK','ODD','19–36']):
 x=108+198*i
 d.rectangle((x,469,x+198,578),numcolor(3) if i==2 else numcolor(2) if i==3 else None,cream,3)
 txt(x+99,522,s,41,cream,'trebucbd')
grid=im
create(2706,1005,'#064436')
im.alpha_composite(grid,(1183,192))
for j in [74,84]:
 d.rounded_rectangle((j,j,2706-j,1005-j),44,outline=gold,width=3)
txt(1922,842,'CASINO ROYALE    •    ROULETTE',42,gold,'times')
for x in [1372,2472]:
 d.line((x-125,842,x+125,842),gold,3)
 diamond(x,842,18,gold,4)
save('layout',3)
order=[0,32,15,19,4,21,2,25,17,34,6,27,13,36,11,30,8,23,10,5,24,16,33,1,20,14,31,9,22,18,29,7,28,12,35,3,26]
create(1536,1536,(0,0,0,0))
for k,i in enumerate(order):
 a=k*360/37
 d.pieslice((4,4,1532,1532),a-90-180/37,a-90+180/37,numcolor(i),gold,4)
 t=Image.new('RGBA',(110,128))
 ImageDraw.Draw(t).text((55,61),str(i),cream,font('trebucbd',62),anchor='mm')
 x,y=polar(768,768,a*pi/180,681)
 im.alpha_composite(t.rotate(-a,resample=Image.Resampling.BICUBIC,expand=True),dest=(int(x)-t.rotate(-a,expand=True).width//2,int(y)-t.rotate(-a,expand=True).height//2))
circle(768,768,599,None,gold,9)
circle(768,768,451,'#501522',gold,9)
save('wheel')
for i in range(53):
 create(256,360,(0,0,0,0))
 d.rounded_rectangle((1,1,254,358),17,cream,'#b99159',3)
 if i==52:
  d.rounded_rectangle((12,12,244,348),12,plum,gold,5)
  for n in range(10,112,9):diamond(128,180,n,gold,2)
  circle(128,180,60,plum,gold,4);crest(128,180,44)
 else:
  c='#bb1031' if 13<=i<39 else '#191521'
  rank='A23456789TJQK'[i%13].replace('T','10')
  suit='♠♥♦♣'[i//13]
  txt(48,51,rank,67,c,'georgiab');txt(46,112,suit,64,c,'seguisym')
  txt(128,187,suit,151,c,'seguisym')
  txt(204,308,rank,61,c,'georgiab')
 save('card%02d'%i)
create(1600,920,'#083d55')
for j in [78,89]:
 d.rounded_rectangle((j,j,1600-j,920-j),48,outline=gold,width=3)
txt(800,167,'B A C C A R A T',58,gold,'times')
for x,side,rate in [(471,'P L A Y E R','1  TO  1'),(1129,'B A N K E R','19  TO  20')]:
 d.rounded_rectangle((x-289,234,x+289,544),25,outline='#7bb3b5',width=3)
 txt(x,606,side,44)
 txt(x,663,rate,27,gold,'trebucbd')
 circle(x,756,49,None,gold,4)
for r in (82,91):circle(800,682,r,None,gold,3)
txt(800,655,'T I E',34)
txt(800,710,'8  TO  1',26,gold,'trebucbd')
crest(800,386,36)
save('baccarat',4)
# Six enamel reel badges and the illuminated Mount Olympus marquee.
navy='#09253c'; ink='#111932'; ochre='#d28118'; honey='#ffc943'
def poly(points,c,edge=ink,n=5):
 d.polygon(points,c,edge,width=n)
def frond(x,y,r,side,c):
 for i in range(10):
  a=side*(2.91-i*.185)
  p=polar(x,y,a,r)
  d.line((p,polar(x,y,a-side*.22,r)),c,3)
  for mult in [.83,1.17]:
   d.polygon([p,polar(x,y,a-side*.248,r*mult),polar(x,y,a-side*.102,r*mult)],c)
for icon in range(6):
 create(240,212,'#fff3d9')
 if icon==0: # Zeus
  for j in range(12):
   a=j*pi/6
   d.line((polar(120,106,a,64),polar(120,106,a,90)),ochre,5)
  circle(120,106,77,navy,ochre,6)
  poly([(126,9),(190,9),(137,82),(179,82),(65,202),(100,120),(57,120)],honey,ink,7)
  d.line([(129,19),(77,109),(113,109)],cream,6)
 elif icon==1: # Apollo's lyre
  for x in [94,112,130,148]:
   d.line((x,66,x,152),ink,5)
  for s in [-1,1]:
   p=[(120+s*x,y) for x,y in [(9,169),(47,161),(72,135),(79,97),(67,63),(83,47),(57,24),(39,48),(48,85),(49,118),(28,135),(9,139)]]
   poly(p,honey)
  d.rounded_rectangle((60,50,180,71),8,ochre,ink,5)
  d.rounded_rectangle((70,134,170,180),18,'#ed7954',ink,6)
  circle(120,156,13,navy)
  d.rectangle((85,177,155,191),honey,ink,4)
 elif icon==2:
  for x in [67,173]:circle(x,86,31,None,ink,12)
  poly([(74,27),(166,27),(151,59),(185,79),(175,126),(137,171),(160,190),(80,190),(103,171),(65,126),(55,79),(89,59)],'#c44729')
  d.rectangle((68,84,172,119),ink)
  for x in [73,103,133]:
   d.line([(x,111),(x,90),(x+20,90),(x+20,104),(x+10,104)],honey,5)
  d.rectangle((66,21,174,38),honey,ink,5)
  d.line((81,132,159,132),ink,6)
 elif icon==3: # Athena
  poly([(41,28),(98,49),(142,49),(199,28),(186,87),(178,150),(148,187),(92,187),(62,150),(54,87)],'#0f7983',ink,7)
  for x in [85,155]:
   circle(x,88,38,honey,ink,6)
   circle(x,88,18,ink)
   circle(x+5,82,6,cream)
   d.line((x-10,186,x+10,186),ochre,11)
  poly([(103,119),(137,119),(120,145)],ochre,ink,4)
  d.line([(95,144),(120,163),(145,144)],cream,5)
 elif icon==4:
  poly([(23,80),(120,16),(217,80)],'#da5941',ink,6)
  circle(120,57,11,honey,ink,3)
  for x in [56,99,142,185]:
   d.rectangle((x-13,82,x+13,168),honey,ink,5)
   d.rectangle((x-17,85,x+17,99),ochre,ink,4)
  for x,w,y in [(120,92,77),(120,89,156),(120,99,173)]: d.rectangle((x-w,y,x+w,y+20),honey,ink,5)
 else: # Poseidon
  circle(120,105,81,'#098698',ink,6)
  for x,y in [(60,35),(120,8),(180,35)]:
   poly([(x,y),(x+24,y+48),(x+9,y+47),(x+9,118),(x-9,118),(x-9,y+47),(x-24,y+48)],honey,ink,4)
  for c,w in [(ink,27),(honey,15)]:
   d.line([(60,100),(60,119),(120,146),(180,119),(180,100)],c,w,joint='curve')
   d.line((120,104,120,188),c,w)
  circle(120,183,14,ochre,ink,5)
 save('symbol'+str(icon))
create(900,236,navy)
for s in [1,-1]:
 x=72 if s<0 else 828
 d.polygon([polar(x,117,k*pi/8,[55,10,29,10][k%4]) for k in range(16)],gold)
for inset in [5,13]:d.rounded_rectangle((inset,inset,899-inset,235-inset),18,None,gold,3)
txt(450,90,'OLYMPUS',110,gold,'times')
txt(450,166,'T H U N D E R    O F    Z E U S',31,cream,'trebucbd')
save('slot')
create(900,236,navy)
for s in [1,-1]:
 frond(450+s*51,57,105,s,gold)
txt(450,99,'×50',78,honey,'georgiab')
txt(450,198,'J A C K P O T',28,cream,'trebucbd')
for x in [177,723]:
 poly([(x+6,35),(x+64,35),(x+19,97),(x+54,97),(x-58,202),(x-20,124),(x-58,124)],honey,ochre,4)
save('olympus')
create(2048,1024,'#100d32')
for y in range(1024):
 f=min(1,y/670)
 d.line((0,y,2048,y),(int(12+198*f**3),int(20+66*f**2),int(59+32*f)))
for _ in range(380):circle(random.randint(0,2048),random.randrange(534),random.choice([1,2]),'#dbbbff')
for layer in range(3):
 x=0
 while x<2048:
  w=random.randrange(44,161);top=random.randrange(290,610)+layer*115
  d.rectangle((x,top,x+w,1024),['#4c1f30','#251730','#100d24'][layer])
  color=random.choice(['#ff7942','#ffcd6e','#54c8bd','#ef5d42'])
  if random.random()<.53:
   d.line([(x+3,top+150),(x+3,top),(x+w-4,top),(x+w-4,top+220)],color,4)
  if random.random()<.32:
   d.line((x+16,top-58,x+16,top),'#462f49',4)
   circle(x+16,top-60,5,'#ff0624')
  for i in range(x+10,x+w-6,12):
   for j in range(top+13,1024,17):
    if random.random()<.48:d.rectangle((i,j,i+6,j+8),random.choice(['#733741','#e09d74',color,'#447884']))
  x+=w+random.randrange(6)
save('strip')
create(128,128,(0,0,0,0))
for r in range(64,0,-1):circle(64,64,r,(255,255,255,int((1-r/64)**2*255)))
save('mist')
for name in ['oak','linen','cloth','steel']:
 w=32
 create(w,w,cream)
 for y in range(w):
  tone=random.randint(-22,20)
  for x in range(w):
   n={'oak':194+tone+random.randint(-10,14),'linen':205+random.randint(-30,30),'cloth':207+random.randint(-36,36),'steel':221+random.randint(-25,25)}[name]
   d.point((x,y),(n,n,n))
 save(name)
