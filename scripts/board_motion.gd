extends RefCounted
# Local coordinates are relative to the brass rim of the real desk board.
var started=-1.
var hand
var grip
var victim
var moving
var rook
var from
var to
var sign_side=1
var height=0.
var marks=[]
var dyes=[]
var after
const TIME=1.03

func spot(k):
	return Vector3((k%8-3.5)*.104,.04,(k/8-3.5)*.104)

func build(g,mount):
	hand=g.group(mount,Vector3.ZERO,"Moving hand")
	var palm=g.group(hand)
	palm.basis=Basis(Vector3.UP,Vector3.FORWARD,Vector3.LEFT)
	palm.scale=Vector3.ONE*1.31
	grip=g.rig_hand(palm,"chess")
	g.shirt_arm(grip,palm.transform.affine_inverse()*Vector3(.12,.576,1.23))
	hand.hide()
	dyes=[g.mat("dd9932",.15,.4,.39),g.mat("479d86",.04,.41,.41),g.mat("b47642",.16,.5,.25),g.mat("bb2535",.09,.5,.27)]
	for k in 64:
		var tile=g.box(mount,spot(k)+Vector3.UP*.0012,Vector3(.099,.002,.099),dyes[0])
		tile.hide()
		marks.append(tile)

func light(g,p,i):
	var board=p.game if p.game and p.index==i else p.boards[i]
	var playing=p.active==p.KINDS[i] and p.game and started<0
	var check=-1
	if playing and !i and board.checked(board.side): check=board.cells.find(board.side*6)
	for k in 64:
		var mode=-1
		if board.last and k in [board.last[0],board.last[1]]: mode=2
		if playing:
			if check==k: mode=3
			if k==p.pick: mode=0
			elif p.options.any(func(m):return m[1]==k): mode=1
		marks[k].visible=mode>=0
		if mode>=0: marks[k].material_override=dyes[mode]

func camera(g,p):
	var mount=p.mounts[p.index]
	var reverse_view=p.ui.reverse(g,p)
	var side=-1 if reverse_view else 1
	var at=mount.global_position+Vector3(.244*side,.054,0)
	var pos=at+Vector3(0,1.67,.69*side)
	var target=Transform3D(Basis.looking_at(at-pos),pos)
	var t=1.-exp(-g.get_process_delta_time()*14.)
	if g.playing_test and DisplayServer.get_name()=="headless": t=1.
	g.cam.global_transform=g.cam.global_transform.interpolate_with(target,t)
	g.cam.fov=lerpf(g.cam.fov,35.,t)

func hit(g,mount,pixels):
	var ray=mount.global_basis.inverse()*g.cam.project_ray_normal(pixels)
	var pt=Plane(Vector3.UP,.04).intersects_ray(mount.to_local(g.cam.project_ray_origin(pixels)),ray)
	if pt==null or absf(pt.x)>=.416 or absf(pt.z)>=.416: return -1
	return floori((pt.x+.416)/.104)+8*floori((pt.z+.416)/.104)

func finish(g,p,i):
	if started<0: return
	started=-1.
	hand.hide()
	moving.position=from
	moving.rotation=Vector3.ZERO
	if rook: rook.position=spot(rook_from)
	if victim:
		victim.scale=Vector3.ONE
		victim.position=spot(lost)
	p.rebuild(g,i,after)
	after=null

var lost=-1
var rook_from=-1
var rook_to=-1

func begin(g,p,i,b):
	finish(g,p,i)
	if g.zone!="library" or !b.last or !p.pieces[i][b.last[0]]:
		p.rebuild(g,i,b)
		return
	var a=b.last[0]
	var z=b.last[1]
	var man=p.drawn[i][a]
	if !man or signi(man)!=signi(b.cells[z]):
		p.rebuild(g,i,b)
		return
	moving=p.pieces[i][a]
	from=spot(a)
	to=spot(z)
	sign_side=signi(man)
	height=(.027*absi(man)-.012 if i else [0.,.095,.115,.14,.113,.158,.175][absi(man)])
	grip.fit("checker" if i else ("rook" if absi(man)==4 else "chess"))
	rook=null
	victim=null
	for k in 64:
		if k!=a and p.drawn[i][k] and p.drawn[i][k]!=b.cells[k]:
			if signi(p.drawn[i][k])!=sign_side:
				lost=k
				victim=p.pieces[i][k]
			elif !i and absi(man)==6:
				rook_from=k
				rook_to=(a+z)/2
				rook=p.pieces[i][k]
	started=g.clock
	after={"cells":b.cells.duplicate()}
	hand.show()
	hand.rotation.y=0 if sign_side==1 else PI
	light(g,p,i)
	tick(g,p,i)

func tick(g,p,i):
	if started<0: return
	var t=(g.clock-started)/TIME
	if t>=1.:
		finish(g,p,i)
		g.sfx("chip",-15,.86 if i else 1.07)
		light(g,p,i)
		return
	var grip_amount=smoothstep(.13,.24,t)*(1.-smoothstep(.76,.87,t))
	var lift=smoothstep(.235,.39,t)*(1.-smoothstep(.609,.765,t))
	var path=smoothstep(.32,.68,t)
	var delta=to-from
	var arch=sin(path*PI)
	moving.position=from.lerp(to,path)+Vector3.UP*(lift*(.095 if i else .242)+arch*.018)
	moving.rotation.z=-delta.x*.112*arch
	moving.rotation.x=delta.z*.112*arch
	var retreat=1.-smoothstep(0.,.215,t)+smoothstep(.785,1.,t)
	hand.position=moving.position+Vector3(.46*sign_side*retreat,height+.31*retreat,sign_side*1.05*retreat)
	grip.grasp(-.29*(1.-grip_amount),-.34*(1.-grip_amount))
	if victim:
		var remove=smoothstep(.36,.68,t)
		victim.position=spot(lost)+Vector3(.13*remove,.044*sin(remove*PI),0)
		victim.scale=Vector3.ONE*maxf(.001,1.-remove)
	if rook:
		var shift=smoothstep(.57,.96,t)
		rook.position=spot(rook_from).lerp(spot(rook_to),shift)+Vector3.UP*.251*sin(shift*PI)
