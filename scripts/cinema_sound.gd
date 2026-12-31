extends RefCounted
# Each viewer hears the movie from their own position, independent of Party time.
const Plan=preload("res://scripts/cinema_floor.gd")
const BUS="Cinema Reels"
var gain=0.
var cutoff=20000
var bus=-1
var filter

func setup(engine):
	bus=AudioServer.get_bus_index(BUS)
	if bus<0:
		AudioServer.add_bus()
		bus=AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,BUS)
		AudioServer.add_bus_effect(bus,AudioEffectLowPassFilter.new())
	filter=AudioServer.get_bus_effect(bus,0)
	engine.bus=BUS
	quiet()

func quiet():
	gain=0.
	AudioServer.set_bus_mute(bus,true)

func listen(p,door_gap):
	# Behind the stalls wall the side stairs rise continuously to the balcony.
	var upstairs=smoothstep(Plan.EYE+.06,Plan.EYE+Plan.DECK-.2,p.y)
	var opening=clampf(door_gap/1.4,0.,1.)*(1.-smoothstep(1.25,4.2,absf(p.x)))
	var wall=Plan.Interior.DOOR_Z
	var lobby=smoothstep(wall-1.1,wall+.72+opening*1.5,p.z)*(1.-upstairs)
	var inside=(1.-smoothstep(wall,Plan.NORTH,p.z))*(1.-smoothstep(10.2,Plan.COURT,absf(p.x)))
	gain=lerpf(1.,(.16+.24*opening)*inside,lobby)
	if p.z>=Plan.NORTH or absf(p.x)>=Plan.COURT: gain=0.
	cutoff=roundi(20000.*pow(lerpf(.037,.102,opening),lobby))
	AudioServer.set_bus_mute(bus,gain==0.)
	AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(.0001,gain)))
	filter.cutoff_hz=cutoff
	AudioServer.set_bus_effect_enabled(bus,0,cutoff<19000)
