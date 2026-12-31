extends RefCounted
# Eight-ball and practice. The simulation runs on the XZ plane, in metres.
const R=.038
const HALF=Vector2(1.346,.662)
const COLORS=["fff0cf","edbd22","2561cd","ed283d","79339e","ff7628","18874f","8f2435","141725"]
var base
var balls=[]
var pos=[]
var vel=[]
var pockets=[]
var aiming=false
var charge=0.
var rolling=false
var shots=0
var sunk=0
var cue
var follow=0.
var origin=Vector2.ZERO
var stroke=Vector2.RIGHT
var rival=false
var bridge
var shooting_guest=0
var shooter=preload("res://scripts/cue_player.gd").new()
var energy=0.
var scratch=false
const Rules=preload("res://scripts/match_rules.gd")
var practice_group=0
var on_eight=false
var result=0
var potted={}
var first_hit=0
var cushions={}
var rail=false

func clear_at(v,behind=false,ignore=-1):
	if absf(v.x)>HALF.x-R or absf(v.y)>HALF.y-R or (behind and v.x>-.674): return false
	for hole in pockets:
		if v.distance_to(hole)<.103: return false
	for j in 16:
		if j!=ignore and balls[j].visible and pos[j].distance_to(v)<2.*R+.001: return false
	return true

func placement_preview(h):
	var pt=pointer(h.game,h.cursor)
	var valid=clear_at(pt,false,0)
	var tint=h.MINT if valid else Color("ff696a")
	var r=12.
	if absf(pt.x)<1.55 and absf(pt.y)<.85:
		r=h.cursor.distance_to(h.game.cam.unproject_position(base.to_global(xyz(pt)+Vector3.RIGHT*R)))
	h.draw_circle(h.cursor,r,Color(1.,.96,.79,.84) if valid else Color(1.,.2,.16,.36))
	h.draw_circle(h.cursor,r+2,tint,false,2.,true)
	if !valid:
		for k in [-1,1]: h.draw_line(h.cursor+Vector2(-6,k*6),h.cursor+Vector2(6,-k*6),tint,2.,true)

func finish_practice():
	if potted.has(8):
		result=1 if on_eight and first_hit==8 and !scratch else -1
	elif !practice_group and !scratch:
		for n in potted:
			if Rules.group_for(n):
				practice_group=Rules.group_for(n)
				break

func place_white(p):
	scratch=false
	pos[0]=p
	vel[0]=Vector2.ZERO
	balls[0].position=xyz(p)
	balls[0].show()

func pointer(g,p):
	var hit=Plane(Vector3.UP,1.+R).intersects_ray(g.cam.project_ray_origin(p),g.cam.project_ray_normal(p))
	if hit==null: return Vector2(5,5)
	var v=base.to_local(hit)
	return Vector2(v.x,v.z)

func build(g,root,at,index):
	base=g.group(root,at,"Billiards "+str(index+1))
	var stand=g.group(base)
	var trim=g.mat("d19a45",.51,.27,.12)
	var cloth=g.mat("086049" if !index else "075560",0.,.98,.036)
	var cushion=g.mat("0d4738" if !index else "114653")
	g.box(stand,Vector3(0,.728,0),Vector3(3.08,.427,1.692),g.wood)
	for y in [.55,.83,.943]: g.box(stand,Vector3(0,y,0),Vector3(3.117,.029,1.71),trim)
	g.box(stand,Vector3(0,.97,0),Vector3(2.86,.06,1.42),cloth)
	for side in [-1,1]:
		for end in [-1,1]:
			var foot=Vector3(1.197*end,0,.576*side)
			g.cyl(stand,foot+Vector3.UP*.281,.119,.561,g.wood,1.53,12)
			for j in [.07,.168,.479]: g.cyl(stand,foot+Vector3.UP*j,.168,.06,trim)
			g.box(stand,Vector3(.68*end,1.018,.696*side),Vector3(1.18,.055,.068),cushion)
		g.box(stand,Vector3(0,1.,.797*side),Vector3(3.16,.1,.198),g.wood)
		g.box(stand,Vector3(1.471*side,1.,0),Vector3(.204,.1,1.408),g.wood)
		g.box(stand,Vector3(1.379*side,1.018,0),Vector3(.068,.055,1.137),cushion)
		g.box(stand,Vector3(0,.979,.895*side),Vector3(3.163,.013,.019),trim)
		for i in [-3,-2,-1,1,2,3]:
			g.box(stand,Vector3(.337*i,1.052,.756*side),Vector3(.021,.005,.021),g.silk).rotation.y=PI/4
		for i in [-1,0,1]:
			g.box(stand,Vector3(1.453*side,1.052,.335*i),Vector3(.021,.005,.021),g.silk).rotation.y=PI/4
			var p=Vector2(i*1.348,side*.682)
			pockets.append(p)
			var pocket=xyz(p,1.046)
			g.cyl(stand,pocket,.102,.019,g.mat("08070d",0,.98))
			g.hoop(stand,pocket+Vector3.UP*.009,.1,.007,trim)
		var plaque=g.group(stand,Vector3(0,.694,.862*side))
		if side<0: plaque.rotation.y=PI
		g.box(plaque,Vector3.ZERO,Vector3(.793,.161,.03),trim)
		g.box(plaque,Vector3(0,0,.017),Vector3(.762,.134,.01),g.ebony)
		g.label3(plaque,Vector3(0,0,.024),"R O Y A L E    /    0"+str(index+1),.058,"ffdc95")
		g.cyl(stand,Vector3(.83*side,4.268,0),.015,1.04,trim)
	g.rod(stand,Vector3(-1.07,3.78,0),Vector3(1.07,3.78,0),.031,trim)
	for i in [-1,0,1]:
		var lamp=Vector3(i*.852,3.349,0)
		g.cyl(stand,lamp+Vector3.UP*.296,.062,.251,trim)
		g.cyl(stand,lamp+Vector3.UP*.083,.381,.308,g.mat("105243",.32,.22,.19),.292,12)
		g.hoop(stand,lamp-Vector3.UP*.069,.38,.017,trim)
		g.cyl(stand,lamp-Vector3.UP*.082,.359,.014,g.mat("ffebbd",0.,.52,.77))
		g.spot(stand,lamp-Vector3.UP*.12,Vector3(i*.904,0,0),"ffefce",3.46,4.41,39,false).light_specular=.042
	g.batch(stand)
	for i in 16:
		var ball=g.group(base)
		var dye=ShaderMaterial.new()
		dye.shader=preload("res://scripts/billiard_ball.gdshader")
		dye.set_shader_parameter("enamel",Color(COLORS[i if i<=8 else i-8]))
		dye.set_shader_parameter("striped",i>8)
		g.orb(ball,Vector3.ZERO,Vector3.ONE*R,dye)
		if i:
			g.cyl(ball,Vector3.UP*.036,.019,.005,g.silk,1.,20)
			g.label3(ball,Vector3.UP*.040,str(i),.026,"171222",0,false).rotation.x=-PI/2
			g.cyl(ball,Vector3.DOWN*.036,.019,.005,g.silk,1.,20)
			g.label3(ball,Vector3.DOWN*.040,str(i),.026,"171222",0,false).rotation.x=PI/2
		else:
			for axis in [Vector3.UP,Vector3.RIGHT,Vector3.FORWARD]:
				for s in [-1,1]: g.orb(ball,axis*R*.973*s,Vector3.ONE*.004,g.wine)
		balls.append(ball)
		pos.append(Vector2.ZERO)
		vel.append(Vector2.ZERO)
	cue=g.group(base)
	g.rod(cue,Vector3.ZERO,Vector3(-1.26,.18,0),.008,g.silk,1.89)
	g.rod(cue,Vector3(-.81,.116,0),Vector3(-1.35,.193,0),.014,g.wood,1.26)
	g.rod(cue,Vector3.ZERO,Vector3(.012,-.002,0),.008,g.teal)
	bridge=g.group(base)
	var npc=g.group(bridge,Vector3.ZERO,"Jules")
	var leather=g.mat("282232",.13,.56,.23)
	shooter.build(g,npc,leather)
	g.rod(npc,Vector3(-.64,.077,.166),Vector3(-.36,.016,.079),.063,g.ebony,.71)
	g.rod(npc,Vector3(-.393,.02,.089),Vector3(-.356,.012,.08),.049,g.silk,.93)
	g.orb(npc,Vector3(-.315,.008,.063),Vector3(.081,.034,.054),leather)
	for i in 4:
		g.rod(npc,Vector3(-.3,.014,.026+i*.022),Vector3(-.191-i*.011,-.026,.005+i*.041),.013,leather,.78)
	g.rod(npc,Vector3(-.349,.009,.042),Vector3(-.274,.025,-.025),.017,leather,.8)
	reset()

func xyz(p,y=1.+R):
	return Vector3(p.x,y,p.y)

func reset():
	follow=0.
	cancel()
	rolling=false
	scratch=false
	result=0
	practice_group=0
	potted={}
	shots=0
	sunk=0
	pos[0]=Vector2(-.73,0)
	var order=[1,9,3,10,8,6,2,12,5,14,11,7,13,15,4]
	var k=0
	for row in 5:
		for col in row+1:
			pos[order[k]]=Vector2(.456+.0667*row,(col-row*.5)*.077)
			k+=1
	for i in 16:
		balls[i].show()
		balls[i].basis=Basis.IDENTITY
		vel[i]=Vector2.ZERO
		balls[i].position=xyz(pos[i])

func view(g):
	g.aim_pos=base.to_global(Vector3(0,3.077,1.024))
	g.aim_rot=Vector3(-1.13,base.global_rotation.y,0)
	g.aim_fov=57

func cancel():
	aiming=false
	cue.hide()
	cue.scale.x=1.
	bridge.hide()
	shooting_guest=0
	rival=false

func show_cue(d,power,opponent=true,guest_id=0):
	rival=opponent
	shooting_guest=guest_id
	cue.visible=!d.is_zero_approx()
	cue.rotation.y=-d.angle()
	cue.position=xyz(pos[0]-d*(.062+.225*power))
	bridge.visible=opponent and cue.visible
	bridge.rotation.y=cue.rotation.y
	bridge.position=xyz(pos[0])
	cue.scale.x=1.
	if bridge.visible:
		if guest_id:
			cue.scale.x=shooter.stance(pos[0],d.normalized())
		shooter.set_player(guest_id!=0)
		shooter.pose(.225*power)

func follow_through(v):
	origin=pos[0]
	stroke=v.normalized()
	follow=.24
	cue.rotation.y=-stroke.angle()
	cue.show()

func remote_cue(g,dt):
	var i=g.lounge.pools.find(self)
	var m=g.lounge.duels.states[i]
	# World snapshots include our own previous aim. Replaying it as a rival
	# would skip local mouse tracking and the power charge below.
	if m.phase!="play" or m.hand or m.players[m.turn]==g.party.me: return false
	var info=g.party.positions.get(m.players[m.turn],[])
	if !info or info[0]!="coin": return false
	var pose=info[3]
	var keys=g.party.Pose
	if keys.SEATS[pose[keys.SEAT]]!="pool"+str(i) or !pose[keys.CUE]: return false
	var a=(pose[keys.CUE]-1)*.001
	if rival: a=lerp_angle(-cue.rotation.y,a,1.-exp(-24.*dt))
	show_cue(Vector2.RIGHT.rotated(a),pose[keys.PULL]*.01,true,m.players[m.turn])
	if shooter.player: shooter.player.set_appearance(pose.slice(keys.LOOK))
	return true

func direction(g,p):
	var hit=Plane(Vector3.UP,1.+R).intersects_ray(g.cam.project_ray_origin(p),g.cam.project_ray_normal(p))
	if hit==null: return Vector2.ZERO
	var v=base.to_local(hit)
	return (Vector2(v.x,v.z)-pos[0]).normalized()

func click(g,p,pressed):
	if rolling or scratch or result or sunk==15: return
	if pressed:
		aiming=true
		charge=0.
	elif aiming:
		cancel()
		var d=direction(g,p)
		if d.is_zero_approx(): return
		g.lounge.games.play(g,d*(1.46+4.44*charge))

func strike(g,v):
	aiming=false
	follow_through(v)
	on_eight=practice_group!=0 and Rules.remaining(self,practice_group)==0
	potted={}
	first_hit=0
	cushions={}
	rail=false
	vel[0]=v
	rolling=true
	shots+=1
	if g.zone=="coin": g.sfx("tap",-4,.93)

func tick(g,dt):
	if follow>0:
		follow=maxf(0.,follow-dt)
		var t=1.-follow/.24
		cue.position=xyz(origin+stroke*(.043-.164*smoothstep(.24,1.,t)-.076*(1.-smoothstep(0.,.16,t))))
		if bridge.visible: shooter.pose((origin-Vector2(cue.position.x,cue.position.z)).dot(stroke)-.062)
		if !follow: cancel()
	if !rolling:
		if g.party.online and remote_cue(g,dt): return
		if g.lounge.current==self and g.seat.begins_with("pool") and !g.transitioning and !g.actions.wheel and !g.watch_up and sunk<15 and g.hud.cursor.x>=0 and g.lounge.duels.can_aim(g):
			if aiming: charge=minf(1.,charge+dt*.93)
			var d=direction(g,g.hud.cursor)
			show_cue(d,charge if aiming else 0.,false)
		else: cancel()
		return
	energy=0.
	var start=pos.duplicate()
	var count=ceili(dt*240.)
	for n in count: step(dt/count)
	if g.zone=="coin" and energy>.44: g.sfx("tap",clampf(-19.+energy*2.,-19,-9),1.27)
	rolling=false
	for i in 16:
		if !balls[i].visible: continue
		var travel=pos[i]-start[i]
		if travel.length_squared()>.00000000001:
			var axis=Vector3(travel.y,0,-travel.x).normalized()
			balls[i].basis=(Basis(axis,travel.length()/R)*balls[i].basis).orthonormalized()
		balls[i].position=xyz(pos[i])
		if vel[i].length_squared()>.0001: rolling=true
	# Scratch leaves the white off the table pending the next shooter's click.

func step(dt):
	for i in 16:
		if !balls[i].visible: continue
		var p=pos[i]+vel[i]*dt
		for k in pockets.size():
			if p.distance_squared_to(pockets[k])<.0081:
				potted[i]=k
				balls[i].hide()
				vel[i]=Vector2.ZERO
				if i: sunk+=1
				else: scratch=true
				break
		if !balls[i].visible: continue
		for axis in 2:
			if absf(p[axis])>HALF[axis]-R:
				if i>0: cushions[i]=true
				if first_hit: rail=true
				p[axis]=signf(p[axis])*(HALF[axis]-R)
				vel[i][axis]=-signf(p[axis])*absf(vel[i][axis])*.84
		pos[i]=p
		vel[i]=vel[i].move_toward(Vector2.ZERO,.65*dt)
		for j in i:
			if !balls[j].visible: continue
			var offset=pos[i]-pos[j]
			if offset.length_squared()>=4.*R*R: continue
			var normal=offset.normalized()
			var correction=normal*(R-offset.length()*.5)
			pos[i]+=correction
			pos[j]-=correction
			var impulse=maxf(0.,(vel[j]-vel[i]).dot(normal))*.97
			if j==0 and !first_hit and impulse>.0001: first_hit=i
			energy=maxf(energy,impulse)
			vel[i]+=impulse*normal
			vel[j]-=impulse*normal

func draw(h):
	var g=h.game
	if cue.visible and !rival and !rolling:
		var start=g.cam.unproject_position(balls[0].global_position)
		var d=direction(g,h.cursor)
		var end=pos[0]
		for i in 180:
			end+=d*.018
			if abs(end.x)>HALF.x-R or abs(end.y)>HALF.y-R: break
			var blocked=false
			for j in range(1,16):
				if balls[j].visible and pos[j].distance_to(end)<2.*R: blocked=true
			if blocked: break
		var screen=g.cam.unproject_position(base.to_global(xyz(end)))
		h.draw_dashed_line(start,screen,Color("fff8d4a9"),1.9,6.)
		h.draw_circle(screen,10,h.HONEY,false,1.5,true)
	if g.lounge.duels.panel(h,self): return
	h.plate(28,161,208,74)
	h.type_at(28,181,208,"PRACTICE   •   %d shots"%shots,14,h.HONEY,h.bold)
	var stat="Open table"
	if practice_group:
		var left=Rules.remaining(self,practice_group)
		stat=(("Solids" if practice_group==1 else "Stripes")+"   •   %d left"%left) if left else "On the 8-ball"
	if result: stat="Rack won" if result>0 else "Rack lost"
	h.type_at(28,210,208,stat,18,h.IVORY,h.bold)
	h.button(28,245,208,40,"R    Rack again","rebet",false,!rolling,h.PANEL,16)
	var line="Aim with mouse    •    Hold left click for power    •    Release to shoot"
	if rolling: line="Balls in motion"
	elif result:
		line=("Rack won" if result>0 else "Early 8-ball or foul on the 8   •   Rack lost")+"   •   R to rack again"
	elif scratch:
		placement_preview(h)
		line="Scratch   •   Click anywhere on clear felt to place the cue ball"
	elif !aiming:
		line=("Clear your group, then the 8" if practice_group else "First pot sets solids or stripes")+"   •   Hold for power   •   Early 8 loses"
	elif aiming: line="Power   %d%%      •      Release to shoot      •      Right-click to cancel"%roundi((1.46+charge*4.44)/5.9*100)
	h.plate(339,735,762,49)
	h.type_at(339,759,762,line,17,h.IVORY,h.bold)
	if aiming: h.draw_rect(Rect2(402,779,636*(1.46+charge*4.44)/5.9,4),h.MINT)
