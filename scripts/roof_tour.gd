extends RefCounted

func run(g):
	g.start_mode("gambit")
	g.enter_zone("foyer")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.foyer.to_global(Vector3(6.89,1.72,-5.89))
	g.yaw=-PI/4
	g.pitch=.053
	g.choose_view("lift")
	await g.shot("pelides_lift",.71)
	g.action("floor3")
	await g.shot("pelides_arrival",3.1)
	for view in [["pelides",0.,6.14,0.,.036],["roof_garden",-6.14,3.39,1.56,-.112],["nectar",-8.91,-1.24,0.,.015],["roof_chair",2.51,3.53,.1,-.026],["roof_green",8.88,7.71,0.,-.23],["roof_lobby",0.,5.6,PI,.079]]:
		g.walk=g.roots.roof.to_global(Vector3(view[1],1.72,view[2]))
		g.intro=0.
		g.yaw=view[3]
		g.pitch=view[4]
		await g.shot(view[0],.63)
		if view[0]=="nectar":
			g.choose_view("order")
			await g.shot("iris",.68)
			g.action("drink3")
			await g.shot("nectar_pour",1.63)
			g.leave()
			g.service.clear()
		if view[0]=="roof_chair":
			g.choose_view("sofa")
			await g.shot("fireside",.73)
			g.leave()
	g.choose_view("putt")
	await g.get_tree().create_timer(.74).timeout
	var p=g.rooftop.putt
	p.start(2)
	p.aim=Vector2(.849,.528).normalized()
	p.charging=true
	await g.shot("pelides_putt",.81)
