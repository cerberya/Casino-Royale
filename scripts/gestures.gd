extends RefCounted
# This array is cosmetic only. No inventory, balance or card data is accepted from other players.
enum { WATCH, RAISE, CIG, USED, DRAW, BREATH, GLASS, FILL, SIP, PROP, TIME, SEAT, SKIN, FLOW, AIM, BUZZ, DOWN, DUAL, READY, TOAST, FOOD, BITE, CUE, PULL }
const SEATS=["floor","blackjack","roulette","baccarat","toss","holdem","pool0","pool1","sofa","darts0","darts1","film","bowl","gallery_game","tickets","putt","darts2"]
const Look=preload("res://scripts/appearance.gd")
const LOOK=24
static var DEFAULT=[-1,0,0,0,0,0,-1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]+Look.DEFAULT
const Skeletons=preload("res://scripts/skeletons.gd")
static var LIMIT=[Skeletons.FIRST+Skeletons.SERIES.size()-1,100,4,5,100,100,5,100,100,8,100,16,7,1,280,100,19,1,1,2147483647,6,104,6284,100]

static func sample(g):
	var s=g.service
	var a=g.actions
	var cig=2 if g.lit else int(g.cigarette.visible and (a.active!=2 or a.pickup))
	if g.using_pipe and cig: cig+=2
	var progress=roundi(a.t*100)
	# Use the idle prop clock for a tap or discard. Table motions send a percentage.
	var discarding=g.flick.pivot and !a.active
	if discarding and g.flick.tray:
		progress=clampi(roundi(100.*g.flick.elapsed/g.flick.duration()),1,100)
	elif discarding:
		progress=maxi(1,roundi(g.flick.elapsed*100))
	elif g.using_pipe and !a.active:
		progress=roundi(g.pipe_light.time*100) if g.pipe_light and g.pipe_light.time<1. else 0
	var angle=0
	var pull=0
	if g.seat in ["pool0","pool1"] and g.lounge.duels.can_aim(g):
		var table=g.lounge.current
		if table.cue.visible and !table.rolling:
			angle=1+roundi(fposmod(-table.cue.rotation.y,TAU)*1000.)
			if table.aiming: pull=roundi(table.charge*100)
	var drink=s.index if s.carrying() else -1
	return [g.watches.worn,roundi(g.wrist_phase*100),cig,g.flick.used if discarding else g.drags_used,
		roundi(100*(1.-g.drag_t/g.DRAG_SECONDS)) if g.drag_t>0 else 0,roundi(100*g.breath),
		drink,roundi(s.filled*100) if drink>=0 else 0,clampi(roundi(s.t*100/1.55),1,100) if s.stage=="sip" else 0,
		a.active,progress,maxi(0,SEATS.find(g.seat)),g.vending.finish(a.active),int(g.stream.running),roundi((g.pitch+1.4)*100),roundi(g.buzz.level*100),(2+s.fire_slot if s.down and s.fire_slot>=0 else int(s.down)),int(s.dual),int(g.cheers.ready(g)),g.cheers.intent(),
		1 if g.snacks.active==0 else maxi(0,g.snacks.active),clampi(roundi(g.snacks.elapsed*100),0,104) if g.snacks.active>=0 else 0,angle,pull]+g.dressing.saved

static func checked(raw):
	if !(raw is Array): return DEFAULT
	if raw.size()==12: raw=raw+[0,0,140]
	if raw.size()==15: raw=raw+[0]
	if raw.size()==16: raw=raw+[0,0,0]
	if raw.size()==19: raw=raw+[0]
	if raw.size()==20: raw=raw+[0,0]
	if raw.size()==22: raw=raw+[0,0]
	if raw.size()==LOOK: raw=raw+Look.DEFAULT
	if raw.size()-LOOK in [5,9,12]: raw=raw+Look.DEFAULT.slice(raw.size()-LOOK)
	if raw.size()!=DEFAULT.size(): return DEFAULT
	var out=[]
	for i in LIMIT.size():
		var v=raw[i]
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(v) or v!=floor(v) or v<DEFAULT[i] or v>LIMIT[i]: return DEFAULT
		out.append(int(v))
	if out[PROP]!=2 and out[SKIN]>4: out[SKIN]=0
	return out+Look.checked(raw.slice(LOOK))
