extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	for n in OS.get_cmdline_user_args():
		var p=preload("res://scripts/projection.gd").new()
		var id="print:"+n
		var t=Time.get_ticks_msec()
		p.start(id)
		var sync=0
		var first=-1.
		var sought=false
		while !p.failed and Time.get_ticks_msec()-t<62000:
			p.poll()
			var now=Time.get_ticks_msec()
			if now>sync and p.nonce=="":
				sync=now+1100
				p.sync(id,p.status.get("at",31.),true,0)
			if p.status.get("state",-1)==1 and p.frames>3:
				var at=p.status.at
				if first<0: first=at
				if at>first+1. and !sought:
					p.sync(id,183.,true,0,true)
					sync=now+3000
					sought=true
				if at>183.25 and sought:
					print("PLAY + SEEK ",n,"   ",p.status,"   ",p.frames)
					p.texture.get_image().save_png("res://dev/frame"+n+".png")
					break
			await create_timer(.03).timeout
		if !sought or p.status.get("at",0)<183.: print("INCOMPLETE ",n,"   ",p.message,"   ",p.status,"   ",p.frames)
		p.stop()
		await create_timer(1.).timeout
	quit()
