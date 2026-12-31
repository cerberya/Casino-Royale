extends RefCounted
# Every match has a single referee on the host. "turn" indexes the two seats.
static func blank(version=0):
	return {"version":version,"phase":"free","players":[],"names":[],"stake":0,"turn":0,
		"groups":[0,0],"left":[501,501],"visit":501,"count":0,"hand":0,"opening":true,
		"message":"","winner":-1,"called":0,"pocket":-1,"target":0,"safety":false}

static func group_for(ball):
	if ball==8 or ball<=0: return 0
	return 1 if ball<8 else 2

static func remaining(pool,group):
	var n=0
	for j in range(1,16):
		if group_for(j)==group and pool.balls[j].visible: n+=1
	return n

static func target(m,pool):
	var group=m.groups[m.turn]
	if !group:
		return 0 if remaining(pool,1)+remaining(pool,2)>0 else 8
	return group if remaining(pool,group)>0 else 8

static func legal(n,goal):
	if goal==8: return n==8
	return n>0 and n!=8 and (!goal or group_for(n)==goal)

static func finish(m,winner,why):
	m.phase="done"
	m.winner=winner
	m.message=why

static func dart(m,board):
	var score=board.scores.back()
	var r=Vector2(board.target.x,board.target.y).length()
	var double_hit=r<=.0175 or (r>=.439 and r<=.464)
	var next=m.left[m.turn]-score
	m.count+=1
	if next==0 and double_hit:
		m.left[m.turn]=0
		finish(m,m.turn,"Checked out on "+("bull" if score==50 else "double "+str(score/2)))
		return
	var bust=next<2
	m.message=m.names[m.turn]+(" busts   •   Back to "+str(m.visit) if bust else "   •   "+str(score)+" scored")
	m.left[m.turn]=m.visit if bust else next
	if bust or m.count==3:
		m.turn=1-m.turn
		m.visit=m.left[m.turn]
		m.count=0

static func rack(m,pool):
	var other=1-m.turn
	var pots=pool.potted
	var eight=pots.has(8)
	var foul=""
	var scored=pots.size()-int(pots.has(0))
	# Eligibility is locked at the start of the stroke, even on a combination.
	if eight and (m.opening or m.target!=8):
		finish(m,other,"Early 8-ball   •   Rack lost")
		return
	if m.opening:
		# House options are fixed so the next player can shoot immediately.
		if !pots.has(0) and !scored and pool.cushions.size()<4:
			pool.reset()
			m.turn=other
			m.message="Illegal break   •   Re-racked"
			return
		m.opening=false
		if pots.has(0):
			m.hand=1
			m.turn=other
			m.message="Break scratch   •   Ball in hand"
		else:
			if !scored: m.turn=other
			m.message="Open table   •   Pot a ball to claim a group"
		return
	if pots.has(0): foul="Scratch"
	elif !pool.first_hit: foul="No contact"
	elif !legal(pool.first_hit,m.target): foul="Wrong ball first"
	elif !scored and !pool.rail: foul="No cushion after contact"
	if eight:
		if foul: finish(m,other,foul+" on the eight")
		else: finish(m,m.turn,"Eight pocketed")
		return
	# First legal pot in physical order claims the group on an open table.
	var made=0
	for n in pots:
		if n>0 and n!=8 and legal(n,m.target):
			made=n
			break
	if foul:
		m.hand=1
		m.turn=other
		m.message=foul+"   •   Ball in hand"
	elif !m.safety and made:
		if !m.groups[m.turn]:
			m.groups[m.turn]=group_for(made)
			m.groups[other]=3-m.groups[m.turn]
		m.message=("Solids" if m.groups[m.turn]==1 else "Stripes")+"   •   Made the "+str(made)+"   •   Shoot again"
	else:
		m.turn=other
		m.message="Safety" if m.safety else "Turn passes"

# NPCs choose a point on the board or a line of centers and use exactly
# the same flight, collisions, pocket test and foul adjudication as guests.
static func dart_aim(m,board,rng):
	var n=m.left[m.turn]
	var sector=20
	var radius=.273
	if n==50:
		radius=0.
	elif n<=40 and n%2==0:
		sector=n/2
		radius=.451
	elif n<=60:
		sector=n-40 if n>40 else (1 if n%4==1 or n==3 else 3)
		if n==3: sector=1
		radius=.365
	elif n<=100:
		sector=clampi(ceili((n-40)/3.),8,20)
		if (n-sector*3)%2: sector+=1
	var angle=board.ORDER.find(sector)*PI/10.
	var scatter=.023 if radius>.43 else .035
	var p=Vector2(sin(angle),cos(angle))*radius+Vector2(rng.randfn(0,scatter),rng.randfn(0,scatter))
	return p.limit_length(.57)

static func path_clear(pool,a,b,skip):
	for j in range(1,16):
		if j==skip or !pool.balls[j].visible: continue
		var p=pool.pos[j]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))<pool.R*2.: return false
	return true

static func plan(m,pool,rng):
	if m.opening: return [Vector2(5.7,rng.randf_range(-.14,.14)),0,-1]
	var best=INF
	var answer=[]
	var goal=target(m,pool)
	var white=pool.pos[0]
	for j in range(1,16):
		if !pool.balls[j].visible or !legal(j,goal): continue
		var p=pool.pos[j]
		for k in pool.pockets.size():
			var hole=pool.pockets[k]
			var out=(hole-p).normalized()
			var ghost=p-out*pool.R*2.
			var line=ghost-white
			var cosine=line.normalized().dot(out)
			if cosine<.25 or abs(ghost.y)>.628 or abs(ghost.x)>1.31: continue
			var cost=line.length()+.7*p.distance_to(hole)+2.5*(1.-cosine)
			if !path_clear(pool,white,ghost,j): cost+=12.
			if !path_clear(pool,p,hole,j): cost+=5.
			if cost>=best: continue
			best=cost
			var speed=clampf(1.2+sqrt(1.3*(line.length()+p.distance_to(hole)/(cosine*cosine))),1.8,4.35)
			answer=[line.normalized().rotated(rng.randfn(0,.012))*speed,j,k]
		if best>10. and path_clear(pool,white,p,j):
			best=10.
			answer=[(p-white).normalized()*2.91,j,0]
		if !answer: answer=[(p-white).normalized()*2.66,j,0]
	return answer
