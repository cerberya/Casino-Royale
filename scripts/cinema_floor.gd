extends RefCounted
# All walkable geometry on this floor is in the frame of the west foyer arch.
const Interior=preload("res://scripts/palace_interior.gd")
const RISE=5.4
const LIP=29.
const FOOT=39.8
const DECK=3.6
const TOE=12.8
const TOP=5.6
const EDGE=7.55
const EYE=1.72
const HALF_WIDTH=41.
const NORTH=14.7
const DEPTH=9.
const CENTER=(NORTH+LIP)*.5
const COURT=11.
const FRONT=10.
var door_gap=0.
var stalls=[]
var balcony=[]

func place(r,foyer):
	r.rotation.y=PI*.75
	r.position=foyer.position+Vector3(-8.9,RISE,7.9)-r.basis*Vector3.BACK*FOOT

func block(center,half,high=false):
	var rect=Rect2(center-half,half*2.)
	if high: balcony.append(rect)
	else: stalls.append(rect)

func from_foyer(g):
	var r=g.roots.cinema
	var p=r.to_local(g.walk)
	if p.z>FOOT+.42: return
	if absf(p.x)>1.4:
		p.z=FOOT+.42
		g.walk=r.to_global(p)
	elif p.z<FOOT:
		g.show_zone("cinema")
		g.intro=0.
		g.walk=r.to_global(p)
		move(g,Vector3.ZERO)

func reachable(r,eye,spot):
	var p=r.to_local(eye)
	# Keep the stair rails, ticket wall and projection windows solid to interaction.
	if absf(p.x)>EDGE and absf(p.x)<COURT and p.z>TOP and p.z<TOE: return false
	if spot[0]=="box_office": return p.z>9.65 and p.x< -1.7
	if spot[0]=="concessions": return p.z>9.5 and p.x>1.7
	if spot[0]=="stalls_door": return absf(p.x)<1.85 and door_gap<1.32
	if spot[0].begins_with("poster_"): return p.z>15.15
	if spot[0].begins_with("print_") or spot[0] in ["arc_lamp","dimmer"]: return p.z>9.78 and absf(p.x)<3.94 and p.y>4.

	if spot[0]=="return_reel": return p.z<7.1
	if spot[0] in ["prix","moon","projector"]: return p.z>8.5 and absf(p.x)<3.95
	if spot[0]=="film": return p.z<8. and absf(p.x)<EDGE and !(p.y<3. and p.z>Interior.INSIDE_Z-.24 and absf(p.x)<1.12)
	return true

func slide(p,d,blocks):
	var x=p.x+d.x
	for b in blocks:
		if p.z<=b.position.y+.0001 or p.z>=b.end.y-.0001: continue
		if p.x<=b.position.x+.0001 and x>b.position.x: x=b.position.x
		elif p.x>=b.end.x-.0001 and x<b.end.x: x=b.end.x
	var z=p.z+d.z
	for b in blocks:
		if x<=b.position.x+.0001 or x>=b.end.x-.0001: continue
		if p.z<=b.position.y+.0001 and z>b.position.y: z=b.position.y
		elif p.z>=b.end.y-.0001 and z<b.end.y: z=b.end.y
	return Vector3(x,p.y,z)

func move(g,velocity):
	var r=g.roots.cinema
	var old=r.to_local(g.walk)
	# Round off transform noise when sliding along the stair landings.
	old.z=snappedf(old.z,.0001)
	var d=r.basis.inverse()*velocity
	var p=old+d
	var stair=absf(old.x)>EDGE and absf(old.x)<10.8 and old.z>TOP and old.z<TOE
	var high=old.y>EYE+DECK-.01
	if old.z>LIP and absf(old.x)<1.5:
		p.x=clampf(p.x,-1.4,1.4)
	elif stair:
		p.x=signf(old.x)*clampf(absf(p.x),7.96,10.17)
	elif high:
		p=slide(old,d,balcony)
		p.x=clampf(p.x,-10.17,10.17)
		p.z=clampf(p.z,2.65,13.62)
		if p.z>TOP and absf(p.x)>7.16:
			if old.z<=TOP and absf(p.x)<7.96: p.z=TOP
			elif old.z>TOP: p.x=signf(old.x)*7.16
	else:
		p=slide(old,d,stalls)
		var door=Interior.DOOR_Z
		if absf(p.x)<1.51 and absf(p.z-door)<.36 and absf(p.x)+.26>door_gap:
			if old.z>=door: p.z=maxf(p.z,door+.36)
			else: p.z=minf(p.z,door-.36)
		# Follow the faceted wall below the front edge of the balcony.
		if p.z<2.2 and absf(p.x)<10.8:
			var edge=sqrt(maxf(0.,pow(Interior.RADIUS-.74,2)-pow(minf(0.,p.z),2)))
			p.x=clampf(p.x,-edge,edge)
			if old.z<1.8 and absf(p.x)>7.16: p.z=minf(p.z,1.79)
		p.x=clampf(p.x,-HALF_WIDTH+.5,HALF_WIDTH-.5)
		if absf(p.x)>COURT:
			p.z=clampf(p.z,NORTH-DEPTH+.45,LIP+DEPTH-.45)
		else:
			p.z=maxf(-7.22,p.z)
			if absf(p.x)>1.4: p.z=minf(p.z,28.56)
		if p.z>=1.8 and p.z<TOE and absf(p.x)>7.16 and absf(p.x)<10.8:
			if old.z>=TOE and absf(p.x)<7.96: p.z=TOE
			elif old.z<TOE: p.x=signf(old.x)*7.16
	p.y=EYE
	if p.z>=LIP and absf(p.x)<1.5:
		p.y-=RISE*clampf((p.z-LIP)/(FOOT-LIP),0.,1.)
		if p.z>=FOOT and d.z>0:
			g.show_zone("foyer")
			g.intro=0.
	elif absf(p.x)>EDGE and absf(p.x)<10.8 and p.z>TOP and p.z<TOE:
		p.y+=DECK*(TOE-p.z)/(TOE-TOP)
	elif high or (stair and p.z<=TOP):
		p.y+=DECK
		if p.z>4.32 and p.z<5.52:
			var bank=smoothstep(.84,1.45,absf(p.x))*(1.-smoothstep(5.93,6.54,absf(p.x)))
			p.y+=.72*bank*clampf((p.z-4.32)/.84,0.,1.)
	g.walk=r.to_global(p)

