extends RefCounted
const Model=preload("res://scripts/wristwatch.gd")
static var Stock=Model.COLLECTION
const Bank=preload("res://scripts/bank.gd")
const Fixtures=preload("res://scripts/watch_shop.gd")
const PAGE=8
const GROUPS=["All","Metal","Leather","Pocket","Skeleton"]
var maker
var panels=[]
var category=0
var page=0
var stored_ids=range(8)
var owned=[0]
var worn=0
var selected=0
var path="user://timepieces.json"
var storage=[]
var case_lid
var view:SubViewport
var display:Node3D
var sample
var drag=false
var angle=0.
var confirmation=false
var message=""
var in_box=false
var opened=false
var choice_list=[]
var elapsed=0.

func install(g):
	maker=g
	if g.playing_test: path=""
	else: restore()
	g.fit_watch(g.cam,worn)
	Fixtures.new().build(g,self)
	refresh_box()

func restore():
	if !FileAccess.file_exists(path): return
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if !(data is Dictionary) or !(data.get("owned") is Array): return
	owned=[0]
	for id in data.owned:
		if id is float and id==floor(id) and id>=1 and id<Stock.size() and !owned.has(int(id)): owned.append(int(id))
	var current=data.get("worn",0.)
	worn=int(current) if current is float and current==floor(current) and (int(current) in owned or current==-1) else 0

func persist(items,current):
	if path.is_empty(): return true
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if !f: return false
	f.store_string(JSON.stringify({"owned":items,"worn":current}))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func doors(g,dt):
	if g.zone not in ["foyer","chronos"]: return
	var p=g.walk-g.roots.foyer.position
	var opened_near=absf(p.x-11.)<2.05 and absf(p.z)<1.51
	if g.frank.host.position.distance_to(Vector3(11,0,0))<2.05: opened_near=true
	if !opened_near and g.party.online:
		for info in g.party.positions.values():
			if info[0] not in ["foyer","chronos"]: continue
			var other=info[1]-g.roots.foyer.position
			if absf(other.x-11.)<2.05 and absf(other.z)<1.51:
				opened_near=true
				break
	for i in panels.size():
		var goal=(2.26 if opened_near else .765)*(-1 if i==0 else 1)
		panels[i].position.x=move_toward(panels[i].position.x,goal,dt*3.32)

func refresh_box():
	var ids=choice_list.slice(page*PAGE,page*PAGE+PAGE) if opened and in_box else owned.slice(maxi(0,owned.size()-PAGE))
	if !case_lid: return
	var fixture=Fixtures.new()
	for i in storage.size():
		var id=ids[i] if i<ids.size() else -1
		if id>=0 and stored_ids[i]!=id:
			for part in storage[i].get_children():
				storage[i].remove_child(part)
				part.queue_free()
			fixture.miniature(maker,storage[i],id)
			maker.batch(storage[i])
			stored_ids[i]=id
		storage[i].visible=id>=0 and id!=worn

func setup_display(g):
	view=SubViewport.new()
	view.name="Watchmaker’s loupe"
	view.size=Vector2i(960,720)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(view)
	var lens=Camera3D.new()
	view.add_child(lens)
	lens.near=.005
	lens.far=2.
	lens.position=Vector3(0,0,.188)
	lens.fov=30.
	lens.environment=Environment.new()
	lens.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	lens.environment.ambient_light_energy=.8
	lens.environment.ambient_light_color=Color("fff3eb")
	lens.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	for pos in [Vector3(-.14,.12,.1),Vector3(.13,-.055,.14),Vector3(0,.145,-.095)]:
		var light=g.bulb(view,pos,"ffe1bb" if pos.x<0 else "d3eaff",.039 if pos.x!=0 else .068,.54)
		light.light_specular=.56
	display=g.group(view,Vector3.ZERO,"Turntable")

func open(g,box):
	if !view: setup_display(g)
	opened=true
	in_box=box
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	category=0
	choice_list=owned.duplicate() if box else range(Stock.size())
	choice_list.sort()
	var first=worn if worn>=0 else choice_list[0]
	if !box:
		for i in choice_list:
			if i not in owned:
				first=i
				break
	if !box and g.zone=="chronos":
		var gallery=Fixtures.GALLERIES.find(g.prompt.trim_prefix("Browse "))
		if gallery>=0: first=PAGE*(1+gallery)
	select(g,first)

func matches(i,n):
	return n==0 or (Model.skeleton(i) if n==4 else Model.family(i)==n-1)

func filter_list(g,n):
	var options=[]
	for id in (owned if in_box else range(Stock.size())):
		if matches(id,n): options.append(id)
	if options.is_empty(): return
	category=n
	choice_list=options
	choice_list.sort()
	select(g,choice_list[0])

func turn(g,step):
	var count=ceili(choice_list.size()/float(PAGE))
	select(g,choice_list[PAGE*posmod(page+step,count)])

func close():
	if !opened: return
	opened=false
	if in_box: refresh_box()
	drag=false
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	if sample:
		sample.queue_free()
		sample=null

func select(g,i):
	if i not in choice_list: return
	selected=i
	page=choice_list.find(i)/PAGE
	if in_box: refresh_box()
	confirmation=false
	message=""
	angle=0.
	elapsed=0.
	drag=false
	if sample:
		display.remove_child(sample)
		sample.queue_free()
	sample=Model.new()
	display.add_child(sample)
	sample.assemble(g,i)
	if Model.pocket(i):
		sample.position=Vector3(-.022,0,.0)
		sample.open_lid(1.)
		sample.chain.hide()
	else: sample.position=Vector3(0,0,.032)
	tick(0.)

func tick(dt):
	if case_lid:
		case_lid.rotation.x=move_toward(case_lid.rotation.x,-1.96 if opened and in_box else -1.23,dt*3.6)
	if !opened: return
	elapsed+=dt
	display.rotation=Vector3(-.14 if !Model.pocket(selected) else -.05,angle+.22*sin(elapsed*1.25+.55),.055 if !Model.pocket(selected) else -.035)
	if Model.pocket(selected): sample.open_lid(minf(1.,.59+elapsed*.91))

func action(g,id):
	if !opened: return
	if id.begins_with("group_"): filter_list(g,int(id.right(1)))
	elif id in ["back_page","next_page"]: turn(g,-1 if id=="back_page" else 1)
	elif id.begins_with("piece_"): select(g,int(id.substr(6)))
	elif id in ["prev_watch","next_watch"]:
		select(g,choice_list[posmod(choice_list.find(selected)+(1 if id=="next_watch" else -1),choice_list.size())])
	elif id=="leave":
		g.leave()
	elif id=="cancel_buy":
		confirmation=false
		message=""
	elif id=="take_watch":
		var buying=selected not in owned
		var price=Stock[selected][3] if buying else 0
		if buying and (in_box or g.bank.balance<price):
			message="You need "+Bank.money(price-g.bank.balance)+" more."
			return
		if buying and !confirmation:
			confirmation=true
			message="This purchase will end your run." if g.bank.limited and g.bank.balance-price<50 else "Balance after purchase    "+Bank.money(g.bank.balance-price)
			return
		var next=owned.duplicate()
		if buying: next.append(selected)
		var equip=-1 if selected==worn and in_box else selected
		if equip==worn: return
		if !persist(next,equip):
			message="Couldn’t save the collection. No changes made."
			return
		g.bank.balance-=price
		owned=next
		worn=equip
		refresh_box()
		g.fit_watch(g.cam,worn)
		g.sfx("chip",-7,.8 if buying else 1.15)
		confirmation=false
		message=("Stored in your watch box." if worn==-1 else ("Purchased and equipped." if buying else "Equipped."))
		if g.bank.limited and g.bank.balance<50:
			g.leave()
			g.check_run()
	g.hud.queue_redraw()

func keyboard(g,key):
	match key:
		KEY_E: action(g,"leave")
		KEY_ESCAPE: action(g,"cancel_buy" if confirmation else "leave")
		KEY_PAGEUP: turn(g,-1)
		KEY_PAGEDOWN: turn(g,1)
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5: filter_list(g,key-KEY_1)
		KEY_LEFT,KEY_UP: action(g,"prev_watch")
		KEY_RIGHT,KEY_DOWN: action(g,"next_watch")
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE: action(g,"take_watch")
		_: return false
	return true

func draw(h):
	var g=h.game
	var item=Stock[selected]
	var gold=h.HONEY
	var left=HORIZONTAL_ALIGNMENT_LEFT
	var right=HORIZONTAL_ALIGNMENT_RIGHT
	h.draw_rect(Rect2(0,0,1440,810),Color("080611ad"))
	h.plate(111,42,1218,726,Color("180f19fa"),h.EDGE,15)
	h.type_at(158,86,700,"P E N T H O U S E     /     P E R S O N A L   C O L L E C T I O N" if in_box else "C H R O N O S     /     G E N È V E",15,gold,h.bold,left)
	h.type_at(156,137,620,"Watch box" if in_box else "Fine watches",46,h.IVORY,h.serif,left)
	h.type_at(790,90,492,("COLLECTED    %d / %d" % [owned.size(),Stock.size()])+"        •        "+Bank.money(g.bank.balance),19,gold,h.bold,right)
	h.button(1101,117,181,40,"E    Step away","leave",false,true,h.PANEL,16)
	h.draw_line(Vector2(158,175),Vector2(1282,175),h.EDGE,1)
	for n in GROUPS.size():
		var enabled=!in_box or owned.any(func(i): return matches(i,n))
		h.button(157+n*94,190,88,38,GROUPS[n],"group_"+str(n),category==n,enabled,h.PANEL,16)
	var pages=ceili(choice_list.size()/float(PAGE))
	h.button(157,674,91,48,"‹  Prev","back_page",false,pages>1)
	h.type_at(252,698,274,"Page %d of %d    •    %d models"%[page+1,pages,choice_list.size()],16,h.HONEY,h.bold)
	h.button(529,674,92,48,"Next  ›","next_page",false,pages>1)
	for j in mini(PAGE,choice_list.size()-page*PAGE):
		var i=choice_list[page*PAGE+j]
		var spec=Stock[i]
		var y=238+j*54
		var rect=Rect2(157,y,464,50)
		var active=selected==i
		var fill=Color("164541") if active else (Color("423139") if rect.has_point(h.cursor) else Color("271c26"))
		h.plate(157,y,464,50,fill,gold if active else Color("503537"),6)
		h.buttons.append([rect,"piece_"+str(i)])
		h.draw_circle(Vector2(194,y+25),21,Color(spec[5]))
		# Keep the texture alive between HUD redraws, including off-counter models.
		var icon=maker.tex(Model.face(i),1,1,.71,true).albedo_texture
		h.draw_texture_rect(icon,Rect2(175,y+6,38,38),false)
		h.type_at(232,y+16,242,spec[0],19,h.IVORY,h.bold,left)
		h.type_at(232,y+36,248,spec[1],15,h.FAINT,h.sans,left)
		var desc="Equipped" if i==worn else ("Stored" if i in owned else Bank.money(spec[3]))
		h.type_at(475,y+25,126,desc,17,h.MINT if i in owned else gold,h.bold,right)
	if in_box and choice_list.size()<7:
		h.type_at(157,273+54*choice_list.size(),464,"Find more at Chronos in the foyer.",18,h.FAINT)
	h.plate(657,194,625,368,Color("0c2829"),Color("916643"),10)
	for r in [152,159]:
		h.draw_arc(Vector2(969,373),r,0,TAU,128,Color("ceab6247"),1.4,true)
	for i in 60:
		var v=Vector2.from_angle(i*TAU/60)
		h.draw_line(Vector2(969,373)+v*152,Vector2(969,373)+v*(143 if i%5==0 else 149),Color("ebcc7e70"),1.7)
	h.draw_texture_rect(view.get_texture(),Rect2(729,197,480,360),false)
	h.button(681,350,48,48,"‹","prev_watch",false,choice_list.size()>1,h.PANEL,30)
	h.button(1210,350,48,48,"›","next_watch",false,choice_list.size()>1,h.PANEL,30)
	h.type_at(682,217,189,"Nº  %02d"%(selected+1),16,gold,h.serif,left)
	h.type_at(1088,540,170,"Drag to turn",15,h.FAINT,h.sans,right)
	h.type_at(658,599,625,item[0],36,h.IVORY,h.serif)
	h.type_at(658,638,625,item[2]+"     •     "+item[1] if !message else message,19,h.MINT if message else h.FAINT)
	var has=selected in owned
	var afford=has or g.bank.balance>=item[3]
	var label="Equip watch" if has else ("Buy & equip     "+Bank.money(item[3]) if afford else "Need "+Bank.money(item[3]-g.bank.balance)+" more")
	if worn==selected: label="Store in box" if in_box else "Equipped"
	if confirmation:
		h.button(660,674,196,54,"Cancel","cancel_buy")
		h.button(870,674,410,54,"Confirm     "+Bank.money(item[3]),"take_watch",true)
	else: h.button(659,674,622,54,label,"take_watch",true,afford and (worn!=selected or in_box))
