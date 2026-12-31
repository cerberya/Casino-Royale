"""Casino Royale wristwatch dial. Original artwork in local polar coordinates."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
from math import sin,cos,pi
import numpy as np
N=1024
y,x=np.mgrid[-512:512,-512:512]
a=np.arctan2(y,x)
r=np.hypot(x,y)
light=(.54+.26*np.cos(2*a-1.1)+.05*np.cos(257*a)+.055*np.sin(631*a))*(1-.39*(r/512)**2)
rgba=np.stack([7+light*5,17+light*68,23+light*60,255*(r<512)],axis=-1)
im=Image.fromarray(np.uint8(rgba))
d=ImageDraw.Draw(im)
gold='#efc276'
white='#fff1c9'
ink='#0c2026'
def pt(phi,r):return (512+r*sin(phi),512-r*cos(phi))
def circle(r,color,width): d.ellipse((512-r,512-r,512+r,512+r),outline=color,width=width)
def txt(x,y,s,sz,face,c): d.text((x,y),s,c,font=ImageFont.truetype('C:/Windows/Fonts/'+face+'.ttf',sz),anchor='mm')
for radius,w in [(505,10),(492,3),(438,3),(426,1)]:circle(radius,gold,w)
for i in range(60):
 theta=i*pi/30
 if i%5:
  d.line([pt(theta,453),pt(theta,479)],white,4)
 else:
  d.line([pt(theta,448),pt(theta,481)],gold,19)
  d.line([pt(theta,458),pt(theta,475)],white,9)
  label=str(i//5 or 12)
  bx,by=pt(theta,363)
  txt(bx,by,label,96,'georgiab',white)
for i in range(8):
 d.polygon([pt(i*pi/4,294),pt(i*pi/4+.035,263),pt(i*pi/4-.035,263)],gold)
txt(512,298,'CR',68,'timesbd',gold)
txt(512,374,'C A S I N O   R O Y A L E',30,'trebucbd',white)
txt(512,698,'Automatic',44,'georgiai',white)
txt(512,752,'2 1   J E W E L S',23,'trebucbd',gold)
d.rounded_rectangle((689,460,801,564),9,fill=gold)
d.rounded_rectangle((694,465,796,559),6,fill=ink)
d.rounded_rectangle((698,469,792,555),4,fill=white)
im.resize((768,768),Image.Resampling.LANCZOS).save(Path(__file__).resolve().parents[1]/'art'/'royale_dial.png')

