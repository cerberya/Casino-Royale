extends RefCounted
# Coordinates are in the same world space as the walking collision rectangles.
var root
var lines=[]
var drops=[]
var wet
var running=false
var age=0.
var sound
var nearby=[]
var origin=Vector3.ZERO
var impact=Vector3.ZERO

func stop():
	running=false
	age=0.
	if root: root.hide()
	if sound: sound.stop()

func build(g,parent,local):
	root=g.group(parent,Vector3.ZERO,"Stream")
	root.top_level=true
	var fluid=g.mat("eac55c",.12,.16,.28)
	for j in 24: lines.append(g.cyl(root,Vector3.ZERO,1,1,fluid,.95,8))
	for j in 12: drops.append(g.orb(root,Vector3.ZERO,Vector3(.007,.012,.007),fluid))
	wet=g.cyl(root,Vector3.ZERO,.073,.003,g.mat("bda457",.21,.06,.089),1,19)
	if local:
		sound=g.loop_audio(g.sounds.water,-11.)
		sound.stop()

func surface(zone,p):
	if zone=="restroom":
		if absf(p.x)<1.62 and absf(p.x-roundf(p.x/1.32)*1.32)<.31 and p.z< -3.408:
			return 1.39 if p.z< -3.74 else .688
		if p.x>3.365 and absf(p.z-roundf(p.z/1.88)*1.88)<.34: return .52 if p.x<3.971 else 1.05
		if p.x< -3.636 and absf(p.z)<2.394: return .925
	for item in nearby:
		# Toilets and urinals use their bowl profiles above instead of walking bounds.
		if zone=="restroom" and ((item[0].y< -3.7 and absf(item[0].x)<1.5) or item[0].x>3.9): continue
		var d=(Vector2(p.x,p.z)-item[0]).abs()
		if d.x<item[1].x-.14 and d.y<item[1].y-.14: return 1.22
	return .014

func tick(g,parent,feet,angle,pitch,dt,local):
	if !running: return
	if !root: build(g,parent,local)
	if age==0. and sound and !g.playing_test: sound.play()
	age+=dt
	root.show()
	var center=g.roots[g.zone].global_position
	var bound=g.limits[g.zone]+Vector2(.24,.24)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,angle)
	var altitude=feet.y-(1.72 if local else 0.) if g.zone=="cinema" else 0.
	origin=Vector3(feet.x,.9+altitude,feet.z)+forward*.095
	var speed=clampf(4.29+pitch*.71,2.76,4.48)
	var vy=clampf(1.35+pitch*1.21,-1.12,1.15)
	nearby.clear()
	for item in g.obstacles:
		var d=(item[0]-Vector2(origin.x,origin.z)).abs()-item[1]
		if d.x<3.25 and d.y<3.25: nearby.append([item[0]-Vector2(center.x,center.z),item[1]])
	var last=origin
	var hit=false
	for j in lines.size():
		var seg=lines[j]
		seg.visible=!hit and age>.024*j
		if !seg.visible: continue
		var t=.027*(j+1)
		var next=origin+forward*(speed*t)+Vector3.UP*(vy*t-4.905*t*t+.006*sin(age*27.-j*.72))
		var floor_y=surface(g.zone,next-center)+altitude
		var offset=g.roots[g.zone].to_local(next)
		if next.y<=floor_y or absf(offset.x)>bound.x or absf(offset.z)>bound.y:
			if floor_y<last.y and next.y<=floor_y: next=last.lerp(next,(last.y-floor_y)/(last.y-next.y))
			hit=true
		var axis=next-last
		seg.position=(last+next)*.5
		seg.scale=Vector3(.009,maxf(.0001,axis.length()+.001),.009)
		if axis.length_squared()>.000001: seg.quaternion=Quaternion(Vector3.UP,axis.normalized())
		last=next
	impact=last
	wet.visible=hit and last.y<altitude+.03
	wet.position=last
	for j in drops.size():
		var f=fmod(age*4.+j*.31,1.)
		var a=2.4*j
		drops[j].visible=hit
		drops[j].position=last+Vector3(.142*cos(a)*f,.39*f*(1.-f),.142*sin(a)*f)
