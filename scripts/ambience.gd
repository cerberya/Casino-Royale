extends "res://scripts/hands.gd"
var cigarette
var flick=preload("res://scripts/flick.gd").new()
var using_pipe=false
var briar
var pipe_light
var reveal_pipe=0.
var bare_hand
var fire
var tip
var ash
const MAX_DRAGS=5
const PAPER_LENGTH=.091
const STUB_LENGTH=.013
const FILTER_END=.011
const DRAG_SECONDS=1.62
const DRAW_DB=-12.0
var drags_used=0
var ash_after=-1
var burn_progress=0.
var paper
var burn_end
var coal
var lit=false
var drag_t=0.0
var lighting=false
var smoke_timer=.0
var breath=.0
var smoke=[]
var music
var music_on=true
var chatter
var chatter_on=true
var draw_sound
var draw_sound_on=true
var atm_sound
var atm_sound_on=true
var playing_test=false
var sounds={}
var sound_players=[]
var voice_idx=0

func loop_audio(source,db):
	var voice=AudioStreamPlayer.new()
	add_child(voice)
	var track=source.duplicate()
	track.loop_mode=AudioStreamWAV.LOOP_FORWARD
	track.loop_begin=0
	track.loop_end=roundi(track.get_length()*track.mix_rate)
	voice.stream=track
	voice.volume_db=db
	if !playing_test: voice.play()
	return voice

var step_volume=80
var step_take=0

func footstep(carpet,fast):
	if step_volume<=0: return
	step_take=(step_take+decor_rng.randi_range(1,3))%4
	var key=("rug" if carpet else "stone")+"_step"+str(step_take)
	var gain=(-12. if fast else -15.)+linear_to_db(step_volume*.01)+decor_rng.randf_range(-1.,.65)
	sfx(key,gain,decor_rng.randf_range(.953,1.043)*(1.05 if fast else 1.))

func setup_audio():
	for surface in ["rug","stone"]:
		for i in 4:
			var key=surface+"_step"+str(i)
			sounds[key]=load("res://art/"+key+".wav")
	music=loop_audio(preload("res://art/lounge.wav"),-3.5)
	chatter=loop_audio(preload("res://art/crowd.wav"),-21.5)
	draw_sound=AudioStreamPlayer.new()
	draw_sound.volume_db=DRAW_DB
	add_child(draw_sound)
	for i in 7:
		var player=AudioStreamPlayer.new()
		add_child(player)
		sound_players.append(player)
	# Tiny procedural sound effects: paper, chip, lighter, cash rollers, breath.
	for key in ["card","chip","fire","till","breath","tick","tap","bell","atm","water","clink"]:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var duration={"card":.24,"chip":.115,"fire":.41,"till":.71,"breath":1.14,"tick":.047,"tap":.127,"bell":1.08,"atm":.52,"water":1.6,"clink":.68}[key]
		var samples=int(wav.mix_rate*duration)
		var data=PackedByteArray()
		data.resize(samples*2)
		var smooth=0.0
		var slow=.0
		var middle=.0
		var soft=.0
		for i in samples:
			var t=i/22050.0
			var u=float(i)/samples
			var noise=decor_rng.randf_range(-1,1)
			smooth=lerpf(smooth,noise,.22)
			var s=0.0
			match key:
				"card": s=(noise-smooth)*.24*sin(u*PI)*(.24+pow(sin(PI*u*2),4))
				"chip": s=(sin(t*15900)*.23+sin(t*21800)*.12+noise*.2)*exp(-t*63)
				"fire": s=noise*(.52*exp(-t*75)+.28*exp(-abs(t-.091)*110))+smooth*.39*sin(u*PI)
				"till": s=(.17*smooth+.065*sin(t*1160))*(.68+.27*cos(t*66))*sin(PI*u)
				"clink":
					for start in [0.,.043]:
						var v=t-start
						if v>0:
							var phase=v*TAU*(1193 if start==0 else 1445)
							s+=(sin(phase)*.135+sin(phase*1.49)*.058+sin(phase*2.17)*.022)*exp(-v*9.)*smoothstep(0.,.003,v)
				"water":
					slow=lerpf(slow,smooth,.047)
					soft=lerpf(soft,smooth-slow,.22)
					s=.34*soft*(.67+.21*sin(28*t)+.11*sin(71*t))*smoothstep(0,.009,u)*(1.-smoothstep(.991,1.,u))
				"atm":
					# Two gentle passes of the bill rollers, with the hiss filtered out.
					slow=lerpf(slow,smooth,.026)
					middle=lerpf(middle,smooth-slow,.18)
					soft=lerpf(soft,middle,.14)
					var feed=sin(PI*clampf((u-.04)/.54,0,1))
					var release=sin(PI*clampf((u-.43)/.54,0,1))
					var envelope=feed*feed+.68*release*release
					s=clampf(soft*.29,-.065,.065)*envelope
				"breath":
					# Remove rumble, then roll off the hard hiss above the low midrange.
					slow=lerpf(slow,smooth,.027)
					middle=lerpf(middle,smooth-slow,.145)
					soft=lerpf(soft,middle,.114)
					var env=smoothstep(.14,.44,u)*(1.0-smoothstep(.55,.96,u))
					s=clampf(.23*soft*env,-.053,.053)
				"bell": s=(.23*sin(t*3768)+.078*sin(t*7547)+.032*sin(t*10488))*exp(-t*6)*smoothstep(0,.018,t)
				"tap": s=(sin(t*1100)*.45+sin(t*2386)*.18+noise*.3)*exp(-t*62)
				"tick": s=(sin(t*9900)*.19+noise*.32)*exp(-t*107)
			data.encode_s16(2*i,int(s*32000))
		wav.data=data
		sounds[key]=wav
	draw_sound.stream=sounds.breath
	atm_sound=AudioStreamPlayer.new()
	atm_sound.stream=sounds.atm
	atm_sound.volume_db=-14.0
	add_child(atm_sound)

func dispense_sound():
	# Allow rapid withdrawals without layering or retriggering the rollers.
	if atm_sound_on and !playing_test and !atm_sound.playing:
		atm_sound.play()

func _exit_tree():
	if music: music.stop()
	if chatter: chatter.stop()
	if draw_sound: draw_sound.stop()
	if atm_sound: atm_sound.stop()
	for p in sound_players: p.stop()

func sfx(key,volume=-4.0,pitch=1.0,bus="Master"):
	if playing_test: return
	var p=sound_players[voice_idx]
	voice_idx=(voice_idx+1)%sound_players.size()
	p.bus=bus
	p.stream=sounds[key]
	p.volume_db=volume
	p.pitch_scale=pitch
	p.play()

func make_smoke(cam):
	cigarette=group(cam,Vector3.ZERO,"Cigarette")
	cigarette.hide()
	bare_hand=group(cigarette,Vector3.ZERO,"Cigarette grip")
	make_grip(bare_hand)
	make_tap_hand()
	# The hand grips the fixed filter. All of the lit end travels along this axis.
	var shaft=group(cigarette,Vector3.ZERO,"Cigarette axis")
	shaft.quaternion=Quaternion(Vector3.UP,Vector3(-.076,.022,-.069).normalized())
	var ivory=StandardMaterial3D.new()
	ivory.albedo_color=Color("f3dfba")
	ivory.roughness=.87
	ivory.emission_enabled=true
	ivory.emission=Color("c5af89")
	ivory.emission_energy_multiplier=.32
	cyl(shaft,Vector3.UP*(-.0065),.00548,.035,ivory)
	for h in [.0053,.0081]:
		cyl(shaft,Vector3.UP*h,.00557,.00078,gold)
	cyl(shaft,Vector3.DOWN*.02408,.00458,.00027,ivory)
	var paper_finish=ShaderMaterial.new()
	paper_finish.shader=preload("res://scripts/paper.gdshader")
	paper=cyl(shaft,Vector3.ZERO,.00546,PAPER_LENGTH,paper_finish)
	burn_end=group(shaft,Vector3.ZERO,"Ember and ash")
	coal=StandardMaterial3D.new()
	coal.albedo_color=Color("c53513")
	coal.emission_enabled=true
	coal.emission=Color("ff591e")
	coal.roughness=.91
	tip=cyl(burn_end,Vector3.UP*.0008,.00559,.0021,coal,.97,24)
	ash=group(burn_end,Vector3.UP*.0015,"Ash")
	cyl(ash,Vector3.UP*.0027,.00539,.0057,mat("9c9a96"),.9,15)
	for i in 16:
		var a=i*TAU/16
		var p=Vector3(cos(a)*.00416,.0022+.00067*sin(i*12.4),sin(a)*.00416)
		cyl(ash,p,.00132,.0035+.00194*(1.2+cos(i*7.6)),mat(["b4b1a9","726d68","dad5ce","a6978b"][i%4]),.76,6)
		if i%3==0:
			orb(ash,p-Vector3.UP*.00143,Vector3(.00134,.0018,.00134),coal)
	fire=bulb(burn_end,Vector3.UP*.007,"ff6924",0,.15)
	fire.light_volumetric_fog_energy=0
	fire.omni_attenuation=.55
	update_paper(0)
	burn_end.hide()

func update_paper(used):
	var length=lerpf(PAPER_LENGTH,STUB_LENGTH,clampf(used/MAX_DRAGS,0,1))
	paper.scale.y=length
	paper.position.y=FILTER_END+length*.5
	burn_end.position.y=FILTER_END+length
	ash.scale.y=.61+.085*used if ash_after<0 else minf(1.,.14+.41*maxf(0.,used-ash_after))

func draw_pipe():
	if !briar:
		briar=preload("res://scripts/briar.gd").new()
		briar.setup(self,cigarette,true)
	cigarette.get_node("Cigarette axis").hide()
	bare_hand.hide()
	briar.root.show()
	briar.burn(false,0,0)
	cigarette.show()
	reveal_pipe=.44

func strike_match():
	if !pipe_light:
		pipe_light=preload("res://scripts/matchstick.gd").new()
		pipe_light.setup(self,cigarette.get_parent(),true)
	pipe_light.time=0.

func take_drag():
	if drag_t>0 or drags_used>=MAX_DRAGS: return
	flick.cancel(self)
	burn_progress=0.
	lighting=!lit
	drag_t=DRAG_SECONDS
	if lighting:
		if using_pipe:
			if !cigarette.visible: draw_pipe()
			strike_match()
		cigarette.show()
		sfx("fire",-13,.82)
	else:
		drags_used+=1
		if draw_sound_on and !playing_test: draw_sound.play()

func tap_ash():
	if lit and !using_pipe and !drag_t and !flick.pivot and self.seat in flick.trays and self.service.stage!="sip" and tap_time<0:
		flick.begin(self,true)

func put_out():
	if !cigarette.visible: return
	if flick.tapping and flick.elapsed<.85:
		flick.tapping=false
		cigarette.get_node("Cigarette axis").show()
	elif !using_pipe:
		flick.cancel(self)
		flick.begin(self)
	extinguish(false)

func extinguish(clear_motion=true):
	if clear_motion: flick.cancel(self)
	draw_sound.stop()
	if briar:
		briar.root.hide()
		cigarette.get_node("Cigarette axis").show()
	if pipe_light:
		pipe_light.time=1.
		pipe_light.root.hide()
	reveal_pipe=0.
	cigarette.hide()
	burn_end.hide()
	fire.light_energy=0
	lit=false
	drag_t=0
	drags_used=0
	ash_after=-1
	lighting=false
	breath=0
	smoke_timer=0
	update_paper(0)

func wisp(p,exhale,cam,velocity=null):
	var puff=Sprite3D.new()
	add_child(puff)
	puff.texture=preload("res://art/mist.png")
	puff.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	puff.position=p
	var dir=Vector3(.014,.129,-.014)
	if exhale: dir=-cam.global_basis.z*.46+Vector3.UP*.114-cam.global_basis.x*.135
	if velocity!=null: dir=velocity
	smoke.append([puff,0.0,dir,exhale,decor_rng.randf()*TAU])

func smoke_tick(dt,cam,clock,hand_busy=false,drink=null,held=false):
	flick.tick(self,cam,dt)
	if cigarette.visible and !flick.tapping:
		var was=drag_t
		drag_t=maxf(0,drag_t-dt)
		# Keep the draw at the lips across every unit, including the transition from lighting.
		if held and lighting and lit and drag_t<=DRAG_SECONDS*.5:
			lighting=false
			drags_used=1
			if draw_sound_on and !playing_test: draw_sound.play()
		if held and !lighting and drag_t>0 and burn_progress<1.:
			burn_progress+=clampf(DRAG_SECONDS*.765-drag_t,0.,dt)/1.25
			if burn_progress>=1. and drags_used<MAX_DRAGS:
				burn_progress-=1.
				drags_used+=1
			if burn_progress<1.: drag_t=maxf(drag_t,DRAG_SECONDS*.5)
		var t=1-drag_t/DRAG_SECONDS
		var lift=smoothstep(.0,.35,t)*(1-smoothstep(.64,1,t))
		var idle=Vector3(.154+.0018*cos(clock*1.39),-.063+.003*sin(clock*2.1),-.386)
		var raised=Vector3(.045,-.056,-.177)
		if using_pipe:
			idle=Vector3(.153+.002*cos(clock*1.39),-.075+.003*sin(clock*2.1),-.338)
			var blend=smoothstep(.455,.705,pipe_light.time) if pipe_light and !lighting else 0.
			raised=Vector3(.103,-.075,-.223).lerp(Vector3(.079,-.1,-.155),blend)
			reveal_pipe=maxf(0.,reveal_pipe-dt)
			idle.y-=.27*smoothstep(0.,.44,reveal_pipe)
		cigarette.position=idle.lerp(raised,lift)+Vector3(.011,.006,0)*sin(lift*PI)
		cigarette.position.y-=.24*smoothstep(0,1,wrist_phase)
		if hand_busy:
			var show_hand_now=smoothstep(.05,.18,t)*(1-smoothstep(.8,.97,t))
			cigarette.position.y-=.34*(1-show_hand_now)
		if lighting and t<.27: cigarette.position.y-=.177*(1-smoothstep(0,.27,t))
		cigarette.rotation=Vector3(.043*lift,-.13*lift,-.11+.19*lift+.009*sin(clock*1.72))
		if using_pipe:
			cigarette.rotation=Vector3(.24-.085*lift,.03+.39*lift,-.052+.064*lift+.009*sin(clock*1.72))
			briar.fingers.grasp(-.025*reveal_pipe/.44+.009*lift,.014*lift)
			if pipe_light and pipe_light.time<1.:
				var bowl=cigarette.transform*(Vector3.UP*.049)
				pipe_light.pose(minf(1.,pipe_light.time+dt/DRAG_SECONDS),bowl)
		var combined=!using_pipe and drink and drink.dual and drink.in_hand() and !drag_t and drink.amount<.46
		bare_hand.visible=!combined and !using_pipe
		if bare_hand.visible:
			smoking_hand.finger(0,.012*lift,-.004*lift)
			smoking_hand.finger(1,.009*lift,.004*lift)
			smoking_hand.finger(2,.118*lift)
			smoking_hand.finger(3,.18*lift)
			smoking_hand.thumb(.11*lift)
		if combined:
			var hand=drink.fingers[drink.index]
			var profile="dual_"+drink.PROFILES[drink.index]
			hand.fit(profile)
			var fit=hand.poses[profile]
			var orient=Quaternion(Vector3(-.076,.022,-.069).normalized(),hand.vec(fit.direction).normalized())
			cigarette.transform=drink.holder.transform*Transform3D(Basis(orient),hand.vec(fit.filter))
			if !drink.holder.visible: cigarette.position.y-=.68
		else: cigarette.scale=Vector3.ONE
		if lighting and t>(.335 if using_pipe else .26): lit=true
		burn_end.visible=lit
		var drawing=!lighting and drag_t>0
		var fraction=smoothstep(.235,.677,t) if drawing else 1.0
		if drawing and burn_progress>0.:
			fraction=lerpf(minf(burn_progress,1.),1.,smoothstep(.50,.677,t))
		update_paper(float(drags_used)-1.0+fraction)
		var heat=lift*smoothstep(.17,.36,t)*(1-smoothstep(.58,.78,t))
		var spent=drags_used==MAX_DRAGS and !drawing
		if using_pipe: briar.burn(lit and !spent,heat,drags_used)
		coal.emission_energy_multiplier=(.085 if spent else .54)+heat*2.5
		fire.light_energy=(.006+.032*heat) if lit and !spent else .0
		if lighting and t>.26 and t<.415: fire.light_energy=.19
		if !lighting and was>.46 and drag_t<=.46: breath=.93
		breath=maxf(0,breath-dt)
		smoke_timer-=dt
		if smoke_timer<=0 and lit:
			smoke_timer=.052
			if !spent: wisp(briar.origin() if using_pipe else ash.to_global(Vector3.UP*.006),false,cam)
			if breath>0: wisp(cam.to_global(Vector3(0,-.062,-.19)),true,cam)
	for i in range(smoke.size()-1,-1,-1):
		var item=smoke[i]
		var puff=item[0]
		item[1]+=dt
		var a=item[1]
		var exhale=item[3]
		var life=1.76 if exhale else 1.33
		if a>=life:
			puff.queue_free()
			smoke.remove_at(i)
			continue
		puff.position+=item[2]*dt+Vector3(.04*sin(9*a+clock*2+item[4]*.15),.025*a,.012)*dt
		puff.pixel_size=(.09+.42*a if exhale else .019+.094*a)/128
		puff.modulate=Color(.87,.91,1,(.113 if exhale else .23)*pow(1-a/life,1.45))
