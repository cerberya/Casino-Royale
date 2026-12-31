extends "res://scripts/room.gd"
const Bank = preload("res://scripts/bank.gd")
var bank=Bank.new()
var wheel
var marble_ball
var r_table
var b_table
var head
var eyes
var wrists=[]
var cards=[]
var shoe
var bet_stack
var marker
var spin_t=0.0
var spin_origin=0.0
var ball_start=0.0
var ball_finish=0.0
var wave_time=0.0

func build_tables():
	b_table=group(self,BJ,"Blackjack")
	r_table=group(self,ROU,"Roulette")
	for t in [b_table,r_table]:
		var parts=group(t,Vector3.ZERO,"Furnishings")
		var bj=t==b_table
		var w=1.41 if bj else 1.54
		obstacles.append([Vector2(t.position.x,t.position.z),Vector2(w+.24,1.09)])
		box(parts,Vector3(0,.79,0),Vector3(w*2,.32,1.64),wood)
		box(parts,Vector3(0,.689,0),Vector3(w*2+.019,.041,1.66),gold)
		box(parts,Vector3(0,.985,0),Vector3(w*2,.084,1.64),tex("felt",2,1) if bj else wood)
		for s in [-1,1]:
			cyl(parts,Vector3(s*.81,.32,0),.27,.63,wood,.84)
			cyl(parts,Vector3(s*.81,.08,0),.37,.16,bronze,.82)
			hoop(parts,Vector3(s*.81,.23,0),.27,.024,gold)
			rod(parts,Vector3(-w,.98,.803*s),Vector3(w,.98,.803*s),.075,ebony)
			rod(parts,Vector3(w*s,.98,-.8),Vector3(w*s,.98,.8),.075,ebony)
			rod(parts,Vector3(-w,.918,.858*s),Vector3(w,.918,.858*s),.012,gold)
			for z in [-1,1]:
				orb(parts,Vector3(s*w,.98,.8*z),Vector3.ONE*.077,gold)
			var seat=Vector3(s*.91,0,1.23)
			stool(parts,seat)
			obstacles.append([Vector2(t.position.x+seat.x,t.position.z+seat.z),Vector2(.44,.44)])
		sheet(parts,Vector3(0,.813,.826),2*w,.205,tex("greek",2,1,.18),true)
		sheet(parts,Vector3(0,.22,.12),w*2,.07,tex("greek",4,1))
		var sign=group(parts,Vector3(-1.262 if bj else 1.365,0,-.62),"Table sign")
		cyl(sign,Vector3.UP*1.55,.023,1.05,gold)
		cyl(sign,Vector3.UP*1.075,.092,.08,bronze,.38)
		box(sign,Vector3.UP*2.04,Vector3(1.22,.364,.068),gold)
		box(sign,Vector3(0,2.04,.04),Vector3(1.18,.322,.034),ebony)
		label3(sign,Vector3(0,2.077,.07),"BLACKJACK" if bj else "ROULETTE",.146,"ffda91")
		label3(sign,Vector3(0,1.949,.07),"P A Y S   3   T O   2" if bj else "S I N G L E    Z E R O",.058,"f5ead1",0,false)
		for i in 7:
			var x=(-.35 if bj else .57)+(i-3)*.077
			stack(parts,Vector3(x,1.042 if bj else 1.028,-.638),i,4+(i*3)%7)
		if bj:
			blackjack_details(parts)
			shoe=Vector3(.926,1.121,-.366)
			var tray=group(parts,shoe-Vector3.UP*.09,"Six deck shoe")
			tray.rotation.y=-.24
			box(tray,Vector3(0,.025,0),Vector3(.246,.049,.355),wood)
			box(tray,Vector3(0,.051,0),Vector3(.247,.007,.354),gold)
			box(tray,Vector3(0,.074,.003),Vector3(.177,.041,.268),silk)
			for j in 5: box(tray,Vector3(0,.058+j*.008,.139),Vector3(.17,.0018,.004),bronze)
			sheet(tray,Vector3(0,.096,.003),.176,.259,tex("card52",1,1,.13,true))
			for x in [-.107,.107]:
				box(tray,Vector3(x,.083,0),Vector3(.038,.109,.352),ebony)
				box(tray,Vector3(x,.139,0),Vector3(.037,.004,.351),gold)
			box(tray,Vector3(0,.09,-.156),Vector3(.191,.114,.04),ebony)
			label3(tray,Vector3(0,.023,.179),"R O Y A L E",.022,"ffdf92")
			for i in 4: stack(parts,Vector3(-.978+i*.083,1.031,.364+.078*cos(i*.96)),i,4+i)
			droid(t)
			obstacles.append([Vector2(BJ.x,BJ.z-1.06),Vector2(.68,.58)])
		else:
			sheet(parts,Vector3(0,1.03,0),3.08,1.64,tex("layout"))
			make_wheel()
		batch(parts)
	bet_stack=group(b_table,Vector3(.592,1.032,.398),"Your wager")
	stack(bet_stack,Vector3.ZERO,0,6)
	bet_stack.hide()
	marker=group(r_table,Vector3.ZERO,"Wager markers")
	marker.hide()

func blackjack_details(p):
	var felt=tex("baize",1,1,.075)
	felt.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	felt.roughness=.98
	sheet(p,Vector3(0,1.029,0),2.82,1.64,felt)
	var leather=mat("37131f",.036,.45)
	var accent=mat("d5a357",.52,.24,.09)
	for sign_x in [-1,1]:
		var x=sign_x*1.389
		rod(p,Vector3(x,1.011,-.783),Vector3(x,1.011,.78),.062,leather,1.,22)
		for off in [-.041,.041]:
			rod(p,Vector3(x+off,1.059,-.766),Vector3(x+off,1.059,.766),.0038,accent)
		for z in [-.763,-.343,.343,.763]:
			cyl(p,Vector3(x,1.075,z),.022,.007,accent)
		for z in [-.791,.791]:
			orb(p,Vector3(x,1.01,z),Vector3(.067,.069,.067),accent)
			rod(p,Vector3(0,1.009,z),Vector3(x,1.009,z),.061,leather,1.,24)
			rod(p,Vector3(0,1.059,z-.035),Vector3(x,1.059,z-.035),.004,accent)
			for j in 33:
				box(p,Vector3((j+.5)*.041*sign_x,1.068,z+.016),Vector3(.022,.002,.002),silk)
	var rack=group(p,Vector3(-.35,1.026,-.638),"Brass chip rack")
	box(rack,Vector3.ZERO,Vector3(.633,.02,.15),accent)
	box(rack,Vector3.UP*.008,Vector3(.593,.018,.129),ebony)
	for j in 8: box(rack,Vector3((j-3.5)*.077,.028,0),Vector3(.006,.026,.119),accent)
	for end in [-.07,.07]: box(rack,Vector3(0,.025,end),Vector3(.624,.039,.011),wood)
	box(rack,Vector3(0,.041,.071),Vector3(.627,.006,.014),accent)
	var discard=group(p,Vector3(-1.095,1.03,-.392),"Discard tray")
	box(discard,Vector3.UP*.012,Vector3(.223,.024,.291),wood)
	for side in [-1,1]:
		box(discard,Vector3(side*.106,.052,0),Vector3(.011,.077,.289),accent)
		box(discard,Vector3(0,.052,side*.138),Vector3(.204,.077,.011),wood)
	for j in 5:
		var card=sheet(discard,Vector3(0,.027+j*.005,0),.179,.244,tex("card52",1,1,.13,true))
		card.rotation.y=.037*j

func chip_position(kind,number):
	var x=0.0
	var y=0.0
	if kind<6:
		x=207+[2,3,1,4,0,5][kind]*198
		y=522
	elif kind<9:
		x=306+396*(kind-6)
		y=416
	elif kind==9:
		x=65 if !number else 157+int((number-1)/3)*99
		y=196 if !number else 84+(3-number%3)%3*112
	else:
		x=1336
		y=84+(kind-10)*112
	return Vector3(.604+(x/1400.0-.5)*1.594,1.033,(y/620.0-.5)*1.012)

func mark_bet():
	for n in marker.get_children(): n.queue_free()
	var piles={}
	for entry in bank.chips:
		var k=Vector2i(entry[0],entry[1])
		piles[k]=piles.get(k,0)+entry[2]
	for k in piles:
		var p=chip_position(k.x,k.y)
		var outside=k.x<9
		p+=Vector3(.061 if outside else .025,.0,.029 if outside else .041)
		var qty=mini(4,1+int(piles[k]/500))
		var color=clampi(bank.STAKES.bsearch(piles[k]),0,bank.STAKES.size()-1)
		pile(marker,p,color,qty,.026,.009)
		hoop(marker,p+Vector3.UP*.003,.031,.002,neon)
	marker.show()

func stool(parent,p):
	var seat=group(parent,p,"Velvet stool")
	cyl(seat,Vector3(0,.053,0),.259,.092,bronze,.71)
	cyl(seat,Vector3(0,.314,0),.056,.56,gold)
	hoop(seat,Vector3(0,.21,0),.208,.016,gold)
	cyl(seat,Vector3(0,.602,0),.285,.114,bronze)
	hoop(seat,Vector3(0,.659,0),.277,.012,gold)
	orb(seat,Vector3(0,.686,0),Vector3(.304,.095,.304),wine)
	for s in [-1,1]:
		rod(seat,Vector3(s*.182,.58,.156),Vector3(s*.18,1.01,.248),.02,gold)
	orb(seat,Vector3(0,1,.236),Vector3(.316,.183,.074),wine)
	orb(seat,Vector3(0,1,.292),Vector3(.269,.15,.036),mat("64132b"))
	for x in [-.135,0,.135]:
		orb(seat,Vector3(x,1,.324),Vector3.ONE*.012,gold)

	return seat

const CLAY=["c72d39","118c79","422f85","225abe","222036","cc742a","951657","188a9c"]
var chip_colors={}

func chip_material(tint):
	if !chip_colors.has(tint):
		var m=ShaderMaterial.new()
		m.shader=preload("res://scripts/clay.gdshader")
		m.set_shader_parameter("tint",tint)
		chip_colors[tint]=m
	return chip_colors[tint]

func pile(parent,p,i,n,r=.038,height=.011):
	var clay=chip_material(Color(CLAY[i%CLAY.size()]))
	for j in n:
		var offset=Vector3(.025*cos(j*3.2),0,.023*sin(j*2.4))*r
		var c=cyl(parent,p+offset+Vector3.UP*((.5+j)*height),r,height*.985,clay,1,32)
		c.rotation.y=.56*j+.45*i

func stack(parent,p,i,n):
	pile(parent,p,i,n)

func make_wheel():
	var base=group(r_table,Vector3(-.82,1.031,0),"European wheel")
	cyl(base,Vector3.UP*.091,.579,.18,wood,1.043,64)
	hoop(base,Vector3.UP*.179,.57,.042,gold)
	hoop(base,Vector3.UP*.201,.538,.018,ebony)
	hoop(base,Vector3.UP*.071,.591,.009,gold)
	wheel=group(base,Vector3.UP*.19,"Rotor")
	sheet(wheel,Vector3.ZERO,1.048,1.048,tex("wheel",1,1,.11,true))
	cyl(wheel,Vector3.UP*.038,.308,.074,wood,.54,48)
	for r in [.309,.411,.523]: hoop(wheel,Vector3.UP*.008,r,.006,gold)
	for i in 37:
		var a=TAU*(i+.5)/37
		var v=Vector3(sin(a),0,-cos(a))
		rod(wheel,v*.31+Vector3.UP*.015,v*.41+Vector3.UP*.015,.006,gold)
	cyl(wheel,Vector3.UP*.091,.143,.125,bronze,.4)
	cyl(wheel,Vector3.UP*.176,.027,.219,gold)
	orb(wheel,Vector3.UP*.295,Vector3.ONE*.047,gold)
	for i in 4:
		var p=Vector3(cos(i*PI/2)*.143,.222,sin(i*PI/2)*.143)
		rod(wheel,Vector3.UP*.222,p,.015,gold)
		orb(wheel,p,Vector3.ONE*.025,gold)
	marble_ball=orb(base,Vector3(0,.218,-.365),Vector3.ONE*.024,mat("fff3d5",.07,.23,.55))
	batch(wheel)

func start_spin(number=-1):
	if !bank.can_spin(): return
	bank.spin()
	if number>=0: bank.result=number
	spin_t=0.0
	spin_origin=wheel.rotation.y
	ball_start=atan2(marble_ball.position.x,-marble_ball.position.z)
	# The printed ring runs clockwise, Godot's positive yaw is counterclockwise.
	ball_finish=ball_start+TAU*5+fposmod(TAU*Bank.ORDER.find(bank.result)/37-spin_origin-ball_start,TAU)

func animate_wheel(delta):
	spin_t+=delta
	var t=minf(1,spin_t/4.2)
	wheel.rotation.y=spin_origin+TAU*2*(1-pow(1-t,2.2))
	var a=lerpf(ball_start,ball_finish,1-pow(1-t,2.18))
	var radius=.36+.136*smoothstep(0,.09,t)*(1-smoothstep(.67,.93,t))
	marble_ball.position=Vector3(sin(a)*radius,.22+.023*abs(sin(61*t))*(1-smoothstep(.72,.95,t)),-cos(a)*radius)
	if t>=1:
		wheel.rotation.y=spin_origin
		bank.land()

func show_hand(animate=true,deal_all=false,draw_side=-1):
	bet_stack.visible=!bank.player.is_empty()
	bet_stack.position.x=.939 if bank.player.size()>=6 else .592
	var old_count=0 if deal_all else cards.size()
	for n in cards: n.queue_free()
	cards.clear()
	var idx=0
	for side in [0,1]:
		var hand=bank.player if side==0 else bank.dealer
		var sep=minf(.197,1.51/maxi(1,hand.size()-1))
		for j in hand.size():
			var id=52 if side==1 and j==1 and bank.state=="play" else hand[j]
			var goal=Vector3((j-(hand.size()-1)*.5)*sep,1.035+j*.001,.393 if side==0 else -.28)
			var n=sheet(b_table,goal,.182,.256,tex("card%02d"%id,1,1,.12,true))
			# Keep the edge and contact shadow attached to the card as it slides.
			var edge=box(n,Vector3(0,-.0015,0),Vector3(.955,.0027,.96),silk)
			edge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.rotation.y=.023*sin(idx*51)
			cards.append(n)
			if animate and (old_count==0 or (old_count<bank.player.size()+bank.dealer.size() and j==hand.size()-1 and side==draw_side)):
				n.position=shoe+Vector3.UP*.01
				var tw=create_tween()
				tw.tween_property(n,"position",goal,.23).set_delay(.08*idx if old_count==0 else 0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			idx+=1
	if animate and old_count<cards.size(): wave_time=.49

func droid(parent):
	var body=preload("res://art/staff/rene.glb").instantiate()
	parent.add_child(body)
	body.name="René • croupier 07"
	body.position=Vector3(0,0,-1.035)
	head=body.find_child("ReneHead",true,false)
	eyes=head.get_node("ReneEyes")
	wrists=[body.find_child("ReneWristL",true,false),body.find_child("ReneWristR",true,false)]
	bulb(parent,Vector3(0,1.88,.14),"ffe3c4",.88,2.35)

func animate_dealer(clock,dt,camera_pos):
	wave_time=maxf(0,wave_time-dt)
	var reach=sin(wave_time*PI/.49)
	wrists[1].rotation.x=-reach*.36
	wrists[1].rotation.y=-reach*.51
	# Rest the brass cuff above the tallest stack in the chip rack.
	wrists[0].rotation.x=-.29-.035*(1+sin(clock*1.42))
	var delta_x=camera_pos.x-head.global_position.x
	var delta_z=camera_pos.z-head.global_position.z
	var target=clampf(atan2(delta_x,delta_z),-.68,.68) if delta_z>0 else 0.0
	head.rotation.y=lerp_angle(head.rotation.y,target,1-exp(-dt*4))
	head.rotation.x=.063+.032*sin(1.83*clock)+.19*reach
	head.rotation.z=.025*sin(clock)
	eyes.scale.y=.13 if fmod(clock,4.12)<.124 else 1.
