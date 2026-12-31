extends RefCounted
# A local WebView2 instance renders directly to the cinema material. Only the
# video ID and clock ever go over Party. The frame pipe stays on this machine.
const ARCHIVE="res://art/projector.bin"
const FILES=["Projection.exe","Microsoft.Web.WebView2.Core.dll","WebView2Loader.dll","LICENSE.txt","NOTICE.txt"]
var listener=TCPServer.new()
var socket
var nonce=""
var pid=-1
var expires=0
var need=0
var buffer=PackedByteArray()
var texture
var message=""
var status={}
var failed=false
var frames=0

func install():
	var zip=ZIPReader.new()
	if zip.open(ARCHIVE)!=OK: return ""
	var dir=ProjectSettings.globalize_path("user://projection/"+FileAccess.get_sha256(ARCHIVE))
	if DirAccess.make_dir_recursive_absolute(dir)!=OK: return ""
	for name in FILES:
		var path=dir.path_join(name)
		var contents=zip.read_file(name)
		if contents.is_empty(): return ""
		if FileAccess.file_exists(path) and FileAccess.get_file_as_bytes(path)==contents: continue
		var file=FileAccess.open(path,FileAccess.WRITE)
		if !file: return ""
		file.store_buffer(contents)
		file.close()
		if FileAccess.get_file_as_bytes(path)!=contents: return ""
	zip.close()
	return dir.path_join("Projection.exe")

func start(id=""):
	stop()
	if OS.get_name()!="Windows": return fail("Projection needs Windows and Edge WebView2.")
	var exe=install()
	if exe=="": return fail("Could not install the cinema player.")
	if listener.listen(0,"127.0.0.1")!=OK: return fail("Local cinema connection unavailable.")
	nonce=Crypto.new().generate_random_bytes(24).hex_encode()
	var args=[str(listener.get_local_port()),nonce]
	var film=preload("res://scripts/film_archive.gd").index(id)
	if film>=0:
		var dir=ProjectSettings.globalize_path("res://release") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
		args.append(dir.path_join("Films"))
		args.append("%02d"%(film+1))
	pid=OS.create_process(exe,args)
	if pid<0: return fail("Could not launch the cinema player.")
	expires=Time.get_ticks_msec()+30000
	message="Threading film…" if film>=0 else "Connecting to YouTube…"

func stop():
	if socket:
		socket.disconnect_from_host()
		socket=null
	listener.stop()
	pid=-1
	need=0
	buffer.clear()
	texture=null
	status={}
	nonce=""
	message=""
	failed=false
	frames=0

func fail(reason):
	stop()
	failed=true
	message=reason

func send(line):
	if socket and nonce=="" and socket.get_status()==StreamPeerTCP.STATUS_CONNECTED:
		socket.put_data((line+"\n").to_utf8_buffer())

func sync(id,at,playing,volume,force=false,cutoff=20000):
	send("S %s %.3f %d %d %d %d"%[id,at,int(playing),volume,int(force),cutoff])

func poll():
	if pid<0: return
	var now=Time.get_ticks_msec()
	if now>expires: return fail("Screening timed out. Check your connection and retry.")
	if !socket:
		if !listener.is_connection_available(): return
		socket=listener.take_connection()
		socket.set_no_delay(true)
	socket.poll()
	if socket.get_status()!=StreamPeerTCP.STATUS_CONNECTED:
		return fail("Player closed. Check Microsoft Edge WebView2.")
	var jpeg
	for i in 32:
		var n=socket.get_available_bytes()
		if !need:
			if n<4: break
			need=socket.get_u32()
			if need<=0 or need>1500000: return fail("Invalid cinema frame.")
			n-=4
		if !n: break
		var part=socket.get_data(mini(need,n))
		if part[0]!=OK: return fail("Cinema connection interrupted.")
		buffer.append_array(part[1])
		need-=part[1].size()
		if need: continue
		var data=buffer
		buffer=PackedByteArray()
		if nonce!="":
			if data.get_string_from_ascii()!=nonce: return fail("Unexpected cinema connection.")
			nonce=""
			listener.stop()
		elif data[0]==255:
			jpeg=data
		else:
			var info=JSON.parse_string(data.get_string_from_utf8())
			if !(info is Dictionary): continue
			var error=int(info.get("error",0))
			if error:
				match error:
					-1: return fail("Player unavailable. Check Microsoft Edge WebView2.")
					-3: return fail("Print unavailable. Retry or supply a local print.")
					-4: return fail("This print needs a local copy in Films.")
					-2: return fail("YouTube unreachable. Check your connection.")
					100: return fail("This video is private or unavailable.")
					101,150: return fail("This video does not allow embedded playback.")
					_: return fail("YouTube error %d. Try another video."%error)
			if !info.has_all(["id","state","at","length","blocked"]): continue
			status=info
			expires=now+15000
			message="Click the player in U to start." if info.blocked else ("Buffering…" if info.state in [-1.,3.] else "")
	if jpeg!=null:
		var image=Image.new()
		if image.load_jpg_from_buffer(jpeg)==OK and image.get_size()==Vector2i(960,540):
			if !texture: texture=ImageTexture.create_from_image(image)
			else: texture.update(image)
			frames+=1
