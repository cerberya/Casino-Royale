extends RefCounted

const NAMES=["Grand foyer","Sports club","Penthouse suite","PELIDES · Rooftop","Cinema & Galleria"]
const DEPTH=3.1
const SPEED=1.18
var landings={}
var cars={}
var leaves={}
var buttons={}
var displays={}
var jazz=AudioStreamPlayer.new()
var active=""
var target=""
var gap=0.
var age=0.
var away=0.
var selected=-1
var moving=false
var closing=false
var locked_until={}

# Network poses stay in the landing's coordinate frame during the ride.
func network_position(g):
	return g.walk-Vector3.UP*cars[active].position.y if moving else g.walk

func inside(id,point):
	if !cars.has(id): return false
	var p=cars[id].get_parent().to_local(point)
	return absf(p.x)<=1.07 and absf(p.y-1.72)<.16 and p.z>=-2.51 and p.z<0.

func request(g,peer,origin,dest):
	if !(origin is String) or !cars.has(origin) or !(dest is String): return
	var net=g.party
	var pose=[g.zone,network_position(g)] if peer==1 else net.positions.get(peer,[])
	if !pose or pose[0]!=origin: return
	var now=Time.get_ticks_msec()
	if now<locked_until.get(origin,0): return
	if dest=="":
		if cars[origin].get_parent().to_local(pose[1]).distance_to(Vector3.UP*1.72)>4.2: return
		locked_until[origin]=now+250
	else:
		if !cars.has(dest) or origin==dest or !inside(origin,pose[1]): return
		# Only one button wins while the doors close and the car travels.
		var distance=abs(g.club.FLOORS.find(origin)-g.club.FLOORS.find(dest))
		locked_until[origin]=now+2300+580*distance
	net.broadcast("table",["lift",origin,dest])

func receive(g,origin,dest):
	if g.zone!=origin or g.screen!="play" or target!="": return
	if dest=="":
		if active!=origin: summon(g)
		away=0.
		return
	if inside(origin,g.walk):
		active=origin
		start_ride(g,g.club.FLOORS.find(dest))
	elif active==origin:
		closing=true
		if cars[origin].to_local(g.walk).z<.5:
			var p=cars[origin].to_local(g.walk)
			if absf(p.x)<1.1 and p.z>=0.:
				p.z=.55
				g.walk=cars[origin].to_global(p)

func install(g):
	jazz.stream=preload("res://art/lift_jazz.wav")
	jazz.volume_db=-13
	g.add_child(jazz)
	# Build after the rooms batch static meshes so each door remains movable.
	for i in 5:
		var id=g.club.FLOORS[i]
		var car=g.group(landings[i],Vector3.ZERO,"Royal lift")
		cars[id]=car
		var jade=g.mat("0c2929",.24,.32)
		var glow=g.mat("ffdb94",.2,.31,1.45)
		g.box(car,Vector3(0,-.036,-1.46),Vector3(2.98,.1,3.38),g.marble)
		g.sheet(car,Vector3(0,.017,-1.56),2.42,2.68,g.tex("carpet",2,2))
		g.box(car,Vector3(0,2.73,-1.46),Vector3(2.98,.18,3.38),g.wood)
		g.box(car,Vector3(0,2.62,-1.5),Vector3(1.91,.045,1.95),glow)
		g.bulb(car,Vector3(0,2.38,-1.49),"ffdcaf",2.25,4.6)
		g.box(car,Vector3(0,1.33,-3.16),Vector3(2.98,2.7,.12),g.wood)
		leaves[id]=[]
		for s in [-1,1]:
			g.box(car,Vector3(1.45*s,1.33,-1.48),Vector3(.12,2.69,3.3),g.wood)
			g.box(car,Vector3(s*1.275,1.32,.015),Vector3(.31,2.65,.12),jade)
			for j in 4:
				var z=-.41-j*.75
				g.box(car,Vector3(1.38*s,1.39,z),Vector3(.04,2.22,.68),jade)
				g.box(car,Vector3(1.35*s,1.39,z+.34),Vector3(.04,2.22,.018),g.gold)
			for y in [.24,.94,2.53]:
				g.box(car,Vector3(1.327*s,y,-1.5),Vector3(.089,.052,3.06),g.gold)
			var leaf=g.group(car,Vector3(.568*s,0,.13),"Sliding brass")
			leaves[id].append(leaf)
			g.box(leaf,Vector3(0,1.32,0),Vector3(1.138,2.65,.08),g.bronze)
			var metal=ShaderMaterial.new()
			metal.shader=preload("res://scripts/lift_brass.gdshader")
			metal.set_shader_parameter("aspect",2.27/2.62)
			metal.set_shader_parameter("offset",0. if s<0 else .5)
			g.sheet(leaf,Vector3(0,1.31,.045),1.135,2.62,metal,true)
			g.label3(leaf,Vector3(-s*.13,1.31,.054),"C" if s<0 else "R",.29,"ffda87")
			g.box(leaf,Vector3(0,1.325,-.043),Vector3(1.07,2.54,.014),g.gold)
			g.box(leaf,Vector3(0,1.325,-.055),Vector3(.98,2.44,.013),g.bronze)
			for x in [-.45,.45]:
				g.box(leaf,Vector3(x,1.325,-.065),Vector3(.013,2.36,.012),g.gold)
		g.box(car,Vector3(0,1.52,-3.06),Vector3(1.78,1.94,.08),g.gold)
		g.box(car,Vector3(0,1.52,-3.01),Vector3(1.73,1.89,.034),jade)
		displays[id]=g.label3(car,Vector3(0,2.26,-2.98),"%02d"%(i+1),.18,"ffdc96")
		buttons[id]=[]
		for j in 5:
			var y=.83+j*.284
			g.label3(car,Vector3(-.18,y,-2.98),NAMES[j],.104,"ffedc5")
			g.cyl(car,Vector3(.613,y,-2.97),.123,.045,g.gold).rotation.x=PI/2
			var key=g.group(car,Vector3(.613,y,-2.92),"Floor %d"%(j+1))
			g.cyl(key,Vector3.ZERO,.102,.054,glow if i==j else g.ebony).rotation.x=PI/2
			g.label3(key,Vector3(0,0,.032),str(j+1),.13,"211507" if i==j else "ffde95",0,false)
			buttons[id].append(key)
		g.label3(car,Vector3(0,.668,-2.98),"AIM AT A BUTTON   •   PRESS E",.047,"ffc975",0,false)
		g.box(car,Vector3(0,.018,.13),Vector3(2.26,.018,.28),g.gold)

func slide(value):
	gap=clampf(value,0.,1.)
	for j in 2:
		leaves[active][j].position.x=(2*j-1)*(.568+1.135*smoothstep(0.,1.,gap))

func open(g):
	if target!="" or active==g.zone: return
	if g.party.online:
		g.party.command("table",["lift",g.zone,""])
		return
	summon(g)

func summon(g):
	closing=false
	if active!="": slide(0.)
	active=g.zone
	away=0.
	g.sfx("bell",-13)
	g.notify("Step inside and face the floor buttons")

func move(g,v):
	if active!=g.zone or active=="" or closing: return false
	var car=cars[active]
	var p=car.to_local(g.walk)
	var d=car.global_basis.inverse()*v
	if p.z>1.12 or absf(p.x)>1.06 or absf(p.y-1.72)>.15: return false
	if p.z>.48 and (d.z>=0 or absf(p.x+d.x)>.82 or gap<.98): return false
	if gap<.98 and target=="" and p.z>0.: return false
	var limit=.82 if p.z>-.4 else 1.059
	p.x=clampf(p.x+d.x,-limit,limit)
	var stop=-.36 if target!="" or absf(p.x)>.82 else 1.25
	p.z=clampf(p.z+d.z,-DEPTH+.61,stop)
	g.walk=car.to_global(p)
	return true

func aim(g):
	selected=-1
	if active=="" or active!=g.zone: return false
	var car=cars[active]
	var p=car.to_local(g.walk)
	if p.z>1.4 or absf(p.x)>1.2: return false
	g.prompt=""
	if target!="" or p.z>-.38: return true
	var ray=car.global_basis.inverse()*(-g.cam.global_basis.z)
	if ray.z>-.05: return true
	var hit=p+ray*((-2.888-p.z)/ray.z)
	for j in 5:
		var key=buttons[active][j]
		if absf(hit.y-key.position.y)<.137 and absf(hit.x-key.position.x)<.18 and g.club.FLOORS[j]!=active:
			selected=j
			g.focus="cab_button"
			g.prompt="Press %d  •  %s"%[j+1,NAMES[j]]
			break
	return true

func press(g):
	if selected<0 or target!="" or active!=g.zone: return
	if g.party.online:
		g.party.command("table",["lift",active,g.club.FLOORS[selected]])
		return
	if g.memory.attempt(g): return
	start_ride(g,selected)

func start_ride(g,index):
	closing=false
	target=g.club.FLOORS[index]
	buttons[active][index].position.z=-2.946
	displays[active].text="%02d   →   %02d"%[g.club.FLOORS.find(active)+1,index+1]
	age=0.
	g.focus=""
	g.sfx("tap",-6)
	jazz.play()
	sync_audio(g)

func sync_audio(g):
	jazz.stream_paused=!g.music_on
	g.music.stream_paused=true

func tick(g,dt):
	if active=="": return
	var car=cars[active]
	var p=car.to_local(g.walk)
	if active!=g.zone or g.screen!="play":
		displays[active].text="%02d"%(g.club.FLOORS.find(active)+1)
		if moving: car.position=Vector3.ZERO
		moving=false
		jazz.stop()
		slide(0.)
		active=""
		target=""
		return
	if target=="":
		away=away+dt if p.z>1.55 or absf(p.x)>1.25 else 0.
		if g.party.online and away>0. and !closing:
			for pose in g.party.positions.values():
				if pose[0]==active and inside(active,pose[1]):
					away=0.
					break
		slide(gap+dt*SPEED*(-1. if closing or away>4. else 1.))
		if gap==0.: active=""
		return
	age+=dt
	var start=g.club.FLOORS.find(active)
	var end=g.club.FLOORS.find(target)
	if age>.16: buttons[active][end].position.z=-2.92
	if gap>0.:
		slide(gap-dt*SPEED)
		age=0.
		return
	# Carry the enclosed car clear of level geometry during vertical travel.
	moving=true
	var duration=1.45+.58*abs(end-start)
	var t=clampf(age/duration,0.,1.)
	var progress=smoothstep(0.,1.,t)
	car.position.y=100.+(end-start)*5.4*progress
	g.walk=car.to_global(p)
	g.cam.position=g.walk
	displays[active].text="%s   %02d"%["▲" if end>start else "▼",roundi(lerpf(start,end,progress))+1]
	if t<1.: return
	var heading=g.yaw-car.global_rotation.y
	var pitch=g.pitch
	car.position=Vector3.ZERO
	displays[active].text="%02d"%(start+1)
	var from=active
	active=target
	target=""
	moving=false
	away=0.
	jazz.stop()
	g.enter_zone(active)
	var dest=cars[active]
	g.walk=dest.to_global(p)
	g.yaw=dest.global_rotation.y+heading
	g.pitch=pitch
	g.cam.position=g.walk
	g.cam.rotation=Vector3(pitch,g.yaw,0)
	g.intro=0.
	if from!="suite" and active!="suite": g.sfx("bell",-11)
	g.notify(NAMES[end]+"  •  Doors opening")
