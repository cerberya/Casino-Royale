extends RefCounted
const TITLES=["After the Last Hand","Ipanema Terrace","The Velvet Strut"]
const GENRES=["Soft jazz   /   1962","Bossa nova   /   1964","Uptempo funk   /   1969"]
const PLAYER=preload("res://art/records/royale_r66.glb")
const VINYL=[preload("res://art/records/lp_0.glb"),preload("res://art/records/lp_1.glb"),preload("res://art/records/lp_2.glb")]
const COVERS=[preload("res://art/records/sleeve_0.glb"),preload("res://art/records/sleeve_1.glb"),preload("res://art/records/sleeve_2.glb")]
const MODEL_SCALE=2.45
# Leave the straight path from the elevator to the dressing room clear at z=5.6.
const SUITE_AT=Vector3(-3.12,0,6.46)
var zone_id
var at
const AT=Vector3(-3.78,0,4.16)
var tracks=[]
var selected=-1
var since=0.
var speaker
var platter
var unit
var pickup
var rest
var last_angle=0.
var last_yaw=PARK
var last_lift=CRADLE
var lift=CRADLE
var arm
var playing=-1
var gain=70
var records=[]
var jackets=[]
var deck
var focus=0
var flip=0.
var direction=1
var was=-1
var changed=-100.
var delay=0.
var disc
var hands=[]
var grips=[]
var flip_from=0
var browse_time=-100.
# The R66's pivot angles put the stylus over the rest and the 145–62 mm groove band.
const PARK=.61
const LEAD=.155
const RUNOUT=-.26
const CRADLE=.014
const LIFT=.132
const RPM=TAU/1.8 # 33 1/3 revolutions per minute, in radians per second
const RETURN_TIME=1.64
const PLAY_DELAY=3.34

func build(g,root):
	speaker=AudioStreamPlayer.new()
	g.add_child(speaker)
	for i in 3:
		var wav=load("res://art/record_%d.wav"%i)
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=roundi(wav.get_length()*wav.mix_rate)
		tracks.append(wav)
	zone_id=String(root.name)
	at=SUITE_AT if zone_id=="suite" else AT
	deck=g.group(root,at,"Hi-Fi • 1966")
	deck.rotation.y=PI
	var lib=g.library
	g.zone_obstacle(root,Vector2(at.x,at.z),Vector2(1.61,.79))
	g.zone_spot(root,"records",at+Vector3(0,1.17,-.47),"Choose a record",2.65)
	for s in [-1,1]:
		for z in [-.31,.31]: g.rod(deck,Vector3(s*1.18,0,z),Vector3(s*1.086,.31,z),.044,g.gold,1.65)
	g.box(deck,Vector3(0,.662,0),Vector3(2.51,.787,.93),lib.walnut)
	for y in [.31,.99]: g.box(deck,Vector3(0,y,.47),Vector3(2.51,.026,.034),lib.gold)
	for s in [-1,1]:
		g.box(deck,Vector3(.83*s,.651,.47),Vector3(.72,.59,.044),lib.panel)
		for i in 17: g.box(deck,Vector3(.83*s+(i-8)*.04,.651,.496),Vector3(.013,.56,.021),lib.gold)
		g.cyl(deck,Vector3(.267*s,.534,.516),.069,.116,g.gold,1.,24).rotation.x=PI/2
	g.label3(deck,Vector3(0,.749,.487),"S T E R E O",.105,"f5c16a")
	unit=PLAYER.instantiate()
	deck.add_child(unit)
	unit.scale=Vector3.ONE*MODEL_SCALE
	unit.position=Vector3(-.55,1.0555,0)
	platter=unit.find_child("Platter",true,false)
	arm=unit.find_child("Tonearm",true,false)
	pickup=arm.get_node("Pickup")
	rest=unit.transform*(platter.position+Vector3.UP*.0169)
	disc=g.group(deck,rest,"Record")
	for i in VINYL.size():
		var pressing=VINYL[i].instantiate()
		disc.add_child(pressing)
		pressing.scale=Vector3.ONE*MODEL_SCALE
		records.append(pressing)
	for side in [-1,1]:
		var hand=g.group(deck)
		hands.append(hand)
		var palm=g.group(hand)
		palm.scale=Vector3.ONE*1.65
		grips.append(g.rig_hand(palm,"jacket" if side>0 else "vinyl"))
		g.shirt_arm(grips[-1],Vector3(.35,-.8,.29) if side<0 else Vector3(.31,-.49,.9))
		hand.hide()
	var crate=g.group(deck,Vector3(.706,1.057,0))
	for side in [-1,1]:
		g.box(crate,Vector3(side*.487,.226,0),Vector3(.048,.441,.87),lib.walnut)
		g.box(crate,Vector3(side*.487,.451,0),Vector3(.048,.018,.87),lib.gold)
		g.box(crate,Vector3(0,.16,side*.424),Vector3(1.01,.315,.04),lib.walnut)
		g.box(crate,Vector3(0,.31,side*.424),Vector3(1.03,.022,.049),lib.gold)
	g.box(crate,Vector3(0,.161,.45),Vector3(.567,.136,.027),lib.panel)
	g.label3(crate,Vector3(0,.166,.468),"L  P     /    3  3",.072,"ffdb87")
	for i in COVERS.size():
		var jacket=g.group(deck,Vector3.ZERO,TITLES[i])
		jackets.append(jacket)
		var cover=COVERS[i].instantiate()
		jacket.add_child(cover)
		cover.scale=Vector3.ONE*2.67
	pose()
	g.bulb(deck,Vector3(.17,2.42,.84),"ffe3be",.72,2.48)
	var fill=g.spot(deck,Vector3(-.8,1.93,-.48),rest,"c4e3ff",.65,1.53,58.,false)
	fill.light_specular=.64
	if zone_id=="suite": return
	g.box(deck,Vector3(0,2.58,-.618),Vector3(2.64,.365,.084),lib.gold)
	g.box(deck,Vector3(0,2.58,-.563),Vector3(2.59,.326,.041),lib.panel)
	g.label3(deck,Vector3(0,2.58,-.538),"R O Y A L E    R E C O R D S",.159,"ffd389")


func now():
	return Time.get_ticks_msec()*.001

func elapsed():
	return fposmod(maxf(0.,now()-since),tracks[selected].get_length()) if selected>=0 else 0.

func busy():
	return now()<since

func packet():
	return ["suite_vinyl" if zone_id=="suite" else "vinyl",selected,now()-since if busy() else elapsed(),was]

func valid(data):
	if data.size()!=4 or !(data[1] is int) or data[1] not in [-1,0,1,2] or !(data[3] is int) or data[3] not in [-1,0,1,2]: return false
	return typeof(data[2]) in [TYPE_INT,TYPE_FLOAT] and data[2]>= -5 and data[2]<=65

func set_track(g,i,offset=0.,previous=-1):
	if previous>=0 and previous==selected:
		pose()
		last_angle=platter.rotation.y
		last_yaw=arm.rotation.y
		last_lift=lift
	was=previous
	selected=i
	if i>=0: focus=i
	delay=(RETURN_TIME if was>=0 else 0.)+(PLAY_DELAY if i>=0 else 0.)
	since=now()-offset
	changed=since-delay
	browse_time=-100.
	playing=-1
	speaker.stop()
	update(g)

func choose(g,id,i):
	if !(i is int) or i not in [-1,0,1,2] or busy(): return
	if id!=1:
		var pos=g.party.positions.get(id,[])
		if !pos or pos[0]!=zone_id or pos[1].distance_to(g.roots[zone_id].to_global(at+Vector3.UP*1.72))>3.5: return
	var pause=(RETURN_TIME if selected>=0 else 0.)+(PLAY_DELAY if i>=0 else 0.)
	set_track(g,i,-pause if g.zone==zone_id or g.party.online else 0.,selected)
	if g.party.server:
		for peer in g.party.people:
			if peer!=1: g.party.send(peer,"table",packet())

func browse(dir):
	if busy(): return
	direction=dir
	flip_from=focus
	focus=posmod(focus+dir,3)
	browse_time=now()

func camera(g):
	var target=deck.to_global(Vector3(0,1.48,0))
	var pos=deck.to_global(Vector3(0,2.95,2.10))
	var t=1.-exp(-g.get_process_delta_time()*13.)
	g.cam.global_transform=g.cam.global_transform.interpolate_with(Transform3D(Basis.looking_at(target-pos),pos),t)
	g.cam.fov=lerpf(g.cam.fov,45.,t)

func cue(yaw,pitch):
	arm.rotation.y=yaw
	lift=pitch
	pickup.basis=Basis(Vector3(.88266,0,.47).normalized(),-lift)

func follow_groove(t):
	var length=tracks[selected].get_length()
	var remaining=length-t
	var yaw=lerpf(LEAD,RUNOUT,t/length)
	# Lift, sweep back and set down for the next revolution of the audio loop.
	var reset=smoothstep(.65,.21,remaining)
	cue(lerpf(yaw,LEAD,reset),LIFT*(smoothstep(.86,.65,remaining)-smoothstep(.21,0.,remaining)))

# A change uses the same path in reverse after the needle clears the vinyl.
func transfer(i,t):
	var slide=smoothstep(.58,1.58,t)
	var lower=smoothstep(1.53,2.36,t)
	var flatten=smoothstep(1.31,2.,t)
	var jacket=jackets[i]
	var opening=jacket.transform*Vector3(-.825,0,0)
	var flat=Vector3(rest.x,1.88,rest.z)
	disc.visible=t>.57
	disc.position=jacket.position.lerp(opening,slide).lerp(flat,flatten).lerp(rest,lower)
	disc.basis=(jacket.basis*Basis(Vector3.RIGHT,PI/2)).slerp(Basis.IDENTITY,flatten)

func pose():
	var age=now()-changed
	var removing=was>=0 and age<RETURN_TIME
	var t=age-(RETURN_TIME if was>=0 else 0.)
	var current=was if removing else selected
	var handling=remap(clampf(age,.5,RETURN_TIME),.5,RETURN_TIME,2.36,.1) if removing else t
	var flipping=now()-browse_time<.46
	flip=smoothstep(0.,.46,now()-browse_time)
	for i in 3:
		var j=jackets[i]
		var n=posmod(i-focus,3)
		if flipping: n=lerpf(posmod(i-flip_from,3),n,flip)
		j.position=Vector3(.706,1.509-n*.031,.189-.173*n)
		j.rotation=Vector3(-.16-.089*n,0,0)
		if flipping:
			var u=sin(PI*flip)
			if i==(flip_from if direction>0 else focus):
				j.position+=Vector3(-.103,.283,.114)*u
				j.rotation.x+=.72*u
				j.rotation.z=.16*u
			elif i==(focus if direction>0 else flip_from):
				j.position.y+=u*.177
				j.rotation.x-=u*.21
		elif current==i and handling<2.2:
			var rise=smoothstep(.13,.63,handling)-smoothstep(1.47,2.19,handling)
			j.position=j.position.lerp(Vector3(.436,1.955,.379),rise)
			j.rotation.x=lerpf(j.rotation.x,-.16,rise)
			j.rotation.z=rise*.10
	for i in records.size(): records[i].visible=i==current
	disc.visible=current>=0
	# The carrier tilts with the player's hand. Only the pressing spins on it.
	var spin=0.
	if removing:
		var brake=minf(age,.42)
		spin=last_angle-RPM*brake*(1.-brake/.84)
		var raised=lerpf(last_lift,LIFT,smoothstep(0.,.15,age))
		cue(lerpf(last_yaw,PARK,smoothstep(.13,.47,age)),lerpf(raised,CRADLE,smoothstep(.46,.58,age)))
		transfer(current,handling)
	elif selected>=0:
		transfer(current,t)
		# Integrate a 0.48 s spin-up and keep the phase across track loops.
		var running=maxf(0.,t-2.36)
		spin=-RPM*(running*running/.96 if running<.48 else fposmod(running-.24,1.8))
		if t<PLAY_DELAY:
			var raised=lerpf(CRADLE,LIFT,smoothstep(2.28,2.54,t))
			cue(lerpf(PARK,LEAD,smoothstep(2.54,3.01,t)),raised*(1.-smoothstep(3.01,PLAY_DELAY,t)))
		else: follow_groove(elapsed())
	else: cue(PARK,CRADLE)
	platter.rotation.y=spin
	if current>=0: records[current].rotation.y=spin
	for hand in hands: hand.hide()
	if flipping:
		var jacket=jackets[flip_from if direction>0 else focus]
		reach(1,jacket.transform*Vector3(.408,.345,0),sin(PI*flip),jacket.basis)
	elif removing:
		var home=disc.transform*Vector3(-.359,0,0)
		reach(0,home,smoothstep(.18,.5,age)*smoothstep(.24,.58,handling),disc.basis)
		var jacket=jackets[was]
		reach(1,jacket.transform*Vector3(.408,.268,0),smoothstep(.4,.66,age)-smoothstep(1.49,RETURN_TIME,age),jacket.basis)
	elif selected>=0 and t<PLAY_DELAY+.31:
		if t<2.25:
			reach(1,jackets[selected].transform*Vector3(.408,.268,0),smoothstep(0.,.19,t)-smoothstep(2.,2.25,t),jackets[selected].basis)
		if t>.28 and t<2.6:
			var rim=disc.transform*Vector3(-.359,0,0)
			reach(0,rim,smoothstep(.28,.58,t)-smoothstep(2.31,2.6,t),disc.basis)
		if t>2.32:
			var stylus=unit.transform*arm.transform*pickup.transform*Vector3(-.069,.011,.166)
			reach(1,stylus,smoothstep(2.32,2.58,t)-smoothstep(PLAY_DELAY,PLAY_DELAY+.31,t),arm.basis*pickup.basis,true)

func reach(n,contact,amount,surface,stylus=false):
	var hand=hands[n]
	hand.visible=amount>.005
	hand.position=contact+Vector3(.55 if n else -.55,.12,1.37)*(1.-amount)
	# Pinch the opposing faces in the moving object's frame, including disc tilt.
	hand.basis=surface
	if !n: hand.basis=surface*Basis(Vector3.LEFT,Vector3.FORWARD,Vector3.UP)
	elif stylus:
		hand.basis=surface*Basis(Vector3.UP,Vector3.BACK,Vector3.RIGHT).rotated(Vector3.UP,-1.6).rotated(Vector3.RIGHT,.39)
	grips[n].fit("vinyl" if !n else ("stylus" if stylus else "jacket"))
	grips[n].grasp(lerpf(-.28,.24 if stylus else .0,amount),lerpf(-.32,.28 if stylus else .0,amount))

func update(g):
	if g.zone!=zone_id:
		if playing>=0: speaker.stop()
		playing=-1
		return
	pose()
	var live=selected>=0 or busy()
	if !live or !g.music_on or busy() or selected<0 or g.club.elevator.target!="":
		if playing>=0: speaker.stop()
		playing=-1
	else:
		if playing!=selected:
			speaker.stream=tracks[selected]
			speaker.play(elapsed())
			playing=selected
		speaker.volume_db=linear_to_db(gain*.007)
	g.music.stream_paused=live or !g.music_on or g.club.elevator.target!=""

func draw(h):
	var status="Flip through the crate"
	if busy():
		var age=now()-changed-(RETURN_TIME if was>=0 else 0.)
		status="Returning the record" if age<0 else ("Taking out the record" if age<1.51 else ("Setting it on the platter" if age<2.37 else "Lowering the needle"))
	elif selected>=0: status="Playing   ·   "+TITLES[selected]
	h.plate(32,28,488,82)
	h.type_at(53,53,443,"R O Y A L E    /    R E C O R D S",14,h.HONEY,h.bold,HORIZONTAL_ALIGNMENT_LEFT)
	h.type_at(53,84,443,status,23,h.IVORY,h.serif,HORIZONTAL_ALIGNMENT_LEFT)
	h.button(1187,31,219,47,"Esc    Step away","exit",false,true,h.PANEL,17)
	h.plate(80,664,1280,122,Color("160f18f8"),h.EDGE,11)
	h.button(103,681,60,55,"‹","prev",false,!busy())
	h.button(557,681,60,55,"›","next",false,!busy())
	h.type_at(170,695,380,TITLES[focus],25,h.IVORY,h.serif)
	h.type_at(170,725,380,GENRES[focus],16,h.HONEY,h.bold)
	h.button(643,681,232,55,"Play record" if selected!=focus else "Play again","play",true,!busy())
	h.button(889,681,128,55,"Stop","stop",false,!busy() and selected>=0)
	h.button(1041,681,54,55,"−","quieter")
	h.type_at(1099,708,171,"Volume   %d%%"%gain,17,h.IVORY,h.bold)
	h.button(1281,681,54,55,"+","louder")
	h.type_at(105,760,1230,"Wheel or arrows    Flip sleeves      •      Enter    Play record      •      "+((zone_id.capitalize()+" only") if h.game.music_on else "Music off   ·   M to enable"),16,h.FAINT,h.bold)
