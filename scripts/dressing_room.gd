extends RefCounted

const Closet=preload("res://scripts/closet.gd")
const Look=preload("res://scripts/appearance.gd")
const Pose=preload("res://scripts/gestures.gd")
const DressingPanel=preload("res://scripts/dressing_panel.gd")
const BODY_LAYER=1<<17
const FIRST_PERSON_LAYER=1<<18
const RESOLUTION=Vector2i(1072,1024)

var saved=Look.DEFAULT.duplicate()
var draft=[]
var path="user://appearance.json"
var panel=DressingPanel.new()
var view:SubViewport
var lens:Camera3D
var glass:MeshInstance3D
var player
var backdrop
var fitting=preload("res://scripts/walk_cycle.gd").new()
var previous_props=[]
var opened=false
var close_up=true
var torso_view=false
var motion=preload("res://scripts/shade_motion.gd").new()
var close_hand=preload("res://scripts/shade_view.gd").new()
var film:ShaderMaterial
var filter=Vector3.ONE

func stop_gesture():
	motion.active=false
	close_hand.hide()

func shade_view(g,dt,playing):
	if motion.active:
		if !playing or (!opened and (g.transitioning or g.watch_up or g.actions.active or g.snacks.active>=0 or g.flick.pivot)):
			stop_gesture()
		else:
			motion.advance(dt)
	if motion.active and !opened: close_hand.draw(g,motion)
	else: close_hand.hide()
	# This is applied before the HUD, keeping text and swatch colors intact.
	var style=motion.style if motion.active else (saved[Look.SHADES] if saved[Look.WORN] else 0)
	if !playing or opened: style=0
	var target=Vector3.ONE
	if style:
		var c=Color(Look.LENSES[style])
		var strength=smoothstep(.52,.616,motion.t) if motion.active else 1.
		target=Vector3.ONE.lerp(Vector3(c.r,c.g,c.b),.19*strength)
	if filter.is_equal_approx(target): return
	filter=filter.lerp(target,1.-exp(-14.*dt))
	film.set_shader_parameter("transmission",filter)

func install(g):
	glass=g.hospitality.suite_mirror
	if g.playing_test: path=""
	saved=read_profile()
	update_hands(g)
	g.cam.cull_mask &= ~BODY_LAYER

func read_profile():
	if path.is_empty() or !FileAccess.file_exists(path): return Look.DEFAULT.duplicate()
	return Look.checked(JSON.parse_string(FileAccess.get_file_as_string(path)))

func update_hands(g):
	g.hand_material.set_shader_parameter("complexion",Look.complexion(saved))
	g.wrist_material.albedo_color=Look.complexion(saved)
	g.player_linen().albedo_color=Color("eee6dd")*Look.shirt(saved)
	g.sleeve_material.albedo_color=Look.sleeve(saved)
	g.coat_on=saved[Look.JACKET]!=0
	g.coat_changed.emit(g.coat_on)

func toggle_shades(g):
	if !saved[Look.SHADES]:
		g.notify("Choose sunglasses in the suite wardrobe")
		return
	var next=saved.duplicate()
	next[Look.WORN]=1-next[Look.WORN]
	if !persist(next):
		g.notify("Could not save sunglasses setting")
		return
	saved=next
	motion.begin(saved[Look.SHADES],saved[Look.WORN],g.service.in_hand() or g.cigarette.visible)
	g.party.motion=0.
	g.notify(Look.SUN_NAMES[saved[Look.SHADES]]+("   •   On" if saved[Look.WORN] else "   •   Off"))

func persist(values):
	if path.is_empty(): return true
	var file=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if !file: return false
	file.store_string(JSON.stringify(values))
	file.flush()
	var ok=file.get_error()==OK
	file.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK

func setup(g):
	# A second camera shares the actual suite, lights and other guests.
	view=SubViewport.new()
	view.name="Dressing mirror"
	view.size=RESOLUTION
	view.msaa_3d=Viewport.MSAA_2X
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(view)
	lens=Camera3D.new()
	view.add_child(lens)
	lens.rotation.y=-PI/2
	lens.cull_mask &= ~(Closet.GLASS_LAYER|FIRST_PERSON_LAYER)
	lens.current=true
	var silver=StandardMaterial3D.new()
	silver.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	silver.albedo_texture=view.get_texture()
	silver.uv1_scale=Vector3(-1,1,1)
	silver.uv1_offset=Vector3(1,0,0)
	glass.material_override=silver
	player=preload("res://scripts/visitor.gd").new()
	g.roots.suite.add_child(player)
	player.shades=motion
	player.build(g,-1,"")
	player.name="Reflection"
	player.tag.hide()
	backdrop=Closet.screen(g,g.roots.suite,BODY_LAYER)
	var shadow=ShaderMaterial.new()
	shadow.shader=preload("res://scripts/foot_shadow.gdshader")
	g.sheet(player,Vector3(0,.014,.018),1.05,.78,shadow).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func stop():
	opened=false
	panel.drag=-1
	if view:
		player.hide()
		backdrop.hide()
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		glass.show()

func open(g,wardrobe):
	stop_gesture()
	if !view: setup(g)
	opened=true
	draft=saved.duplicate()
	fitting.reset()
	panel.begin(wardrobe)
	close_up=!wardrobe
	torso_view=false
	g.transitioning=0.
	glass.hide()
	tick(g,0.)

func finish(g,apply):
	stop_gesture()
	var previous=saved
	if apply:
		if !persist(draft):
			panel.error="Could not save. Try again or cancel."
			return
		saved=draft.duplicate()
		update_hands(g)
		g.party.motion=0.
	stop()
	g.choose_view("floor")
	g.transitioning=0.
	g.nearest()
	if apply: motion.change(previous,saved,g.service.in_hand() or g.cigarette.visible)
	tick(g,0.)
	if apply: g.notify("Appearance saved")

func tick(g,dt):
	if g.zone!="suite": return
	var eye=g.cam.get_camera_transform().origin
	var center=glass.global_position
	if !opened:
		var pos=g.roots.suite.to_local(eye)
		if g.seat!="floor" or (pos.x> -5.6 and pos.z<2.7) or g.cam.is_position_behind(center):
			if view and player.visible: stop()
			return
	if !view: setup(g)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	backdrop.visible=opened
	player.show()
	player.seated=false
	player.elapsed+=dt
	var look=draft if opened else saved
	if opened and !panel.wardrobe and !panel.grooming and look[Look.WORN]:
		look=look.duplicate()
		look[Look.WORN]=0
	if opened and panel.grooming and !panel.preview_hat and look[Look.HAT]!=0:
		look=look.duplicate()
		look[Look.HAT]=0
	if opened:
		# Bring a clean, front-facing fitting pose into the same room.
		player.position=Vector3(-9.22,0,Closet.MIRROR.z)
		player.rotation.y=-PI/2+panel.angle
		var hatted=look[Look.HAT]!=0
		var offset=Vector3(-2.02,.88,0)
		var fov=72.
		if close_up:
			offset=Vector3(-1.07,1.757 if hatted else (1.71 if panel.grooming else 1.68),0)
			fov=35. if hatted else (27. if panel.grooming else 25.)
		elif torso_view:
			offset=Vector3(-1.62,1.492,0)
			fov=44.
		lens.global_position=player.global_position+offset
		lens.set_perspective(fov,.035,30.)
		player.pose=Pose.DEFAULT.duplicate()
		player.pose[Pose.WATCH]=g.watches.worn
		player.gait=fitting
		if panel.walking: fitting.advance(Vector3.BACK*1.58*dt,dt)
		else: fitting.reset()
	else:
		# Off-axis projection through the pane from the reflected eye. Near
		# clipping removes the solid backing and the wall behind the glass.
		var d=maxf(.05,eye.x-center.x)
		lens.global_position=Vector3(center.x-d,eye.y,eye.z)
		lens.set_frustum(Closet.SIZE.y,Vector2(center.z-eye.z,center.y-eye.y),d,40.)
		player.position=g.roots.suite.to_local(g.walk)
		player.position.y=0.
		player.rotation.y=g.yaw+PI
		player.pose=Pose.sample(g)
		player.gait=g.gait
	player.avatar.set_appearance(look)
	player.mirror_pitch=0. if opened else clampf(-g.pitch*.66,-.55,.65)
	player.animate_guest(g,dt)
	# Reassign render layers only when a prop or watch is rebuilt.
	var props=[player.watch,player.glass,player.props,player.briar,player.matchstick,g.watch,g.cam.get_child_count()]
	if previous_props!=props:
		previous_props=props
		for obj in player.find_children("*","VisualInstance3D",true,false): obj.layers=BODY_LAYER
		for obj in g.cam.find_children("*","VisualInstance3D",true,false): obj.layers=FIRST_PERSON_LAYER
