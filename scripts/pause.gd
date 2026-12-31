extends RefCounted
var page="pause"
var sensitivity=100
var invert=false
var show_hud=true

const FILE="user://royale_options.cfg"
const SWITCHES=["music_on","chatter_on","draw_sound_on","atm_sound_on"]

func restore(g):
	if g.playing_test: return
	var cfg=ConfigFile.new()
	if cfg.load(FILE)!=OK: return
	for key in SWITCHES: g.set(key,bool(cfg.get_value("audio",key,true)))
	g.music.stream_paused=!g.music_on
	g.chatter.stream_paused=!g.chatter_on
	g.step_volume=clampi(int(cfg.get_value("audio","steps",80)),0,100)
	sensitivity=clampi(int(cfg.get_value("controls","sensitivity",100)),30,200)
	invert=bool(cfg.get_value("controls","invert",false))
	g.buzz.enabled=bool(cfg.get_value("display","effects",true))
	show_hud=bool(cfg.get_value("display","hud",true))
	if cfg.has_section_key("display","vsync"):
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if cfg.get_value("display","vsync") else DisplayServer.VSYNC_DISABLED)
	if cfg.has_section_key("display","full"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.get_value("display","full") else DisplayServer.WINDOW_MODE_WINDOWED)

func store_settings(g):
	if g.playing_test: return
	var cfg=ConfigFile.new()
	for key in SWITCHES: cfg.set_value("audio",key,g.get(key))
	cfg.set_value("audio","steps",g.step_volume)
	cfg.set_value("controls","sensitivity",sensitivity)
	cfg.set_value("controls","invert",invert)
	cfg.set_value("display","effects",g.buzz.enabled)
	cfg.set_value("display","hud",show_hud)
	cfg.set_value("display","vsync",DisplayServer.window_get_vsync_mode()!=DisplayServer.VSYNC_DISABLED)
	cfg.set_value("display","full",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN)
	if cfg.save(FILE)!=OK: g.notify("Could not save options")

func action(g,id):
	match id:
		"pause","options","audio","display","controls": page=id
		"back": page="pause" if page=="options" else "options"
		"step_less","step_more":
			g.step_volume=clampi(g.step_volume+(-10 if id=="step_less" else 10),0,100)
			g.footstep(false,false)
		"slow","fast": sensitivity=clampi(sensitivity+(-10 if id=="slow" else 10),30,200)
		"invert": invert=!invert
		"toggle_hud": show_hud=!show_hud
		"vsync":
			var on=DisplayServer.window_get_vsync_mode()!=DisplayServer.VSYNC_DISABLED
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if on else DisplayServer.VSYNC_ENABLED)
		_: return false
	if id in ["step_less","step_more","slow","fast","invert","vsync","toggle_hud"]: store_settings(g)
	g.hud.buttons.clear()
	g.hud.queue_redraw()
	return true

func toggle(h,y,title,id,on):
	h.button(464,y,512,46,title+"     ·     "+("On" if on else "Off"),id,false,true,Color("194441") if on else h.PANEL,18)

func adjust(h,y,title,value,less,more):
	h.button(464,y,58,46,"−",less,false,value>0)
	h.type_at(527,y+23,386,title+"    "+str(value)+"%",19,h.IVORY,h.bold)
	h.button(918,y,58,46,"+",more)

func draw(h):
	var g=h.game
	var party=g.party
	h.draw_rect(Rect2(0,0,1440,810),Color("070912b8"))
	h.plate(408,63,624,684,Color("121620fa"),h.HONEY,15)
	h.star(720,111,19,h.HONEY)
	h.type_at(408,152,624,"C A S I N O    R O Y A L E     /     1 9 6 6",15,h.HONEY,h.bold)
	var title="Party menu" if party.online else "Paused"
	h.type_at(408,207,624,title if page=="pause" else page.capitalize(),45,h.IVORY,h.serif)
	h.banner(469,250,502)
	match page:
		"pause":
			h.button(464,287,512,60,"Resume","resume",true)
			h.button(464,359,512,60,"Options","options")
			h.button(464,431,512,60,"Main Menu","confirm")
			h.button(464,503,512,60,"Quit Game","quit",false,true,Color("4b2330"))
			if party.online and party.internet:
				h.button(464,582,512,46,party.code+"    /    "+("Invite copied" if party.relay.copied>0 else "Copy invite"),"invite",false,true,Color("225046"),17)
			var hint="Party play continues while this menu is open." if party.online else "Save at the telephone in your suite."
			if g.zone=="cinema" and g.cinema.screening.playing: hint="Movie still playing   •   Resume and press U for controls."
			h.type_at(422,662,596,hint,17,h.FAINT)
			h.type_at(422,701,596,"Esc    Resume",16,h.HONEY,h.bold)
			return
		"options":
			for i in 3:
				var name=["Audio","Display","Controls"][i]
				h.button(464,298+90*i,512,67,name,name.to_lower())
		"audio":
			toggle(h,281,"Music","music",g.music_on)
			toggle(h,338,"Background chatter","chatter",g.chatter_on)
			toggle(h,395,"Smoking sounds","draw_sound",g.draw_sound_on)
			toggle(h,452,"ATM","atm_sound",g.atm_sound_on)
			adjust(h,529,"Footsteps",g.step_volume,"step_less","step_more")
		"display":
			toggle(h,315,"Fullscreen    F11","full",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN)
			toggle(h,380,"Vertical sync","vsync",DisplayServer.window_get_vsync_mode()!=DisplayServer.VSYNC_DISABLED)
			toggle(h,445,"Drink effects","effects",g.buzz.enabled)
			toggle(h,510,"Show HUD    F2","toggle_hud",show_hud)
		"controls":
			adjust(h,278,"Mouse sensitivity",sensitivity,"slow","fast")
			toggle(h,337,"Invert vertical look","invert",invert)
			var lines=["WASD   Move      •      Shift   Hurry      •      E   Interact","Tab   Pockets      •      T   Watch      •      J   Journal","G   Sip      •      Q   Set down or pick up      •      Y   Cheers","C   Smoke      •      X   Put out      •      Z   Combined grip","− / +   Stake      •      Space   Deal      •      R   Rebet","H   Hit      •      S   Stand      •      D   Double"]
			for i in lines.size(): h.type_at(420,422+i*32,600,lines[i],17,h.IVORY)
	h.button(464,650,512,53,"Esc    Back","back",false,true,h.PANEL,19)
