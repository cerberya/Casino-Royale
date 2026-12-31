extends RefCounted
const Look=preload("res://scripts/appearance.gd")
const LABELS=["Skin tone","Undertone","Eye color","Eye brightness"]
const ENDS=[["Light","Dark"],["Cool","Warm"],["Brown","Grey"],["Deep","Bright"]]
const X=907
const W=474
const FIRST=259
const STEP=103
const VELVET=Color("112728")
const TRIM=Color("ad844f")
var wardrobe=false
var grooming=false
var preview_hat=false
var walking=false
var selected=0
var drag=-1
var angle=0.
var error=""

func begin(is_wardrobe):
	wardrobe=is_wardrobe
	walking=false
	grooming=false
	preview_hat=false
	drag=-1
	selected=0
	angle=0.
	error=""

func draw(h):
	var room=h.game.dressing
	var values=room.draft
	h.draw_set_transform(Vector2(848,0),0,Vector2(-1,1))
	h.draw_texture_rect(room.view.get_texture(),Rect2(0,0,848,810),false)
	h.anchor(0,0,true)
	h.draw_rect(Rect2(848,0,592,810),Color("0c191c"))
	h.draw_rect(Rect2(848,0,3,810),TRIM)
	h.draw_rect(Rect2(856,0,1,810),Color("79603e"))
	h.star(1012,43,7,h.HONEY)
	h.star(1276,43,7,h.HONEY)
	h.type_at(X,43,W,"M A I S O N    R O Y A L E",15,h.HONEY,h.bold)
	h.type_at(X,92,W,"Dressing room",44,h.IVORY,h.serif)
	h.button(X,144,152,46,"Appearance","features",!wardrobe and !grooming,true,VELVET,17)
	h.button(X+161,144,152,46,"Wardrobe","clothes",wardrobe,true,VELVET,17)
	h.button(X+322,144,152,46,"Hair","hair",grooming,true,VELVET,17)
	if grooming: salon(h,values)
	elif wardrobe: clothes(h,values)
	else:
		for i in 4: slider(h,values,i)
	h.banner(X,648,W)
	if error!="": h.type_at(X,675,W,error,17,Color("ff9580"),h.bold)
	else: h.type_at(X,675,W,"Tab   Switch section     •     Arrow keys   Adjust",16,h.FAINT)
	h.button(X,710,111,55,"Reset","reset_look",false,true,VELVET,18)
	h.button(X+124,710,151,55,"Esc   Cancel","discard",false,true,VELVET,18)
	h.button(X+288,710,186,55,"E   Apply","apply_look",true)
	h.plate(164,22,520,61,Color("0b191bed"),TRIM,10)
	h.button(176,31,101,43,"Face","face",room.close_up,true,VELVET,17)
	h.button(285,31,110,43,"Torso","torso",room.torso_view,true,VELVET,17)
	h.button(403,31,134,43,"Full length","body",!room.close_up and !room.torso_view,true,VELVET,17)
	h.button(545,31,127,43,"Face front","straight",false,true,VELVET,17)
	h.plate(28,742,173,40,Color("0b191be6"),TRIM,20)
	h.type_at(28,762,173,"↔   Drag to turn",16,h.IVORY,h.bold)

	if wardrobe:
		h.button(619,740,201,44,("K   Take off" if values[Look.WORN] else "K   Put on") if values[Look.SHADES] else "K   Sunglasses","toggle_shades",false,values[Look.SHADES]!=0,VELVET,17)
		h.button(337,740,174,44,"Stand still" if walking else "Preview walk","walk_preview",walking,true,VELVET,17)

func slider(h,values,i):
	var y=FIRST+STEP*i
	var t=float(values[i])/Look.MAXIMUM[i]
	var focused=selected==i or Rect2(X,y-43,W,93).has_point(h.cursor)
	h.type_at(X,y-30,W,LABELS[i],21,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	var label=Look.EYE_NAMES[values[i]] if i==Look.EYES else str(values[i])
	h.type_at(X,y-30,W,label,20,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_RIGHT)
	var temp=values.duplicate()
	var n=7 if i==Look.EYES else 100
	h.plate(X-3,y-10,W+6,20,Color("070b0d"),TRIM if focused else Color("3b4140"),6)
	for j in n:
		temp[i]=roundi(float(j)*Look.MAXIMUM[i]/(n-1))
		var c=Look.complexion(temp) if i<Look.EYES else Look.eyes(temp)
		h.draw_rect(Rect2(X+float(W)*j/n,y-6,float(W)/n+.5,12),c)
	var p=Vector2(X+W*t,y)
	h.draw_circle(p,15,Color("090f12"),true,-1,true)
	h.draw_circle(p,13,h.HONEY if focused else h.IVORY,true,-1,true)
	h.draw_circle(p,9,Look.complexion(values) if i<Look.EYES else Look.eyes(values),true,-1,true)
	h.type_at(X,y+26,W,ENDS[i][0],15,h.FAINT,h.sans,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(X,y+26,W,ENDS[i][1],15,h.FAINT,h.sans,HORIZONTAL_ALIGNMENT_RIGHT)

func salon(h,values):
	for row in Look.GROOM.size():
		var index=values[Look.GROOM[row]]
		var y=221+row*139
		if row==selected: h.star(X-16,y,7,h.HONEY)
		h.type_at(X,y,W,["Hairstyle","Facial hair","Hair color"][row],20,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		if row==2:
			h.type_at(X,y,W,Look.DYE_NAMES[index],19,h.HONEY,h.sans,HORIZONTAL_ALIGNMENT_RIGHT)
			for j in Look.DYES.size():
				var x=X+j*60
				var rect=Rect2(x,y+20,54,42)
				h.plate(x,y+20,54,42,h.HONEY if index==j else VELVET,h.IVORY if rect.has_point(h.cursor) or j==index else Color("66573f"),6)
				h.plate(x+4,y+24,46,34,Color(Look.DYES[j]),h.INK,4)
				h.buttons.append([rect,"groom_2_%d"%j])
		else:
			var options=Look.CUTS if row==0 else Look.BEARDS
			for j in options.size():
				h.button(X+(j%4)*120,y+20+(46 if j>=4 else 0),114,40,options[j],"groom_%d_%d"%[row,j],index==j,true,VELVET,15)
	if values[Look.HAT]!=0:
		h.button(X,585,W,43,"Hide hat" if preview_hat else "Preview with hat","hat_preview",preview_hat,true,VELVET,17)
	else:
		h.type_at(X,601,W,"Color applies to hair, brows and facial hair",16,h.FAINT)

func clothes(h,values):
	for row in Look.ROWS.size():
		var slot=Look.ROWS[row]
		var index=values[slot]
		var y=216+row*72
		if row==selected: h.star(X-16,y,7,h.HONEY)
		h.type_at(X,y,W,Look.TITLES[row],20,h.IVORY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
		h.type_at(X,y,W,Look.ITEMS[row][index],19,h.HONEY,h.sans,HORIZONTAL_ALIGNMENT_RIGHT)
		for j in Look.ITEMS[row].size():
			var x=X+j*60
			var rect=Rect2(x,y+16,54,36)
			var hover=rect.has_point(h.cursor)
			h.plate(x,y+16,54,36,h.HONEY if index==j else VELVET,h.IVORY if hover or j==index else Color("66573f"),6)
			var col=Color(Look.PALETTES[row][j])
			var p=rect.get_center()
			if j==0 and slot in [Look.JACKET,Look.HAT,Look.TIE,Look.SHADES]:
				var ink=h.INK if index==0 else h.FAINT
				h.draw_circle(p,10,ink,false,1.7,true)
				h.draw_line(p+Vector2(-7,7),p+Vector2(7,-7),ink,1.7,true)
			elif slot==Look.SHADES:
				h.plate(x+4,y+20,46,28,Color("725f4b") if j<=4 else Color("bda987"),h.INK,4)
				glasses(h,j,p,col)
			elif slot in [Look.HAT,Look.TIE]:
				h.plate(x+4,y+20,46,28,Color("736c60") if col.get_luminance()<.34 else Color("30262b"),h.INK,4)
				accessory(h,slot,j,p,col)
			else:
				h.plate(x+4,y+20,46,28,col,h.INK,4)
				if (slot!=Look.SHIRT and j in [3,5]) or (slot==Look.SHIRT and j==5):
					var line=Color("536892") if slot==Look.SHIRT else Color("dddbc577")
					for k in range(-2,3):
						h.draw_line(p+Vector2(k*8,-12),p+Vector2(k*8,12),line,2. if slot==Look.SHIRT else 1.)
					if j==5 and slot!=Look.SHIRT:
						for k in range(-1,2): h.draw_line(p+Vector2(-22,k*8),p+Vector2(22,k*8),line)
			h.buttons.append([rect,"wear_%d_%d"%[row,j]])

func glasses(h,i,p,col):
	var frame=Color(Look.FRAMES[i])
	var wire=i<=4
	var shape=[[3,-4],[6,-6],[15,-6],[19,-3],[18,4],[14,7],[9,6],[4,2]] if wire else [[3,-5],[8,-6],[19,-6],[18,3],[16,6],[7,6],[4,4]]
	for side in [-1,1]:
		var pts=PackedVector2Array()
		for v in shape: pts.append(p+Vector2(side*v[0],v[1]))
		h.draw_colored_polygon(pts,col)
		pts.append(pts[0])
		h.draw_polyline(pts,frame,1.4 if wire else 2.6,true)
		h.draw_line(p+Vector2(side*9,-3),p+Vector2(side*12,-3),Color("ffffff9c"),1.3,true)
	h.draw_line(p+Vector2(-4,-3),p+Vector2(4,-3),frame,1.5 if wire else 3.,true)
	if wire: h.draw_line(p+Vector2(-7,-6),p+Vector2(7,-6),frame,1.2,true)

func accessory(h,slot,i,p,col):
	var shape=[]
	if slot==Look.TIE:
		if i<4:
			shape=[[-16,-9],[0,-3],[16,-9],[16,9],[0,3],[-16,9]]
			h.draw_circle(p,5,col.lightened(.1))
		else:
			shape=[[-6,-14],[6,-14],[3,-7],[6,8],[0,14],[-6,8],[-3,-7]]
	else:
		shape=[[-13,4],[-10,-9],[0,-7],[10,-9],[13,4]]
		if i==3: shape=[[-12,4],[-11,-4],[-7,-10],[0,-12],[7,-10],[11,-4],[12,4]]
		if i==4: shape=[[-10,7],[-12,-13],[12,-13],[10,7]]
		if i==5: shape=[[-16,3],[-13,-6],[-7,-9],[3,-8],[15,1],[20,4],[9,4],[7,7],[-13,7]]
		if i==6: shape=[[-13,4],[-13,-8],[13,-8],[13,4]]
		if i!=5:
			var y=7 if i==4 else 4
			h.draw_line(p+Vector2(-19,y+1),p+Vector2(19,y+1),col,4,true)
		if i==7:
			for s in [-1,1]: h.draw_line(p+Vector2(s*18,5),p+Vector2(s*21,-2),col,4,true)
	var verts=PackedVector2Array()
	for v in shape: verts.append(p+Vector2(v[0],v[1]))
	h.draw_colored_polygon(verts,col)
	if slot==Look.HAT and i!=5:
		h.draw_line(p+Vector2(-11,1),p+Vector2(11,1),Color("bf9a61") if i in [1,3,4,7] else h.INK,3,true)
	if slot==Look.TIE and i<4: h.draw_circle(p,4,col.lightened(.1))

func choose(room,slot,value):
	room.draft[slot]=value
	if slot==Look.SHADES:
		room.stop_gesture()
		room.draft[Look.WORN]=int(value!=0)
		room.close_up=true
		room.torso_view=false
		walking=false

func action(g,id):
	var room=g.dressing
	drag=-1
	error=""
	match id:
		"features","clothes","hair":
			room.stop_gesture()
			walking=false
			grooming=id=="hair"
			preview_hat=false
			wardrobe=id=="clothes"
			room.close_up=!wardrobe
			room.torso_view=false
			selected=0
			angle=0.
		"face","torso","body":
			if id!="body": walking=false
			room.close_up=id=="face"
			room.torso_view=id=="torso"
		"walk_preview":
			walking=!walking
			room.close_up=false
			room.torso_view=false
		"toggle_shades":
			if wardrobe and room.draft[Look.SHADES]:
				room.draft[Look.WORN]=1-room.draft[Look.WORN]
				room.motion.begin(room.draft[Look.SHADES],room.draft[Look.WORN],false)
		"straight": angle=0.
		"hat_preview": preview_hat=!preview_hat
		"apply_look": room.finish(g,true)
		"discard": room.finish(g,false)
		"reset_look":
			room.stop_gesture()
			if wardrobe: room.draft[Look.WORN]=0
			if wardrobe or grooming:
				for slot in (Look.GROOM if grooming else Look.ROWS): room.draft[slot]=Look.DEFAULT[slot]
			else:
				for i in 4: room.draft[i]=Look.DEFAULT[i]
			angle=0.
		_:
			if id.begins_with("wear_") or id.begins_with("groom_"):
				var choice=id.split("_")
				selected=int(choice[1])
				var slots=Look.GROOM if id.begins_with("groom_") else Look.ROWS
				choose(room,slots[selected],int(choice[2]))

func scrub(g,x):
	g.dressing.draft[drag]=roundi(clampf((x-X)/W,0.,1.)*Look.MAXIMUM[drag])

func input(g,event):
	var room=g.dressing
	if event is InputEventMouseMotion:
		g.hud.cursor=event.position
		if drag==4: angle=wrapf(angle-event.relative.x*.009,-PI,PI)
		elif drag>=0: scrub(g,event.position.x)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		drag=-1
		if !event.pressed or g.hud.click(event.position): return
		if event.position.x<848:
			drag=4
		elif !wardrobe and !grooming:
			for i in 4:
				if Rect2(X-16,FIRST+i*STEP-21,W+32,45).has_point(event.position):
					selected=i
					drag=i
					scrub(g,event.position.x)
					return
	elif event is InputEventKey and event.pressed:
		if event.echo and event.keycode not in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]: return
		var slots=Look.GROOM if grooming else (Look.ROWS if wardrobe else [0,1,2,3])
		match event.keycode:
			KEY_ESCAPE: action(g,"discard")
			KEY_ENTER,KEY_KP_ENTER,KEY_E: action(g,"apply_look")
			KEY_TAB: action(g,"hair" if wardrobe else ("features" if grooming else "clothes"))
			KEY_K: action(g,"toggle_shades")
			KEY_F11: g.action("full")
			KEY_UP,KEY_DOWN: selected=wrapi(selected+(1 if event.keycode==KEY_DOWN else -1),0,slots.size())
			KEY_LEFT,KEY_RIGHT:
				var i=slots[selected]
				var step=5 if event.shift_pressed and Look.MAXIMUM[i]==100 else 1
				var next=room.draft[i]+(step if event.keycode==KEY_RIGHT else -step)
				choose(room,i,wrapi(next,0,Look.MAXIMUM[i]+1) if wardrobe or grooming else clampi(next,0,Look.MAXIMUM[i]))
