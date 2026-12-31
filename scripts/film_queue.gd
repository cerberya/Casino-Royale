extends RefCounted
const LIMIT=24
var items=[]
var votes=[]
var needed=1
var current=""
var failed_at=0.
var announced=""
var page=0
var ticket=0

func audience(g):
	if !g.party.online: return [1]
	var ids=[]
	for id in g.party.people:
		var pos=g.party.positions.get(id,[])
		if (g.zone=="cinema" if id==1 else pos and pos[0]=="cinema"): ids.append(id)
	return ids

func data():
	return ["programme",items,votes,needed,current,ticket]

func valid(s,d):
	if d.size()!=6 or !(d[1] is Array) or d[1].size()>LIMIT or !(d[2] is Array) or d[2].size()>8: return false
	if !(d[3] is int) or d[3]<1 or d[3]>5 or !(d[4] is String) or d[4].length()>14 or !(d[5] is int): return false
	for row in d[1]:
		if !(row is Array) or row.size()!=3 or !(row[0] is String) or row[0].length()!=11 or s.parse_id(row[0])=="" or !(row[1] is String) or row[1].length()>14 or !(row[2] is int): return false
	for id in d[2]:
		if !(id is int): return false
	return true

func receive(g,s,d):
	if s.master(g) or !valid(s,d): return
	items=d[1]
	votes=d[2]
	needed=d[3]
	current=d[4]
	ticket=d[5]

func sync(g):
	if g.party.server:
		for id in g.party.people:
			if id!=1: g.party.send(id,"table",data())

func request(g,s,cmd,value=""):
	var args=[cmd,value,ticket]
	if g.party.online: g.party.command("table",["cinema","programme",args])
	else: apply(g,s,1,args)

func note(g,id,text):
	if id==1: feedback(g,text)
	else: g.party.send(id,"table",["booth",text])

func feedback(g,text):
	if g.cinema.screening.panel.open: g.cinema.screening.panel.notice=text
	else: g.notify(text)

func apply(g,s,id,args):
	if !s.master(g) or !(args is Array) or args.size()!=3 or !(args[0] is String) or !(args[1] is String) or !(args[2] is int): return
	var crowd=audience(g)
	if id not in crowd: return
	var code=s.parse_id(args[1])
	match args[0]:
		"add":
			if !code: return
			if code==s.video or items.any(func(row): return row[0]==code): return note(g,id,"That video is already on the programme.")
			if items.size()>=LIMIT: return note(g,id,"The queue is full.")
			items.append([code,g.party.people.get(id,"You"),id])
			if !s.video: advance(g,s)
			else: sync(g)
			note(g,id,"Added to the programme.")
		"vote":
			if !s.video or args[2]!=ticket or id in votes: return
			votes.append(id)
			tally(g,s,crowd,true)
		"remove":
			for i in items.size():
				if items[i][0]==code and (id==1 or id==items[i][2]):
					items.remove_at(i)
					sync(g)
					return
		"length":
			# A guest can be watching while the host is in another room.
			if args[2]==ticket and s.video and !s.duration and (g.zone!="cinema" or s.suspended or s.player.failed) and args[1].length()<16 and args[1].is_valid_float():
				var length=float(args[1])
				if length>=1 and length<=604800: s.duration=length
		"clear":
			if id==1:
				items.clear()
				advance(g,s)

func advance(g,s):
	var row=items.pop_front() if items else ["","",0]
	current=row[1]
	votes=[]
	ticket+=1
	page=0
	announced=""
	failed_at=0.
	s.change(g,row[0],0.,row[0]!="")
	needed=audience(g).size()/2+1
	sync(g)

func tally(g,s,crowd,force=false):
	var previous=votes.size()
	var threshold=crowd.size()/2+1
	votes=votes.filter(func(id): return id in crowd)
	if votes.size()>=threshold:
		advance(g,s)
		return
	if force or votes.size()!=previous or needed!=threshold:
		needed=threshold
		sync(g)

func tick(g,s):
	if !s.video: return
	if s.master(g):
		if g.party.online: tally(g,s,audience(g))
		if s.player.failed and items:
			if !failed_at: failed_at=s.now()
			elif s.now()-failed_at>5.: advance(g,s)
		else: failed_at=0.
	elif !s.duration and s.player.status.get("length",0)>0 and announced!=s.video:
		announced=s.video
		request(g,s,"length",str(s.player.status.length))

func draw(h,s):
	var g=h.game
	var me=g.party.me if g.party.online else 1
	page=clampi(page,0,maxi(0,(items.size()-1)/6))
	h.plate(166,160,768,432,Color("21161d"),h.EDGE,6)
	h.type_at(190,195,303,"Up next   ·   %d"%items.size(),28,h.IVORY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.button(660,177,112,36,"Previous","qprev",false,page>0,h.PANEL,15)
	h.button(782,177,125,36,"Next","qnext",false,(page+1)*6<items.size(),h.PANEL,15)
	var print_id=g.cinema.archive.index(s.video)
	var title=g.cinema.archive.TITLES[print_id] if print_id>=0 else s.video
	h.type_at(190,239,718,"Now    /    "+(title+"     •     "+current if title else "House reels"),17,h.MINT,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	if !items: h.type_at(180,403,740,"Paste a YouTube link below to add a video.",22,h.FAINT,h.serif)
	for i in mini(6,items.size()-page*6):
		var ix=page*6+i
		var row=items[ix]
		var y=269+i*51
		h.draw_line(Vector2(190,y),Vector2(904,y),h.EDGE)
		h.type_at(190,y+24,52,"%02d"%(ix+1),17,h.HONEY,h.bold)
		h.type_at(261,y+24,260,"youtu.be/"+row[0],18,h.IVORY,h.sans,HORIZONTAL_ALIGNMENT_LEFT)
		h.type_at(525,y+24,234,row[1],17,h.FAINT,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		if me==1 or me==row[2]: h.button(788,y+7,116,36,"Remove","drop"+row[0],false,true,h.PANEL,15)
