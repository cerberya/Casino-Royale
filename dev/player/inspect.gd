extends SceneTree
func _initialize():
	var names=["drink0","drink1","drink2","drink3","drink4","drink5","dual1","dual3","bowl","match","cigarette","watch0","watch55","lighter","packet","case","flask","coin","cards","shuffle","deal","prize","spin","tap","chess","checker","vinyl"]
	for page in 3:
		var sheet=Image.create_empty(1536,960,false,Image.FORMAT_RGB8)
		for k in 9:
			var pic=Image.load_from_file("res://dev/player/fp_"+names[page*9+k]+".png")
			pic.convert(Image.FORMAT_RGB8)
			pic.resize(512,320,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(pic,Rect2i(0,0,512,320),Vector2i(k%3*512,k/3*320))
		sheet.save_png("res://dev/player/fp_sheet"+str(page)+".png")
	var cover=Image.create_empty(1448,908,false,Image.FORMAT_RGB8)
	cover.fill(Color("151315"))
	var picks=["shuffle","drink3","watch3","coin"]
	for i in 4:
		var frame=Image.load_from_file("res://dev/player/fp_"+picks[i]+".png")
		frame.convert(Image.FORMAT_RGB8)
		if i==1: frame=frame.get_region(Rect2i(432,frame.get_height()-450,720,450))
		else: frame.resize(720,450,Image.INTERPOLATE_LANCZOS)
		cover.blit_rect(frame,Rect2i(0,0,720,450),Vector2i(i%2*728,i/2*458))
	cover.save_png("res://dev/player/first_person.png")
	var extras=Image.create_empty(1536,960,false,Image.FORMAT_RGB8)
	var shots=["coaster70","coaster82","coaster93","vinyl","jacket","stylus","deal","prize","spin"]
	for i in 9:
		var frame=Image.load_from_file("res://dev/player/fp_"+shots[i]+".png")
		frame.convert(Image.FORMAT_RGB8)
		frame.resize(512,320,Image.INTERPOLATE_LANCZOS)
		extras.blit_rect(frame,Rect2i(0,0,512,320),Vector2i(i%3*512,i/3*320))
	extras.save_png("res://dev/player/fp_extra.png")
	quit()
