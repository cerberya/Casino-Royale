extends RefCounted
const TABLES=["blackjack","roulette","baccarat","toss","holdem","pool0","pool1"]
const RAIL=[Vector2(1.19,-.427),Vector2(-1.1,-.325),Vector2(.676,-.553),Vector2(-.773,-.51),Vector2(1.243,.152),Vector2(-1.242,.142),Vector2(-1.179,.59)]

static func point(g,seat,slot=-1):
	var pos=RAIL[clampi(slot,0,6)]
	match seat:
		"pool0","pool1":
			return g.lounge.pools[int(seat.right(1))].base.to_global(Vector3([1.025,-1.025,.604,-.604,1.025,-1.025,.604,-.604][slot+1],1.05,.797 if slot<3 else -.797))
		"blackjack":
			if slot<0: pos=Vector2(1.079,.276)
			if slot==1: pos=Vector2(-1.138,-.182)
			if slot==3: pos=Vector2(-.79,-.45)
			return g.b_table.to_global(Vector3(pos.x,1.032,pos.y))
		"baccarat":
			if slot<0: slot=g.party.live.rows[g.party.me].color if g.party.live.rows.has(g.party.me) else 1
			pos=[Vector2(-1.61,.115),Vector2(-.869,.676),Vector2(.869,.676),Vector2(1.61,.115)][clampi(slot,0,3)]
			return g.bac_table.to_global(Vector3(pos.x,1.032,pos.y))
		"roulette":
			# Outside the numbers and wheel, along the narrow felt border.
			var p=Vector2(1.028,.675) if slot<0 else [Vector2(1.31,-.673),Vector2(-1.361,-.65),Vector2(.252,-.67),Vector2(-.25,-.67),Vector2(1.312,.666),Vector2(-1.32,.657),Vector2(-.286,.66)][slot]
			return g.r_table.to_global(Vector3(p.x,1.033,p.y))
		"toss":
			var a=1.12 if slot<0 else [1.76,-1.76,2.91,-2.91,1.51,-1.51,-1.10][slot]
			return g.oracle.root.to_global(Vector3(sin(a)*1.076,1.076,cos(a)*1.076))
		"holdem":
			var a=g.poker.ANGLES[maxi(0,slot)]-(.48 if slot<=0 else .22)
			return g.poker.table.to_global(Vector3(1.56*sin(a),.988,.962*cos(a)))
	return Vector3.ZERO

static func coaster(g,parent):
	var root=g.group(parent,Vector3.ZERO,"Drinks coaster")
	g.cyl(root,Vector3.UP*.003,.093,.006,g.gold,1,40)
	g.cyl(root,Vector3.UP*.006,.088,.004,g.mat("301422",.1,.32),1,40)
	g.hoop(root,Vector3.UP*.008,.077,.002,g.gold)
	g.label3(root,Vector3(0,.009,0),"CR",.047,"ffd693").rotation.x=-PI*.5
	root.hide()
	return root
