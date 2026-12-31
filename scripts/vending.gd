extends RefCounted
const Props=preload("res://scripts/pocket_props.gd")
const Bank=preload("res://scripts/bank.gd")
const STOCK=Props.FINISHES
const MACHINES=["lighters","cartons"]
const Z=[-3.27,3.27]
var drawer=false
var owned=[[0],[0]]
var equipped=[0,0]
var path="user://pocket_finishes.json"
var opened=false
var row=0
var index=0
var confirm=false
var message=""
var preview
var elapsed=0.

func finish(prop):
	return equipped[prop-1] if prop in [1,2] else 0

func install(g):
	if g.playing_test: path=""
	else: restore()
	g.using_pipe=equipped[1]==Props.PIPE
	var root=g.roots.foyer
	for i in 2:
		var p=Vector3(-10.45,0,Z[i])
		var cabinet=g.group(root,p,MACHINES[i])
		cabinet.rotation.y=PI/2
		build(g,cabinet,i)
		g.zone_obstacle(root,Vector2(-10.34,Z[i]),Vector2(.795,1.025))
		g.zone_spot(root,MACHINES[i],p+Vector3(.46,1.42,0),"Browse lighter skins" if !i else "Browse cartons, cases & pipes",2.43)

func restore():
	if !FileAccess.file_exists(path): return
	var data=JSON.parse_string(FileAccess.get_file_as_string(path))
	if !(data is Array) or data.size()!=2: return
	for i in 2:
		if !(data[i] is Array) or data[i].is_empty(): continue
		for n in data[i]:
			if n is float and n==floor(n) and n>=0 and n<STOCK[i].size() and int(n) not in owned[i]: owned[i].append(int(n))
		if data[i][0] is float and int(data[i][0]) in owned[i]: equipped[i]=int(data[i][0])

func persist():
	if path=="": return true
	var data=[]
	for i in 2: data.append([equipped[i]]+owned[i])
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if !f: return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func build(g,p,i):
	var enamel=g.mat("832035" if i else "145552",.34,.29,.09)
	var metal=g.mat("ddc793",.52,.32,.16)
	var glow=g.mat("fff1bd",0,.34,.94)
	g.box(p,Vector3(0,1.22,0),Vector3(1.61,2.4,.83),enamel)
	for x in [-.764,.764]:
		g.cyl(p,Vector3(x,1.23,.422),.048,2.37,metal)
	for y in [.12,.86,1.952,2.395]:
		g.box(p,Vector3(0,y,.424),Vector3(1.502,.053,.05),metal)
	g.box(p,Vector3(0,2.176,.425),Vector3(1.415,.314,.04),glow)
	g.label3(p,Vector3(0,2.173,.45),"CARTONS  •  CASES  •  PIPES" if i else "LIGHTERS",.105 if i else .213,"371722")
	g.box(p,Vector3(0,1.452,.422),Vector3(1.412,.83,.047),g.ebony)
	for j in 5:
		var item=STOCK[i][j]
		var x=(j-2)*.268
		var sample=g.group(p,Vector3(x,1.538,.476))
		var main=g.mat(item[1],.31,.25,.27)
		var edge=g.mat(item[2],.3,.23,.35)
		g.box(sample,Vector3.ZERO,Vector3(.199,.324,.09),edge)
		g.box(sample,Vector3(0,.077 if i else -.045,.005),Vector3(.202,.158 if i else .21,.095),main)
		g.label3(sample,Vector3(0,.079 if i else -.045,.056),item[4],.112,item[3],0,false)
		g.box(sample,Vector3(0,-.198,0),Vector3(.248,.031,.174),metal)
		g.orb(sample,Vector3(0,-.332,.025),Vector3(.056,.056,.025),glow)
		g.label3(sample,Vector3(0,-.332,.055),str(j+1),.073,"351623")
	g.box(p,Vector3(0,1.881,.49),Vector3(1.375,.029,.08),g.neon)
	g.label3(p,Vector3(0,.971,.431),"S E L E C T    •    1 9 6 6",.073,"fff1c5")
	g.box(p,Vector3(-.111,.491,.424),Vector3(.943,.334,.076),metal)
	g.box(p,Vector3(-.111,.491,.47),Vector3(.869,.253,.022),g.ebony)
	g.box(p,Vector3(-.111,.392,.533),Vector3(.871,.047,.156),metal)
	g.box(p,Vector3(.531,.503,.445),Vector3(.181,.487,.05),metal)
	g.box(p,Vector3(.531,.59,.472),Vector3(.035,.19,.01),g.ebony)
	g.orb(p,Vector3(.531,.38,.47),Vector3.ONE*.051,g.ruby)
	g.bulb(p,Vector3(0,1.92,1.01),"ffe7b6",.61,2.48)
	g.batch(p)

func open(g,seat):
	drawer=seat=="case_drawer"
	row=1 if drawer else MACHINES.find(seat)
	opened=true
	var w=g.watches
	if !w.view: w.setup_display(g)
	w.view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	select(g,equipped[row] if drawer else (equipped[row]+1)%STOCK[row].size())

func close(g):
	if !opened: return
	if preview: preview.root.queue_free()
	preview=null
	g.watches.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	opened=false

func select(g,n):
	index=posmod(n,STOCK[row].size())
	message=""
	confirm=false
	elapsed=0
	if preview: preview.root.queue_free()
	preview=Props.new()
	preview.setup(g,g.watches.display,row+1,false,index)
	preview.root.scale=Vector3.ONE*(.79 if row else 1.08)
	preview.root.position=Vector3(0,-.002 if row else -.005,0)
	if row and index==Props.PIPE:
		preview.root.scale=Vector3.ONE*.71
		preview.root.position=Vector3(.032,-.012,-.014)
	if !row: preview.fire.hide()
	tick(g,0)

func tick(g,dt):
	if !opened: return
	elapsed+=dt
	if preview.is_case():
		var cycle=fmod(elapsed,5.2)
		var opening=smoothstep(1.1,2.14,cycle)-smoothstep(3.91,4.85,cycle)
		preview.open_case(opening)
		preview.root.scale=Vector3.ONE*lerpf(.765,.638,opening)
		preview.root.position=Vector3(.026*opening,0,-.028*sin(PI*opening))
	g.watches.display.rotation=Vector3(-.158,.39*sin(elapsed*1.55+.34),.05)

func key(g,k):
	match k:
		KEY_E: g.leave()
		KEY_TAB: action(g,"switch_case")
		KEY_ESCAPE:
			if confirm: action(g,"cancel")
			else: g.leave()
		KEY_1,KEY_2,KEY_3,KEY_4,KEY_5: select(g,k-KEY_1)
		KEY_6,KEY_7,KEY_8,KEY_9:
			if row: select(g,k-KEY_1)
		KEY_LEFT,KEY_UP: select(g,index-1)
		KEY_RIGHT,KEY_DOWN: select(g,index+1)
		KEY_SPACE,KEY_ENTER,KEY_KP_ENTER: action(g,"buy")

func action(g,id):
	if id=="leave": g.leave()
	elif id=="switch_case" and drawer:
		row=1-row
		select(g,equipped[row])
	elif id=="cancel":
		confirm=false
		message=""
	elif id.begins_with("skin_"): select(g,int(id.right(1)))
	elif id=="buy" and equipped[row]!=index:
		var cost=0 if index in owned[row] else STOCK[row][index][6]
		if cost and drawer:
			message="Available at the foyer vending machine"
			return
		if cost>g.bank.balance:
			message="Not enough chips"
			return
		if cost and !confirm:
			confirm=true
			message="This purchase will end your run." if g.bank.limited and g.bank.balance-cost<Bank.STAKES[0] else "After purchase    "+Bank.money(g.bank.balance-cost)
			return
		confirm=false
		var prev=equipped[row]
		if cost: owned[row].append(index)
		equipped[row]=index
		if !persist():
			equipped[row]=prev
			if cost: owned[row].erase(index)
			message="Could not save your selection"
			return
		if row and g.using_pipe!=(index==Props.PIPE):
			g.extinguish()
			g.using_pipe=index==Props.PIPE
		g.bank.balance-=cost
		g.sfx("chip",-10,1.05)
		message="C    Light pipe     •     X    Stow" if row and g.using_pipe else "Equipped    •    Tab + "+str(row+1)+" to use"
		g.check_run()

func draw(h):
	var g=h.game
	var left=HORIZONTAL_ALIGNMENT_LEFT
	var stock=STOCK[row]
	h.draw_rect(Rect2(0,0,1440,810),Color("09091399"))
	h.plate(174,78,1092,654,Color("190f1afa"),h.EDGE,16)
	h.type_at(223,127,585,"P E N T H O U S E     /     P R I V A T E    C A S E" if drawer else "R O Y A L E     /     A U T O M A T I C    S E R V I C E",15,h.HONEY,h.bold,left)
	h.type_at(221,179,600,"Cartons, cases & pipes" if row else "Flip lighters",46,h.IVORY,h.serif,left)
	if drawer: h.button(763,138,251,45,"Tab    Lighters" if row else "Tab    Smokes","switch_case",false,true,h.PANEL,18)
	else: h.type_at(765,162,228,Bank.money(g.bank.balance),24,h.HONEY,h.bold)
	h.button(1034,138,181,45,"E    Step away","leave",false,true,h.PANEL,16)
	h.draw_line(Vector2(224,222),Vector2(1216,222),h.EDGE,1.)
	for i in stock.size():
		var y=249+75*i
		if row: y=248+41*i
		var height=38 if row else 67
		var box=Rect2(224,y,446,height)
		h.plate(224,y,446,height,Color("184141") if index==i else Color("423139" if box.has_point(h.cursor) else "281b25"),h.HONEY if index==i else h.EDGE)
		h.buttons.append([box,"skin_"+str(i)])
		if row: y-=15
		h.type_at(228,y+33,48,"0"+str(i+1),16,h.HONEY,h.bold)
		h.draw_circle(Vector2(307,y+34),17 if row else 23,Color(stock[i][2]))
		h.draw_circle(Vector2(307,y+34),15 if row else 20,Color(stock[i][1]))
		h.type_at(284,y+34,46,stock[i][4],17 if row else 21,Color(stock[i][3]),h.bold)
		h.type_at(340 if row else 350,y+33,196,stock[i][0],21 if row else 24,h.IVORY,h.serif,left)
		if row and i>=5: h.type_at(465,y+33,65,"PIPE" if i==Props.PIPE else "CASE",13,h.HONEY,h.bold)
		var price="Equipped" if i==equipped[row] else "Owned" if i in owned[row] else ("Locked" if drawer else Bank.money(stock[i][6]))
		h.type_at(531,y+34,122,price,18,h.MINT if i in owned[row] else h.HONEY,h.bold)
	h.plate(704,249,512,367,Color("122c31" if !row else "381822"),h.EDGE,10)
	for r in [148,156]: h.draw_arc(Vector2(960,433),r,0,TAU,120,Color("ccae696e"),1.2,true)
	h.draw_texture_rect(g.watches.view.get_texture(),Rect2(720,253,480,360),false)
	h.type_at(224,663,446,message if message else ("1 – 5   Packs     •     6 – 8   Cases     •     9   Pipe" if row else "1 – 5    Preview     •     Enter    Select"),18,h.MINT if message else h.FAINT)
	var price=stock[index][6]
	var has=index in owned[row]
	var label="Equipped" if index==equipped[row] else "Equip" if has else "Buy & equip     "+Bank.money(price)
	if drawer and !has: h.button(704,637,512,52,"Available at the foyer vending machine","buy",false,false,h.PANEL,17)
	elif confirm:
		h.button(704,637,160,52,"Cancel","cancel")
		h.button(876,637,340,52,"Confirm    "+Bank.money(price),"buy",true)
	else: h.button(704,637,512,52,label,"buy",true,index!=equipped[row] and (has or price<=g.bank.balance))
