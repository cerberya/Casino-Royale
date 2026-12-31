extends RefCounted
# Cosmetic only. Sips affect the camera, guest posture and focus on action buttons.
var level=0.
var visible_level=0.
var enabled=true
var copy
var blur

class SoftFocus extends Control:
	var targets=[]
	func _draw():
		for rect in targets: draw_rect(rect,Color.WHITE)

func install(layer):
	copy=BackBufferCopy.new()
	copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT
	layer.add_child(copy)
	copy.hide()
	blur=SoftFocus.new()
	blur.mouse_filter=Control.MOUSE_FILTER_IGNORE
	blur.size=Vector2(1440,810)
	blur.material=ShaderMaterial.new()
	blur.material.shader=preload("res://scripts/soft_focus.gdshader")
	layer.add_child(blur)
	blur.hide()

func reset(g):
	level=0.
	visible_level=0.
	clear_camera(g)
	if copy:
		copy.hide()
		blur.hide()

func clear_camera(g):
	g.cam.h_offset=0
	g.cam.v_offset=0
	g.cam.rotation.z=0

func toggle(g):
	enabled=!enabled
	if !enabled:
		clear_camera(g)
		visible_level=0.
	g.hud.queue_redraw()

func restore(data):
	var n=data.get("intoxication",0.)
	if typeof(n) in [TYPE_FLOAT,TYPE_INT] and is_finite(n): level=clampf(n,0.,1.)

func consume(i):
	level=minf(1.,level+[.133,.127,.141,.139,.103][i])

func tick(g,dt):
	level=maxf(0.,level-dt/170.)
	var active=enabled and !g.watches.opened and !g.vending.opened and !g.dressing.opened
	visible_level=move_toward(visible_level,level if active else 0.,dt*.41)
	if visible_level<=0:
		if g.cam.h_offset!=0. or g.cam.v_offset!=0.: clear_camera(g)
		return
	var sway=visible_level*(1. if g.seat=="floor" else .56)
	var t=g.clock
	g.cam.h_offset=sway*(.057*sin(1.32*t)+.02*sin(.72*t))
	g.cam.v_offset=sway*.015*cos(1.75*t)
	g.cam.rotation.z=sway*(.037*sin(1.47*t+.24)+.012*cos(.83*t))

func focus(h):
	var g=h.game
	var active=enabled and visible_level>.015 and !g.paused and g.screen=="play" and !g.watches.opened and !g.vending.opened and !g.dressing.opened and h.buttons.size()>0
	copy.visible=active
	blur.visible=active
	if !active: return
	blur.targets.clear()
	for item in h.buttons:
		if !item[1].begins_with("inspect"): blur.targets.append(item[0])
	blur.material.set_shader_parameter("amount",visible_level)
	blur.queue_redraw()

func meter(h):
	if level<.015: return
	var y=187 if h.game.service.carrying() and h.game.seat not in ["cart","order"] else 135
	if h.game.seat in h.game.service.Rest.TABLES and h.game.service.carrying(): y+=46
	if h.game.seat=="floor":
		y+=48
		if h.game.zone=="restroom" or h.game.stream.running: y+=50
	var name="Buzzed" if level<.32 else ("Tipsy" if level<.68 else "Drunk")
	h.plate(1224,y,188,35,h.PANEL,h.EDGE)
	h.type_at(1231,y+17,78,name,15,h.HONEY,h.bold)
	for i in 8:
		h.draw_rect(Rect2(1319+i*10,y+12,7,11),h.MINT if i<level*8 else Color("60434a"))
