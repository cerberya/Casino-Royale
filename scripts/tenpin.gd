extends RefCounted
# Lane coordinates are metres across and along the deck, measured at the foul line.
const LINE=6.75
const HEAD=17.1
const WIDTH=.79
const LANES=[-4.8,-2.4,0.,2.4,4.8]
var pins=[]
var balls=[]
var lanes=[]
var lane=2
var frames=[[]]
var fresh=true
var finished=false
var aim=.0
var curve=0.
var charging=false
var charge=0.
var power_time=0.
var after=0.
var rolling=false
var ball_pos=Vector2.ZERO
var velocity=Vector2.ZERO
var gutter=false
var timer=0.
var message=""
var best=0
var accumulator=0.

func build(g,r):
	var floor_mat=g.mat("d19a55",.16,.24)
	var maple=g.mat("f3be7d",.15,.29)
	var porcelain=g.mat("fff3cf",0,.29,.46)
	g.zone_obstacle(r,Vector2(0,-3.),Vector2(7.99,9.92))
	g.box(r,Vector3(0,2.4,-12.65),Vector3(15.82,4.78,.44),g.ebony)
	g.label3(r,Vector3(0,3.53,-12.31),"S T A R L I T E",1.05,"ffdb80")
	g.label3(r,Vector3(0,2.41,-12.31),"T E N    P I N      •      C A S I N O    R O Y A L E",.287,"74ffdf")
	for i in 5:
		var x=LANES[i]
		g.zone_spot(r,"bowl",Vector3(x,1,6.73),"Bowl   •   Lane 0"+str(i+1),2.67)
		for j in 12:
			g.box(r,Vector3(x+(j-5.5)*.132,.035,-2.6),Vector3(.132,.075,18.7),maple if (j+i)%3 else floor_mat)
		for j in 7:
			g.box(r,Vector3(x+(j-3)*.167,.077,3.1-abs(j-3)*.26),Vector3(.056,.007,.12),g.ebony).rotation.y=.78
		g.box(r,Vector3(x,.073,LINE),Vector3(1.61,.012,.067),g.ebony)
		g.box(r,Vector3(x,1.68,-12.27),Vector3(2.18,.062,.07),g.teal)
		g.label3(r,Vector3(x,1.29,-12.19),"0"+str(i+1),.394,"ffcc81")
		for s in [-1,1]:
			g.box(r,Vector3(x+s*.96,.006,-2.62),Vector3(.34,.027,18.71),g.ebony)
			g.box(r,Vector3(x+s*1.15,.097,-2.62),Vector3(.086,.196,18.71),g.wood)
			g.box(r,Vector3(x+s*1.15,.199,-2.62),Vector3(.029,.012,18.71),g.teal)
		g.bulb(r,Vector3(x,2.51,-9.31),"ffedc1",1.31,5.6)
	for s in [-1,1]:
		var bench=g.group(r,Vector3(4.55*s,0,12.96))
		bench.rotation.y=PI
		preload("res://scripts/foyer.gd").new().bench(g,bench)
		g.zone_obstacle(r,Vector2(s*4.55,12.13),Vector2(2.05,1.01))
		for j in 7:
			var p=Vector3(s*7.81,2.66,j*3.-10)
			for k in [-1,1]:
				g.box(r,p+Vector3(0,0,k*.61),Vector3(.11,2.15,.085),g.ruby if j%2 else g.teal).rotation.x=-k*.61
		for j in 3:
			var p=Vector3(s*6.78,.49,7.79+j*.38)
			g.orb(r,p,Vector3.ONE*.172,[g.wine,g.ebony,g.gold][j])
		g.box(r,Vector3(s*6.78,.2,8.17),Vector3(.62,.41,1.34),g.wood)
		g.zone_obstacle(r,Vector2(s*6.78,8.17),Vector2(.59,1.02))
	g.batch(r)
	for i in 5:
		var rack=[]
		var lane_root=g.group(r,Vector3(LANES[i],.076,LINE))
		lanes.append(lane_root)
		for row in 4:
			for col in row+1:
				var start=Vector2((col-row*.5)*.337,HEAD+row*.297)
				var pin=g.group(lane_root,Vector3(start.x,0,-start.y),"Pin")
				g.cyl(pin,Vector3.UP*.064,.056,.128,porcelain,1.61,16)
				g.cyl(pin,Vector3.UP*.19,.09,.13,porcelain,.42,16)
				g.cyl(pin,Vector3.UP*.288,.038,.083,porcelain,1.08,16)
				for y in [.269,.303]: g.cyl(pin,Vector3.UP*y,.042,.019,g.mat("ed2343",0,.3,.44),1,16)
				g.orb(pin,Vector3.UP*.356,Vector3(.053,.073,.053),porcelain)
				g.batch(pin)
				rack.append({"node":pin,"start":start,"pos":start,"v":Vector2.ZERO,"tilt":0.,"angle":0.})
		pins.append(rack)
		var ball=g.group(lane_root,Vector3(0,.131,0),"Midnight")
		g.orb(ball,Vector3.ZERO,Vector3.ONE*.131,g.mat("222567",.33,.17,.26))
		g.hoop(ball,Vector3.ZERO,.13,.003,g.gold).rotation.z=.48
		for pt in [Vector3(.026,.126,0),Vector3(-.025,.126,0),Vector3(0,.114,.055)]:
			g.orb(ball,pt,Vector3.ONE*.014,g.ebony)
		balls.append(ball)
	reset()

func reset():
	frames=[[]]
	fresh=true
	finished=false
	aim=0.
	curve=0.
	message=""
	charging=false
	charge=0.
	rolling=false
	for i in pins.size(): rack_pins(i)

func rack_pins(i):
	for p in pins[i]:
		p.pos=p.start
		p.v=Vector2.ZERO
		p.tilt=0.
		p.node.position=Vector3(p.pos.x,0,-p.pos.y)
		p.node.rotation=Vector3.ZERO
		p.node.show()

func view(g):
	var closest=0
	var x=g.roots.lanes.to_local(g.walk).x
	for i in 5:
		if absf(LANES[i]-x)<absf(LANES[closest]-x): closest=i
	if closest!=lane:
		# Bring the player's unfinished scorecard and standing pins to any open lane.
		for i in 10: pins[closest][i].node.visible=pins[lane][i].node.visible
		rack_pins(lane)
		lane=closest
	g.aim_pos=lanes[lane].to_global(Vector3(0,1.15,2.61))
	g.aim_rot=Vector3(-.203,0,0)
	g.aim_fov=46.

func input(g,e):
	if rolling or finished: return
	if e is InputEventMouseMotion:
		aim=clampf((e.position.x-720.)/484.,-1.,1.)
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode in [KEY_A,KEY_D]: curve=clampf(curve+(.25 if e.keycode==KEY_D else -.25),-1.,1.)
		if e.keycode in [KEY_LEFT,KEY_RIGHT]: aim=clampf(aim+(.03 if e.keycode==KEY_RIGHT else -.03),-1.,1.)
	if (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT) or (e is InputEventKey and !e.echo and e.keycode==KEY_SPACE):
		if e.pressed:
			charging=true
			charge=0.
			power_time=0.
		elif charging:
			charging=false
			if g.party.online and !g.club.network.duel.practice and g.club.network.duel.playing(0): g.club.network.duel.roll(g)
			else: launch(g)

func action(_g,id):
	if id=="again" and finished: reset()

func launch(g):
	rolling=true
	charging=false
	gutter=false
	timer=0.
	after=0.
	accumulator=0.
	message=""
	ball_pos=Vector2.ZERO
	var speed=6.+charge*5.
	velocity=Vector2(aim*.91/HEAD*speed,speed)
	if g: g.sfx("tap",-9,.57)

func step(g,dt):
	if ball_pos.y<19.:
		if !gutter and ball_pos.y>7.: velocity.x+=curve*.38*dt
		ball_pos+=velocity*dt
		if absf(ball_pos.x)>WIDTH:
			gutter=true
			ball_pos.x=signf(ball_pos.x)*.96
			velocity.x=0.
	if ball_pos.y<HEAD-.25 or gutter: return
	var rack=pins[lane]
	for i in rack.size():
		var a=rack[i]
		if !a.node.visible: continue
		var delta=a.pos-ball_pos
		if delta.length()<.221:
			var n=delta.normalized()
			var hit=(velocity-a.v).dot(n)
			if hit>0.:
				a.v+=n*hit*1.41
				velocity-=n*hit*.26
				if g: g.sfx("tap",-13,1.07+i*.05)
		for j in range(i+1,rack.size()):
			var b=rack[j]
			if !b.node.visible: continue
			var d=b.pos-a.pos
			if d.length()>.18+.047*(a.tilt+b.tilt): continue
			var normal=d.normalized()
			var force=(a.v-b.v).dot(normal)*.79
			if force>0:
				b.v+=normal*force
				a.v-=normal*force
				if g and force>1.5: g.sfx("tap",-17,1.12+j*.04)
		if !a.tilt and a.v.length()>.48:
			a.angle=atan2(-a.v.x,a.v.y)
			a.tilt=.001
		if a.tilt:
			a.pos+=a.v*dt
			a.v*=exp(-5.6*dt)
			a.tilt=minf(1.,a.tilt+dt*5.6)

# The host uses a rack with no scene nodes so a match keeps running while
# the host is in a different room. The rendered ball uses the same fixed step.
func simulate_throw(mask,shot):
	aim=shot[0]
	curve=shot[1]
	charge=shot[2]
	lane=0
	var rack=[]
	for row in 4:
		for col in row+1:
			var pos=Vector2((col-row*.5)*.337,HEAD+row*.297)
			rack.append({"node":{"visible":bool(mask & (1<<rack.size()))},"pos":pos,"v":Vector2.ZERO,"tilt":0.,"angle":0.})
	pins=[rack]
	launch(null)
	var stop=3.55
	for i in 1120:
		step(null,.004)
		if ball_pos.y>18.66: stop=minf(stop,i*.004)
		if i*.004>stop+.91: break
	var left=mask
	var down=0
	for j in 10:
		if rack[j].tilt:
			left &= ~(1<<j)
			down+=1
	return [down,left,stop+.96]

func sync_rack(mask):
	charging=false
	rolling=false
	balls[lane].position=Vector3(0,.131,0)
	balls[lane].show()
	rack_pins(lane)
	for i in 10: pins[lane][i].node.visible=bool(mask & (1<<i))

func tick(g,dt):
	if charging:
		power_time+=dt*.79
		charge=pingpong(power_time,1.)
	if !rolling: return
	timer+=dt
	accumulator+=dt
	while accumulator>=.004:
		step(g,.004)
		accumulator-=.004
	var ball=balls[lane]
	ball.position=Vector3(ball_pos.x,.056 if gutter else .131,-ball_pos.y)
	ball.rotation.x=-ball_pos.y/.131
	ball.visible=ball_pos.y<18.7
	for p in pins[lane]:
		if !p.tilt: continue
		p.node.rotation=Vector3(-p.tilt*PI*.5,p.angle,0)
		p.node.position=Vector3(clampf(p.pos.x,-1.,1.),p.tilt*.091,-minf(18.78,p.pos.y))
	var follow=smoothstep(0.,17.,ball_pos.y)
	g.cam.position=g.aim_pos+Vector3(0,-.31,-16.7)*follow
	g.cam.fov=46.-follow*12.
	if (ball_pos.y>18.66 or timer>3.55) and settled(dt): finish_roll(g)

func settled(dt):
	after+=dt
	return after>.91

func finish_roll(g):
	var n=0
	for p in pins[lane]:
		if p.node.visible and p.tilt: n+=1
	if !g.party.online or g.club.network.duel.practice or !g.club.network.duel.playing(0): record_roll(n)
	for p in pins[lane]:
		p.v=Vector2.ZERO
		if p.tilt: p.node.hide()
	if fresh: rack_pins(lane)
	if gutter: message="Gutter ball"
	if finished:
		best=maxi(best,total())
		message="Final    %d / 300     •     Best    %d"%[total(),best]
		g.sfx("bell",-14)
	elif n==10 or fresh and n>0: g.sfx("chip",-11)
	balls[lane].position=Vector3(0,.131,0)
	balls[lane].show()
	rolling=false
	after=0.
	g.transitioning=.41

func close(g):
	charging=false
	if rolling:
		while rolling: tick(g,.045)

func record_roll(n):
	if finished: return
	var f=frames.back()
	f.append(n)
	var spare=f.size()>=2 and f[-2]!=10 and f[-2]+n==10 and (f.size()==2 or f[0]==10)
	message="Spare!" if spare else ("Strike!" if n==10 else "%d down"%n)
	if frames.size()<10:
		fresh=n==10 or f.size()==2
		if fresh: frames.append([])
	else:
		finished=f.size()==3 or (f.size()==2 and f[0]+f[1]<10)
		fresh=finished or n==10 or spare

func scores():
	var all=[]
	for frame in frames: all.append_array(frame)
	var out=[]
	var offset=0
	var sum=0
	for i in frames.size():
		var f=frames[i]
		if f.is_empty(): break
		var needed=3 if f[0]==10 or (f.size()>=2 and f[0]+f[1]==10) else 2
		if all.size()-offset<needed: break
		for n in needed: sum+=all[offset+n]
		offset+=f.size()
		out.append(sum)
	return out

func total():
	var result=scores()
	return 0 if result.is_empty() else result.back()

func draw(h,shared=false,can_roll=true):
	h.button(28,24,158,43,"E    Leave","leave")
	h.plate(212,18,1016,116)
	var sums=scores()
	for i in 10:
		var x=223+100*i
		h.type_at(x,39,95,str(i+1),15,h.HONEY,h.bold)
		if i==frames.size()-1 and !finished: h.draw_rect(Rect2(x,52,95,72),Color("115654"))
		if i<frames.size():
			var f=frames[i]
			var marks=""
			for j in f.size():
				var spare=j and f[j-1]!=10 and f[j-1]+f[j]==10 and (j==1 or f[0]==10)
				marks+=("/" if spare else ("X" if f[j]==10 else ("–" if f[j]==0 else str(f[j]))))+" "
			h.type_at(x,69,95,marks.strip_edges(),19,h.IVORY,h.bold)
		if i<sums.size(): h.type_at(x,103,95,str(sums[i]),24,h.MINT,h.bold)
	h.plate(1242,24,166,43)
	h.type_at(1242,46,166,"LANE   0"+str(lane+1),18,h.HONEY,h.bold)
	if rolling: return
	if shared and !can_roll: return
	if finished:
		h.plate(430,550,580,76)
		h.type_at(430,589,580,message,26,h.HONEY,h.bold)
		h.button(567,647,306,59,"New game","again",true)
		return
	var cam=h.game.cam
	if !h.game.transitioning:
		for i in range(1,32):
			var z=i*.531
			var x=aim*.91*z/HEAD+.19*curve*pow(maxf(z-7.,0.)/8.5,2)
			var p=cam.unproject_position(lanes[lane].to_global(Vector3(x,.016,-z)))
			h.draw_circle(p,4.3 if i<13 else 2.6,h.MINT if absf(x)<=WIDTH else Color("ed6540"))
	if message and !shared:
		h.plate(552,157,336,48)
		h.type_at(552,181,336,message,22,h.HONEY,h.bold)
	h.plate(297,685,846,102)
	h.type_at(312,713,806,"Mouse   Aim      •      A / D   Hook     %+.2f      •      Hold click or Space, release to roll"%curve,18,h.IVORY,h.bold)
	h.draw_rect(Rect2(365,748,710,11),h.EDGE)
	h.draw_rect(Rect2(365,748,710*(charge if charging else 0.),11),h.MINT)
