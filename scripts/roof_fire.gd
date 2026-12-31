extends RefCounted
var root
var light
var sparks=[]
var haze=[]

func build(g,deck):
	root=g.group(deck,Vector3(0,0,-1.1),"Hearth")
	g.zone_obstacle(deck,Vector2(0,-1.1),Vector2(1.58,1.58))
	var hearth=g.group(root)
	var stone=g.mat("433337",.13,.69,.13)
	var copper=g.mat("be7242",.55,.31,.16)
	var coals=g.mat("ec4614",0,.73,1.19)
	var wood=g.mat("382020",.04,.97,.18)
	for layer in [[1.51,.074,.144,stone],[1.49,.161,.045,copper],[1.37,.301,.26,g.ebony],[1.44,.452,.084,copper],[1.46,.526,.081,stone],[1.242,.566,.022,g.ebony],[1.04,.583,.022,coals]]:
		g.cyl(hearth,Vector3.UP*layer[1],layer[0],layer[2],layer[3],1,48)
	for j in 32:
		var a=j*TAU/32.
		var p=Vector3(sin(a),0,cos(a))
		g.box(hearth,p*1.357+Vector3.UP*.584,Vector3(.246,.055,.193),g.marble).rotation.y=a
		g.box(hearth,p*1.371+Vector3.UP*.3,Vector3(.088,.133,.036),g.gold).rotation.y=a
		for k in 3:
			g.orb(hearth,p*(1.076+.049*k)+Vector3.UP*(.592+.048*sin(a*8.+k)),Vector3(.112,.089,.116),stone if (j+k)%4 else wood)
	for j in 12:
		var a=j*TAU/12.
		var p=Vector3(cos(a),0,sin(a))
		var start=.97*p+Vector3.UP*.64
		var tip=Vector3.UP*(1.28+.21*cos(j*3.))-.11*p+p.cross(Vector3.UP)*.32
		g.rod(hearth,start,tip,.121,wood,.76,9)
		g.rod(hearth,start,start.lerp(tip,.027),.122,copper,.99,9)
		for f in [.29,.61,.72]:
			g.rod(hearth,start.lerp(tip,f),start.lerp(tip,f+.017),.124-.023*f,coals,1,9)
	g.batch(hearth)
	var flame=ShaderMaterial.new()
	flame.shader=preload("res://scripts/bonfire.gdshader")
	var mesh=CylinderMesh.new()
	mesh.radial_segments=8
	mesh.rings=11
	mesh.height=1.
	mesh.bottom_radius=.5
	mesh.top_radius=.006
	for i in 29:
		var a=i*2.4
		var r=.915*sqrt(float(i)/29.)
		var h=2.48-1.53*r+.3*sin(i*12.3)
		var w=.49+.134*cos(i*8.01)
		var p=Vector3(r*cos(a),.593+h*.5,r*sin(a))
		var tongue=g.mesh_obj(root,mesh,p,flame,Vector3(w,h,w))
		tongue.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light=g.bulb(root,Vector3.UP*1.81,"ff8534",6.,8.1)
	light.light_specular=.34
	for j in 54: sparks.append(g.orb(root,Vector3.ZERO,Vector3.ONE*.013,coals if j%2 else g.neon))
	for j in 8:
		var mist=Sprite3D.new()
		mist.texture=preload("res://art/mist.png")
		mist.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		mist.modulate=Color(.66,.51,.48,.18)
		root.add_child(mist)
		haze.append(mist)
	tick(0.)

func tick(t):
	light.light_energy=6.+.59*sin(t*12.6)+.42*cos(t*8.3)+.209*sin(t*23.)
	for i in sparks.size():
		var u=fposmod(i*.618+t*(.38+.103*sin(i*31.)),1.)
		var a=2.41*i+u*2.
		var r=.74+.33*sin(i*.72+u*6.)
		sparks[i].position=Vector3(r*sin(a)+.63*u*u,.71+u*(2.56+cos(i*3.9)),r*cos(a))
		sparks[i].scale=Vector3(.011,.032,.011)*(1.-u)
	for i in haze.size():
		var u=fposmod(i*.125+t*.167,1.)
		haze[i].position=Vector3(.21*sin(i*9.+u*4.)+u*u*2.65,1.37+u*6.,.38*cos(i*7.+u*4.))
		haze[i].modulate.a=.155*sin(PI*u)
		haze[i].pixel_size=(1.13+u*2.7)/128.
