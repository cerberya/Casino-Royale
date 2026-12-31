extends RefCounted
# All distances on the carpet are in metres. X is the long axis.
const HALF=Vector2(5.,2.44)
const R=.086
const DRAG=1.82
const CUP=.168
const TEES=[Vector2(-3.95,0),Vector2(-4.,1.45),Vector2(-4.,-1.46)]
const HOLES=[Vector2(3.85,-.51),Vector2(3.87,-1.4),Vector2(3.92,1.41)]
const PAR=[2,3,4]
const BUMPERS=[[],[Vector2(.17,.04)],[Vector2(-1.46,-.68),Vector2(1.55,.68),Vector2(-.1,1.89)]]
var base
var ball
var other
var club
var flag
var flag_number
var bumpers=[]
var pos=Vector2.ZERO
var velocity=Vector2.ZERO
var aim=Vector2.RIGHT
var hole=0
var scores=[0,0,0]
var charging=false
var charge=0.
var swing=0.
var sunk=false
var best=0

func xyz(p,h=.196):
	return Vector3(p.x,h,p.y)

func build(g,root):
	base=g.group(root,Vector3(8.91,0,-.36),"Pelides • putting green")
	base.rotation.y=PI/2
	g.zone_obstacle(root,Vector2(8.91,-.36),Vector2(2.89,5.46))
	for x in [-4.,-2.,0.,2.,4.]:
		for z in [-2.44,2.44]:
			g.zone_spot(root,"putt",base.transform*Vector3(x,.43,z),"Play rooftop putting",2.17)
	for x in [-5.,5.]:
		for z in [-1.42,0.,1.42]:
			g.zone_spot(root,"putt",base.transform*Vector3(x,.43,z),"Play rooftop putting",2.17)
	var fixed=g.group(base)
	g.box(fixed,Vector3.UP*.045,Vector3(10.41,.09,5.29),g.wood)
	for j in 14:
		var felt=g.mat("248754" if j%2 else "217e51",.05,.86,.32)
		g.box(fixed,Vector3((j-6.5)*10./14.,.09,0),Vector3(10./14.+.001,.038,4.88),felt)
	for s in [-1,1]:
		for axis in 2:
			var rail=g.group(fixed)
			rail.rotation.y=axis*PI/2
			var half=HALF[1-axis]
			var length=2.*HALF[axis]+(.36 if axis else 0.)
			g.box(rail,Vector3(0,.166,s*(half+.09)),Vector3(length,.193,.18),g.wood)
			g.box(rail,Vector3(0,.263,s*(half+.03)),Vector3(length,.014,.027),g.gold)
			g.box(rail,Vector3(0,.131,s*(half+.184)),Vector3(length,.028,.013),g.neon)
			for i in range(-int(half),int(half)+1):
				g.box(rail,Vector3(i*.93,.265,s*(half+.11)),Vector3(.046,.012,.046),g.opal).rotation.y=PI/4
	g.batch(fixed)
	for j in 3:
		var bumper=g.group(base)
		g.cyl(bumper,Vector3.UP*.22,.511,.22,g.bronze)
		g.cyl(bumper,Vector3.UP*.343,.488,.046,g.marble)
		g.hoop(bumper,Vector3.UP*.355,.48,.019,g.gold)
		g.hoop(bumper,Vector3.UP*.223,.511,.012,g.neon)
		g.cyl(bumper,Vector3.UP*.37,.397,.01,g.mat("103d33",0,.6,.3))
		g.label3(bumper,Vector3.UP*.378,"CR",.264,"f5ce83").rotation.x=-PI/2
		bumpers.append(bumper)
	flag=g.group(base)
	g.cyl(flag,Vector3.UP*.111,CUP,.004,g.mat("070e15"))
	g.hoop(flag,Vector3.UP*.115,CUP,.013,g.silk)
	g.cyl(flag,Vector3.UP*.697,.018,1.167,g.silk)
	for y in [.21,.51,.81]: g.cyl(flag,Vector3.UP*y,.019,.14,g.wine)
	g.orb(flag,Vector3.UP*1.306,Vector3.ONE*.041,g.gold)
	g.box(flag,Vector3(.227,1.102,0),Vector3(.45,.308,.019),g.mat("cf2840",0,.52,.31))
	flag_number=g.label3(flag,Vector3(.223,1.102,.016),"1",.259,"fff1b7")
	ball=g.orb(base,Vector3.ZERO,Vector3.ONE*R,g.mat("fff9df",.07,.33,.74))
	other=g.orb(base,Vector3.ZERO,Vector3.ONE*R,g.mat("ef8836",.07,.33,.62))
	other.hide()
	club=g.group(base)
	g.box(club,Vector3.ZERO,Vector3(.08,.135,.38),g.mat("434556",.7,.26,.21))
	g.box(club,Vector3(.04,0,0),Vector3(.012,.129,.344),g.gold)
	g.rod(club,Vector3(0,.04,.131),Vector3(-.164,1.,.66),.018,g.silk)
	g.rod(club,Vector3(-.131,.8,.55),Vector3(-.19,1.14,.74),.034,g.ebony)
	reset()

func reset():
	other.hide()
	scores=[0,0,0]
	start(0)

func start(n):
	hole=n
	pos=TEES[n]
	velocity=Vector2.ZERO
	sunk=false
	aim=Vector2.RIGHT
	swing=0.
	cancel()
	ball.show()
	ball.position=xyz(pos)
	flag.position=xyz(HOLES[n],0)
	flag_number.text=str(n+1)
	for j in bumpers.size():
		bumpers[j].visible=j<BUMPERS[n].size()
		if bumpers[j].visible: bumpers[j].position=xyz(BUMPERS[n][j],0)

func cancel():
	charging=false
	# A released stroke keeps its power even if the player steps away mid-swing.
	if swing<=0.: charge=0.
	club.hide()

func view(g):
	g.aim_pos=base.to_global(Vector3(0,7.88,4.32))
	g.aim_rot=Vector3(-1.078,base.rotation.y,0)
	g.aim_fov=49.
	g.hud.cursor=Vector2(1050,405)

func idle():
	return !sunk and velocity==Vector2.ZERO and swing<=0.

func point(g,mouse):
	var hit=Plane(Vector3.UP,.196).intersects_ray(g.cam.project_ray_origin(mouse),g.cam.project_ray_normal(mouse))
	if hit==null: return
	var p=base.to_local(hit)
	var offset=Vector2(p.x,p.z)-pos
	if offset.length()>.08: aim=offset.normalized()

func power():
	return .49+charge*6.12

func input(g,e,duel=null):
	if !duel and e is InputEventKey and e.pressed and !e.echo:
		if e.keycode==KEY_R: action(g,"reset")
		elif e.keycode in [KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]: action(g,"go")
	if !idle(): return
	if e is InputEventMouseMotion: point(g,e.position)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT: cancel()
		elif e.button_index==MOUSE_BUTTON_LEFT:
			point(g,e.position)
			if e.pressed:
				charging=true
				charge=0.
			elif charging:
				if duel:
					charging=false
					duel.putt(g,aim,charge)
					return
				charging=false
				swing=.15
				scores[hole]+=1

func action(g,id):
	if id=="reset" or (id=="go" and sunk and hole==2): reset()
	elif id=="go" and sunk: start(hole+1)

func total():
	return scores[0]+scores[1]+scores[2]

func tick(g,dt):
	var playing=g.seat=="putt" and !g.transitioning
	var shared=g.party.online and !g.club.network.duel.practice
	if shared: playing=playing and (swing>0 or g.club.network.duel.can_roll(g,g.club.network.duel.states[2]))
	club.visible=playing and !sunk and velocity==Vector2.ZERO
	if idle() and playing and charging: charge=minf(1.,charge+dt*.76)
	if club.visible:
		club.position=xyz(pos-aim*(.133+.55*charge*(1.-smoothstep(0.,.15,.15-swing) if swing>0 else 1.)))
		club.rotation.y=-aim.angle()
	if swing>0.:
		swing-=dt
		if swing<=0.:
			velocity=aim*power()
			cancel()
			g.sfx("tap",-9,1.27)
	if velocity==Vector2.ZERO: return
	advance(dt,g,shared)
	ball.position=xyz(pos)

# The host runs the same integrator without a scene or camera.
func advance(dt,g=null,shared=true):
	var steps=maxi(1,ceili(dt*180.))
	var bounce=false
	for j in steps:
		var step=dt/steps
		pos+=step*velocity
		for k in 2:
			if absf(pos[k])>HALF[k]-R:
				pos[k]=signf(pos[k])*(HALF[k]-R)
				velocity[k]*=-.76
				bounce=true
		for obstacle in BUMPERS[hole]:
			var delta=pos-obstacle
			if delta.length()>=.523+R: continue
			var normal=delta.normalized()
			pos=obstacle+normal*(.523+R)
			if velocity.dot(normal)<0.: velocity=velocity.bounce(normal)*.78
			bounce=true
		var distance=pos.distance_to(HOLES[hole])
		if distance<CUP and (velocity.length()<2.65 or distance<.061):
			sunk=true
			velocity=Vector2.ZERO
			if !g: return
			ball.hide()
			if !shared and hole==2 and (!best or total()<best): best=total()
			g.sfx("bell",-13,1.23)
			return
		velocity=velocity.move_toward(Vector2.ZERO,step*DRAG)
		if velocity==Vector2.ZERO: break
	if bounce and g: g.sfx("tap",-15,.82)

func pixel(g,p):
	return g.cam.unproject_position(base.to_global(xyz(p)))

func draw(h):
	var g=h.game
	h.anchor(0,0,true)
	h.button(28,28,154,44,"E    Leave","leave",false,true,h.PANEL,17)
	h.button(1235,28,176,44,"R    New round","reset",false,true,h.PANEL,16)
	h.plate(416,21,608,79)
	h.type_at(416,44,608,"P E L I D E S     /     P U T T I N G    G R E E N",14,h.HONEY,h.bold)
	h.type_at(416,76,608,"Hole %d of 3      •      Par %d      •      Strokes %d      •      Total %d"%[hole+1,PAR[hole],scores[hole],total()],19,h.IVORY,h.bold)
	if sunk:
		h.plate(484,302,472,196)
		var title="Hole in one!" if scores[hole]==1 else "In the cup"
		if hole==2: title="Round complete"
		h.type_at(484,345,472,title,33,h.HONEY,h.serif)
		var line="Hole %d    •    %d %s"%[hole+1,scores[hole],"stroke" if scores[hole]==1 else "strokes"]
		if hole==2: line="%d strokes   •   Par 9   •   Best %d"%[total(),best]
		h.type_at(484,391,472,line,19,h.IVORY,h.bold)
		h.button(548,428,344,45,"Space    Play again" if hole==2 else "Space    Next hole","go",true)
		return
	guide(h)

func guide(h):
	var g=h.game
	if idle() and !g.transitioning:
		var end=pos
		for j in 240:
			end+=aim*.047
			if absf(end.x)>HALF.x-R or absf(end.y)>HALF.y-R: break
			var blocked=false
			for obstacle in BUMPERS[hole]:
				if end.distance_to(obstacle)<.523+R:
					blocked=true
					break
			if blocked: break
		h.draw_dashed_line(pixel(g,pos),pixel(g,end),Color("fff3c9ae"),2.,8.)
		if charging:
			var dist=minf(end.distance_to(pos),power()*power()/(2.*DRAG))
			h.draw_circle(pixel(g,pos+aim*dist),8,h.HONEY,false,2.2,true)
	h.plate(352,712,736,64)
	var hint="Aim with mouse    •    Hold left click for power    •    Release to putt"
	if charging: hint="Power   %d%%      •      Right click to cancel"%roundi(charge*100)
	elif !idle(): hint="Ball in play"
	h.type_at(352,739,736,hint,18,h.IVORY,h.bold)
	h.draw_rect(Rect2(373,762,694,5),h.EDGE)
	if charging: h.draw_rect(Rect2(373,762,694*charge,5),h.HONEY)
