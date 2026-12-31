extends SceneTree
# Exercise the in-game browser against the specific archive cut, including seeks.
var ID="print:04"
var p=preload("res://scripts/projection.gd").new()

func _initialize():
	run.call_deferred()

func run():
	for n in ["01","02","07","09","10"]:
		if OS.get_cmdline_user_args().has(n): ID="print:"+n
	p.start(ID)
	var start=Time.get_ticks_msec()
	while !p.failed and (p.nonce!="" or !p.socket) and Time.get_ticks_msec()-start<20000:
		p.poll()
		await create_timer(.03).timeout
	var spans=[[63.,false,2.],[null,true,6.],[2543.,true,1.],[null,false,3.],[null,true,4.],[3833.,false,1.],[3855.,true,3.],[5026.,false,1.],[5047.,true,3.],[5470.,false,1.],[110.,true,4.]]
	if ID=="print:02":
		spans=[[1280.,false,1.],[null,true,4.],[1305.,false,1.],[3373.,false,1.],[null,true,4.],[3896.,true,3.],[5365.,false,1.],[null,true,4.],[5405.,false,1.],[5425.,true,3.],[5440.,false,1.],[1290.,true,3.]]
	if ID=="print:01":
		spans=[[20.,false,1.],[46.,true,4.],[57.,false,1.],[692.,true,5.],[775.,false,1.],[1204.,true,5.],[1338.,false,1.],[42.,true,3.]]
	if ID=="print:09":
		spans=[[2104.,false,1.],[null,true,4.],[2182.,false,1.],[2200.,true,4.],[3886.,true,4.],[3964.,true,4.],[4094.,true,4.],[4286.,true,4.],[4410.,false,1.],[2120.,true,4.]]
	if ID=="print:07" or ID=="print:10":
		var lo=16. if ID=="print:07" else 12.
		var hi=76. if ID=="print:07" else 88.
		spans=[[lo-4.,false,1.],[null,true,4.],[hi-8.,true,4.],[null,false,1.],[36.,true,4.]]
	for span in spans:
		if span[0]!=null: p.sync(ID,span[0],true,15,true)
		var deadline=Time.get_ticks_msec()+34000
		var first=-1.
		while !p.failed and Time.get_ticks_msec()<deadline:
			p.poll()
			var d=p.status
			if d.get("state",-1)==1 and (span[0]==null or (d.at>=span[0] and d.at<span[0]+20.)):
				if d.get("dialogue",false) and d.sound==span[1] and (!d.sound or absf(d.at-d.audioTime)<.23):
					if first<0 and (!d.sound or d.peak>.000001): first=d.at
					if first>=0 and d.at-first>=span[2]: break
			await create_timer(.03).timeout
		if p.failed or Time.get_ticks_msec()>=deadline:
			print("FAIL ",span," ",p.status," ",p.message)
			p.stop()
			quit(1)
			return
		print("Dialogue ",span[1]," at ",p.status.at," audio clock ",p.status.audioTime)
	p.stop()
	print("DIALOGUE PASSED")
	quit()
