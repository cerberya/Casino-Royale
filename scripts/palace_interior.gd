extends RefCounted
# Convex wall bays, stepped circular cornice, fresco and pipe-organ crown.
var brass
var alabaster
var plaster
var glow
var lining
var doors=[]
var travel=0.
var open=false
var remote_until=0.
var fixtures=[]
var level=1.
var fresco
const DOOR_Z=8.1
const INSIDE_Z=5.54
const SETTINGS=["Auto","100%","75%","50%","25%","Off"]
const LEVELS=[1.,1.,.75,.5,.25,0.]
var setting=0
var knob
var readout
const RADIUS=10.55

func build(g,r,hall,plan):
	brass=g.mat("e4a553",.55,.28,.31).duplicate()
	alabaster=g.mat("ffdeb3",.08,.57,.32).duplicate()
	plaster=g.mat("bc7949",.12,.62,.23).duplicate()
	glow=g.mat("ffc66e",.09,.29,1.74).duplicate()
	lining=g.mat("310e20",.06,.84,.045)
	vestibule(g,r,hall,plan)
	g.box(hall,Vector3(0,6.2,-8.21),Vector3(22,12.4,.4),plaster)
	g.box(hall,Vector3(0,9.84,8.14),Vector3(22,4.94,.25),lining)
	g.box(hall,Vector3(0,7.57,11.3),Vector3(22,.22,6.8),lining)
	g.box(hall,Vector3(0,12.38,0),Vector3(22,.27,17),plaster)
	fresco=g.tex("foyer_fresco",1,1,.69).duplicate()
	fresco.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	g.sheet(hall,Vector3.UP*12.23,16.05,16.05,fresco).rotation.x=PI
	for ring in [[8.,11.95,.24,brass],[7.78,11.92,.078,glow],[7.56,12.,.11,alabaster],[7.35,12.08,.06,brass],[4.3,12.,.12,brass],[4.09,12.03,.068,glow],[3.94,12.03,.075,brass]]:
		g.hoop(hall,Vector3.UP*ring[1],ring[0],ring[2],ring[3])
	for i in 64:
		var a=i*TAU/64.
		var leaf=g.group(hall,Vector3(7.12*sin(a),12.12,7.12*cos(a)))
		leaf.rotation.y=a
		g.orb(leaf,Vector3.ZERO,Vector3(.09,.082,.25),brass)
		if i%2==0: g.orb(leaf,Vector3(0,-.041,-.32),Vector3.ONE*.071,glow)
	for s in [-1,1]:
		# Gilded spandrels above the booth continue the stage detailing.
		for j in 5:
			var x=s*(.91+1.82*j)
			g.box(hall,Vector3(x,9.78,7.97),Vector3(1.69,3.98,.16),brass)
			g.box(hall,Vector3(x,9.78,7.83),Vector3(1.56,3.84,.16),plaster)
			for m in range(-3,4):
				g.box(hall,Vector3(x+m*.18,9.78,7.71),Vector3(.062,3.57-.49*abs(m),.052),brass)
			g.hoop(hall,Vector3(x,9.78,7.62),.46,.05,glow).rotation.x=PI/2
			g.cyl(hall,Vector3(x,9.78,7.61),.437,.07,lining).rotation.x=PI/2
			g.box(hall,Vector3(x,9.78,7.54),Vector3(.385,.385,.052),brass).rotation.z=PI/4
		g.bulb(hall,Vector3(s*3.21,6.3,6.19),"ffbb84",1.27,5.2)
		# Arc terminates just outside the stairs and behind the false stage wall.
		for i in 7:
			var angle=-.94+(i+.5)*.21
			var bay=g.group(hall,Vector3(s*cos(angle)*RADIUS,0,sin(angle)*RADIUS),"Gilded box")
			bay.rotation.y=-s*(PI/2.+angle)
			if i>=5:
				bay.position=Vector3(s*10.82,0,2.22+(i-5)*2.24)
				bay.rotation.y=-s*PI/2
			wall_bay(g,bay,i)
		g.box(hall,Vector3(s*9.84,9.69,6.59),Vector3(.29,5.1,3.76),plaster)
		g.box(hall,Vector3(s*9.85,9.01,5.61),Vector3(2.14,2.93,.19),lining)
		for j in 15:
			g.cyl(hall,Vector3(s*(5.54+.16*j),4.37,-7.67+.089*sin(j*2.)),.16,8.74,g.mat("921832" if j%2 else "650e21",.04,.86,.13),1,12)
		for x in [5.5,5.65]:
			g.cyl(hall,Vector3(x*s,3.61,-7.39),.056,7.22,brass)
		g.bulb(hall,Vector3(s*4.76,7.74,-6.4),"ffb55c",1.65,5.4)
	for y in [6.91,7.12,10.92,11.26,11.49]:
		g.box(hall,Vector3(0,y,-7.65),Vector3(13.5,.124,.44),brass if y!=11.26 else glow)
	for bank in range(-2,3):
		var x=bank*1.59
		var crest=10.49-.53*abs(bank)
		g.box(hall,Vector3(x,(crest+7.)*.5,-7.72),Vector3(1.61,crest-7.,.39),lining)
		for side in [-1,1]:
			var cx=x+.77*side
			g.cyl(hall,Vector3(cx,(crest+7.)*.5,-7.37),.094,crest-7.,brass)
			g.orb(hall,Vector3(cx,crest,-7.37),Vector3(.155,.19,.155),brass)
		for j in range(-4,5):
			var high=crest-abs(j)*.169
			var px=x+j*.145
			g.cyl(hall,Vector3(px,(high+7.1)*.5,-7.36),.059,high-7.1,alabaster if j%2 else brass,1,12)
			g.box(hall,Vector3(px,7.54,-7.303),Vector3(.087,.138,.023),g.ebony)
			g.cyl(hall,Vector3(px,high,-7.36),.084,.072,brass)
	g.bulb(hall,Vector3(0,9.,-5.46),"ffcc91",2.8,6.)

func console(g,r,hall,wash):
	# Keep the screen reflection, aisle markers and booth work lights independent.
	for lamp in hall.find_children("*","OmniLight3D",true,false):
		if lamp not in wash and r.to_local(lamp.global_position).z<7.9:
			fixtures.append([lamp,lamp.light_energy])
	var base=g.group(r,Vector3(2.851,5.03,9.184),"House lights")
	base.rotation.x=-.22
	var rim=g.mat("c69248",.75,.25,.16)
	var enamel=g.mat("15423e",.42,.31,.09)
	var index_light=g.mat("ffce76",.1,.24,1.22)
	g.box(base,Vector3.ZERO,Vector3(1.23,.686,.288),g.wood)
	g.box(base,Vector3(0,0,.142),Vector3(1.24,.691,.048),rim)
	g.box(base,Vector3(0,0,.172),Vector3(1.19,.64,.033),enamel)
	for x in [-.552,.552]:
		for y in [-.277,.277]:
			g.cyl(base,Vector3(x,y,.194),.022,.018,rim).rotation.x=PI/2
			g.box(base,Vector3(x,y,.204),Vector3(.028,.006,.004),g.ebony).rotation.z=PI/4
	var dial=g.group(base,Vector3(-.248,0,.19))
	g.cyl(dial,Vector3.ZERO,.282,.024,rim,1.,48).rotation.x=PI/2
	g.cyl(dial,Vector3.BACK*.015,.267,.015,g.ebony,1.,48).rotation.x=PI/2
	for i in 26:
		var mark=g.group(dial,Vector3.BACK*.025)
		mark.rotation.z=deg_to_rad(135.-i*10.8)
		var major=i%5==0
		g.box(mark,Vector3.UP*.179,Vector3(.009,.034 if major else .014,.009),index_light if major else rim)
		if major:
			var pt=mark.basis*Vector3.UP*.23
			g.label3(dial,pt+Vector3.BACK*.03,["A","100","75","50","25","0"][floori(i/5.)],.034 if i==5 else .046,"ffe9b1",0,false)
	g.label3(base,Vector3(.275,.179,.195),"HOUSE LIGHTS",.065,"ffdfa4",0,false)
	g.box(base,Vector3(.275,.009,.2),Vector3(.486,.19,.034),rim)
	g.box(base,Vector3(.275,.009,.22),Vector3(.45,.159,.014),g.ebony)
	readout=g.label3(base,Vector3(.275,.012,.235),"AUTO",.111,"ffcd71",0,false)
	g.label3(base,Vector3(.275,-.159,.195),"D I M M E R",.064,"fff4d5")
	g.batch(base)
	knob=g.group(dial,Vector3.BACK*.04,"Dimmer dial")
	knob.rotation.z=deg_to_rad(135.)
	g.cyl(knob,Vector3.BACK*.041,.134,.103,rim,1.,48).rotation.x=PI/2
	g.cyl(knob,Vector3.BACK*.096,.118,.024,enamel,1.,48).rotation.x=PI/2
	for i in 36:
		var a=i*TAU/36.
		g.cyl(knob,Vector3(.133*sin(a),.133*cos(a),.05),.007,.082,rim,1.,8).rotation.x=PI/2
	g.box(knob,Vector3(0,.083,.115),Vector3(.021,.101,.012),index_light)
	g.cyl(knob,Vector3.BACK*.112,.04,.027,rim).rotation.x=PI/2
	g.batch(knob)
	g.zone_spot(r,"dimmer",Vector3(2.85,5.03,9.47),"Turn dimmer",2.27)

func set_dimmer(value):
	if !(value is int) or value<0 or value>=SETTINGS.size(): return
	setting=value
	readout.text=SETTINGS[value].to_upper()

func turn(g):
	if !g.cinema.screening.master(g):
		g.notify("The Party host controls the house lights.")
		return
	set_dimmer((setting+1)%SETTINGS.size())
	if g.party.server: g.party.broadcast("table",["dimmer",setting])
	g.sfx("tap",-6,.87)
	g.notify("House lights   •   "+SETTINGS[setting])

func wall_bay(g,bay,i):
	g.box(bay,Vector3(0,6.13,0),Vector3(2.32,12.31,.28),alabaster)
	g.box(bay,Vector3(0,1.01,.16),Vector3(2.26,2.08,.12),lining)
	g.box(bay,Vector3(0,5.22,.15),Vector3(1.76,5.87,.12),plaster)
	g.box(bay,Vector3(0,5.22,.21),Vector3(1.62,5.72,.09),alabaster if i%2 else lining)
	for x in [-.99,.99]:
		g.cyl(bay,Vector3(x,5.84,.235),.088,10.4,brass,1,12)
		for y in [2.07,8.27,10.65]:
			g.cyl(bay,Vector3(x,y,.235),.133,.214,brass)
	for y in [.3,1.97,2.16,8.21,8.39,10.48,10.79,11.09,11.67]:
		g.box(bay,Vector3(0,y,.24),Vector3(2.33,.099,.17),glow if y in [2.16,10.79] else brass)
	for y in [4.98,9.43]:
		g.hoop(bay,Vector3(0,y,.31),.527,.048,brass).rotation.x=PI/2
		for j in range(-2,3):
			var x=.145*j
			var h=.355-.071*abs(j)
			g.cyl(bay,Vector3(x,y,.417),.054,h*2,glow,1,10)
			for end in [-1,1]:
				g.cyl(bay,Vector3(x,y+end*h,.417),.067,.063,brass)
		if i%2==1: g.bulb(bay,Vector3(0,y,1.11),"ffbd78",1.84,4.35)
	for y in [2.95,7.28]:
		g.box(bay,Vector3(0,y,.31),Vector3(.42,.42,.068),brass).rotation.z=PI/4
		g.box(bay,Vector3(0,y,.36),Vector3(.29,.29,.054),lining).rotation.z=PI/4

func vestibule(g,r,hall,plan):
	var length=DOOR_Z-INSIDE_Z
	var mid=(DOOR_Z+INSIDE_Z)*.5
	var tunnel=g.group(hall,Vector3(0,0,mid),"Stalls • light lock")
	g.box(tunnel,Vector3(0,2.74,0),Vector3(3.16,.18,length),g.ebony)
	g.box(tunnel,Vector3(0,3.067,0),Vector3(3.16,.51,length),lining)
	for s in [-1,1]:
		g.box(tunnel,Vector3(s*1.51,1.39,0),Vector3(.22,2.8,length),lining)
		plan.block(Vector2(s*1.51,mid),Vector2(.41,length*.5+.24))
		for j in 4:
			var z=lerpf(-length*.5+.08,length*.5-.35,j/3.)
			g.box(tunnel,Vector3(s*1.384,1.31,z),Vector3(.064,2.62,.054),g.bronze)
			g.box(tunnel,Vector3(s*1.339,.26,z),Vector3(.065,.088,.21),glow)
		for y in [.12,2.52]:
			g.box(tunnel,Vector3(s*1.36,y,0),Vector3(.053,.027,length),brass)
		# Both leaves disappear into the same wall as the refreshments stand.
		for side in [-1,1]:
			g.box(hall,Vector3(s*1.81,1.69,DOOR_Z+side*.25),Vector3(.82,3.38,.079),lining)
			g.box(hall,Vector3(s*1.47,1.65,DOOR_Z+side*.305),Vector3(.087,3.3,.067),brass)
			g.box(hall,Vector3(s*1.825,1.65,DOOR_Z+side*.302),Vector3(.55,3.26,.045),g.wood)
			for k in [-1,0,1]:
				g.box(hall,Vector3(s*(1.825+k*.128),1.6,DOOR_Z+side*.336),Vector3(.025,2.64-abs(k)*.44,.028),brass)
		plan.block(Vector2(s*1.81,DOOR_Z),Vector2(.71,.54))
		var leaf=g.group(r,Vector3(s*.7,0,DOOR_Z),"Pocket door")
		doors.append(leaf)
		g.box(leaf,Vector3(0,1.34,0),Vector3(1.405,2.68,.15),g.wood)
		for side in [-1,1]:
			g.box(leaf,Vector3(0,1.35,.08*side),Vector3(1.24,2.39,.032),brass)
			g.box(leaf,Vector3(0,1.35,.102*side),Vector3(1.194,2.33,.025),lining)
			for j in range(-4,5):
				g.box(leaf,Vector3(j*.125,1.37,.12*side),Vector3(.019,2.17-abs(j)*.147,.023),brass)
			g.box(leaf,Vector3(0,1.44,.143*side),Vector3(.62,.62,.05),brass).rotation.z=PI/4
			g.box(leaf,Vector3(0,1.44,.174*side),Vector3(.54,.54,.03),g.ebony).rotation.z=PI/4
			g.label3(leaf,Vector3(0,1.44,.197*side),"R",.389,"ffcc78").rotation.y=PI if side<0 else 0.
			g.cyl(leaf,Vector3(-s*.49,1.17,.187*side),.037,.68,g.gold)
		g.batch(leaf)
	g.bulb(tunnel,Vector3(0,.45,0),"ed623c",.18,1.9)
	var arch=g.group(hall,Vector3(0,0,DOOR_Z))
	g.box(arch,Vector3(0,3.02,0),Vector3(3.06,.65,.48),lining)
	g.box(arch,Vector3(0,2.98,.258),Vector3(3.16,.52,.14),brass)
	g.box(arch,Vector3(0,2.98,.332),Vector3(3.05,.425,.033),g.ebony)
	g.label3(arch,Vector3(0,2.98,.357),"S T A L L S",.259,"ffdb96")
	g.label3(tunnel,Vector3(0,2.9,-length*.5-.02),"E X I T",.19,"83e2ba").rotation.y=PI
	g.zone_spot(r,"stalls_door",Vector3(0,1.52,DOOR_Z),"Open theatre doors",2.64)

func dim_lights(g,dt):
	var s=g.cinema.screening
	knob.rotation.z=move_toward(knob.rotation.z,deg_to_rad(135.-54.*setting),dt*9.)
	var target=LEVELS[setting]
	if setting==0 and s.video and s.playing and s.player.texture and !s.suspended: target=.28
	if is_equal_approx(level,target): return
	level=move_toward(level,target,.48*dt)
	for pair in fixtures: pair[0].light_energy=pair[1]*level
	brass.emission_energy_multiplier=.31*level
	alabaster.emission_energy_multiplier=.32*level
	plaster.emission_energy_multiplier=.23*level
	fresco.emission_energy_multiplier=.69*level
	glow.emission_energy_multiplier=1.74*sqrt(level)

func tick(g,p,dt):
	if g.zone=="cinema" and remote_until>g.clock: open=true
	elif p.y>3. or absf(p.z-DOOR_Z)>2.22 or absf(p.x)>2.: open=false
	travel=move_toward(travel,1. if open else 0.,dt*1.55)
	var amount=smoothstep(0.,1.,travel)
	g.cinema.floorplan.door_gap=1.4*amount
	doors[0].position.x=-.7-1.4*amount
	doors[1].position.x=.7+1.4*amount
