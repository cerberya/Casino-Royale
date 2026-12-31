extends Node3D

# The bowl floor is the common reference for the ashes and the cigarette tip.
const BED=.022
const HITS=[.47,.72]
const PRESS=1.08
const LET_GO=1.34
const STOW=1.93
const RETURN=1.29
var chips=[]
var spent
var flakes=[]
var tip=Vector3.ZERO

static func stations(g):
	return {
		"blackjack":[g.b_table,Vector3(.817,1.031,.531)],
		"roulette":[g.r_table,Vector3(.57,1.054,.799)],
		"baccarat":[g.bac_table,Vector3(.64,1.081,.888)],
		"toss":[g.oracle.root,Vector3(.56,1.074,.483)],
		"holdem":[g.poker.table,Vector3(.706,.982,.823)],
		"pool0":[g.lounge.pools[0].base,Vector3(.383,1.052,.796)],
		"pool1":[g.lounge.pools[1].base,Vector3(.383,1.052,.796)]}

# Guest seats rotate around the local player's view. Keep each guest's dish
# on the nearest rail, clear of that seat's coaster.
static func guest_point(g,id,slot):
	var side=1. if slot%2==0 else -1.
	match id:
		"holdem":
			var angle=g.poker.ANGLES[slot]
			return Vector3(2.02*sin(angle),1.08,1.25*cos(angle))
		"baccarat":
			return Vector3([-1.87,-1.14,1.14,1.87][slot],1.08,.28 if slot in [0,3] else .89)
		"pool0","pool1": return Vector3(-.39,1.051,.797)
		"toss":
			var angle=side*[2.16,2.61,1.71,1.24][slot/2]
			return Vector3(sin(angle)*1.337,1.144,cos(angle)*1.337)
		_:
			var bj=id=="blackjack"
			var w=1.41 if bj else 1.54
			return Vector3(side*(.96 if slot in [2,3] else w),1.071 if bj else 1.055,[-.45,-.80,-.013,.497][slot/2])

func build(g,parent,p):
	name="Royale ashtray"
	parent.add_child(self)
	position=p
	var dish=g.group(self)
	var enamel=g.mat("10353c",.32,.21,.08)
	var brass=g.mat("e8af61",.62,.23,.21)
	var inside=g.mat("273036",.1,.6,.08)
	g.cyl(dish,Vector3.UP*.006,.091,.012,g.ebony,1.08,32)
	g.cyl(dish,Vector3.UP*.014,.1,.012,brass,1.05,32)
	g.cyl(dish,Vector3.UP*.017,.104,.009,enamel,1.,32)
	g.cyl(dish,Vector3.UP*.021,.086,.002,inside,1.,32)
	g.hoop(dish,Vector3.UP*.022,.061,.00165,brass)
	g.hoop(dish,Vector3.UP*.033,.092,.017,enamel)
	g.hoop(dish,Vector3.UP*.048,.093,.003,brass)
	# Faceted brass flutes and four paired cigarette rests.
	for i in 32:
		var a=TAU*i/32.
		var v=Vector3(sin(a),0,cos(a))
		var trim=g.box(dish,v*.106+Vector3.UP*.029,Vector3(.005,.02,.005),brass)
		trim.rotation.y=a
		if i%8==0:
			for s in [-1.,1.]:
				var tab=g.box(dish,v*.092+v.cross(Vector3.UP)*s*.015+Vector3.UP*.051,Vector3(.013,.014,.036),brass)
				tab.rotation.y=a
	g.batch(dish)
	g.label3(self,Vector3.UP*.0226,"CR",.048,"daba79").rotation.x=-PI/2
	var ash=[g.mat("98948a"),g.mat("cec5b4"),g.mat("5b5550")]
	for j in 2:
		var bits=g.group(self)
		for i in 7:
			var chip=g.box(bits,Vector3.ZERO,Vector3(.006,.003,.008)*(1.+.17*(i%3)),ash[i%3])
			chips.append(chip)
		bits.hide()
		flakes.append(bits)
	spent=g.group(self,Vector3.ZERO,"Stub")
	g.rod(spent,Vector3.ZERO,Vector3.RIGHT*.041,.008,g.silk,1.,16)
	g.rod(spent,Vector3.RIGHT*.019,Vector3.RIGHT*.022,.0082,brass,1.,16)
	g.rod(spent,Vector3.RIGHT*.041,Vector3.RIGHT*.048,.008,ash[2])
	spent.hide()

static func beat(t):
	var bounce=0.
	for hit in HITS:
		bounce+=smoothstep(hit-.094,hit,t)*(1.-smoothstep(hit,hit+.11,t))
	return bounce

static func reach(t,tap):
	return smoothstep(0.,.386,t)*(1.-smoothstep(.855 if tap else 1.425,RETURN if tap else STOW,t))

func animate(g,t,before,tap,lit,length):
	var knock=beat(t)
	var press=0. if tap else smoothstep(.829,PRESS,t)
	var twist=sin(TAU*smoothstep(PRESS,LET_GO,t))
	tip=Vector3(-.022+.012*twist, BED+(.138-.054*knock)*(1.-press),-.008+.005*twist)
	for j in 2:
		var hit=HITS[j]
		if t<hit or !lit: continue
		if before<hit:
			if g.draw_sound_on: g.sfx("tap",-20,1.19-.17*j)
			flakes[j].show()
		for i in 7:
			var progress=clampf((t-hit-i*.004)/(.122+.008*(i%4)),0.,1.)
			var chip=chips[7*j+i]
			var end=Vector3(.039*cos(i*2.69+j),.003,.034*sin(i*3.51+j))
			chip.position=Vector3(-.022,BED,-.008)+Vector3.UP*.084*(1.-progress*progress)+end*progress
			chip.rotation=Vector3(PI*2.*progress,i*1.1,PI*progress)
	if tap: return
	if before<PRESS and t>=PRESS:
		spent.hide()
		if g.draw_sound_on: g.sfx("tap",-21,.81)
		if lit: g.wisp(to_global(tip),false,g.cam)
	if t>=LET_GO:
		spent.show()
		var fall=smoothstep(LET_GO,LET_GO+.154,t)
		# Roll the filter onto its side and let the crushed end settle inside the lip.
		var size=lerpf(length,minf(.13,length),fall)
		spent.rotation=Vector3(0,PI-.32,lerpf(-1.12,0.,fall))
		spent.scale.x=size/.048
		var contact=Vector3(-.022,BED+.008,-.008).lerp(Vector3(-size*.47,BED+.009,-size*.16),fall)
		spent.position=contact-spent.basis.x*.048
