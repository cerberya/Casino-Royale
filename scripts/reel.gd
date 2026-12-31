extends Node2D
# 24 frame-per-second original shorts, framed as a continuous 1966 matinee.
const LENGTH=56.
const STARTS=[0.,18.,26.,46.,LENGTH]
const TITLES=["Grand Prix 1966","Vespers Whiskey","Moon Cheese","Sierra Rye Whiskey"]
const KINDS=["RIVIERA NEWSREEL","INTERMISSION","A PIP THE MOUSE SHORT","INTERMISSION"]
const INK="19172b"
const PAPER="fff1d1"
const HONEY="ffcb56"
const RUBY="e93a32"
var time=0.
var roman=SystemFont.new()
var bold=SystemFont.new()
var pen=SystemFont.new()
var rng=RandomNumberGenerator.new()

func _ready():
	roman.font_names=PackedStringArray(["Georgia","Times New Roman"])
	bold.font_names=PackedStringArray(["Arial Black","Arial"])
	bold.font_weight=900
	pen.font_names=PackedStringArray(["Georgia"])
	pen.font_italic=true
	pen.font_weight=700

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func disc(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c),true,-1,true)

func oval(x,y,w,h,c):
	var points=PackedVector2Array()
	for i in 32:
		var a=TAU*i/32.
		points.append(Vector2(x+w*cos(a),y+h*sin(a)))
	draw_colored_polygon(points,Color(c))

func shape(coords,c):
	var p=PackedVector2Array()
	for j in range(0,coords.size(),2): p.append(Vector2(coords[j],coords[j+1]))
	draw_colored_polygon(p,Color(c))

func line(x,y,u,v,c,w=3.):
	draw_line(Vector2(x,y),Vector2(u,v),Color(c),w,true)

func title(x,y,words,size,c,face=null):
	var f=face if face else bold
	var w=f.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(f,Vector2(x-w*.5,y),words,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))

func sparkle(x,y,r,c):
	shape([x,y-r,x+r*.2,y-r*.19,x+r*.64,y,x+r*.18,y+r*.15,x,y+r,x-r*.17,y+r*.15,x-r*.64,y,x-r*.18,y-r*.19],c)

func checkers(x,y,n,side):
	for i in n:
		for j in 2: box(x+i*side,y+side*j,side,side,INK if (i+j)%2 else PAPER)

func racer(x,y,sz,paint,number,t):
	draw_set_transform(Vector2(x,y),0.,Vector2.ONE*sz)
	oval(3,7,216,9,"24173382")
	box(-197,-40,99,14,"847978")
	for j in 6:
		line(-115+11*j,-46,-145+11*j,-83,INK,7)
		line(-118+11*j,-50,-145+11*j,-83,"c5b69b",3)
	line(-117,-51,-201,-52,INK,10)
	shape([-172,-37,-107,-66,-53,-74,5,-76,68,-55,180,-42,216,-20,198,-12,-141,-12],paint)
	shape([-116,-64,-52,-75,10,-76,190,-36,78,-45],PAPER)
	oval(-10,-70,50,12,INK)
	disc(-23,-86,24,PAPER)
	disc(-23,-86,20,HONEY if number==7 else RUBY)
	box(-32,-96,32,12,INK)
	box(-12,-95,9,5,"99d6d4")
	line(21,-70,6,-93,"8bc8cf",5)
	line(6,-93,42,-72,PAPER,3)
	line(-160,-19,147,-19,INK,7)
	for a in [-135,134]:
		var r=44 if a<0 else 36
		disc(a,-r,r,INK)
		disc(a,-r,r*.66,"3b3941")
		disc(a,-r,r*.5,"ddbb73")
		for j in 5:
			var b=t*27.+TAU*j/5
			disc(a+r*.34*sin(b),-r+r*.34*cos(b),5,INK)
		disc(a,-r,7,PAPER)
	disc(31,-43,25,PAPER)
	title(31,-32,str(number),31,INK)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func prix(t):
	box(0,0,960,540,"68bace")
	disc(746,101,69,"ffde8c")
	for j in 6:
		var x=fposmod(j*236.-t*27.,1330.)-168
		var y=35+38*(j%3)
		oval(x,y,91,7,PAPER)
		oval(x+19,y-9,36,12,PAPER)
	for j in 2:
		for i in 10:
			var x=fposmod(i*174.-t*(32.+j*47.),1740.)-343
			var y=79+59*j+34*sin(i*5.)
			shape([x,264,x+144,y,x+199,y+27,x+290,267],"447993" if !j else "175a6b")
			for k in 5:
				var h=22+17*abs(sin(k*4.+i))
				box(x+110+k*23,243-h,21,h,["ffe4b7","cf795d","fbcc77"][k%3])
				box(x+115+k*23,250-h,4,9,INK)
	box(0,246,960,75,"188ca3")
	for j in 27: box(fposmod(j*71.-t*163.,1050.)-66,249+(j*23)%47,51,3,"99efde")
	for j in 3:
		var x=fposmod(398*j-t*168.,1194.)-81
		shape([x,271,x+62,271,x+51,282,x+11,282],INK)
		shape([x+33,215,x+32,267,x+2,267],PAPER)
		shape([x+37,232,x+37,266,x+56,266],HONEY)
	box(0,305,960,235,"49445a")
	box(0,312,960,7,"ffdad0")
	for j in 14:
		var x=fposmod(j*86.-t*574.,1204.)-100
		box(x,290,10,38,INK)
		box(x,326,87,14,RUBY if j%2 else PAPER)
		box(x,499,87,22,PAPER if j%2 else RUBY)
		box(x,434,57,4,"eecca6")
	line(0,300,960,300,"eacad0",7)
	box(0,520,960,20,"d79655")
	var q=smoothstep(8.,13.,t)
	if t>12.7: checkers(0,363,49,20)
	var finish=clampf(t-14.52,0.,1.7)*707.
	racer(660+74*sin(t*1.57)-306*q+finish*.85,395,.8,"19654d",12,t)
	racer(361+72*sin(t*1.43)+301*q+finish,486,1.2,RUBY,7,t)
	if t<2.35 or t>15.39:
		var mid=480+420*(smoothstep(1.95,2.35,t) if t<3. else 0)
		box(mid-346,87,692,180,INK)
		checkers(mid-346,67,69,10)
		title(mid,129,"R I V I E R A    •    1 9 6 6",25,HONEY)
		title(mid,211,"GRAND PRIX" if t<3. else "No. 7  WINS!",80,PAPER,pen)
		box(mid-346,238,692,7,RUBY)
	else:
		box(32,29,298,53,INK)
		box(32,29,8,53,RUBY)
		title(183,64,"GRAND PRIX   /   "+("LAP  41" if t<8. else "FINAL LAP"),19,PAPER)
		if t>12.7: checkers(798,30,8,16)

func mouse(x,y,s,t,angle=0.):
	draw_set_transform(Vector2(x,y),angle,Vector2.ONE*s)
	for k in 2:
		var foot=26*(1-2*k)+26*sin(t*12.+PI*k)
		line(-6,26,foot,73,INK,11)
		oval(foot+8,74,24,10,INK)
		oval(foot+8,70,21,8,"f67451")
	draw_arc(Vector2(-60,14),39,.67,4.7,34,Color("faafa1"),5,true)
	oval(-5,8,39,47,INK)
	oval(4,12,25,35,PAPER)
	shape([-28,-19,-103,-6+7*sin(18*t),-84,-29,-108,-39,-26,-31],RUBY)
	disc(-40,-76,36,INK)
	disc(-40,-76,25,"f5908e")
	disc(2,-55,53,INK)
	oval(24,-45,58,30,PAPER)
	oval(20,-70,17,27,PAPER)
	oval(28,-70+4*sin(t*3),7,15,INK)
	oval(77,-56,13,11,INK)
	draw_arc(Vector2(28,-44),21,.27,2.17,18,Color(INK),4,true)
	box(-35,-19,69,13,RUBY)
	line(-23,2,17,22,INK,13)
	line(17,22,51,5+sin(t*10.)*9,INK,11)
	disc(54,5+sin(t*10.)*9,14,PAPER)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

func cartoon(t):
	box(0,0,960,540,"1e2349")
	for i in 80:
		var x=fposmod(i*337.-t*42.-smoothstep(6.,11.,t)*1280.,1010.)-25
		var y=18+(i*79+i*i*11)%481
		if i%7==0: sparkle(x,y,9+4*sin(i+t*4),PAPER)
		else: disc(x,y,1.6,"adeade")
	var launch=smoothstep(5.,9.,t)
	var land=smoothstep(10.,14.,t)
	var moon=Vector2(766.-106*land,142.+123*land)
	var rad=83.+61.*land
	disc(moon.x-6,moon.y+6,rad,"db7242")
	disc(moon.x,moon.y,rad,HONEY)
	for j in 8:
		var u=moon+Vector2.from_angle(j*2.4)*rad*(.44+.28*sin(j*4.))
		disc(u.x,u.y,rad*(.072+.046*(j%3)),"e99144")
		disc(u.x-3,u.y-4,rad*.043,"b96040")
	if t>14.1:
		for j in 3:
			var r=37*smoothstep(14.+j*.44,14.3+j*.44,t)
			disc(536+19*(j%2),227+j*42,r,"1e2349")
		for j in 13:
			var v=fmod(t*1.75+j*.31,1.)
			disc(548.-j*4+17*sin(j),263+110*v,6*(1.-v),HONEY)
	oval(300-1180*launch,631,829,231,"4081a3")
	oval(263-1180*launch,655,744,236,"22415c")
	for j in 10:
		oval(124*j-89-1200*launch,430+8*(j%4),32,9,"599db0")
	if t<2.68:
		title(423,111,"R O Y A L E    C A R T O O N S",19,"95eddb")
		title(421,229,"Moon Cheese",88,HONEY,pen)
		title(422,280,"A   P I P   T H E   M O U S E   S H O R T",18,PAPER)
		mouse(429,405,.87,t)
		return
	var x=74+291*smoothstep(2.62,5.2,t)+146*launch-67*land
	var y=341-171*launch+107*land+11*sin(t*8.)
	if t>14.: x+=26*sin(8*t)
	if t>=5. and t<13.6:
		for j in 3: oval(x-103-j*46,y+61,78-j*13,24-j*5,[RUBY,HONEY,PAPER][j])
		oval(x-11,y+61,113,32,PAPER)
		shape([x+52,y+33,x+126,y+62,x+52,y+89],RUBY)
		disc(x+10,y+61,18,INK)
		disc(x+10,y+61,12,"66dccc")
	mouse(x,y,1.14,t,-.23*sin(PI*launch)+.17*sin(PI*land))
	if t>16.4:
		title(477,473,"That’s a gouda moon!",49,PAPER,pen)
		for j in 5: sparkle(375+66*j,105+32*sin(t*5.+j),15,HONEY)

func ad(t,western):
	var ink="182e31" if western else "351629"
	var color="cf6231" if western else "b32f34"
	box(0,0,960,540,ink)
	if western:
		disc(729,176,132,"ffbd58")
		for j in 3:
			for k in 6:
				var x=k*245-260-t*6*j
				var y=211+j*57+61*sin(k*4+j)
				shape([x,541,x+173,y,x+262,y+61,x+399,541],["b85430","633233","12272d"][j])
	else:
		for i in 48:
			var a=TAU*i/48.+t*.073
			line(743+cos(a)*98,259+sin(a)*98,743+cos(a)*357,259+sin(a)*357,"592236",8)
		draw_arc(Vector2(743,259),212,0.,TAU,129,Color("bc7140"),3,true)
	for inset in [16,23]: draw_rect(Rect2(inset,inset,960-2*inset,540-2*inset),Color("ebbf72"),false,2)
	var shift=104*(1.-smoothstep(0.,1.24,t))
	draw_set_transform(Vector2(726+shift,265),0.,Vector2.ONE*.97)
	oval(-7,199,182,23,"140e1c")
	shape([-100,188,-100,-18,-83,-53,-37,-78,-32,-174,32,-174,37,-78,83,-53,100,-18,100,188,80,201,-80,201],"f1ba63")
	shape([-93,182,-93,-17,-77,-48,-31,-74,-26,-170,26,-170,31,-74,77,-48,93,-17,93,182,74,194,-74,194],"582118")
	box(-85,-19,169,184,"a74015")
	box(-81,81,165,92,"d86d1a")
	box(-88,3,176,134,PAPER)
	box(-82,9,164,122,ink)
	box(-77,15,154,110,"fff1ce" if western else "641e2a")
	box(-36,-189,72,37,color)
	for j in range(-4,5): box(j*7,-188,2,36,"ffbc567a")
	box(-32,-152,64,21,HONEY)
	disc(0,19,28,color)
	sparkle(0,19,21,HONEY)
	title(0,77,"SIERRA" if western else "VESPERS",28,ink if western else PAPER,pen)
	title(0,103,"W H I S K E Y",13,ink if western else PAPER)
	line(-73,-32,-34,-57,"ffd289",7)
	box(-91,-2,6,165,"ffd289")
	line(81,147,81,178,HONEY,6)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	var u=smoothstep(1.,3.6,t)
	var glass=Vector2(577.-68*u,458)
	draw_set_transform(glass,0,Vector2.ONE)
	shape([-64,-115,64,-115,54,4,-54,4],"ffe5ad70")
	box(-49,-72*u,98,72*u,"ea9229")
	for j in 3:
		var y=-18-j*17*u
		var x=-35+j*27
		shape([x,y-31,x+29,y-24,x+23,y+6,x-7,y],"ffebc7bf")
	line(-63,-116,-52,4,PAPER,5)
	line(63,-116,52,4,PAPER,5)
	line(-53,3,53,3,PAPER,9)
	line(-64,-116,64,-116,PAPER,3)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	title(304,123,"F R O M    T H E    H I G H    W E S T" if western else "T H E    H O U S E    O F",18,HONEY)
	title(305,225,"Sierra" if western else "Vespers",97,PAPER,pen)
	title(305,272,"R Y E     W H I S K E Y" if western else "B L E N D E D    W H I S K E Y",21,HONEY)
	line(111,307,473,307,HONEY,2)
	if t>1.6:
		title(275,379,"A long way home." if western else "After the curtain.",33,PAPER,pen)
		title(275,422,"A little closer." if western else "Before the dawn.",33,PAPER,pen)
	sparkle(738+shift,113,13+9*sin(t*5),PAPER)
	sparkle(glass.x-56,341,10+6*sin(t*4),PAPER)

func segment():
	return clampi(STARTS.bsearch(time,false)-1,0,TITLES.size()-1)

func _draw():
	var i=segment()
	var t=time-STARTS[i]
	var edge=minf(t,STARTS[i+1]-time)
	match i:
		0: prix(t)
		2: cartoon(t)
		_: ad(t,i==3)
	rng.seed=int(time*24.)
	for j in 66: disc(rng.randf()*960,rng.randf()*540,rng.randf_range(.4,1.55),"ffefbb54")
	if rng.randf()<.15: box(rng.randf()*960,0,1,540,"ffffff45")
	draw_rect(Rect2(0,0,960,540),Color(.023,.015,.043,1.-.977*smoothstep(0.,.39,edge)))
