extends RefCounted
const AT=Vector3(2.57,0,-1.45)

func build(g,room):
	var cart=g.group(room,AT,"Penthouse champagne service")
	g.zone_obstacle(room,Vector2(AT.x,AT.z),Vector2(.992,.632))
	g.zone_spot(room,"cart",AT+Vector3.UP*1.26,"Take a drink",2.51)
	var brass=g.mat("eab65f",.54,.21,.16)
	var pad=g.mat("14514b",.11,.26,.16)
	var green=g.mat("0c3425",.37,.21,.07)
	var amber=g.mat("ac4814",.21,.19,.28)
	for x in [-.64,.64]:
		for z in [-.311,.311]:
			g.cyl(cart,Vector3(x,.65,z),.023,1.08,brass)
			g.orb(cart,Vector3(x,1.202,z),Vector3.ONE*.036,brass)
			g.hoop(cart,Vector3(x,.105,z),.088,.019,g.ebony).rotation.x=PI/2
			g.cyl(cart,Vector3(x,.105,z),.069,.069,brass).rotation.x=PI/2
		g.rod(cart,Vector3(x,1.194,-.31),Vector3(x,1.194,.31),.022,brass)
	for y in [.272,1.032]:
		g.box(cart,Vector3(0,y,0),Vector3(1.352,.061,.68),brass)
		g.box(cart,Vector3(0,y+.034,0),Vector3(1.269,.016,.63),pad)
		for s in [-1,1]:
			g.rod(cart,Vector3(-.64,y+.096,s*.31),Vector3(.64,y+.096,s*.31),.011,brass)
			g.rod(cart,Vector3(.64*s,y+.096,-.31),Vector3(.64*s,y+.096,.31),.011,brass)
	g.box(cart,Vector3(0,.836,.31),Vector3(1.071,.247,.067),brass)
	g.box(cart,Vector3(0,.836,.346),Vector3(1.044,.222,.024),g.ebony)
	g.label3(cart,Vector3(0,.877,.365),"C H A M P A G N E    •    W H I S K E Y",.052,"f6dfac")
	g.label3(cart,Vector3(0,.796,.365),"S U I T E    S E R V I C E",.033,"deae53")
	for x in [-.43,-.16,.16,.43]:
		for j in 3:
			g.box(cart,Vector3(x,.355+.073*j,0),Vector3(.241,.068,.391),g.silk)
		g.box(cart,Vector3(x,.433,0),Vector3(.06,.232,.394),g.wine)
	var pail=g.group(cart,Vector3(-.384,1.075,-.081))
	g.cyl(pail,Vector3.UP*.136,.136,.275,g.mat("a3b1b8",.77,.2,.136),1.29)
	for y in [.023,.241,.272]: g.hoop(pail,Vector3.UP*y,.136+.143*y,.008,brass)
	for i in 15:
		var pos=Vector3(.115*sin(2.4*i),.273+.019*sin(i),.113*cos(2.4*i))
		g.box(pail,pos,Vector3.ONE*.064,g.mat("bbd9dc",.41,.15,.29)).rotation=Vector3(.72*i,.64*i,.12*i)
	var bottle=g.group(pail,Vector3.ZERO)
	bottle.rotation.z=.225
	for a in [[.253,.089,.415,1.,green],[.512,.089,.111,.424,green],[.639,.037,.156,.91,brass],[.724,.043,.062,1.,brass],[.36,.091,.136,1.,g.silk],[.563,.052,.032,.83,g.wine]]:
		g.cyl(bottle,Vector3.UP*a[0],a[1],a[2],a[4],a[3])
	g.label3(bottle,Vector3(0,.369,.095),"CR",.069,"402215")
	var decanter=g.group(cart,Vector3(.391,1.075,-.085))
	for a in [[.027,.127,.054,1.,brass],[.194,.116,.289,1.,amber],[.378,.116,.083,.39,amber],[.449,.044,.067,1.,brass],[.521,.064,.081,1.,g.silk]]:
		g.cyl(decanter,Vector3.UP*a[0],a[1],a[2],a[4],a[3],10)
	for j in 14:
		var a=j*TAU/14.
		g.cyl(decanter,Vector3(.109*sin(a),.182,.109*cos(a)),.01,.28,brass)
	g.box(decanter,Vector3(0,.208,.113),Vector3(.195,.152,.031),g.ebony)
	g.label3(decanter,Vector3(0,.21,.133),"12",.085,"ffe7ae")
	# Static display glasses use satin reflections to avoid subpixel glare
	# on the far side of the suite. The player's held glass stays unchanged.
	var display_crystal=StandardMaterial3D.new()
	display_crystal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	display_crystal.albedo_color=Color("d3eceb24")
	display_crystal.roughness=.42
	display_crystal.metallic_specular=.12
	display_crystal.render_priority=2
	for j in 2:
		for i in 2:
			var x=(-1 if j==0 else 1)*(.114+i*.193)
			var pos=Vector3(x,1.074,.15+.062*i)
			g.cyl(cart,pos,.091,.009,brass)
			var glass=g.service.glasses[4 if !j else 0].duplicate(0)
			for piece in glass.find_children("*","MeshInstance3D",true,false):
				var mat=piece.material_override
				if mat is StandardMaterial3D and mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:
					piece.material_override=display_crystal
				elif mat is ShaderMaterial:
					var tint=mat.get_shader_parameter("tint")
					piece.material_override=g.mat(tint.to_html(false),.02,.46,.23)
			cart.add_child(glass)
			glass.position=pos+Vector3.UP*.007
			glass.show()
	g.bulb(cart,Vector3(0,1.909,.552),"ffdfa6",.82,2.816).light_specular=.012

func draw(h):
	h.plate(416,602,608,175)
	h.type_at(416,637,608,"Compliments of the house",28,h.IVORY,h.serif)
	h.type_at(420,675,600,"This replaces your current drink." if h.game.service.carrying() else "Take a glass with you. Press G to sip.",17,h.FAINT)
	h.button(440,705,271,51,"1     Champagne","champagne",true)
	h.button(729,705,271,51,"2     Whiskey","whiskey")
	h.button(28,112,208,43,"E    Step away","leave",false,true,h.PANEL,17)
