extends RefCounted
const Props=preload("res://scripts/pocket_props.gd")
const Look=preload("res://scripts/appearance.gd")
const CENTER=Vector2(720,405)
const LABELS=["Flip lighter","Cigarette pack","Shuffle deck","Check time","Sip drink","Light up","Flip coin","Flask","Spin revolver","Sunglasses","Open beer"]
const BEER=10
const SHADES=9
var slice_angle=TAU/LABELS.size()
var wheel=false
var index=-1
var active=0
var t=0.
var sets={}
var prop
var cached_mouse=Vector2.ZERO
var pickup=false
var owner
var coin_rng=RandomNumberGenerator.new()

func _init():
	coin_rng.randomize()

func reset():
	if active==2 and !pickup and owner:
		owner.paper.show()
		owner.cigarette.get_node("Cigarette axis").show()
		owner.cigarette.hide()
	if prop: prop.root.hide()
	active=0
	t=0.
	pickup=false
	wheel=false
	index=-1

func menu(g,on):
	wheel=on
	index=-1
	g.sync_mouse()
	if on and !g.playing_test:
		cached_mouse=g.get_viewport().get_mouse_position()
		g.get_viewport().warp_mouse(CENTER)
	elif !on and !g.playing_test and g.seat!="floor":
		g.get_viewport().warp_mouse(cached_mouse)

func hint(g,i):
	if i==-1: return "Choose an action"
	if i==SHADES and !g.dressing.saved[Look.SHADES]: return "Choose sunglasses in the suite wardrobe"
	if i==8 and !g.club.midway.won: return "Win at the Level II shooting range"
	if i==1 and g.cigarette.visible: return "Put it out with X first"
	if i==3 and !g.watch: return "Equip a watch first"
	if i==4 and !g.service.carrying(): return "Order at the bar first"
	if i==5 and g.drags_used>=g.MAX_DRAGS: return "Put it out with X first"
	return ""

func choose(g,i):
	var notice=hint(g,i)
	menu(g,false)
	if i<0: return
	if notice:
		g.notify(notice)
		return
	if i==SHADES:
		g.dressing.toggle_shades(g)
		return
	if i==1 and g.using_pipe:
		g.draw_pipe()
		g.notify("C    Light pipe      •      X    Stow")
		return
	if i>=3 and i<6:
		g.action(["watch","sip","smoke"][i-3])
		return
	owner=g
	active=Props.BEER if i==BEER else ((4+coin_rng.randi_range(0,1)) if i==6 else (i-1 if i>=7 else i+1))
	var finish=g.vending.finish(active)
	if sets.has(active) and sets[active].skin!=finish:
		sets[active].root.queue_free()
		sets.erase(active)
	if !sets.has(active):
		var built=Props.new()
		built.setup(g,g.cam,active,true,finish)
		sets[active]=built
	prop=sets[active]
	prop.root.show()
	t=0.
	pickup=false
	prop.first_person(g,0.)
	g.sfx("card",-15,.81)

func handle(g,e):
	var key=e.keycode if e is InputEventKey and e.pressed and !e.echo else 0
	var click=e is InputEventMouseButton and e.pressed
	if wheel:
		if g.seat in ["floor","sofa"] and (key==KEY_B or (click and e.button_index==MOUSE_BUTTON_LEFT and e.position.distance_to(CENTER)<102)):
			menu(g,false)
			g.library.reader.open(g)
		elif key in [KEY_ESCAPE,KEY_TAB] or (click and e.button_index==MOUSE_BUTTON_RIGHT): menu(g,false)
		elif key in [KEY_0,KEY_KP_0,KEY_K]: choose(g,SHADES)
		elif key==KEY_G: choose(g,BEER)
		elif key>=KEY_1 and key<=KEY_9: choose(g,key-KEY_1)
		elif key in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN]:
			index=posmod(index+(-1 if key in [KEY_LEFT,KEY_UP] else 1),LABELS.size()) if index>=0 else 0
		elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: choose(g,index)
		elif e is InputEventMouseMotion or (click and e.button_index==MOUSE_BUTTON_LEFT):
			var d=e.position-CENTER
			index=-1 if d.length()<102 else posmod(roundi((d.angle()+PI*.5)/slice_angle),LABELS.size())
			if click: choose(g,index)
		g.hud.queue_redraw()
		return true
	if active:
		if key==KEY_TAB:
			reset()
			menu(g,true)
		elif key in [KEY_ESCAPE,KEY_E] or (click and e.button_index==MOUSE_BUTTON_RIGHT): reset()
		elif active==1 and click and e.button_index==MOUSE_BUTTON_LEFT:
			if t<.72: t=.72
			else: t=.175
		elif key!=0 and key not in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT]:
			reset()
			return false
		elif e is InputEventMouseMotion and g.seat in ["floor","sofa","film"]: return false
		return true
	if key!=KEY_TAB or g.vending.opened or g.watches.opened or g.watch_up or g.wrist_phase>0: return false
	if g.drag_t>0 or g.service.stage=="sip" or g.tap_time>=0 or g.lever_held or g.transitioning>0:
		g.notify("Finish your current action first.")
		return true
	menu(g,true)
	return true

func tick(g,dt):
	if !active: return
	var before=t
	t=minf(1.,t+dt/(2.95 if prop.is_case() else Props.DURATION[active]))
	prop.first_person(g,t)
	if active==Props.BEER:
		var seconds=t*Props.DURATION[active]
		var prev=before*Props.DURATION[active]
		if prev<prop.beer.POP and seconds>=prop.beer.POP:
			g.sfx("chip",-8,1.45)
			g.sfx("fire",-14,1.3)
		for beat in [1.38,1.98,2.61]:
			if prev<beat and seconds>=beat: g.sfx("water",-22,1.48)
		if prev<prop.beer.EMPTY and seconds>=prop.beer.EMPTY: g.buzz.consume(0)
		if prev<4.17 and seconds>=4.17: g.sfx("clink",-13,.84)
	if active==1:
		for beat in [.232,.756]:
			if before<beat and t>=beat: g.sfx("chip",-15,1.39 if beat<.5 else 1.05)
		if before<.28 and t>=.28: g.sfx("fire",-16,1.15)
	if active==2:
		if prop.is_case():
			for beat in [.178,.883]:
				if before<beat and t>=beat: g.sfx("chip",-16,.86 if beat<.5 else .74)
		else:
			for beat in [.374,.514]:
				if before<beat and t>=beat: g.sfx("tap",-10,1.22)
		if t>=.47 and t<.62:
			var reach=smoothstep(.47,.62,t)
			g.cigarette.show()
			g.paper.hide()
			g.cigarette.get_node("Cigarette axis").hide()
			g.cigarette.position=Vector3(.23,-.19,-.29).lerp(prop.root.transform*prop.pickup_point(),reach)
			g.cigarette.quaternion=Quaternion(Vector3(-.076,.022,-.069).normalized(),Vector3(-.14,-1,-.03).normalized())
		if t>=.62:
			if !pickup:
				pickup=true
				g.cigarette.show()
				g.paper.show()
				g.cigarette.get_node("Cigarette axis").show()
				g.sfx("card",-14,1.24)
			var rise=Vector3(.026,.009,.012) if prop.is_case() else Vector3(.024,.041,.022)
			var start=prop.root.transform*prop.pickup_point()+rise*smoothstep(.62,.727,t)
			var pull=smoothstep(.646,.836,t)
			var settle=smoothstep(.82,.998,t)
			var target=Vector3(.134,.037,-.304)
			g.cigarette.position=start.lerp(target,pull).lerp(Vector3(.154,-.063,-.386),settle)
			var angle=Quaternion(Vector3(-.076,.022,-.069).normalized(),Vector3(-.14,-1,-.03).normalized())
			g.cigarette.quaternion=angle.slerp(Quaternion(Vector3.BACK,-.11),smoothstep(.8,1.,t))
	if active==3:
		if t>.317 and t<.639 and int(before*35)!=int(t*35): g.sfx("card",-19,.87+t*.45)
		if before<.805 and t>=.805: g.sfx("tap",-13,.96)
	if active==7:
		for beat in [.202,.355,.605]:
			if before<beat and t>=beat: g.sfx("card",-15,.68)
		for beat in [.519,.803]:
			if before<beat and t>=beat: g.sfx("chip",-14,.77 if beat<.6 else .91)
		if before<.92 and t>=.92: g.sfx("tap",-16,.68)
	if active==6:
		if before<.243 and t>=.243: g.sfx("chip",-15,1.09)
		if before<.539 and t>=.539:
			g.buzz.consume(0)
			g.sfx("tap",-17,.68)
		if before<.796 and t>=.796: g.sfx("chip",-15,.81)
	if active in [4,5] and ((before<.217 and t>=.217) or (before<.64 and t>=.64)):
		g.sfx("chip",-15,1.42 if t<.5 else .9)
	if t>=1.:
		if active==2: g.notify("C    Light cigarette      •      X    Discard")
		reset()

func screen(h):
	var g=h.game
	if !wheel:
		var label=["","Click to flip     •     Right click to stow","Taking a cigarette","Shuffling the deck","Heads" if t>=.64 else "In the air","Tails" if t>=.64 else "In the air","Taking a swig","Golden Six     •     Right click to stow","Royale Lager"][active]
		h.plate(489,715,462,49)
		h.type_at(489,740,462,label,18,h.HONEY,h.bold)
		return
	h.draw_rect(Rect2(0,0,1440,810),Color("0806109a"))
	h.draw_circle(CENTER,298,Color("120f18dc"),true,-1,true)
	for r in [102,109,288,298]:
		h.draw_arc(CENTER,r,0,TAU,144,h.HONEY if r in [102,298] else h.EDGE,1.55,true)
	var worn=g.dressing.saved[Look.WORN]
	for i in LABELS.size():
		var a=-PI*.5+i*slice_angle
		var shape=PackedVector2Array()
		for k in 2:
			for j in 29:
				var ang=a+(j/28.-.5)*(slice_angle-.024)*(1 if !k else -1)
				shape.append(CENTER+Vector2.from_angle(ang)*(285 if !k else 112))
		var enabled=hint(g,i)==""
		h.draw_colored_polygon(shape,Color("235852") if i==index and enabled else (Color("512838") if i==index else Color("271821e8")))
		var ink=h.HONEY if enabled else Color("947975")
		var p=CENTER+Vector2.from_angle(a)*197
		glyph(h,i,p+Vector2(0,-18),ink)
		var name=LABELS[i]
		if i==SHADES and enabled: name="Take off shades" if worn else "Put on shades"
		if i==8 and !enabled: name="Range prize"
		if i==1 and g.vending.equipped[1]>=5: name="Bent Briar" if g.using_pipe else "Cigarette case"
		if i==5: name=("Puff pipe" if g.lit else "Light pipe") if g.using_pipe else ("Take a drag" if g.lit else "Light up")
		h.type_at(p.x-91,p.y+27,182,name,15,h.IVORY if enabled else ink,h.bold)
		h.type_at(p.x-91,p.y+52,182,"G" if i==BEER else ("0" if i==SHADES else str(i+1)),14,ink,h.bold)
	h.star(720,362,16,h.HONEY)
	var books=g.seat in ["floor","sofa"]
	h.type_at(616,408,208,("Books · %d"%g.library.reader.borrowed.size() if g.library.reader.borrowed else "Books") if books else "Pockets",31,h.IVORY,h.serif)
	h.type_at(623,444,194,"B    /    R E A D" if books else "T A B    /    C L O S E",13,h.HONEY,h.bold)
	var line=hint(g,index)
	if index==SHADES and !line:
		line=("Take off" if worn else "Put on")+"    •    "+Look.SUN_NAMES[g.dressing.saved[Look.SHADES]]
	h.plate(457,729,526,46)
	h.type_at(457,752,526,line if line else "Click to use     •     1 – 9, 0, G   Quick select",18,h.IVORY,h.bold)

func glyph(h,i,p,c):
	var edge=func(x,y,u,v): h.draw_line(p+Vector2(x,y),p+Vector2(u,v),c,2.6,true)
	match i:
		BEER:
			for s in [-1,1]:
				edge.call(5*s,-21,5*s,-9)
				edge.call(5*s,-9,11*s,-2)
				edge.call(11*s,-2,11*s,22)
			edge.call(-7,-23,7,-23)
			edge.call(-11,22,11,22)
			edge.call(-11,2,11,2)
			edge.call(-11,16,11,16)
			h.star(p.x,p.y+9,5,c)
		SHADES:
			var classic=h.game.dressing.saved[Look.SHADES]>=5
			edge.call(-7,-5,7,-5)
			if !classic: edge.call(-15,-11,15,-11)
			for side in [-1,1]:
				edge.call(29*side,-9,34*side,-9)
				var lens=PackedVector2Array()
				for j in 32:
					var a=TAU*j/32.
					var x=cos(a)
					var y=sin(a)
					if classic:
						x=signf(x)*pow(absf(x),.54)
						y=signf(y)*pow(absf(y),.54)
					lens.append(p+Vector2(side*(17+12*x),11*y+(0. if classic else 3*x*maxf(0.,y))))
				h.draw_colored_polygon(lens,Color(c,.22))
				lens.append(lens[0])
				h.draw_polyline(lens,c,3.2 if classic else 2.4,true)
				edge.call(17*side,-5,21*side,-5)
		0:
			h.draw_rect(Rect2(p+Vector2(-12,-4),Vector2(29,31)),c,false,2.7,true)
			edge.call(-12,-4,-31,-13)
			edge.call(-31,-13,-26,-25)
			edge.call(-26,-25,-6,-15)
			edge.call(-6,-15,-12,-4)
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-3,-11),p+Vector2(5,-32),p+Vector2(12,-11),p+Vector2(5,-7)]),c)
		1:
			if h.game.using_pipe:
				h.draw_arc(p+Vector2(15,4),12,0,PI,20,c,2.6,true)
				for side in [3,27]: edge.call(side,4,side,-12)
				edge.call(3,-12,27,-12)
				edge.call(3,-6,27,-6)
				edge.call(4,8,-10,2)
				edge.call(-10,2,-22,-11)
				edge.call(-22,-11,-32,-11)
				return
			if h.game.vending.equipped[1]>=5:
				for j in [-1,1]:
					h.draw_rect(Rect2(p+Vector2(-32 if j<0 else 2,-22),Vector2(30,42)),c,false,2.2,true)
				for j in 4: edge.call(8+j*6,-15,8+j*6,13)
				edge.call(4,5,30,5)
				h.star(p.x-17,p.y,11,c)
				return
			h.draw_rect(Rect2(p+Vector2(-19,-12),Vector2(38,41)),c,false,2.6,true)
			for j in 4: edge.call(-12+j*8,-12,-12+j*8,-20 if j!=2 else -32)
			edge.call(-19,-4,19,-4)
			h.type_at(p.x-20,p.y+11,40,"CR",17,c,h.serif)
		2:
			for j in [-1,0,1]:
				var pt=p+Vector2(11*j,abs(j)*4)
				var corners=PackedVector2Array()
				for v in [Vector2(-15,-23),Vector2(15,-23),Vector2(15,23),Vector2(-15,23),Vector2(-15,-23)]: corners.append(pt+v.rotated(j*.39))
				h.draw_polyline(corners,c,2.5,true)
			h.type_at(p.x-12,p.y,24,"♠",20,c,h.sans)
		3:
			h.draw_circle(p,19,c,false,2.6,true)
			for j in [-1,1]: h.draw_rect(Rect2(p+Vector2(-10,23*j-5),Vector2(20,10)),c)
			edge.call(0,0,0,-13)
			edge.call(0,0,10,4)
		4:
			edge.call(-25,-17,25,-17)
			for j in [-1,1]:
				edge.call(25*j,-17,0,8)
				edge.call(0,27,17*j,27)
			edge.call(0,8,0,27)
			edge.call(-14,-6,14,-6)
			edge.call(3,-8,21,-28)
			h.draw_circle(p+Vector2(12,-18),5,c)
		8:
			edge.call(-34,-16,13,-16)
			edge.call(-34,-16,-34,-7)
			edge.call(-34,-7,8,-7)
			edge.call(13,-16,26,13)
			edge.call(26,13,16,17)
			edge.call(16,17,8,-7)
			h.draw_circle(p+Vector2(1,-3),8,c,false,2.,true)
			h.draw_rect(Rect2(p+Vector2(-13,-19),Vector2(17,16)),c)
		7:
			h.draw_rect(Rect2(p+Vector2(-19,-14),Vector2(38,39)),c,false,2.6,true)
			h.draw_rect(Rect2(p+Vector2(-8,-24),Vector2(16,10)),c,false,2.6,true)
			h.type_at(p.x-20,p.y+6,40,"CR",16,c,h.serif)
		6:
			for r in [17,22]: h.draw_circle(p,r,c,false,2.3,true)
			h.type_at(p.x-20,p.y,40,"CR",17,c,h.serif)
		5:
			h.draw_rect(Rect2(p+Vector2(-25,5),Vector2(50,10)),c,false,2.5,true)
			edge.call(10,5,10,15)
			for j in [-1,1]:
				var points=PackedVector2Array()
				for k in 18: points.append(p+Vector2(-17+j*5+sin(k*.32)*4,-k*1.6))
				h.draw_polyline(points,c,2.,true)
