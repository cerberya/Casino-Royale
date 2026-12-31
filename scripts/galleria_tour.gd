extends "res://scripts/cinema_tour.gd"

func run(g):
	g.start_mode("gambit")
	g.enter_zone("cinema")
	g.cinema.override_time=6.38
	g.fade=0.
	g.intro=0.
	await view(g,Vector3(0,1.72,25.86),-.94,.143,"mall_court")
	await view(g,Vector3(12.3,1.72,18.55),-1.77,.165,"mall_east")
	await view(g,Vector3(-13.2,1.72,24.54),1.327,.154,"mall_west")
	await view(g,Vector3(-12.49,1.72,24.04),.70,.139,"mall_shops")
	await view(g,Vector3(24.,1.72,18.14),-2.526,.109,"mall_across")
	await view(g,Vector3(16.,1.72,7.27),PI,.086,"mall_unit")
	await view(g,Vector3(26.,1.72,29.64),PI,.09,"mall_empty")
	await view(g,Vector3(25.87,1.72,21.85),-PI/2,.153,"mall_fountain")
	await view(g,Vector3(39.56,1.72,23.01),1.504,.16,"mall_return")
	await view(g,Vector3(-3.,1.72,20.96),2.719,.127,"mall_directory")
	await view(g,Vector3(0,1.72,26.34),0,.153,"mall_cinema")
