extends RefCounted

# One lift per press. The prop advances its contents independently of the pose.
var held=""
var source=0
var start=[]
var origin=Vector2.ZERO
var moving=false
var pile=0

func clear():
	held=""
	source=0
	start=[]
	moving=false
	pile=0

func press(g,id,key):
	if g.drag_t>0 or g.service.stage=="sip": return
	g.action(id)
	if (id=="smoke" and g.drag_t>0) or (id=="sip" and g.service.stage=="sip"):
		held=id
		source=key

func release(e):
	if e is InputEventKey and !e.pressed and (e.keycode==source or (e.keycode==KEY_X and held=="smoke")):
		held=""
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and !e.pressed and source==-1:
		held=""

func tick(g):
	if !held: return
	if g.actions.wheel or g.actions.active or g.watch_up or g.cheers.partner:
		held=""
		return
	if held=="sip" and g.service.stage!="sip": held=""
	if held=="smoke" and g.drag_t<=0:
		held=""
		if g.lit and g.drags_used>=g.MAX_DRAGS: g.put_out()

func editable(g):
	var live=g.party.live
	return g.seat=="roulette" and g.bank.state=="idle" and !g.transitioning and !g.paused and (!g.party.online or !(live.locked or live.running() or live.inspect))

func grab(g,p):
	if !editable(g): return false
	var spot=g.felt_spot(p)
	if spot==null: return false
	pile=0
	for chip in g.bank.chips:
		if chip[0]==spot[0] and chip[1]==spot[1]: pile+=chip[2]
	if !pile: return false
	start=spot
	origin=p
	moving=false
	return true

func motion(p):
	if start and p.distance_to(origin)>6.: moving=true

func drop(g,p):
	if !start: return
	motion(p)
	var from=start
	var drag=moving
	clear()
	if !editable(g): return
	var to=g.felt_spot(p)
	if to==null: return
	if !drag and to==from:
		g.felt_click(p)
		return
	if to==from: return
	var changed=false
	for chip in g.bank.chips:
		if chip[0]==from[0] and chip[1]==from[1]:
			chip[0]=to[0]
			chip[1]=to[1]
			changed=true
	if !changed: return
	g.bank.pick=to[0]
	if to[0]==9: g.bank.number=to[1]
	g.browse=false
	g.mark_bet()
	if g.party.online: g.party.live.edit(g,"place")
	g.sfx("chip",-3,1.17)

func draw(h):
	if !moving: return
	h.anchor(0,0,true)
	var g=h.game
	var p=h.cursor
	var spot=g.felt_spot(p)
	var target="Release to cancel"
	if spot!=null:
		target=h.bet_name(spot[0],spot[1])
		var q=g.cam.unproject_position(g.r_table.global_position+g.chip_position(spot[0],spot[1]))
		h.draw_circle(q,22,h.MINT,false,2,true)
	h.draw_texture_rect(h.chip,Rect2(p-Vector2(15,15),Vector2(30,30)),false)
	var x=clampf(p.x-129,8,1174)
	var y=maxf(4,p.y-65)
	h.plate(x,y,258,39)
	h.type_at(x,y+19,258,g.Bank.money(pile)+"   →   "+target,16,h.HONEY,h.bold)
