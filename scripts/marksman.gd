extends RefCounted

const PRIZE="user://royale_six.star"
const GOAL=8
var won=false
var targets=[]
var current=-1
var rising=0.
var falling={}
var elapsed=0.
var timer=0.
var shots=0
var hits=0
var state="idle"
var flash=0.
var ring=0.
var impact=Vector2.ZERO
var rng=RandomNumberGenerator.new()

func build(g,r):
	rng.randomize()
	won=!g.playing_test and FileAccess.file_exists(PRIZE)
	g.zone_obstacle(r,Vector2(0,-3),Vector2(7.,5.43))
	g.zone_spot(r,"gallery_game",Vector3(0,1.5,2.09),"Try the shooting range",3.3)
	g.box(r,Vector3(0,.51,2),Vector3(14,1.02,.52),g.wood)
	g.box(r,Vector3(0,1.052,2),Vector3(14,.097,.638),g.gold)
	g.box(r,Vector3(0,1.107,2),Vector3(13.8,.031,.54),g.ebony)
	for i in range(-6,7):
		g.box(r,Vector3(i,.53,2.276),Vector3(.057,.9,.044),g.gold)
	g.label3(r,Vector3(0,.6,2.326),"P L A Y    H E R E",.22,"ffe5b1")
	g.box(r,Vector3(0,2.46,-7.61),Vector3(13.8,4.87,.45),g.ebony)
	g.label3(r,Vector3(0,4.17,-7.33),"T H E    G O L D E N    S I X",.605,"ffd083")
	g.label3(r,Vector3(0,3.49,-7.33),"S H O O T I N G     G A L L E R Y",.244,"79ecd5")
	for s in [-1,1]:
		for j in 4:
			var z=1.-j*2.16
			g.box(r,Vector3(s*6.45,2.54,z),Vector3(.34,5.,.24),g.wood)
			g.box(r,Vector3(s*6.23,2.54,z),Vector3(.06,4.85,.08),g.neon)
		var panel=g.group(r,Vector3(4.23*s,1.805,1.96))
		g.box(panel,Vector3.ZERO,Vector3(2.28,1.53,.151),g.gold)
		g.box(panel,Vector3.BACK*.08,Vector3(2.19,1.44,.047),g.ebony)
		g.label3(panel,Vector3(0,.489,.122),"R A N G E    P R I Z E",.142,"ffd074")
		g.label3(panel,Vector3(0,-.539,.122),"8   H I T S    /    1 2   S H O T S",.125,"9ffadd")
		var trophy=replica(g,panel)
		trophy.scale=Vector3.ONE*4.87
		trophy.position=Vector3(.204,-.122,.23)
		trophy.rotation.z=-.25
	for j in 3:
		g.box(r,Vector3(0,.54+j*.52,-2.35-j*1.94),Vector3(12.21,.18,.29),g.bronze)
		g.box(r,Vector3(0,.54+j*.52,-2.19-j*1.94),Vector3(12.22,.035,.027),g.teal)
	for j in 27:
		g.orb(r,Vector3((j-13)*.434,4.82,-7.32),Vector3.ONE*.061,g.neon)
	g.batch(r)
	for j in 3:
		for i in 5:
			var p=g.group(r,Vector3((i-2)*1.56,.54+j*.52,-2.35-j*1.94))
			g.cyl(p,Vector3.ZERO,.069,.293,g.bronze).rotation.z=PI/2
			for side in [-1,1]: g.cyl(p,Vector3.RIGHT*side*.129,.076,.022,g.gold).rotation.z=PI/2
			g.box(p,Vector3.UP*.36,Vector3(.078,.72,.07),g.gold)
			for k in 5:
				g.cyl(p,Vector3(0,.69,.016*k),.334-k*.066,.029,g.wine if k%2==0 else g.silk,1,32).rotation.x=PI/2
			var light=g.cyl(p,Vector3(0,.69,.099),.072,.029,g.neon)
			light.rotation.x=PI/2
			targets.append(p)
	cancel()

# An ornamental prize, animated only. The same model sits in the display case.
static func replica(g,parent):
	return preload("res://scripts/golden_six.gd").new().build(g,parent)

func view(g):
	g.aim_pos=g.roots.arcade.to_global(Vector3(0,1.63,2.97))
	g.aim_rot=Vector3(.012,0,0)
	g.aim_fov=46.
	cancel()

func cancel():
	state="idle"
	flash=0.
	ring=0.
	current=-1
	falling.clear()
	rising=0.
	for i in targets.size():
		targets[i].rotation.x=0.
		targets[i].visible=i%3==1

func show_target(n):
	if current==n: return
	if current>=0:
		falling[current]=0.
	else:
		for p in targets: p.hide()
	current=n
	if n<0: return
	falling.erase(n)
	rising=.225
	targets[n].rotation.x=-PI*.486
	targets[n].show()

func hinges(dt):
	for i in falling.keys():
		falling[i]+=dt
		var t=minf(1.,falling[i]/.31)
		targets[i].rotation.x=-1.55*(1.-pow(1.-t,3.))+.15*sin(t*PI*3.)*sin(PI*t)
		if t>=1.:
			targets[i].hide()
			falling.erase(i)
	if rising>0. and current>=0:
		rising=maxf(0.,rising-dt)
		var t=1.-rising/.225
		targets[current].rotation.x=-1.53*pow(1.-t,3.)+.195*sin(t*PI*2.5)*sin(t*PI)

func next():
	var n=current
	while n==current: n=rng.randi_range(0,targets.size()-1)
	show_target(n)

func action(_g,id):
	if id!="go" or state=="live": return
	state="live"
	hits=0
	shots=0
	timer=20.
	elapsed=0.
	next()

func tick(g,dt):
	hinges(dt)
	flash=maxf(0.,flash-dt)
	ring=maxf(0.,ring-dt)
	if state!="live" or g.transitioning: return
	elapsed+=dt
	timer=maxf(0.,timer-dt)
	var p=targets[current]
	p.position.x=(current%5-2)*1.56+sin(elapsed*2.57+current)*.74
	if timer<=0: finish(g)

func input(g,e):
	if state!="live" or rising>.046 or flash>0 or !(e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed): return
	var center=targets[current].to_global(Vector3(0,.69,.063))
	var at=g.cam.unproject_position(center)
	var radius=at.distance_to(g.cam.unproject_position(center+Vector3.RIGHT*.334))
	shots+=1
	impact=e.position
	flash=.13
	ring=0.
	g.sfx("tap",-8,.69)
	if e.position.distance_to(at)<=radius:
		hits+=1
		ring=.25
		g.sfx("chip",-13,1.22)
		if shots<12 and hits<GOAL: next()
		else: show_target(-1)
	if shots==12 or hits>=GOAL: finish(g)

func finish(g):
	state="result"
	if hits<GOAL: return
	award(g)

func award(g):
	g.sfx("bell",-13)
	won=true
	if !g.playing_test:
		var file=FileAccess.open(PRIZE,FileAccess.WRITE)
		if file: file.store_8(1)
		else: g.notify("Could not save the prize")

func draw(h):
	h.button(28,24,158,43,"E    Leave","leave")
	if state=="live":
		h.plate(375,25,690,71)
		h.type_at(375,60,690,"Hits    %d / 8          •          %d shots left          •          %.1f s"%[hits,12-shots,timer],24,h.HONEY,h.bold)
		if flash>0 or ring>0: h.draw_arc(impact,25.-flash*61,0,TAU,40,h.MINT if ring else Color("f5634a"),3,true)
		if h.cursor.y>100:
			h.draw_arc(h.cursor,14,0,TAU,36,h.IVORY,1.6,true)
			for i in 4:
				var d=Vector2.from_angle(i*PI/2.)
				h.draw_line(h.cursor+d*6,h.cursor+d*20,h.IVORY,1.6,true)
		return
	h.plate(327,535,786,235)
	var title="The Golden Six" if state=="idle" else ("%d hits    •    "%hits+("Prize won!" if hits>=8 else "Try again"))
	h.type_at(327,582,786,title,35,h.HONEY,h.serif)
	h.type_at(327,625,786,"Click 8 moving targets in 20 seconds. You have 12 shots.",21,h.IVORY)
	h.type_at(327,660,786,"Tab  /  9     •     Golden Six unlocked" if won else "Win a gold and ivory revolver for your pockets.",17,h.MINT,h.bold)
	h.button(549,690,342,54,"Space    Start round","go",true)
