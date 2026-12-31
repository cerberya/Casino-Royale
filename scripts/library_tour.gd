extends RefCounted
func run(g):
	g.start_mode("gambit")
	g.enter_zone("gallery")
	g.fade=0.
	g.intro=0.
	g.walk=g.roots.gallery.to_global(Vector3(-4.,1.72,0))
	g.yaw=PI/2
	g.pitch=.085
	await g.shot("library_door",.5)
	g.enter_zone("library")
	g.intro=0.
	await g.shot("library",.65)
	for view in [["landing",6.82,5.32,5.64,.566,-.35],["library_fire",.24,1.72,.656,.028,.11],["library_stairs",0.,1.72,-5.912,PI,.19],["stacks",-4.92,1.72,-4.7,1.85,.016],["atlas",-4.68,1.72,-5.68,.015,-.25],["salon",4.65,1.72,.571,.62,.084]]:
		g.walk=g.roots.library.to_global(Vector3(view[1],view[2],view[3]))
		g.yaw=view[4]
		g.pitch=view[5]
		await g.shot(view[0],.57)
	var reader=g.library.reader
	reader.open(g)
	await g.shot("catalog",.46)
	reader.select(g,1)
	reader.show_chapter(g,3)
	await g.shot("odyssey",.55)
	reader.select(g,0)
	reader.show_chapter(g,1)
	await g.shot("genesis",.61)
	reader.action(g,"contents")
	await g.shot("contents",.5)
	for i in 10:
		reader.select(g,i)
		assert(reader.loaded==i)
		reader.action(g,"last")
		await g.get_tree().process_frame
	await g.shot("last_page",.36)
	reader.close(g)
