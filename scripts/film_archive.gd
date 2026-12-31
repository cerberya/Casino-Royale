extends RefCounted
const TITLES=["Charade","Night of the Living Dead","Metropolis","His Girl Friday","Nosferatu","All Quiet on the Western Front","House on Haunted Hill","The General","The Last Man on Earth","Carnival of Souls","The Cabinet of Dr. Caligari","The Phantom of the Opera"]
const YEARS=[1963,1968,1927,1940,1922,1930,1959,1926,1964,1962,1920,1925]
const ATLAS=preload("res://art/cinema/one_sheets.png")
const PAIR=preload("res://art/cinema/silent_pair.png")
const FRAME=preload("res://art/cinema/marquee_case.glb")
const TIN=preload("res://art/cinema/archive_tin.glb")
const DISPLAY=[-8.57,5.73,8.57,-5.73]
var posters=[]
var order=[2,10,11,3]
var tins=[]
var shelf=[]
var carrying=-1
var loaded=-1
var screens=[]
var held
var picked_up=0.
var label

static func code(i):
	return "print:%02d"%(i+1)

static func index(id):
	if !id.begins_with("print:"): return -1
	var i=id.substr(6).to_int()-1
	return i if i>=0 and i<TITLES.size() and code(i)==id else -1

func build(g,r):
	var gold=g.cinema.palace.gilt
	for i in TITLES.size():
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=ATLAS
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mat.uv1_scale=Vector3(.196,.494,1)
		mat.uv1_offset=Vector3((i%5)*.2+.002,floori(i/5.)*.5+.003,0)
		if i>=10:
			mat.albedo_texture=PAIR
			mat.uv1_scale=Vector3(.495,.994,1)
			mat.uv1_offset=Vector3((i-10)*.5+.0025,.003,0)
		screens.append(mat)
	for i in DISPLAY.size():
		var x=DISPLAY[i]
		var frame=g.group(r,Vector3(x,1.69,15.17),"One sheet")
		frame.add_child(FRAME.instantiate())
		for y in [-1.17,1.17]:
			g.bulb(frame,Vector3(0,y,.65),"ffc875",1.05,2.2)
		posters.append(g.sheet(frame,Vector3.BACK*.126,1.76,2.63,screens[order[i]],true))
		g.zone_spot(r,"poster_"+str(i),Vector3(x,1.69,15.33),"Change poster",2.76)
		g.cinema.floorplan.block(Vector2(x,15.13),Vector2(1.28,.49))
	var rack=g.group(r,Vector3(0,3.6,13.08),"Film library")
	rack.rotation.y=PI
	g.box(rack,Vector3(0,1.27,-.16),Vector3(7.64,2.54,.24),g.ebony)
	g.box(rack,Vector3(0,1.075,0),Vector3(7.65,.13,.51),gold)
	g.box(rack,Vector3(0,.53,-.05),Vector3(7.6,1.,.4),g.wood)
	g.box(rack,Vector3(0,1.957,.04),Vector3(7.62,.094,.45),gold)
	g.label3(rack,Vector3(0,2.249,.018),"R O Y A L E     •     F I L M    A R C H I V E",.212,"ffd38b")
	g.cinema.floorplan.block(Vector2(0,13.12),Vector2(3.99,.67),true)
	for j in 3: g.bulb(rack,Vector3((j-1)*2.59,2.04,.94),"ffdfad",1.16,3.1)
	for i in TITLES.size():
		var x=(i-5.5)*.622
		var loc=Vector3(x,1.411,.079)
		shelf.append(loc)
		var tin=g.group(rack,loc,"Print %02d"%(i+1))
		tin.scale=Vector3.ONE*.89
		tins.append(tin)
		tin.add_child(TIN.instantiate())
		g.sheet(tin,Vector3(0,.014,.062),.149,.222,screens[i],true)
		g.label3(tin,Vector3(0,-.129,.063),"Nº %02d    •    %d"%[i+1,YEARS[i]],.026,"651920",0,false)
		g.box(rack,Vector3(x,1.075,.259),Vector3(.59,.104,.018),g.ebony)
		var caption=g.label3(rack,Vector3(x,1.075,.274),TITLES[i],.055,"ffda97",0,false)
		caption.pixel_size=minf(.055,.93/TITLES[i].length())/80.
		g.box(rack,Vector3(x+.311,1.51,.002),Vector3(.03,.85,.301),gold)
		g.zone_spot(r,"print_"+str(i),Vector3(-x,5.05,12.98),"Pick up "+TITLES[i],1.92)
	held=g.group(g,Vector3(.24,-.221,-.529),"Carried print")
	held.rotation=Vector3(-.36,-.27,-.13)
	held.scale=Vector3.ONE*.49
	held.add_child(TIN.instantiate())
	# The flask grip straddles the two lips of the can.
	var palm=g.group(held,Vector3(.215,-.052,0),"Edge grip")
	palm.scale=Vector3.ONE*2.27
	palm.rotation.z=-.217
	var hand=g.rig_hand(palm,"flask")
	g.shirt_arm(hand,Vector3(.27,-.19,.36))
	label=g.sheet(held,Vector3(0,.014,.062),.149,.222,screens[0],true)
	held.visible=false
	g.label3(r,Vector3(-2.75,4.495,9.58),"35 mm   •   LOAD PRINT",.095,"ffce85",0,false)

func set_posters(values):
	if !(values is Array) or values.size()!=posters.size(): return
	for value in values:
		if !(value is int) or value<0 or value>=TITLES.size(): return
	order=values.duplicate()
	for i in posters.size(): posters[i].material_override=screens[order[i]]

func cycle(g,i):
	if i<0 or i>=posters.size(): return
	var next=(order[i]+1)%TITLES.size()
	order[i]=next
	posters[i].material_override=screens[next]
	if g.party.server: g.party.broadcast("table",["billboards",order])
	g.sfx("card",-7)
	g.notify("%s   •   %d"%[TITLES[next],YEARS[next]])

func prompt(g,id,default_text):
	if id=="dimmer":
		var lights=g.cinema.auditorium.interior
		return "House lights   •   "+lights.SETTINGS[lights.setting]+"   /   Turn dial"
	if id.begins_with("poster_"): return "Change poster   •   "+TITLES[order[id.get_slice("_",1).to_int()]]
	if id.begins_with("print_"):
		var i=id.get_slice("_",1).to_int()
		if i==carrying: return "Return "+TITLES[i]
		if i==loaded: return "In projector   •   "+TITLES[i]
		if carrying>=0: return "Swap for "+TITLES[i]
	if id=="arc_lamp":
		if carrying>=0: return "Load "+TITLES[carrying]
		if loaded>=0: return "Unload "+TITLES[loaded]
		return "Check film projector"
	return default_text

func use(g,id):
	var s=g.cinema.screening
	if id=="stalls_door":
		g.cinema.auditorium.interior.open=true
		if g.party.online: g.party.command("table",["cinema","doors",0])
		g.sfx("tap",-7,.62)
		return
	if id.begins_with("poster_"):
		var slot=id.get_slice("_",1).to_int()
		if g.party.online and !g.party.server: g.party.command("table",["cinema","poster",slot])
		else: cycle(g,slot)
		return
	if !s.master(g):
		g.notify("The Party host handles film prints.")
		return
	if id.begins_with("print_"):
		var i=id.get_slice("_",1).to_int()
		if loaded==i:
			g.notify("Unload this print at the projector.")
			return
		carrying=-1 if carrying==i else i
		if carrying>=0:
			label.material_override=screens[carrying]
			picked_up=g.clock
		g.notify("Print returned" if carrying<0 else TITLES[i]+"   •   E at the brass projector")
		g.sfx("clink",-8,.77)
	elif carrying>=0:
		if s.video and index(s.video)<0:
			g.notify("Stop YouTube in U before loading a print.")
			return
		s.programme.current="Archive"
		s.programme.votes.clear()
		s.programme.ticket+=1
		s.programme.failed_at=0.
		s.suspended=false
		s.change(g,code(carrying),0.,true)
		s.programme.sync(g)
		g.sfx("tap",-4,.82)
		g.notify("Threading   •   "+TITLES[carrying])
		carrying=-1
	elif loaded>=0:
		s.programme.advance(g,s)
		g.sfx("clink",-8)
		g.notify("Print returned to the archive.")
	else: g.notify("Choose a canister on the shelf behind you.")
	update(g)

func update(g):
	var i=index(g.cinema.screening.video)
	if loaded!=i:
		if loaded>=0: tins[loaded].position=shelf[loaded]
		loaded=i
		if i>=0: tins[i].position=Vector3(-2.8,1.379,4.04)
	for j in tins.size(): tins[j].visible=j!=carrying
	held.visible=carrying>=0 and g.zone=="cinema" and g.seat=="floor" and !g.cinema.screening.panel.open and !g.watch_up and !g.actions.active and !g.actions.wheel and !g.drag_t and g.snacks.active<0 and g.service.stage!="sip"
	if held.visible:
		if held.get_parent()!=g.cam: held.reparent(g.cam,false)
		var lift=smoothstep(0.,.4,g.clock-picked_up)
		held.position=Vector3(.20,-.174+.005*sin(g.clock*2.4)-.35*(1.-lift),-.529)
		held.rotation.z=lerpf(-.57,-.13,lift)
