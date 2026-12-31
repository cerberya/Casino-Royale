extends RefCounted

func input(g,p,e):
	var deck=g.record_player()
	if e is InputEventMouseMotion: g.hud.cursor=e.position
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_E]:
			if p.promote: p.clear_pick()
			else: p.close(g)
		elif e.keycode==KEY_M: g.action("music")
		elif p.active=="records":
			match e.keycode:
				KEY_LEFT,KEY_UP: deck.browse(-1)
				KEY_RIGHT,KEY_DOWN: deck.browse(1)
				KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: action(g,p,"play")
		return
	if !(e is InputEventMouseButton and e.pressed): return
	if e.button_index==MOUSE_BUTTON_RIGHT: p.clear_pick()
	if p.active=="records" and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		deck.browse(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
		return
	if e.button_index!=MOUSE_BUTTON_LEFT: return
	for hit in g.hud.buttons:
		if hit[0].has_point(e.position):
			action(g,p,hit[1])
			return
	if p.active=="records":
		if e.position.x>698 and e.position.y<650: deck.browse(1)
	elif p.game:
		var k=pointed(g,p,e.position)
		if k>=0: p.select(g,k)

func pointed(g,p,pos):
	var m=p.motion[p.index]
	var mount=p.mounts[p.index]
	var k=m.hit(g,mount,pos)
	if p.pick>=0 and p.options.any(func(x):return x[1]==k): return k
	if p.index: return k
	# Let the silhouette above a square be grabbed as well as its base.
	var best=26.
	var hit=k
	for j in 64:
		var man=p.game.cells[j]
		if !man: continue
		var origin=m.spot(j)
		var top=origin+Vector3.UP*[0.,.09,.104,.14,.112,.18,.2][absi(man)]
		var a=g.cam.unproject_position(mount.to_global(origin))
		var b=g.cam.unproject_position(mount.to_global(top))
		var distance=Geometry2D.get_closest_point_to_segment(pos,a,b).distance_to(pos)
		if distance<best:
			best=distance
			hit=j
	return hit

func action(g,p,id):
	if id=="exit":
		p.close(g)
		return
	if p.active=="records":
		var d=g.record_player()
		if id in ["louder","quieter"]: d.gain=clampi(d.gain+(10 if id=="louder" else -10),0,100)
		elif id in ["prev","next"]: d.browse(1 if id=="next" else -1)
		elif !d.busy():
			var track=-1 if id=="stop" else d.focus
			if g.party.online: g.party.command("table",[g.zone,"record",track])
			else: d.choose(g,1,track)
	elif id in ["solo","npc","party"]: p.start(g,id)
	elif id=="menu":
		if p.mode=="party": p.send(g,"leave")
		p.open(g,p.active)
		p.place(g,p.index,p.boards[p.index])
	elif id.begins_with("promote") and p.promote:
		p.move(g,p.promote[int(id.right(1))])

func reverse(g,p):
	return p.mode=="party" and p.owners[p.index].find(g.party.me)==1

func draw(h,p):
	var g=h.game
	if p.active=="records":
		g.record_player().draw(h)
		return
	var b=p.game if p.game else p.boards[p.index]
	var seats=p.owners[p.index]
	var busy=p.motion[p.index].started>=0.
	h.plate(1019,54,387,698,Color("19121af5"),h.EDGE,14)
	h.type_at(1030,95,364,"R O Y A L E    /    L I B R A R Y",14,h.HONEY,h.bold)
	h.type_at(1030,149,364,p.active.capitalize(),43,h.IVORY,h.serif)
	h.banner(1061,196,303)
	if !p.mode:
		h.type_at(1030,249,364,"Choose your opponent",24,h.IVORY,h.serif)
		h.button(1045,298,335,55,"Play both sides","solo")
		h.button(1045,365,335,55,"Play the librarian   ·   NPC","npc",true)
		var text=["Invite a Party guest","Join "+str(g.party.people.get(seats[0],"guest")) if seats else "Join","Watch the Party match"][seats.size()]
		h.button(1045,432,335,55,text if g.party.online else "Two players   ·   Party only","party",false,g.party.online)
		h.type_at(1026,540,372,p.message if p.message else ("English rules   ·   Forced captures" if b.draughts else "Ivory moves first"),17,h.MINT,h.bold)
	elif p.promote:
		h.type_at(1030,257,364,"Promote your pawn",27,h.IVORY,h.serif)
		for i in 4: h.button(1045,305+65*i,335,50,["Queen","Rook","Bishop","Knight"][i],"promote"+str(i))
	else:
		var status=b.colour(b.side)+" to move"
		if busy: status=b.colour(b.log[-1][0])+" moving…"
		elif b.result: status=b.result
		elif p.mode=="party" and seats.size()<2: status="Waiting for a guest"
		elif p.mode=="npc" and b.side<0: status="Librarian thinking…"
		elif b.chain>=0: status="Continue the jump"
		elif !b.draughts and b.checked(b.side): status=b.colour(b.side)+" in check"
		h.type_at(1029,243,367,status,22 if status.length()>22 else 26,h.IVORY,h.serif)
		var sub="You play both sides"
		if p.mode=="npc": sub="You play "+b.colour(1)+"    ·    Librarian plays Black"
		if p.mode=="party":
			sub="A guest can join at this desk."
			if seats.size()==2: sub=g.party.people.get(seats[0],"Guest")+"   /   "+g.party.people.get(seats[1],"Guest")
		h.type_at(1029,283,367,sub,16,h.MINT,h.bold)
		h.plate(1045,317,335,222,h.PANEL,h.EDGE)
		h.type_at(1045,343,335,"R E C E N T   M O V E S",13,h.HONEY,h.bold)
		for i in mini(5,b.log.size()):
			var line=b.log[-i-1]
			h.type_at(1076,381+i*31,112,b.colour(line[0]),17,h.FAINT,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
			h.type_at(1199,381+i*31,154,line[1],18,h.IVORY,h.bold)
		if !b.log: h.type_at(1045,439,335,"Opening position",19,h.FAINT,h.serif)
		h.button(1045,574,335,46,"Leave match" if p.mode=="party" else "Choose game mode","menu")
		if p.can_move(g):
			var hover=pointed(g,p,h.cursor)
			var guide="Select a highlighted square" if p.pick>=0 else "Click a piece to move"
			if hover>=0:
				var kind=absi(b.cells[hover])
				var name=["","Checker","King"][kind] if b.draughts else ["","Pawn","Knight","Bishop","Rook","Queen","King"][kind]
				guide+="    ·    "+name+" "+b.square(hover)
			h.plate(229,745,585,46)
			h.type_at(229,768,585,guide,17,h.HONEY,h.bold)
	h.button(1045,666,335,48,"Esc    Step away","exit",false,true,h.PANEL,18)
