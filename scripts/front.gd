@abstract
extends Control
# All interaction is drawn at a stable 1440 × 810 reference size.
const Bank=preload("res://scripts/bank.gd")
const IVORY=Color("fff3cc")
const HONEY=Color("f8c96b")
const MINT=Color("7bedd4")
const FAINT=Color("cdbaa2")
const PANEL=Color("100e16ed")
const EDGE=Color("97683c")
const INK=Color("1c1116")
var game
var bank
var serif=SystemFont.new()
var sans=SystemFont.new()
var bold=SystemFont.new()
var buttons=[]
var interface_scale=1.
var origin=Vector2.ZERO
var zoom=1.

# Draw a whole control group about the nearest screen edge and transform
# its pointer rectangles identically. 3D felt and lever coordinates stay raw.
func anchor(x=0.,y=0.,fixed=false):
	zoom=1. if fixed else interface_scale
	origin=Vector2(x,y)*(1.-zoom)
	draw_set_transform(origin,0.,Vector2.ONE*zoom)

func hit_rect(rect):
	return Rect2(origin+rect.position*zoom,rect.size*zoom)

var cursor=Vector2(-1,-1)
var chip=preload("res://art/chip.png")

@abstract func bet_bar(x,y)

func _ready():
	game=get_parent().get_parent()
	bank=game.bank
	serif.font_names=PackedStringArray(["Georgia","Times New Roman","Liberation Serif"])
	sans.font_names=PackedStringArray(["Trebuchet MS","Arial","Liberation Sans"])
	bold.font_names=sans.font_names
	bold.font_weight=700
	size=Vector2(1440,810)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func click(p):
	for item in buttons:
		if item[0].has_point(p):
			if item[1] in ["smoke","sip"]: game.controls.press(game,item[1],-1)
			else: game.action(item[1])
			return true
	return false

func type_at(x,y,w,s,fs=20,col=IVORY,face=null,align=HORIZONTAL_ALIGNMENT_CENTER):
	if !face: face=sans
	var baseline=y+(face.get_ascent(fs)-face.get_descent(fs))/2
	draw_string(face,Vector2(x,round(baseline)),s,align,w,fs,col)

func plate(x,y,w,h,fill=PANEL,edge=EDGE,r=8):
	var style=StyleBoxFlat.new()
	style.bg_color=fill
	style.border_color=edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(r)
	style.anti_aliasing=true
	draw_style_box(style,Rect2(x,y,w,h))

func star(x,y,r,col):
	var points=PackedVector2Array()
	for i in 16:
		var length=r*(1.0 if i%4==0 else (.63 if i%2==0 else .15))
		points.append(Vector2(x,y)+Vector2.from_angle(i*PI/8)*length)
	draw_colored_polygon(points,col)

func button(x,y,w,h,s,id,primary=false,enabled=true,fill=Color("302329"),fs=19):
	var rect=hit_rect(Rect2(x,y,w,h))
	var hovered=enabled and rect.has_point(cursor)
	var bg=HONEY if primary else fill
	var fg=INK if primary else IVORY
	if !enabled:
		bg=Color("211b20")
		fg=Color("887c70")
	elif hovered:
		bg=IVORY if primary else bg.lightened(.24)
	plate(x,y,w,h,bg,IVORY if hovered else (HONEY if primary else EDGE),6)
	type_at(x,y+h/2,w,s,fs,fg,bold)
	if enabled: buttons.append([rect,id])

func banner(x,y,w):
	draw_line(Vector2(x,y),Vector2(x+w*.5-17,y),EDGE,1)
	draw_line(Vector2(x+w*.5+17,y),Vector2(x+w,y),EDGE,1)
	star(x+w*.5,y,12,HONEY)

func menu_entry(y,id,title,detail,n):
	var area=Rect2(67,y,403,88)
	var live=true
	var active=live and (area.has_point(cursor) or game.choice==n and cursor.x<0)
	if active:
		draw_rect(area,Color("6b402562"))
		draw_rect(Rect2(66,y,3,88),HONEY)
	var c=IVORY if active else (Color("ebcf9e") if live else Color("aea2a3"))
	var color=HONEY if active else (Color("bcaaa0") if live else Color("92828a"))
	star(93,y+44,12 if active else 7,color)
	type_at(121,y+30,343,title,32,c,serif,HORIZONTAL_ALIGNMENT_LEFT)
	type_at(122,y+64,334,detail,16,color,sans,HORIZONTAL_ALIGNMENT_LEFT)
	if active: type_at(422,y+42,40,"›",37,HONEY,serif)
	if live: buttons.append([area,id])
	draw_line(Vector2(67,y+88),Vector2(470,y+88),Color("ab865460"),1)

func title_screen():
	# Leave the window and theatre marquee unobscured.
	for i in 176:
		var a=1-smoothstep(77,175,i)
		draw_rect(Rect2(i*4,0,4,810),Color(.037,.015,.045,.91*a))
	for x in [34,39]:
		draw_line(Vector2(x,68),Vector2(x,742),Color("c3905288"),1)
	star(36,57,11,HONEY)
	star(36,753,11,HONEY)
	var y=111 if game.saved.is_empty() else 75
	var w=403
	banner(133,y,271)
	type_at(67,y+44,w,"C   A   S   I   N   O",24,HONEY,serif)
	type_at(67,y+104,w,"ROYALE",77,IVORY,serif)
	type_at(67,y+168,w,"L A S    V E G A S     •     1 9 6 6",15,HONEY,bold)
	y+=229
	draw_line(Vector2(67,y),Vector2(470,y),EDGE,1)
	menu_entry(y,"gambit","Run the gambit","Single player    /    $20,000 + unlimited ATM",0)
	menu_entry(y+88,"party","Party","Host or join a casino    /    2–8 players",1)
	menu_entry(y+176,"survive","Survive","Double $10,000 or go home    /    No ATM",2)
	if !game.saved.is_empty():
		var mode="Survive" if game.saved.mode=="survive" else "Run the gambit"
		menu_entry(y+264,"continue","Continue",mode+"    /    "+Bank.money(game.saved.balance),3)
	var area=Rect2(74,708,115,54)
	type_at(80,735,106,"Quit game",18,IVORY if area.has_point(cursor) else FAINT,bold,HORIZONTAL_ALIGNMENT_LEFT)
	buttons.append([area,"quit"])
	type_at(213,735,246,"↑  ↓    Choose      Enter    Select",16,FAINT,sans,HORIZONTAL_ALIGNMENT_RIGHT)

func front_panel():
	if game.screen=="party": game.party.draw(self)
	elif game.screen=="title": title_screen()
	elif game.screen=="arrival":
		if game.elapsed<5.1:
			button(1226,737,173,41,"Space    Skip","skip",false,true,Color("130c1399"),16)
	elif game.screen=="confirm":
		draw_rect(Rect2(0,0,1440,810),Color("0a070ebe"))
		plate(401,264,638,282)
		banner(514,308,412)
		type_at(415,358,610,"Return to the limousine?",34,IVORY,serif)
		type_at(415,410,610,("Ending your casino disconnects every guest." if game.party.server else "Leave the party and close your seat?") if game.party.online else "Unsaved progress will be lost. Save at the telephone in your suite.",18,FAINT)
		button(454,459,258,54,"Stay inside","back",true)
		button(726,459,258,54,"Return to menu","home")
	elif game.screen=="finish":
		draw_rect(Rect2(0,0,1440,810),Color("0b0511ae"))
		plate(417,191,606,428,Color("170d16f7"),HONEY,9)
		banner(514,243,412)
		type_at(427,289,586,"S U R V I V E",16,HONEY,bold)
		type_at(427,354,586,game.end_title,53,IVORY,serif)
		var win=bank.balance>=game.TARGET
		type_at(427,411,586,("Goal reached" if win else "Below the $50 minimum bet")+"    •    "+Bank.money(bank.balance),21,MINT if win else FAINT)
		type_at(427,469,586,bank.outcome,22,IVORY,bold)
		button(463,523,246,55,"Go home","home",true)
		button(730,523,246,55,"Try again","again")

func watch_panel():
	if game.wrist_phase>.72:
		plate(552,634,336,98,Color("120e16eb"),EDGE)
		type_at(552,666,336,game.watch.readout,31,IVORY,serif)
		type_at(552,706,336,game.watch.name+"    •    "+("T to stow" if game.watch.cover else "T to lower wrist"),16,HONEY,bold)
		buttons.append([Rect2(552,634,336,98),"watch"])

func service_ui():
	var service=game.service
	var stage=service.stage
	var leaving="E    Take drink" if stage=="served" else ("E    Cancel order" if stage=="mixing" else "E    Step away")
	button(28,112,208,43,leaving,"leave",false,true,PANEL,17)
	var busy=stage in ["mixing","sip"]
	if stage in ["served","held"]:
		button(512,620,416,51,"Space    Sip "+service.DRINKS[service.index].to_lower()+"    ·    "+str(service.remaining)+" left","sip",true,game.drag_t<=0)
	else:
		var text="Drinks on the house"
		if stage=="mixing": text="Mixing your "+service.DRINKS[service.index].to_lower()+"…"
		if stage=="sip": text="Cheers"
		plate(565,621,310,48)
		type_at(565,645,310,text,22,HONEY,serif)
	for i in 4:
		button(285+i*220,698,210,66,str(i+1)+"     "+service.DRINKS[i],"drink"+str(i),i==service.index,!busy)

func toss_ui():
	bet_bar(214,703)
	var live=game.party.live
	var free=!bank.active() and !live.locked and !live.running()
	for i in 2:
		button(510+172*i,703,160,64,["1    Heads","2    Tails"][i],"face"+str(i),i==bank.toss_side,free)
	button(857,703,151,64,"R   Rebet","rebet",false,bank.can_repeat_toss())
	button(1020,703,207,64,(live.ready_text() if game.party.online else "Space    Flip coin") if !live.running() and !bank.active() else "In the air…","flip",game.party.online,bank.can_bet() and !live.running())
	if bank.last_toss_stake>=0 and free and hit_rect(Rect2(857,703,151,64)).has_point(cursor):
		var call_name="Heads" if bank.last_toss_side==0 else "Tails"
		plate(468,621,504,54)
		type_at(468,648,504,"Repeat "+Bank.money(Bank.STAKES[bank.last_toss_stake])+" on "+call_name+(" and ready" if game.party.online else " and flip"),20,IVORY,bold)
		return
	if bank.state=="settled":
		plate(501,621,438,54)
		type_at(501,648,438,bank.outcome,23,MINT if bank.profit>0 else Color("ffaf92"),bold)
	else:
		plate(536,627,368,49)
		type_at(536,651,368,("Heads" if bank.toss_side==0 else "Tails")+"    •    Pays 3 to 1",20,IVORY,serif)
