extends SceneTree
const Stock=preload("res://scripts/skeletons.gd")

func _initialize(): run.call_deferred()

func run():
	var view=SubViewport.new()
	view.size=Vector2i(1024,1024)
	view.transparent_bg=true
	root.add_child(view)
	var plate=Engraver.new()
	view.add_child(plate)
	plate.position=Vector2(512,512)
	for i in Stock.SERIES.size():
		plate.n=i
		plate.queue_redraw()
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var image=view.get_texture().get_image()
		image.resize(512,512,Image.INTERPOLATE_LANCZOS)
		var err=image.save_png("res://art/timepiece%d.png"%(Stock.FIRST+i))
		assert(err==OK)
	print("Engraved ",Stock.SERIES.size()," skeleton dials")
	quit()

class Engraver extends Node2D:
	var n=0
	var trim:Color
	var accent:Color
	var dial:Color
	const BLACK=Color("080b12")
	const WHITE=Color("fff6dd")
	const GOLD=Color("efb958")
	const Z=Vector2.ZERO

	func ring(p,r,c,w):
		draw_arc(p,r,0,TAU,128,c,w,true)

	func screw(p,r,jewel=false):
		draw_circle(p,r+4,BLACK)
		draw_circle(p,r,trim)
		draw_circle(p,r*.78,Color("9c0739") if jewel else Color("37475b"))
		if jewel:
			draw_circle(p-Vector2.ONE*r*.22,r*.38,Color("ff5077"))
			draw_circle(p-Vector2.ONE*r*.32,r*.15,WHITE)
		else:
			var v=Vector2.from_angle(p.angle()+.7)*r*.69
			draw_line(p-v,p+v,BLACK,r*.31,true)

	func bridge(p,q,w,c):
		var v=(q-p).orthogonal().normalized()*w*.33
		draw_line(p,q,BLACK,w+11,true)
		draw_line(p,q,c,w,true)
		draw_line(p+v,q+v,c.lightened(.56),w*.11,true)
		draw_line(p-v,q-v,c.darkened(.55),w*.16,true)
		draw_line(p,q,c.darkened(.26),w*.32,true)

	func wheel(p,r,teeth,spokes,c):
		draw_circle(p,r,BLACK)
		for i in teeth:
			var v=Vector2.from_angle(TAU*i/teeth)
			draw_line(p+v*r*.83,p+v*(r-1),c,r*3.32/teeth,true)
		ring(p,r*.79,c,r*.13)
		ring(p,r*.84,c.lightened(.6),3)
		ring(p,r*.72,c.darkened(.35),4)
		for i in spokes:
			var v=Vector2.from_angle(TAU*i/spokes+.15)
			bridge(p+v*r*.12,p+v*r*.726,r*.102,c)
		draw_circle(p,r*.245,c)
		screw(p,r*.175,true)

	func _draw():
		var spec=Stock.SERIES[n]
		dial=Color(spec[8])
		accent=Color(spec[9])
		trim=Color(spec[5])
		var steel=Color(spec[4])
		var hubs=Stock.centres(n)
		draw_circle(Z,509,BLACK)
		for i in 176:
			ring(Z,2*i+2,dial.darkened(.53+.18*cos(i*.65)),2.5)
		for i in 12:
			var v=Vector2.from_angle(i*TAU/12+.26)
			wheel(v*266,70,18,4,steel.darkened(.44))
		for i in 6:
			var v=Vector2.from_angle(i*TAU/6+.52)
			bridge(v*64,v*344,44,steel.darkened(.48))
			screw(v*306,14)
		var barrel=-hubs[0]*.96
		wheel(barrel,129,36,8,steel)
		for j in 9: ring(barrel,29+j*7,trim.darkened(.26),3)
		bridge(barrel*1.58,Z,48,dial.lightened(.22))
		screw(barrel,24,true)
		var end=-hubs[1]*1.16
		wheel(end,94,26,5,GOLD)
		bridge(end*1.59,Z,29,trim)
		screw(end,17)
		for i in 3:
			var r=[130,96,70][i]
			ring(hubs[i],r+3,steel.darkened(.34),6)
			wheel(hubs[i],r,[34,25,18][i],3+(n+i)%5,[accent,trim,GOLD][i])
		ring(Z,48,BLACK,21)
		ring(Z,47,trim,11)
		draw_circle(Z,38,dial)
		# The date sits directly below the live Label3D at 9.74 mm.
		draw_rect(Rect2(166,-58,134,116),BLACK)
		draw_rect(Rect2(171,-52,124,104),trim)
		draw_rect(Rect2(180,-44,106,88),WHITE)
		ring(Z,423,dial,166)
		for i in 360:
			var v=Vector2.from_angle(i*TAU/360)
			draw_line(v*350,v*498,dial.lightened(.1*(1+cos(i*PI/90))),4,true)
		for r in [343,352,448,497,505]: ring(Z,r,trim,4)
		for i in 60:
			var v=Vector2.UP.rotated(i*TAU/60)
			draw_line(v*489,v*(455 if i%5==0 else 472),WHITE,10 if i%5==0 else 4,true)
			if i%5: continue
			var p=v*400
			if i%15==0 and n%3!=1:
				var label=str(12 if i==0 else i/5)
				draw_string(ThemeDB.fallback_font,p+Vector2(-48,24),label,HORIZONTAL_ALIGNMENT_CENTER,96,66,WHITE)
			elif n%3==1:
				var t=v.orthogonal()*19
				draw_colored_polygon(PackedVector2Array([v*358,p+t,v*441,p-t]),trim)
				draw_circle(p,9,accent)
			else:
				bridge(v*363,v*437,24,trim)
				draw_line(v*370,v*429,WHITE,10,true)
