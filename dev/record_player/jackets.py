"""Original artwork for both faces of the three LPs and their jackets."""
from pathlib import Path
from math import pi, cos, sin, tau
from PIL import Image, ImageFont, ImageDraw
DIR=Path(__file__).parent/'maps'
DIR.mkdir(exist_ok=True)
ivory='#ffecc1'
editions=[
 ('After the Last Hand','SOFT JAZZ','1962','#074849','#55bcb0','#fa6949','#071f27'),
 ('Ipanema Terrace','BOSSA NOVA','1964','#b13821','#f58b39','#ffd068','#0b5559'),
 ('The Velvet Strut','UPTEMPO FUNK','1969','#501143','#ed5793','#ff9b2e','#210f2c')]
def line(x,y,t,size,col=ivory,f='arialbd',spacing=0):
    font=ImageFont.truetype('C:/Windows/Fonts/'+f+'.ttf',size)
    length=sum(font.getlength(c) for c in t)+spacing*(len(t)-1)
    x-=length/2
    for c in t:
        draw.text((x,y),c,font=font,anchor='lm',fill=col)
        x+=font.getlength(c)+spacing
def dot(x,y,r,c=None,b=None,w=1):draw.ellipse((x-r,y-r,x+r,y+r),fill=c,outline=b,width=w)
def star(x,y,r,c):
    draw.polygon([(x+cos(i*pi/4)*s,y+sin(i*pi/4)*s*1.25) for i in range(8) for s in [r if i%2==0 else .18*r]],fill=c)
def motif(i,x,y,s):
    if i==0:
        for j in range(12):
            angle=j*pi/6
            X=x+cos(angle)*s*.76;Y=y+sin(angle)*s*.76
            draw.line((x,y,X,Y),fill=green,width=int(s*.04))
            dot(X,Y,s*.055,ivory)
        dot(x,y,s*.58,dark)
        for j in range(4):dot(x,y,(.57-j*.068)*s,None,green,max(1,int(s*.012)))
        dot(x,y,.31*s,coral)
        star(x,y,.193*s,ivory)
        star(x+.52*s,y-.56*s,.134*s,coral)
    elif i==1:
        dot(x,y-.2*s,s*.61,coral)
        for j,c in enumerate([ivory,dark,green,ivory,dark,green,dark]):
            path=[(x+s*q/100,y+s*(-.065+j*.13+.095*sin(q*.045+j*.29))) for q in range(-100+j*5,101-j*5)]
            draw.polygon(path+[(xx,yy+s*.15) for xx,yy in reversed(path)],fill=c)
        for q in [0,1]:
            a=x+s*(.07+q*.29);b=y-s*(.49+q*.08)
            draw.line([(a-.12*s,b-.025*s),(a,b+.04*s),(a+.12*s,b-.06*s)],fill=dark,width=int(.024*s))
    else:
        for j in range(21):
            a=tau*j/21
            pts=[(x+s*r*cos(a+b),y+s*r*sin(a+b)) for r,b in [(.11,0),(.75,.19),(.95,.45),(.76,.4),(.28,.28)]]
            draw.polygon(pts,[coral,green,ivory][j%3])
        dot(x,y,.41*s,dark)
        dot(x,y,.35*s,coral)
        dot(x,y,.28*s,bg)
        star(x,y,.189*s,ivory)
for i,(title,genre,year,bg,green,coral,dark) in enumerate(editions):
    for label in [False,True]:
        img=Image.new('RGB',(1200,1200),bg)
        draw=ImageDraw.Draw(img)
        if label:
            for radius,color,weight in [(592,ivory,14),(562,ivory,3),(104,ivory,4),(81,dark,6)]:
                dot(600,600,radius,None,color,weight)
            motif(i,600,287,203)
            for x,t in [(255,'SIDE  A'),(945,'33 ⅓')]:
                for y in [541,660]:draw.line((x-132,y,x+132,y),ivory,4)
                line(x,600,t,51,ivory,'segoeuib',1)
            line(600,797,title,78 if not i else 85,ivory,'georgiab' if i==2 else 'georgiai')
            line(600,915,genre+'   /   '+year,35,ivory,'arialbd',5)
            line(600,1011,'ROYALE',52,coral,'georgiab',11)
            img.resize((768,768),Image.Resampling.LANCZOS).save(DIR/f'label_{i}.png')
        else:
            draw.rectangle((0,0,1200,125),dark)
            line(248,63,'ROYALE',49,ivory,'georgiab',9)
            line(927,63,'STEREO    /    0'+str(i+1),33,ivory,'arialbd',5)
            draw.rectangle((42,153,1158,1158),outline=ivory,width=3)
            line(600,261,title,[97,106,101][i],ivory,['georgiai','georgiab','trebucbd'][i])
            line(600,372,genre+'    •    '+year,37,ivory,'arialbd',7)
            motif(i,600,771,377)
            for x in [111,1089]:star(x,1054,32,ivory)
            img.resize((1024,1024),Image.Resampling.LANCZOS).save(DIR/f'jacket_{i}.png')
