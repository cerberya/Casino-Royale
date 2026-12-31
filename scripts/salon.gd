extends "res://scripts/tables.gd"

var machines=[]
var current_machine=0
var nearby_machine=0
var roll_time=0.0
var stops=0
var four=preload("res://scripts/baccarat_four.gd").new()
var bac_table
var bac_cards=[]
var bac_pot
var bac_timer=0.0
var v_head
var v_eyes
var v_wrists=[]
var v_reach=0.0
var v_side=0

func install_games():
	# The cabinet shells are batched with the walls. Moving pieces stay separate.
	for cabinet in cabinets:
		var moving=group(cabinet,Vector3.ZERO,"Mechanism")
		var drums=[]
		var initial=[3,0,5]
		for i in 3:
			var drum=group(moving,Vector3(-.231+i*.202,1.495,.394),"Drum")
			for j in Bank.STRIP.size():
				var a=TAU*j/Bank.STRIP.size()
				var center=Vector3(0,sin(a),cos(a))*.246
				var picture=sheet(drum,center,.195,.161,tex("symbol"+str(Bank.STRIP[j]),1,1,.62))
				picture.rotation.x=PI/2-a
			drum.rotation.x=initial[(i+machines.size())%3]*TAU/10
			drums.append(drum)
		var lever=group(moving,Vector3(.336,1.19,.675),"Pull handle")
		rod(lever,Vector3(-.052,0,0),Vector3(.036,0,0),.056,bronze)
		rod(lever,Vector3.ZERO,Vector3.UP*.375,.016,gold)
		rod(lever,Vector3.UP*.289,Vector3.UP*.356,.026,ebony)
		var knob=orb(lever,Vector3.UP*.385,Vector3.ONE*.058,mat("e0132b",.25,.19,.28))
		hoop(lever,Vector3.UP*.346,.042,.007,gold)
		lever.rotation.x=.17
		var lamp=bulb(moving,Vector3(0,2.35,.36),"ff723d",0,1.52)
		machines.append({"drums":drums,"lever":lever,"knob":knob,"lamp":lamp,"starts":[],"ends":[]})
	build_baccarat()

func pull_handle():
	if !bank.can_bet(): return
	bank.pull()
	var m=machines[current_machine]
	roll_time=0.0
	stops=0
	m.starts.clear()
	m.ends.clear()
	for i in 3:
		var start=m.drums[i].rotation.x
		m.starts.append(start)
		m.ends.append(start+TAU*(2+i)+fposmod(bank.reels[i]*TAU/10-start,TAU))

func roll_tick(dt):
	if bank.state!="reels": return
	roll_time+=dt
	var m=machines[current_machine]
	m.lever.rotation.x=.17+1.52*(smoothstep(0,.26,roll_time)-smoothstep(.28,.65,roll_time))
	m.lamp.light_energy=1.4+.94*sin(roll_time*22)
	for i in 3:
		var t=clampf((roll_time-.16)/(1.42+i*.57),0.0,1.0)
		var eased=1-pow(1-t,1.58)
		var bump=.048*sin(t*PI*32)*smoothstep(.90,.96,t)*(1-smoothstep(.96,1,t))
		m.drums[i].rotation.x=lerpf(m.starts[i],m.ends[i],eased)+bump
		if t>=1:
			stops=maxi(stops,i+1)
			m.drums[i].rotation.x=bank.reels[i]*TAU/10
	if stops==3:
		m.lamp.light_energy=0
		bank.settle_slots()

func build_baccarat():
	bac_table=group(self,BAC,"Baccarat • Vivienne")
	bac_table.rotation.y=PI
	var t=group(bac_table,Vector3.ZERO,"Peacock blue table")
	four.build(self,t)
	bac_pot=group(bac_table,Vector3.ZERO,"Baccarat bet")
	pile(bac_pot,Vector3.ZERO,1,5,.05)
	hoop(bac_pot,Vector3.ZERO,four.SPOT+.009,.006,mat("ffde80",.26,.33,.68))
	place_baccarat()
	batch(t)
	spot(bac_table,Vector3(0,4.1,.97),Vector3(0,1,-.28),"fff2d6",5.4,6,36)
	bulb(bac_table,Vector3(.23,2.16,.36),"bfdeff",1.36,2.59)
	bulb(bac_table,Vector3(-.66,2.41,-1.59),"ff7759",1.66,2.23)
	vivienne()

func place_baccarat():
	bac_pot.position=four.chip(four.local_slot(self),bank.baccarat_side)

func clear_baccarat():
	for node in bac_cards: node.queue_free()
	bac_cards.clear()
	four.dealt=[[],[]]
	v_reach=0

func deal_baccarat(order=[]):
	if !bank.can_bet(): return
	clear_baccarat()
	if order.is_empty(): bank.start_baccarat()
	else:
		bank.begin_round("baccarat")
		bank.deal_order=order.duplicate(true)
	bac_timer=.16

func baccarat_tick(delta):
	bac_timer-=delta
	if bac_timer>0: return false
	if bank.deal_order.is_empty():
		bank.settle_baccarat()
		return true
	var side=bank.deal_order[0][0]
	var card=bank.deal_order[0][1]
	var hand=bank.player if side==0 else bank.dealer
	var target=four.card_position(side,hand.size())
	bank.reveal_baccarat()
	four.dealt[side].append(card)
	var n=sheet(bac_table,Vector3(1.04,1.15,-.541),four.CARD.x,four.CARD.y,tex("card%02d"%card,1,1,.12,true))
	bac_cards.append(n)
	var tw=n.create_tween()
	tw.tween_property(n,"position",target,.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	v_side=side
	v_reach=.43
	bac_timer=.47
	return true

func vivienne():
	var body=preload("res://art/staff/vivienne.glb").instantiate()
	bac_table.add_child(body)
	body.name="Vivienne"
	body.position=Vector3(0,0,-1.024)
	v_head=body.find_child("VivienneHead",true,false)
	v_eyes=v_head.get_node("VivienneEyes")
	v_wrists=[body.find_child("VivienneWristL",true,false),body.find_child("VivienneWristR",true,false)]

func animate_vivienne(clock,dt,camera_pos):
	var look=bac_table.to_local(camera_pos)-v_head.position
	var angle=clampf(atan2(look.x,look.z),-.54,.54) if look.z>0 else .0
	v_head.rotation.y=lerp_angle(v_head.rotation.y,angle,1-exp(-dt*5))
	v_head.rotation.z=.029*sin(clock*.92)
	v_head.rotation.x=.051+.029*sin(clock*1.72)+.12*sin(PI*v_reach/.43)
	v_eyes.scale.y=.11 if fmod(clock+1.1,4.17)<.13 else 1.
	v_reach=maxf(0,v_reach-dt)
	for i in 2:
		var move=sin(PI*v_reach/.43) if i==v_side else 0
		v_wrists[i].rotation.x=-.04-.34*move
		v_wrists[i].rotation.y=(.48 if i==0 else -.48)*move
