extends RefCounted
const DRINKS=["Whiskey","Vodka","Tequila","Martini","Champagne","Soda"]
const SODA=5
const COASTER=Vector3(0,1.135,-2.95)
const SIPS=4
const SIZE=[.568,.76,.91,.635,.626,.76]
const GRIP_HEIGHT=[.041,.061,.052,.041,.043,.061]
const TOP=[.15,.196,.122,.228,.294,.196]
const RIM=[.074,.054,.047,.119,.046,.054]

# The drink tips straight toward the mouth. Approach the glass from the
# outside as it rises so the forearm clears the shirt and lapels.
static func sip_grip(glass_frame:Basis,amount:float) -> Basis:
	return glass_frame*Basis(Vector3.UP,.75*smoothstep(.1,.84,amount))

static func sip_elbow(pole:Vector3,amount:float) -> Vector3:
	return pole.lerp(Vector3(-1.,-.94,-.08),amount)

const Rest=preload("res://scripts/table_drinks.gd")
var dual=false
var down=false
var fire_slot=-1
var amount=0.
var mat
var bar
var holder
const PROFILES=["rocks","tall","shot","stem","stem","tall"]
var grips=[]
var fingers=[]
var remaining=0
var raise_amount=0.0
var seat_drop=0.0
var pour_start=0.0
var consumed=false
var sip_progress=0.
var glasses=[]
var contents=[]
var glass
var liquid
var index=-1
var stage="idle"
var t=0.0
var filled=0.0

func build(g,root):
	bar=root
	mat=Rest.coaster(g,g)
	var crystal=StandardMaterial3D.new()
	crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.albedo_color=Color("efffff1b")
	crystal.render_priority=2
	crystal.roughness=.11
	crystal.cull_mode=BaseMaterial3D.CULL_DISABLED
	var edge=g.mat("cef4ed",.38,.19,.45)
	for i in DRINKS.size():
		var vessel=g.group(root,COASTER,DRINKS[i])
		var foot=[.021,.019,.018,.126,.122,.047][i]
		var top=TOP[i]
		var radius=RIM[i]
		var stem=[.07,.047,.033,.014,.022,.047][i]
		var color=ShaderMaterial.new()
		color.shader=preload("res://scripts/drink.gdshader")
		color.set_shader_parameter("tint",Color(["cf6809","91d7f3","ffb428","cdedc5","ffc750","54200c"][i]))
		color.set_shader_parameter("opacity",[.91,.43,.78,.61,.76,.95][i])
		if i in [3,4]:
			g.cyl(vessel,Vector3.UP*.007,.07,.014,crystal,.84)
			g.cyl(vessel,Vector3.UP*(foot*.5),.009,foot,edge)
			g.hoop(vessel,Vector3.UP*.006,.07,.003,edge)
		else:
			g.cyl(vessel,Vector3.UP*(foot*.5),stem,foot,crystal)
			g.hoop(vessel,Vector3.UP*.006,stem,.003,edge)
		var wall=crystal
		if i==SODA:
			wall=crystal.duplicate()
			wall.albedo_color=Color("fff0dd08")
		g.cyl(vessel,Vector3.UP*((top+foot)*.5),stem,top-foot,wall,radius/stem,48)
		g.hoop(vessel,Vector3.UP*top,radius,.0021,edge)
		if i!=3: g.hoop(vessel,Vector3.UP*(top-.009),radius*.997,.0014,g.gold)
		var fill=g.group(vessel,Vector3.UP*foot,"Drink")
		var depth=(top-foot)*.78
		var fluid=g.cyl(fill,Vector3.UP*(depth*.5),stem*.94,depth,color,lerpf(1,radius/stem,.78),48)
		fluid.mesh=fluid.mesh.duplicate()
		if i==SODA:
			# Keep the cola opaque behind the crystal, with a caramel meniscus.
			var cola=StandardMaterial3D.new()
			cola.albedo_color=Color("451806")
			cola.roughness=.39
			cola.metallic_specular=.16
			cola.emission_enabled=true
			cola.emission=Color("632808")
			cola.emission_energy_multiplier=.62
			fluid.material_override=cola
			for y in [.02,.031,.16,.171]:
				g.hoop(vessel,Vector3.UP*y,.048+.033*y,.004,g.wine if y<.03 or y>.17 else g.silk)
			g.label3(vessel,Vector3(0,.098,.055),"Cola",.032,"ffecd4",4)
		if i<2 or i==SODA:
			var frozen=color.duplicate()
			frozen.set_shader_parameter("tint",Color("ceeaf4"))
			frozen.set_shader_parameter("opacity",.47)
			frozen.render_priority=1
			for j in 3:
				var ice=g.box(fill,Vector3(cos(2*j)*.021,depth+.006*j,sin(2*j)*.021),Vector3.ONE*.035,frozen)
				ice.rotation=Vector3(j*.75,1.94*j,.63)
		if i==4:
			for j in 27:
				var h=(.08+.9*fmod(j*.39,1.))*depth
				var r=.008+h*.096
				g.orb(fill,Vector3(sin(j*2.4)*r,h,cos(j*2.4)*r),Vector3.ONE*(.0016+.0007*(j%3)),g.mat("fff7c3",.04,.13,.87))
		if i==3:
			g.rod(vessel,Vector3(.009,.169,0),Vector3(.15,.298,0),.0027,g.silk)
			g.orb(vessel,Vector3(.079,.233,0),Vector3(.029,.024,.023),g.mat("78871c"))
			g.orb(vessel,Vector3(.084,.238,.019),Vector3.ONE*.009,g.wine)
		elif i==2:
			for step in 2:
				var slice=g.cyl(vessel,Vector3(.039,.121,.009+.004*step),.043-.007*step,.011,g.mat("7aaf2a" if !step else "dce97e"))
				slice.rotation.x=PI/2
		glasses.append(vessel)
		contents.append(fill)
		vessel.hide()

func make_holder(g):
	holder=g.group(g.cam,Vector3.ZERO,"Drink in right hand")
	for profile in PROFILES:
		var grip=g.group(holder)
		var hand=g.rig_hand(grip,profile)
		g.shirt_arm(hand,Vector3(.25,-.21,.212))
		fingers.append(hand)
		grips.append(grip)

func carrying():
	return stage=="held" or stage=="sip"

func clear():
	down=false
	amount=0.
	if mat: mat.hide()
	if holder: holder.hide()
	if glass:
		glass.hide()
		if glass.get_parent()!=bar: glass.reparent(bar,false)
		glass.transform=Transform3D(Basis.IDENTITY,COASTER)
	stage="idle"
	index=-1
	remaining=0
	filled=0.0
	raise_amount=0.0

func select_glass(i):
	clear()
	index=i
	glass=glasses[i]
	liquid=contents[i]
	glass.show()

func counter(g):
	if g.zone=="roof": return g.rooftop.bar
	return g.lounge.bar if g.zone=="coin" else bar

func mixer(g):
	if g.zone=="roof": return g.rooftop.mixer
	return g.lounge.mixer if g.zone=="coin" else g.hospitality

func order(g,i):
	if stage in ["mixing","sip"] or i<0 or i>=DRINKS.size(): return
	select_glass(i)
	var station=counter(g)
	if glass.get_parent()!=station: glass.reparent(station,false)
	glass.transform=Transform3D(Basis.IDENTITY,COASTER)
	stage="mixing"
	t=0.0
	set_fill(0)
	mixer(g).mix(0.0)
	g.sfx("tap",-9,1.34)

func set_fill(amount):
	filled=clampf(amount,0,1)
	liquid.visible=filled>.002
	if !liquid.visible: return
	fill_glass(liquid,index,filled,t)

func fill_glass(liquid,index,filled,t):
	# A V-shaped glass gets narrower at the bottom. Fill by volume
	# while keeping the surface just inside the bowl and the ice afloat.
	var fluid=liquid.get_child(0)
	var bottom=fluid.scale.x
	var full=lerpf(bottom,RIM[index]*.94,.78)
	var radius=pow(lerpf(pow(bottom,3),pow(full,3),filled),1.0/3)
	var height=(TOP[index]-liquid.position.y)*.78*(radius-bottom)/(full-bottom)
	fluid.mesh.top_radius=radius/bottom
	fluid.scale.y=height
	fluid.position.y=height*.5
	if index==4:
		for j in range(1,liquid.get_child_count()): liquid.get_child(j).position.y=height*(.08+.9*fmod((j-1)*.39+t*.35,1.))
		return
	for i in range(1,liquid.get_child_count()):
		liquid.get_child(i).position.y=maxf(.02,height+.006*(i-1))

func restore(g,data):
	var kind=DRINKS.find(data.get("drink",""))
	var count=data.get("sips",0)
	if kind<0 or typeof(count) not in [TYPE_INT,TYPE_FLOAT] or count<1 or count>SIPS: return
	select_glass(kind)
	remaining=int(count)
	set_fill(float(remaining)/SIPS)
	stage="served"
	take_glass(g)

func take_glass(g):
	if stage!="served": return
	if !holder: make_holder(g)
	glass.reparent(holder,false)
	glass.scale=Vector3.ONE*SIZE[index]
	glass.position=Vector3.DOWN*GRIP_HEIGHT[index]
	for i in grips.size(): grips[i].visible=i==index
	holder.show()
	stage="held"
	seat_drop=0.0
	pose(g,0)

func leave_bar(g):
	if stage=="mixing": clear()
	elif stage=="served": take_glass(g)
	mixer(g).mix(0.0)

func in_hand():
	return carrying() and !down

func reset_table():
	fire_slot=-1
	down=false
	amount=0.
	if mat: mat.hide()
	if holder: holder.scale=Vector3.ONE

func place(g):
	if stage!="held" or g.drag_t or g.tap_time>=0 or g.transitioning: return
	if !down and g.seat not in Rest.TABLES:
		var table=g.rooftop.nearby(g)
		if table<0: return
		fire_slot=g.rooftop.free_slot(g,table)
		if fire_slot<0:
			g.notify("Table full")
			return
	down=!down
	if !down: g.sfx("tap",-15,1.14)

func grip_mode(g):
	if g.using_pipe:
		g.notify("Combined grip needs a cigarette")
		return
	dual=!dual
	g.notify("Combined grip   •   "+("On" if dual else "Off"))

func controls(h):
	var g=h.game
	if !carrying(): return
	var can_set=down or g.seat in Rest.TABLES or g.rooftop.nearby(g)>=0
	if g.seat=="floor" and !can_set:
		if g.cigarette.visible and !g.using_pipe:
			h.plate(27,183,247,38)
			h.type_at(27,202,247,"Z    Combined grip    "+("On" if dual else "Off"),16,h.HONEY,h.bold)
		return
	if !can_set: return
	var both=g.cigarette.visible and !g.using_pipe and !down
	var y=235 if g.seat=="floor" else 185
	h.button(1162,y,132 if both else 250,38,"Q   Pick up glass" if down else ("Q   Set down" if both else "Q   Set down glass"),"glass",false,stage=="held" and !g.drag_t and !g.transitioning,h.PANEL,16)
	if both:
		h.button(1301,y,111,38,"Z   Grip "+("on" if dual else "off"),"grip",dual,stage=="held",h.PANEL,16)

func sip(g):
	if stage=="served": take_glass(g)
	if stage!="held" or remaining==0: return
	down=false
	stage="sip"
	consumed=false
	sip_progress=0.
	remaining-=1
	pour_start=filled
	t=0

func pose(g,dt):
	var drinking=stage=="sip"
	var lower=g.flick.lowering() or g.library.games.active!="" or (g.seat in ["cart","concessions","film"] and !drinking) or g.seat in ["journal","concierge","frank"] or g.seat in g.club.VIEWS or g.snacks.active>=0 or g.watch_up or g.actions.active!=0 or g.drag_t>0 or (drinking and remaining==0 and t>1.24)
	raise_amount=move_toward(raise_amount,0.0 if lower else 1.0,dt*4.5)
	seat_drop=move_toward(seat_drop,0.0 if g.seat=="floor" else 1.0,dt*3.3)
	var lift=smoothstep(.08,.66,t)*(1-smoothstep(.97,1.52,t)) if drinking else 0.0
	var tilt=smoothstep(.29,.82,t)*(1-smoothstep(.97,1.37,t)) if drinking else 0.0
	var sway=g.gait.sway()*.005+sin(g.clock*1.64)*.002
	var bob=sin(2.*g.gait.phase)*g.gait.weight*.004+cos(g.clock*1.92)*.002
	var depth=.184/tan(deg_to_rad(g.cam.fov*.5))
	var rim_height=TOP[index]*SIZE[index]-GRIP_HEIGHT[index]
	# Keep the betting surfaces and the slot lever clear when seated.
	var aside=.149 if g.seat=="roulette" else .104
	var idle=Vector3(.167+sway+aside*seat_drop,-.09-rim_height*.31+bob-.059*seat_drop,-depth)
	var angle=lerpf(.52,1.14,1.0-filled)
	holder.scale=Vector3.ONE
	holder.rotation=Vector3(tilt*angle,.14-.19*lift,.032+.076*tilt+sway)
	# Arc around the near rim so it approaches the mouth as the base tips up.
	var lip=Vector3(0,rim_height,RIM[index]*SIZE[index])
	var target=Vector3(.003,-.039,-.066)-holder.basis*lip
	holder.position=idle.lerp(target,lift)
	holder.position.y-=.31*(1-smoothstep(0,1,raise_amount))
	holder.visible=raise_amount>.001
	# Both the glass and the hand move continuously between camera and world space.
	for i in grips.size(): grips[i].visible=i==index
	if down and fire_slot>=0 and g.rooftop.nearby(g)!=fire_slot/3: down=false
	var before=amount
	amount=move_toward(amount,1. if down else 0.,dt*2.42)
	mat.visible=amount>0.
	var landing=amount>0.
	# Seat the base on the coaster, uncurl the digits, then withdraw the palm.
	# Reversing this clock on pickup closes the grip before lifting the glass.
	var release=smoothstep(.70,.905,amount)
	var withdraw=smoothstep(.84,.978,amount)
	var hand=fingers[index]
	var combined=dual and in_hand() and g.cigarette.visible and !g.using_pipe and !g.drag_t and amount<.46
	hand.fit(("dual_" if combined else "")+PROFILES[index])
	var squeeze=0. if index in [3,4] else lift
	hand.grasp(.009*squeeze-(.79 if index in [3,4] else .55)*release,.013*squeeze-.39*release,.047*release)
	grips[index].position=Vector3(.105*withdraw,0,0)+Vector3(.14,-.20,.38)*smoothstep(.95,1.,amount)
	hand.finger(3,-.065*tilt-.52*release,-.026*lift-.047*release)
	var cheers=g.cheers
	if landing or cheers.partner:
		var k=smoothstep(0.,.70,amount) if landing else cheers.progress
		var scale_factor=.96/SIZE[index]
		var dest
		if landing:
			mat.position=g.rooftop.coaster(g,fire_slot) if fire_slot>=0 else Rest.point(g,g.seat)
			dest=mat.position+Vector3.UP*(.009+GRIP_HEIGHT[index]*scale_factor)
			if before<.70 and amount>=.70: g.sfx("tap",-13,.84)
			holder.visible=true
			if amount>=1.: grips[index].hide()
		else:
			dest=cheers.rim_target(g.party,g.party.me,index)-Vector3.UP*rim_height*scale_factor
		var upright=g.cam.global_basis.inverse()*Basis(Vector3.UP,g.cam.rotation.y)
		holder.quaternion=holder.quaternion.slerp(upright.get_rotation_quaternion(),k)
		holder.scale=Vector3.ONE*lerpf(1.,scale_factor,k)
		holder.position=holder.position.lerp(g.cam.to_local(dest),k)+Vector3.UP*(.056*sin(k*PI))
		if !landing and k>.999: holder.position.y+=.0025*sin(cheers.elapsed*31.)

func tick(g,dt):
	t+=dt
	if stage=="mixing":
		mixer(g).mix(minf(t,2.15))
		if t<1.21 and int(t*7)>int((t-dt)*7): g.sfx("card",-18,.91)
		set_fill(smoothstep(1.45,1.92,t))
		if t>=2.15:
			remaining=SIPS
			stage="served"
			g.sfx("chip",-12,1.29)
	elif carrying():
		# Hold at the rim. Advance the liquid and account for each sip without
		# re-entering sip() or restarting the lift, even for the last sip.
		if stage=="sip" and g.controls.held=="sip" and t>.64 and sip_progress<1.:
			sip_progress+=minf(dt,t-.64)/1.25
			if sip_progress>=1. and remaining>0:
				sip_progress-=1.
				pour_start=float(remaining)/SIPS
				remaining-=1
				consumed=false
			if sip_progress<1.: t=minf(t,.82)
		pose(g,dt)
		if index==4 and stage=="held": set_fill(filled)
		if stage=="sip":
			if t>=.68 and !consumed:
				consumed=true
				if index!=SODA: g.buzz.consume(index)
			var fraction=smoothstep(.64,1.01,t)
			if sip_progress>0.:
				fraction=lerpf(minf(sip_progress,1.),1.,smoothstep(.82,1.01,t))
			set_fill(lerpf(pour_start,float(remaining)/SIPS,fraction))
			if t>=1.55:
				if remaining==0: clear()
				else: stage="held"
