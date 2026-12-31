extends SceneTree
## Sample Godot's chest attachments and skinned garment vertices in player space.
## Run layer_contact.py on the resulting file to test triangle intersections.
const Service=preload("res://scripts/service.gd")
var out:FileAccess
var count_poses=0
var player
var studio

func _initialize():
	run.call_deferred()

func capture(label:String,part:MeshInstance3D,sk=null):
	var xforms=[]
	if sk:
		for b in part.skin.get_bind_count():
			var bone=sk.find_bone(part.skin.get_bind_name(b))
			if bone<0: bone=part.skin.get_bind_bone(b)
			assert(bone>=0)
			xforms.append(sk.get_bone_global_pose(bone)*part.skin.get_bind_pose(b))
	out.store_pascal_string(label)
	out.store_32(part.mesh.get_surface_count())
	for i in part.mesh.get_surface_count():
		var arrays=part.mesh.surface_get_arrays(i)
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		if sk:
			var weights=arrays[Mesh.ARRAY_WEIGHTS]
			var joints=arrays[Mesh.ARRAY_BONES]
			for k in vertices.size():
				var v=Vector3.ZERO
				for q in range(k*4,k*4+4):
					if weights[q]>0.: v+=(xforms[joints[q]]*vertices[k])*weights[q]
				vertices[k]=v
		for v in vertices: assert(v.is_finite(),label)
		var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		out.store_32(vertices.size())
		out.store_buffer(vertices.to_byte_array())
		out.store_32(indices.size())
		out.store_buffer(indices.to_byte_array())

func pose(label):
	count_poses+=1
	for part in ["SuitSleeves","Cuffs"]:
		capture(label+"/"+part,player.sections[part],studio.sk)

func run():
	studio=load("res://art/player/preview.tscn").instantiate()
	root.add_child(studio)
	studio.select_view(6)
	player=studio.actor
	out=FileAccess.open("res://dev/player/layer-test.dat",FileAccess.WRITE)
	for jacket in range(1,8):
		for tie in [0,1,4]:
			player.set_appearance([46,50,0,42,5,jacket,3,0,tie])
			if tie==0: capture("Jacket"+str(jacket),player.outfit.jacket)
			if jacket in [1,7] and tie!=1:
				capture("Front"+str(jacket)+"-"+str(tie),player.outfit.shirtfront)
	pose("standing")
	studio.select_view(3)
	# The viewer uses the ordinary shirt for full reach. Dress the T pose.
	player.set_appearance([46,50,0,42,5,1,3,0,4])
	pose("extended")
	var idle=[Vector3(.294,.893,.048),Vector3(-.294,.893,.048)]
	for action in ["watch","table","cards"]:
		player.outfit.watch_fit(action=="watch")
		var goals={
			"watch":[Vector3(-.05,1.376,.402),idle[1]],
			"table":[Vector3(.208,1.321,.425),Vector3(-.208,1.321,.425)],
			"cards":[Vector3(.10,1.32,.399),Vector3(-.10,1.32,.399)]}
		for step in 5:
			for i in 2:
				var sign_x=1.-2.*i
				var target=idle[i].lerp(goals[action][i],step*.25)
				var raised=smoothstep(.91,1.23,target.y)
				var forward=Vector3(.085*sign_x,-1.,.08).lerp(Vector3(-.21*sign_x,-.045,.98),raised)
				var dorsal=Vector3(sign_x,.03,.10)
				if action=="table": dorsal=Vector3(.42*sign_x,1.,.18)
				if action=="watch" and i==0:
					forward=forward.lerp(Vector3(-.96,.14,.22),step*.25)
					dorsal=dorsal.lerp(Vector3(.09,.82,-.58),step*.25)
				player.reach("Left" if i==0 else "Right",target,forward,dorsal,Vector3(sign_x*(.22+.36*raised),-1.,-.69),.35)
			pose(action+str(step))
	# Use the grip height, rim and tilt from the held glass. The sipping
	# action begins with the glass already held out in front of the chest.
	for drink in Service.DRINKS.size():
		var grip=Service.GRIP_HEIGHT[drink]/Service.SIZE[drink]
		var rim=Vector3(0,Service.TOP[drink],-Service.RIM[drink])
		for fill in [0.,.6,1.]:
			for step in 7:
				var sip=step/6.
				var basis=Basis(Vector3.RIGHT,-(.51+.45*(1.-fill))*sip).scaled(Vector3.ONE*.96)
				var hand=Service.sip_grip(basis,sip)
				var glass=Vector3(-.218,1.206-grip,.413).lerp(Vector3(-.018,1.633,.154)-basis*rim,sip)
				var palm=glass+hand*Vector3(-.052,grip,-.037)
				player.reach("Right",palm,hand*Vector3(.09,.03,1.),hand*Vector3(-1.,0.,.09),Service.sip_elbow(Vector3(-.58,-1.,-.69),sip),.9)
				pose(Service.DRINKS[drink]+"-"+str(fill)+"-"+str(step))
	out.store_pascal_string("end")
	out.close()
	print("Garments sampled in ",count_poses," poses")
	quit()
