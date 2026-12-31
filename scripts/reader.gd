extends RefCounted
const VOLUMES=[
	["web","The Holy Bible","World English Bible","5e2031","The Holy\nBible"],
	["1727","The Odyssey","Homer","17453f","The\nOdyssey"],
	["132","The Art of War","Sun Tzu","79402c","The Art\nof War"],
	["2680","Meditations","Marcus Aurelius","253855","Meditations"],
	["1004","The Divine Comedy","Dante Alighieri","462336","The Divine\nComedy"],
	["345","Dracula","Bram Stoker","6d1723","Dracula"],
	["84","Frankenstein","Mary Shelley","234733","Frankenstein"],
	["1184","The Count of Monte Cristo","Alexandre Dumas","332341","The Count of\nMonte Cristo"],
	["1497","The Republic","Plato","1b3749","The\nRepublic"],
	["2701","Moby-Dick","Herman Melville","483423","Moby-Dick"]]
const SAVE="user://royale_library.cfg"
const SIZES=[19,22,25,29,34]
const INK=Color("30201b")
const SEPIA=Color("855229")
var screen=""
var shelf=0
var loaded=-1
var size=1
var entries=[]
var sections=[]
var volume_length=0
var chapter=0
var page=0
var pages=[]
var starts=[]
var config=ConfigFile.new()
var path=SAVE
var query=""
var results=[]
var top=0
var match_pos=-1
var match_length=0
var message=""
var turn=0.
var flip=1
var borrowed=[]
var stacks=false
var pocket=false
var hinge=0.
var closing=false
var old_leaf=[]
var previous_leaf=[]

func save_loans(g):
	config.set_value("reader","loans",borrowed)
	if path and config.save(path)!=OK: message="Could not save the book inventory"
	g.sfx("card",-13,.71)

func carry(g):
	if screen!="read" or !stacks or g.zone!="library": return
	if loaded in borrowed:
		borrowed.erase(loaded)
		message="Returned to the shelves"
		if !borrowed: pocket=false
	else:
		borrowed.append(loaded)
		message="Packed in your pockets   ·   B to read"
	save_loans(g)

func visible_books():
	return borrowed if pocket else range(10)

func shut():
	turn=0.
	closing=true
	hinge=.43

func restore(g):
	if g.playing_test: path=""
	if path and FileAccess.file_exists(path): config.load(path)
	var list=config.get_value("reader","loans",[])
	borrowed=[]
	if list is Array:
		for i in list:
			if i is int and i>=0 and i<10 and i not in borrowed: borrowed.append(i)
	size=clampi(int(config.get_value("reader","size",1)),0,SIZES.size()-1)
	shelf=clampi(int(config.get_value("reader","shelf",0)),0,9)

func open(g,at_stacks=false):
	stacks=at_stacks and g.zone=="library"
	pocket=!stacks and !borrowed.is_empty()
	if pocket and shelf not in borrowed: shelf=borrowed[0]
	closing=false
	hinge=0.
	turn=0.
	g.controls.clear()
	g.cheers.cancel()
	g.stream.stop()
	screen="shelf"
	message=""
	g.sync_mouse()
	g.sfx("card",-14,.84)

func close(g):
	if screen=="read": shut()
	screen=""
	g.sync_mouse()
	g.sfx("card",-14,.73)

func mark():
	var id=VOLUMES[loaded][0]
	var pct=100 if chapter==entries.size()-1 and page+2>=pages.size() else mini(99,floori(100.*(sections[chapter]+starts[page])/volume_length))
	config.set_value(id,"chapter",chapter)
	config.set_value(id,"offset",starts[page])
	config.set_value(id,"read",pct)
	config.set_value("reader","size",size)
	config.set_value("reader","shelf",loaded)
	if path and config.save(path)!=OK: message="Bookmark could not be saved"

func select(g,i):
	if i!=loaded:
		var id=VOLUMES[i][0]
		var data=JSON.parse_string(FileAccess.get_file_as_string("res://art/volume_"+id+".json"))
		if !(data is Array) or !data:
			message="This volume could not be opened"
			return
		loaded=i
		entries=data
		sections.clear()
		volume_length=0
		for entry in entries:
			sections.append(volume_length)
			volume_length+=entry[1].length()
	shelf=i
	query=""
	match_pos=-1
	var key=VOLUMES[i][0]
	show_chapter(g,int(config.get_value(key,"chapter",0)),int(config.get_value(key,"offset",0)))
	closing=false
	hinge=.52
	turn=0.
	g.sfx("card",-15,.8)

# Shape with the same typeface and size used to draw. Retain character offsets
# so bookmarks and search survive a change of type size or fallback font.
func layout(font):
	var body=entries[chapter][1]
	pages.clear()
	starts.clear()
	var lines=[]
	var fs=SIZES[size]
	var step=fs+8
	var offset=0
	var limit=floori(510./step)
	while offset<body.length():
		var end=mini(offset+7200,body.length())
		if end<body.length():
			var split=body.rfind("\n",end-1)
			if split<offset+2500: split=body.rfind(" ",end-1)
			if split>offset: end=split+1
		var text=body.substr(offset,end-offset)
		var paragraph=TextParagraph.new()
		paragraph.width=519.
		paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
		paragraph.add_string(text,font,fs)
		for j in paragraph.get_line_count():
			var span=paragraph.get_line_range(j)
			if span.x>=text.length(): continue
			var row=text.substr(span.x,span.y-span.x).strip_edges()
			if row.is_empty() and lines.is_empty(): continue
			if lines.is_empty(): starts.append(offset+span.x)
			lines.append([offset+span.x,row])
			if lines.size()>=limit:
				pages.append(lines)
				lines=[]
		offset=end
	if lines: pages.append(lines)
	if !pages:
		starts.append(0)
		pages.append([[0,""]])

func show_chapter(g,n,offset=0):
	chapter=clampi(n,0,entries.size()-1)
	layout(g.hud.serif)
	page=0
	while page+2<starts.size() and starts[page+2]<=offset: page+=2
	screen="read"
	mark()

func animate(g,dir):
	hinge=0.
	closing=false
	turn=.36
	flip=dir
	g.sfx("card",-17,1.03 if dir>0 else .92)

func advance(g,dir):
	var old=leaf(1 if dir>0 else 0)
	previous_leaf=leaf(0 if dir>0 else 1)
	match_pos=-1
	if page+dir*2>=0 and page+dir*2<pages.size():
		page+=dir*2
		mark()
	elif chapter+dir>=0 and chapter+dir<entries.size():
		show_chapter(g,chapter+dir,0 if dir>0 else 99999999)
	else: return
	old_leaf=old
	animate(g,dir)

func filter():
	results=[]
	for j in entries.size():
		if query.is_empty() or entries[j][0].findn(query)>=0: results.append(j)
	top=0

func search(g,dir):
	if query.strip_edges().is_empty(): return
	message=""
	var start=starts[page] if match_pos<0 else match_pos
	var c=chapter
	for j in entries.size()+1:
		var body=entries[c][1]
		var pos=-1
		if dir>0:
			var from_index=start+int(match_pos>=0) if j==0 else 0
			pos=body.findn(query,from_index)
		elif j>0 or start>0: pos=body.rfindn(query,start-1 if j==0 else -1)
		if pos>=0:
			show_chapter(g,c,pos)
			match_pos=pos
			match_length=query.length()
			return
		c=posmod(c+dir,entries.size())
	message="No matching text in this volume"

func action(g,id):
	message=""
	match id:
		"close": close(g)
		"carry": carry(g)
		"inventory":
			pocket=!pocket and !borrowed.is_empty()
			if pocket and shelf not in borrowed: shelf=borrowed[0]
		"back":
			if screen=="shelf": close(g)
			elif screen=="read": action(g,"shelf")
			else: screen="read"
		"shelf":
			if screen=="read": shut()
			screen="shelf"
			if pocket and shelf not in borrowed: shelf=borrowed[0]
		"contents":
			screen="contents"
			query=""
			filter()
			top=chapter/9*9
		"find":
			screen="find"
			query=""
			match_pos=-1
		"find_next","find_prev": search(g,1 if id=="find_next" else -1)
		"larger","smaller":
			size=clampi(size+(1 if id=="larger" else -1),0,SIZES.size()-1)
			show_chapter(g,chapter,starts[page])
		"next","prev":
			var d=1 if id=="next" else -1
			if screen=="contents": top=clampi(top+9*d,0,maxi(0,(results.size()-1)/9*9))
			elif screen=="read": advance(g,d)
		"first": show_chapter(g,0)
		"last": show_chapter(g,entries.size()-1,99999999)
		_:
			if id.begins_with("volume"): select(g,int(id.trim_prefix("volume")))
			if id.begins_with("chapter"):
				match_pos=-1
				old_leaf=leaf(1)
				previous_leaf=leaf(0)
				show_chapter(g,int(id.trim_prefix("chapter")))
				animate(g,1)
	g.hud.queue_redraw()

func input(g,e):
	if e is InputEventMouseMotion: g.hud.cursor=e.position
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			if !g.hud.click(e.position) and screen=="read" and Rect2(123,97,1194,602).has_point(e.position):
				action(g,"next" if e.position.x>720 else "prev")
		elif e.button_index==MOUSE_BUTTON_RIGHT: action(g,"back")
		elif e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]: action(g,"next" if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else "prev")
	if !(e is InputEventKey and e.pressed): return
	var k=e.keycode
	if k==KEY_ESCAPE:
		if !e.echo: action(g,"back" if screen in ["find","contents"] else "close")
		return
	if screen in ["contents","find"]:
		if k in [KEY_ENTER,KEY_KP_ENTER]:
			if screen=="find": action(g,"find_prev" if e.shift_pressed else "find_next")
			elif results: action(g,"chapter"+str(results[top]))
			return
		if k==KEY_BACKSPACE or (e.unicode>=32 and e.unicode<0x110000 and !e.ctrl_pressed):
			if k==KEY_BACKSPACE: query=query.left(-1)
			elif query.length()<52: query+=String.chr(e.unicode)
			message=""
			match_pos=-1
			if screen=="contents": filter()
			return
		if screen=="find": return
	if k==KEY_E:
		if !e.echo: close(g)
		return
	if screen=="shelf":
		var ids=visible_books()
		var number=9 if k==KEY_0 else k-KEY_1
		if number>=0 and number<ids.size(): select(g,ids[number])
		elif k==KEY_B: action(g,"inventory")
		elif k in [KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]: select(g,shelf)
		elif k in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]: shelf=ids[posmod(ids.find(shelf)+(-1 if k==KEY_LEFT else (1 if k==KEY_RIGHT else 5)),ids.size())]
		return
	match k:
		KEY_LEFT,KEY_PAGEUP: action(g,"prev")
		KEY_RIGHT,KEY_PAGEDOWN,KEY_SPACE: action(g,"next")
		KEY_HOME: action(g,"first")
		KEY_END: action(g,"last")
		KEY_F: action(g,"find")
		KEY_F3:
			if query: search(g,-1 if e.shift_pressed else 1)
			else: action(g,"find")
		KEY_I: action(g,"contents")
		KEY_B:
			if !e.echo: action(g,"carry")
		KEY_EQUAL,KEY_PLUS,KEY_KP_ADD: action(g,"larger")
		KEY_MINUS,KEY_KP_SUBTRACT: action(g,"smaller")
		KEY_G: g.action("sip")
		KEY_C: g.action("smoke")
		KEY_X: g.action("out")

func draw(h):
	h.anchor(0,0,true)
	h.draw_rect(Rect2(0,0,1440,810),Color("090508be"))
	if closing and hinge>0:
		book(h)
		return
	if screen=="shelf": catalog(h)
	elif screen=="contents": contents(h)
	else: spread(h)
	if message:
		h.plate(417,690,606,44)
		h.type_at(417,712,606,message,18,h.HONEY,h.bold)

func catalog(h):
	h.plate(73,37,1294,737,Color("181318f7"),h.HONEY,18)
	h.type_at(320,75,800,"L E V E L    I I      /      C A S I N O    R O Y A L E",14,h.HONEY,h.bold)
	h.type_at(260,126,920,"Books in my pockets" if pocket else "The Royale Library",44,h.IVORY,h.serif)
	h.button(106,69,232,44,"All books" if pocket else "My books    ·    "+str(borrowed.size()),"inventory",pocket,!borrowed.is_empty(),h.PANEL,17)
	h.button(1167,69,160,44,"Esc    Close","close",false,true,h.PANEL,17)
	var ids=visible_books()
	for n in ids.size():
		var i=ids[n]
		var b=VOLUMES[i]
		var x=126+(n%5)*244+(5-mini(5,ids.size()-(n/5)*5))*122
		var y=178+(n/5)*269+(130 if pocket and ids.size()<=5 else 0)
		var hit=Rect2(x,y,214,237)
		var active=hit.has_point(h.cursor) or i==shelf
		h.buttons.append([hit,"volume"+str(i)])
		h.draw_rect(Rect2(x+4,y+6,212,234),Color("090709"))
		h.plate(x,y,214,237,Color(b[3]).lightened(.063 if active else 0.),h.HONEY if active else h.EDGE,7)
		h.draw_rect(Rect2(x+8,y+2,6,233),Color("0a020551"))
		h.draw_rect(Rect2(x+22,y+14,177,208),Color("ffca78ad"),false,1.)
		h.draw_rect(Rect2(x+26,y+18,169,200),Color("ffca7867"),false,1.)
		h.type_at(x+30,y+39,159,"%02d"%[n+1]+("   ·   Packed" if i in borrowed else ""),15,h.HONEY,h.bold)
		for d in [-1,1]:
			h.draw_line(Vector2(x+110+d*23,y+65),Vector2(x+110+d*55,y+65),Color("edbd71bf"),1.)
			h.draw_line(Vector2(x+110+d*29,y+68),Vector2(x+110+d*47,y+68),Color("edbd717f"),1.)
		h.draw_arc(Vector2(x+110,y+65),14,0,TAU,24,Color("ffca7877"),1.2,true)
		h.star(x+110,y+65,11,h.HONEY)
		var title=b[4].split("\n")
		for j in title.size():
			h.type_at(x+22,y+110+j*28-(title.size()-1)*14,177,title[j],25,h.IVORY,h.serif)
		h.type_at(x+23,y+158,175,b[2],15,h.HONEY,h.bold)
		var read=config.get_value(b[0],"read",-1)
		h.type_at(x+22,y+196,177,"Open" if read<0 else ("Finished" if read==100 else "Resume   ·   %d%%"%read),14,h.IVORY,h.bold)
	h.type_at(146,730,1148,"Open a book and press B to take it or return it" if stacks else "Visit the library shelves to borrow or return books    •    Your place is saved",17,h.FAINT,h.bold)

func contents(h):
	h.plate(227,47,986,713,Color("19161afc"),h.HONEY,12)
	h.type_at(269,99,902,VOLUMES[loaded][1],33,h.IVORY,h.serif)
	h.plate(280,140,880,49,Color("37252b"),h.HONEY,5)
	h.type_at(302,164,841,query+"|" if query else "Type a chapter title or number to filter…",19,h.IVORY,h.sans,HORIZONTAL_ALIGNMENT_LEFT)
	for i in mini(9,results.size()-top):
		var j=results[top+i]
		var title=entries[j][0]
		if title.length()>70: title=title.left(67)+"…"
		h.button(280,207+i*50,880,44,title,"chapter"+str(j),j==chapter,true,h.PANEL,18)
	if !results: h.type_at(330,385,780,"No matching chapter",21,h.FAINT)
	h.button(280,678,130,45,"Previous","prev",false,top>0,h.PANEL,17)
	h.type_at(424,701,253,"%d – %d   of   %d"%[mini(top+1,results.size()),mini(top+9,results.size()),results.size()],17,h.HONEY,h.bold)
	h.button(688,678,130,45,"Next","next",false,top+9<results.size(),h.PANEL,17)
	h.button(950,678,210,45,"Esc    Return","back",false,true,h.PANEL,17)

func leaf(s):
	var n=page+s
	return [VOLUMES[loaded][1] if !s else entries[chapter][0],pages[n] if n<pages.size() else [],n,pages.size(),chapter+1==entries.size()]

func paper(h,s,data):
	var x=105+s*615
	var fs=SIZES[size]
	h.draw_rect(Rect2(x,96,615,605),Color("aa8754"))
	h.draw_rect(Rect2(x,89,615,606),Color("f2e3be" if !s else "f9ebcd"))
	for j in 31:
		h.draw_rect(Rect2(720+j if s else 719-j,89,1,606),Color(.22,.09,.016,.21*pow(1.-j/31.,2.)))
	var title=data[0]
	if title.length()>49: title=title.left(47)+"…"
	h.type_at(x+36,117,543,title,17,SEPIA,h.bold)
	h.draw_line(Vector2(x+48,136),Vector2(x+567,136),Color("a77840"),1.)
	if !data[1]:
		h.star(x+307,360,18,SEPIA)
		h.type_at(x+65,417,485,"End of volume" if data[4] else "Next section",21,SEPIA,h.serif)
		return
	for i in data[1].size():
		var line=data[1][i]
		var y=146+(fs+8)*i
		if match_pos>=0 and match_pos<line[0]+line[1].length() and match_pos+match_length>line[0]:
			h.draw_rect(Rect2(x+44,y,527,fs+7),Color("edc777"))
		h.type_at(x+48,y+(fs+7)*.5,522,line[1],fs,INK,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(x+58,674,499,"%d   /   %d"%[data[2]+1,data[3]],15,SEPIA,h.bold)

func transform_leaf(h,spine,sx,curve):
	# Hold the binding fixed as the fore edge lifts and passes over it.
	var t=Transform2D(Vector2(sx,curve),Vector2(0,1),Vector2.ZERO)
	t.origin=spine-t.basis_xform(Vector2(720,392))
	h.draw_set_transform_matrix(t)

func book(h):
	var b=VOLUMES[loaded]
	var cover=Color(b[3])
	if hinge>0:
		var t=smoothstep(0.,1.,hinge/.43 if closing else 1.-hinge/.52)
		var pivot=Vector2(720-302*(1.-t),392+62*pow(1.-t,3.))
		var angle=t*PI
		transform_leaf(h,pivot,1.,0.)
		h.plate(720,76,633,638,cover,h.HONEY,9)
		paper(h,1,leaf(1))
		var w=absf(cos(angle))
		if w>.005:
			transform_leaf(h,pivot,w,-sin(angle)*.064*signf(cos(angle)))
			if t<.5:
				h.plate(720,76,633,638,cover,h.HONEY,10)
				h.draw_rect(Rect2(741,78,13,632),Color("13091167"))
				for d in [0,8]: h.draw_rect(Rect2(774+d,108+d,538-2*d,536-2*d),h.HONEY,false,2.)
				h.star(1044,242,42,h.HONEY)
				h.type_at(781,371,527,b[1],37,h.IVORY,h.serif)
				h.type_at(781,448,527,b[2],23,h.HONEY,h.bold)
				h.type_at(781,583,527,"R O Y A L E    •    L I B R A R Y",17,h.HONEY,h.bold)
			else:
				h.plate(87,76,633,638,cover,h.HONEY,9)
				paper(h,0,leaf(0))
		h.anchor(0,0,true)
		return
	h.plate(87,76,1266,638,cover,h.HONEY,12)
	var lifted=turn>0 and !old_leaf.is_empty()
	var t=smoothstep(0.,1.,1.-turn/.36)
	var src=1 if flip>0 else 0
	for s in 2:
		if lifted and s!=src and t<.5 and previous_leaf: paper(h,s,previous_leaf)
		else: paper(h,s,leaf(s))
	if lifted:
		var angle=t*PI
		var w=absf(cos(angle))
		var side=src if t<.5 else 1-src
		var x=720 if side else 105
		var edge=720+615*w*(1 if side else -1)
		for n in 36:
			h.draw_rect(Rect2(edge+n*(1 if side else -1),89,1,606),Color(.11,.04,.01,.33*sin(angle)*(1.-n/36.)))
		if w>.004:
			transform_leaf(h,Vector2(720,392),w,-sin(angle)*.07*(1 if side else -1))
			paper(h,side,old_leaf if t<.5 else leaf(side))
			for n in 40:
				var shade=.16*sin(angle)*pow(sin(n*.0785),2)
				h.draw_rect(Rect2(x+n*15.375,89,15.5,606),Color(.26,.12,.06,shade))
			h.anchor(0,0,true)

func spread(h):
	var b=VOLUMES[loaded]
	var fs=SIZES[size]
	book(h)
	if hinge>.12: return
	h.button(91,15,163,46,"Library","shelf",false,true,h.PANEL,17)
	h.button(265,15,188,46,"I    Chapters","contents",false,true,h.PANEL,17)
	h.button(464,15,144,46,"F    Find","find",false,true,h.PANEL,17)
	h.type_at(620,38,252,"%d%%   •   Type %d"%[config.get_value(b[0],"read",0),fs],17,h.HONEY,h.bold)
	h.button(891,15,80,46,"A −","smaller",false,size>0)
	h.button(982,15,80,46,"A +","larger",false,size<SIZES.size()-1)
	h.button(1150,15,201,46,"Esc    Close","close",false,true,h.PANEL,17)
	if screen=="find":
		h.plate(130,734,676,52,h.PANEL,h.HONEY)
		h.type_at(148,760,640,query+"|" if query else "Type text and press Enter to find it…",18,h.IVORY,h.sans,HORIZONTAL_ALIGNMENT_LEFT)
		h.button(823,734,148,52,"Previous","find_prev")
		h.button(984,734,144,52,"Next","find_next")
		h.button(1141,734,161,52,"Done","back")
	else:
		h.button(90,735,208,49,"←   Previous","prev",false,page>0 or chapter>0)
		h.type_at(310,758,510 if stacks else 820,"Section %d of %d     •     F3   Find next"%[chapter+1,entries.size()],17,h.IVORY,h.bold)
		if stacks: h.button(825,735,285,49,"B    Return book" if loaded in borrowed else "B    Take book","carry",true)
		h.button(1142,735,208,49,"Next   →","next",false,page+2<pages.size() or chapter+1<entries.size())
