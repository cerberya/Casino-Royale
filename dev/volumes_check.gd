extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	var r=g.library.reader
	for i in r.SIZES.size():
		r.size=i
		verify(r,g)
	quit()

func verify(r,g):
	var total=0
	var sections=0
	var longest=0.
	for i in 10:
		r.select(g,i)
		assert(r.loaded==i and r.volume_length>290000)
		var count=0
		for n in r.entries.size():
			r.show_chapter(g,n)
			var lines=PackedStringArray()
			assert(r.pages.size()==r.starts.size())
			for p in r.pages:
				for row in p:
					lines.append(row[1])
					var w=g.hud.serif.get_string_size(row[1],HORIZONTAL_ALIGNMENT_LEFT,-1,r.SIZES[r.size]).x
					longest=maxf(longest,w)
			if "".join(lines).replace(" ","").replace("\t","")!=r.entries[n][1].replace("\n","").replace(" ","").replace("\t",""):
				print("Missing text in ",i," / ",n)
				quit(1)
				return
			count+=r.pages.size()
			sections+=1
		print("Full text passed ",r.VOLUMES[i][1],"   ",count," pages")
		total+=count
	print("All volumes   ",sections," sections   ",total," pages   max width ",longest,"   font ",r.SIZES[r.size])
	assert(longest<=522.)
