extends RefCounted
const Rules=preload("res://scripts/parlour_rules.gd")
const KINDS=["chess","checkers"]
const DESKS=[Vector3(-4.5,1.02,-7.16),Vector3(4.5,1.02,-7.16)]
var ui=preload("res://scripts/parlour_panel.gd").new()
var active=""
var index=0
var mode=""
var boards=[Rules.new(),Rules.new(true)]
var owners=[[],[]]
var versions=[0,0]
var game
var pick=-1
var options=[]
var promote=[]
var think=0.
var message=""
var mounts=[]
var drawn=[[],[]]
var pieces=[[],[]]
const Motion=preload("res://scripts/board_motion.gd")
var motion=[Motion.new(),Motion.new()]

func reset(g):
	active=""
	mode=""
	game=null
	for i in 2:
		boards[i]=Rules.new(i==1)
		owners[i]=[]
		versions[i]=0
		place(g,i,boards[i])

func place(g,i,b):
	motion[i].finish(g,self,i)
	rebuild(g,i,b)
	motion[i].light(g,self,i)

func rebuild(g,i,b):
	if mounts.size()<=i: return
	var old=drawn[i]
	if !old:
		old.resize(64)
		pieces[i].resize(64)
	for k in 64:
		var man=b.cells[k]
		if old[k]==man: continue
		old[k]=man
		if pieces[i][k]: pieces[i][k].queue_free()
		pieces[i][k]=null
		if !man: continue
		var root=g.group(mounts[i],Vector3(k%8-3.5,0,k/8-3.5)*.104+Vector3.UP*.04)
		pieces[i][k]=root
		var dye=g.mat("241722") if man<0 else (g.wine if i else g.silk)
		if i:
			for j in absi(man):
				g.cyl(root,Vector3.UP*(.015+j*.027),.043,.027,dye,1,16)
				g.hoop(root,Vector3.UP*(.029+j*.027),.032,.003,g.gold)
		else:
			var n=absi(man)
			var h=[0,.069,.091,.114,.084,.132,.149][n]
			g.cyl(root,Vector3.UP*.013,.04,.023,dye,.9,12)
			g.cyl(root,Vector3.UP*(.019+h*.5),.032,h,dye,.42,12)
			g.cyl(root,Vector3.UP*h,.028,.009,g.gold)
			if n==4:
				g.cyl(root,Vector3.UP*(h+.023),.033,.043,dye,1,12)
				for j in 6:
					g.box(root,Vector3(.026,h+.052,0).rotated(Vector3.UP,j*PI/3),Vector3(.014,.019,.015),dye).rotation.y=j*PI/3
			elif n==2: g.box(root,Vector3(0,h+.024,signi(man)*-.016),Vector3(.038,.051,.064),dye).rotation.x=.37*signi(man)
			else: g.orb(root,Vector3.UP*(h+.026),Vector3(.026,.034 if n==3 else .026,.026),dye)
			if n>=5:
				g.cyl(root,Vector3.UP*(h+.062),.01,.036,g.gold)
				if n==6:
					g.box(root,Vector3.UP*(h+.064),Vector3(.052,.012,.014),g.gold)
				else:
					for j in 7: g.orb(root,Vector3(.024,h+.053,0).rotated(Vector3.UP,j*TAU/7),Vector3(.007,.015,.007),g.gold)
			if n==2:
				for s in [-1,1]: g.cyl(root,Vector3(s*.012,h+.058,0),.009,.027,dye,.15,7)
			if n==3:
				g.cyl(root,Vector3.UP*(h+.058),.017,.025,dye,.1)

func open(g,kind):
	active=kind
	clear_pick()
	index=maxi(KINDS.find(kind),0)
	mode=""
	game=null
	message=""
	g.controls.clear()
	g.stream.stop()
	g.sync_mouse()

func clear_pick():
	pick=-1
	options=[]
	promote=[]
	think=0.

func start(g,id):
	clear_pick()
	message=""
	mode=id
	if id=="party":
		game=boards[index]
		send(g,"join")
	else:
		game=Rules.new(index==1)
		place(g,index,game)

func close(g):
	g.aim_pos=g.walk
	g.aim_rot=Vector3(g.pitch,g.yaw,0)
	g.aim_fov=60.
	g.transitioning=.34
	if mode=="party": send(g,"leave")
	place(g,index,boards[index])
	mode=""
	active=""
	game=null
	clear_pick()
	g.sync_mouse()

func can_move(g):
	if !game or game.result or motion[index].started>=0: return false
	if mode=="party":
		var seats=owners[index]
		return seats.size()==2 and seats[0 if game.side==1 else 1]==g.party.me
	return mode=="solo" or game.side==1

func tick(g):
	for i in 2: motion[i].tick(g,self,i)
	if active in KINDS:
		motion[index].camera(g,self)
		motion[index].light(g,self,index)
	elif active=="records": g.library.deck.camera(g)
	if motion[index].started>=0: return
	if !game or mode!="npc" or game.side!= -1 or game.result: return
	if !think: think=g.clock+.64
	if g.clock>=think:
		var m=game.npc()
		if m: move(g,m)

func move(g,m):
	if mode=="party": send(g,"move",m)
	elif game.play(m):
		motion[index].begin(g,self,index,game)
	clear_pick()

func select(g,k):
	if !can_move(g): return
	if promote: return
	var matching=options.filter(func(m):return m[1]==k)
	if matching.size()>1:
		promote=matching
	elif matching:
		move(g,matching[0])
	else:
		pick=k if game.cells[k]*game.side>0 and pick!=k else -1
		options=game.legal().filter(func(m):return m[0]==pick) if pick>=0 else []

func send(g,cmd,m=[]):
	g.party.command("table",["library","board",[index,cmd,versions[index],m]])

func packet(i):
	var b=boards[i]
	return ["parlour",i,versions[i],owners[i],b.cells,b.side,b.rights,b.ep,b.chain,b.result,b.last,b.log]

func publish(g,i):
	versions[i]+=1
	refresh(g,i)
	for who in g.party.people:
		if who!=1: g.party.send(who,"table",packet(i))

func depart(g,who):
	for i in 2:
		if who in owners[i]:
			owners[i]=[]
			boards[i]=Rules.new(i==1)
			publish(g,i)

func request(g,who,msg):
	if !(msg is Array) or msg.size()!=4 or !(msg[0] is int) or msg[0] not in [0,1] or !(msg[1] is String): return
	var i=msg[0]
	var b=boards[i]
	var seats=owners[i]
	if msg[1]=="leave":
		if who in seats: depart(g,who)
		return
	var pos=[g.zone,g.walk] if who==1 else g.party.positions.get(who,[])
	if !pos or pos[0]!="library" or pos[1].distance_to(g.roots.library.to_global(DESKS[i]))>3.35: return
	if msg[1]=="join":
		if who in owners[1-i] or who in seats: return
		if seats.size()>=2:
			g.party.send(who,"table",packet(i))
			return
		seats.append(who)
	elif msg[1]=="move":
		if msg[2]!=versions[i] or seats.size()!=2 or seats[0 if b.side==1 else 1]!=who: return
		if !(msg[3] is Array) or msg[3].size()!=3 or !msg[3].all(func(x):return x is int): return
		if !b.play(msg[3]): return
	else: return
	publish(g,i)

func valid(d):
	if d.size()!=12 or !(d[1] is int) or d[1] not in [0,1] or !(d[2] is int): return false
	if !(d[3] is Array) or d[3].size()>2 or !d[3].all(func(x):return x is int): return false
	if !(d[4] is Array) or d[4].size()!=64: return false
	for k in 64:
		var p=d[4][k]
		if !(p is int) or p< -6 or p>6: return false
		if d[1]==1 and absi(p)>2: return false
		if d[1]==0 and absi(p)==1 and (k<8 or k>55): return false
	if !d[1] and (d[4].count(6)!=1 or d[4].count(-6)!=1): return false
	for i in [5,6,7,8]:
		if !(d[i] is int) or d[i]< -1 or d[i]>63: return false
	if d[5] not in [-1,1] or !(d[9] is String) or d[9].length()>60: return false
	if !(d[10] is Array) or d[10].size() not in [0,3] or !d[10].all(func(x):return x is int and x>=0 and x<64): return false
	if !(d[11] is Array) or d[11].size()>8: return false
	for row in d[11]:
		if !(row is Array) or row.size()!=2 or row[0] not in [-1,1] or !(row[1] is String) or row[1].length()>20: return false
	return true

func receive(g,d):
	if g.party.server or !valid(d): return
	var i=d[1]
	if d[2]<versions[i]: return
	versions[i]=d[2]
	owners[i]=d[3]
	var b=boards[i]
	b.cells=d[4]
	b.side=d[5]
	b.rights=d[6]
	b.ep=d[7]
	b.chain=d[8]
	b.result=d[9]
	b.last=d[10]
	b.log=d[11]
	refresh(g,i)

func refresh(g,i):
	if active==KINDS[i]:
		if mode!="party" and game: return
		if mode=="party":
			if owners[i].is_empty():
				mode=""
				game=null
				message="The other player left the table."
			else:
				game=boards[i]
			clear_pick()
	if boards[i].last: motion[i].begin(g,self,i,boards[i])
	else: place(g,i,boards[i])
