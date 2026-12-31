extends RefCounted
# The bridge stays planted in cue-ball space. The rear hand travels with the stick.
var body
var head
var back_arm
var forearm
var grip
var sleeve
var npc
var player
const OFFSET=-.23
var depth=1.365
var extension=1.
func build(g,anchor,leather):
	npc=anchor
	var coat=g.mat("144139",.16,.55,.11)
	body=g.group(anchor,Vector3(-1.06,.206,.195),"Shooter")
	g.orb(body,Vector3(-.18,-.06,0),Vector3(.345,.155,.232),coat)
	g.orb(body,Vector3(-.036,.016,0),Vector3(.141,.139,.259),coat)
	for s in [-1,1]:
		g.orb(body,Vector3(0,0,.208*s),Vector3(.108,.115,.098),coat)
	g.cyl(body,Vector3(.035,.064,0),.106,.067,g.silk)
	head=g.group(body,Vector3(.122,.11,-.046))
	head.rotation.z=-.63
	g.cyl(head,Vector3.ZERO,.114,.217,g.bronze,.98,24)
	g.cyl(head,Vector3(0,-.018,0),.119,.089,g.ebony)
	for s in [-1,1]:
		g.orb(head,Vector3(.107,-.015,.052*s),Vector3(.022,.022,.018),g.opal)
		g.cyl(head,Vector3(0,0,s*.112),.038,.03,g.gold).rotation.x=PI/2
	g.cyl(head,Vector3.UP*.126,.167,.026,g.ebony,1.,36)
	g.cyl(head,Vector3.UP*.176,.118,.102,g.ebony,.91)
	g.cyl(head,Vector3.UP*.15,.12,.033,g.gold)
	sleeve=g.cyl(anchor,Vector3.ZERO,.081,1.,coat,.82)
	back_arm=g.cyl(anchor,Vector3.ZERO,.077,1.,coat,.78)
	forearm=g.cyl(anchor,Vector3.ZERO,.061,1.,g.ebony,.68)
	grip=g.group(anchor)
	g.orb(grip,Vector3.ZERO,Vector3(.064,.048,.049),leather)
	for i in 4:
		g.rod(grip,Vector3(-.033+i*.021,-.009,.038),Vector3(-.038+i*.021,.037,.014),.013,leather)
	g.cyl(grip,Vector3(-.01,.064,-.021),.046,.034,g.silk)
	g.cyl(grip,Vector3(-.01,.078,-.021),.047,.01,g.gold)
	g.batch(body)

func link(node,a,b):
	var d=b-a
	node.position=(a+b)*.5
	node.quaternion=Quaternion(Vector3.UP,d.normalized())
	node.scale.y=d.length()

func stance(ball,d):
	# Cast back along the shot, offset so the cue passes under the right shoulder.
	# Keep the hips outside the rails. Long shots use a cue extension.
	var center=ball+Vector2(-d.y,d.x)*OFFSET
	var dx=(1.79+signf(d.x)*center.x)/absf(d.x) if absf(d.x)>.0001 else INF
	var dz=(1.11+signf(d.y)*center.y)/absf(d.y) if absf(d.y)>.0001 else INF
	depth=maxf(1.365,minf(dx,dz))
	extension=maxf(1.,(depth-.14)/1.35)
	return extension

func set_player(enabled):
	if enabled and !player:
		player=preload("res://art/player/royale_player.tscn").instantiate()
		npc.get_parent().add_child(player)
		player.rotation.y=PI/2
		# The guest wardrobe installs its own shirt mesh and material on first aim.
	if enabled: player.position=Vector3(-depth,-1.038,OFFSET)
	if player: player.visible=enabled
	npc.visible=!enabled

func player_pose(pull):
	# Both targets are expressed relative to the cue ball before table yaw.
	player.turn("Hips",Basis(Vector3.RIGHT,1.11))
	player.stride(.46,false)
	player.turn("Head",Basis(Vector3.RIGHT,.44+pull*.2))
	var local=player.transform.affine_inverse()
	var lead=local*Vector3(.92-depth,.143*(depth-.982)/extension-.029,-.055)
	var rear=local*Vector3(.32-depth-pull,.143*(depth-.382)/extension+.038,.023)
	player.reach("Left",lead,Vector3(0,-.12,1),Vector3.UP,Vector3(.86,.19,-.16),.063)
	player.reach("Right",rear,Vector3(.86,-.43,.06),Vector3(.36,.83,.13),Vector3(-.43,.98,-.4),.99)

func pose(pull):
	if player and player.visible:
		player_pose(pull)
		return
	var shoulder=body.position
	link(sleeve,shoulder+Vector3(0,0,.206),Vector3(-.612,.07,.156))
	var elbow=shoulder+Vector3(-.205,.153,-.278)
	grip.position=Vector3(-1.-pull,.149,-.003)
	link(back_arm,shoulder+Vector3(0,0,-.2),elbow)
	link(forearm,elbow,grip.position+Vector3(0,.069,-.018))
	head.rotation.z=-.69+pull*.43
