extends RefCounted
const P=preload("res://scripts/gestures.gd")
const REACH=1.85
const LIFETIME=5.
const LENGTH=1.73
const CONTACT=.81
var pairs={}
var sent=0
var offered=0
var until=0.
var partner=0
var elapsed=0.
var progress=0.
var hits=0

func now():
	return Time.get_ticks_msec()*.001

func reset():
	pairs.clear()
	cancel()

func cancel():
	sent=0
	offered=0
	until=0.
	partner=0
	progress=0.
	elapsed=0.

static func ready(g):
	return g.seat=="floor" and g.screen=="play" and !g.paused and !g.passage and !g.transitioning and g.service.stage=="held" and !g.service.down and !g.watch_up and !g.wrist_phase and !g.actions.active and !g.actions.wheel and !g.drag_t and !g.stream.running

func close(net,a,b):
	if a==b or !net.people.has(a) or !net.people.has(b): return false
	var one=net.positions.get(a,[])
	var two=net.positions.get(b,[])
	if one.size()<4 or two.size()<4 or one[0]!=two[0]: return false
	var distance=one[1].distance_to(two[1])
	return distance>=.65 and distance<=REACH

func available(net,a,b):
	if !close(net,a,b): return false
	for id in [a,b]:
		var s=net.positions[id][3]
		if !s[P.READY] or s[P.GLASS]<0 or s[P.DOWN] or s[P.SEAT]!=0 or s[P.SIP] or s[P.PROP]: return false
	return true

func other(g):
	if !ready(g) or partner or !g.party.online or pairs.has(g.party.me): return 0
	var net=g.party
	if offered and available(net,net.me,offered): return offered
	if sent and until>now() and available(net,net.me,sent): return sent
	var nearest=0
	var best=100.
	for id in net.people:
		if !available(net,net.me,id) or pairs.has(id): continue
		if net.positions[id][3][P.TOAST] not in [0,net.me]: continue
		var delta=net.positions[id][1]-g.walk
		var score=delta.length()+.68*g.cam.global_basis.z.dot(delta.normalized())
		if score<best:
			nearest=id
			best=score
	return nearest

func offer(g):
	var id=other(g)
	if !id:
		g.notify("Stand near a guest with a drink in hand.")
		return
	if sent and now()<until: return
	sent=id
	offered=0
	until=now()+LIFETIME
	g.party.motion=0.

# A toast is a paired gesture. Only a locally confirmed invitation can
# animate this client. Both intents stay in the pose until the glasses part.
func intent():
	if partner: return partner
	return sent if until>now() else 0

func sync(net):
	var t=now()
	for id in pairs.keys():
		var in_progress=partner and id in [partner,net.me]
		if !net.people.has(id) or (!in_progress and pairs[id][1]+.4<=t): pairs.erase(id)
	if partner: return
	offered=0
	if sent and (!available(net,net.me,sent) or until<=t):
		sent=0
		until=0.
	for id in net.positions:
		var target=net.positions[id][3][P.TOAST]
		if !target or !available(net,id,target) or pairs.has(id) or pairs.has(target): continue
		if target==net.me and !sent:
			offered=id
			continue
		if net.positions[target][3][P.TOAST]!=id: continue
		if net.me in [id,target]:
			var other_id=target if id==net.me else id
			if sent!=other_id or !ready(net.g): continue
			begin(net.g,id,target)
			return
		begin(net.g,id,target)

func begin(g,a,b):
	var end=now()+LENGTH
	pairs[a]=[b,end]
	pairs[b]=[a,end]
	if g.party.me in [a,b]:
		cancel()
		partner=b if a==g.party.me else a
		g.toast_time=0.

func curve(t):
	return smoothstep(.08,CONTACT,t)*(1.-smoothstep(1.03,LENGTH,t))

func guest_lift(net,id):
	if !pairs.has(id): return 0.
	var match_data=pairs[id]
	if !close(net,id,match_data[0]): return 0.
	return progress if id==partner else curve(LENGTH+now()-match_data[1])

# Both rims touch at the same midpoint, even with two different glass heights.
func rim_target(net,id,drink):
	var p=net.positions[id][1]
	var q=net.positions[pairs[id][0]][1]
	var side=(q-p).cross(Vector3.UP).normalized()
	var center=(p+q)*.5
	center.y-=.169
	return center+side*net.g.service.RIM[drink]*.96

func tick(g,dt):
	if !g.party.online: return
	if until and now()>=until:
		sent=0
		offered=0
		until=0.
	if !partner: return
	var net=g.party
	if !close(net,net.me,partner) or !ready(g) or !pairs.has(net.me):
		cancel()
		return
	var prev=elapsed
	elapsed+=dt
	progress=curve(elapsed)
	var look=net.positions[partner][1]-g.walk
	var a=atan2(-look.x,-look.z)
	var turn=smoothstep(0.,.53,elapsed)*(1.-smoothstep(1.14,LENGTH,elapsed))
	g.cam.rotation.y=lerp_angle(g.yaw,a,turn)
	g.cam.rotation.x=lerp_angle(g.pitch,-.22,turn)
	if prev<CONTACT and elapsed>=CONTACT:
		g.sfx("clink",-10,.98)
		hits+=1
	if elapsed>=LENGTH: cancel()

func prompt(h):
	var g=h.game
	if !g.party.online or g.seat!="floor": return
	if partner:
		h.plate(592,636,256,50)
		h.type_at(592,661,256,"Cheers!",27,h.HONEY,h.serif)
		return
	var id=other(g)
	if !id: return
	var who=g.party.people[id]
	var message="Y    CHEERS    •    "+who
	if sent==id: message="Waiting for "+who+"…"
	if offered==id: message="Y    CHEERS    •    Join "+who
	h.plate(503,551,434,50,Color("0c3936ed") if offered==id else h.PANEL,h.HONEY)
	h.type_at(503,576,434,message,19,h.HONEY,h.bold)
