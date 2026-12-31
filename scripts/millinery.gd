extends "res://scripts/garment_mesh.gd"
const Look=preload("res://scripts/appearance.gd")
# Dimensions are relative to the hat mount at the crown of the head.
var style:int
var tilt:float

func point(t,x,z,h,brim=false):
	var f=cos(t)
	var s=sin(t)
	var rim=clampf((x-.09)/.065,0.,1.)
	var tuck=0.
	if brim:
		match style:
			1,2: h+=rim*(.009*s*s-.016*f)
			3,4: h+=rim*.019*s*s
			7: h+=rim*(.055*pow(absf(s),4.)-.021*f*f)
	elif style in [1,2,7]:
		tuck=.016*maxf(f,0.)*exp(-pow((h-.092)/.036,2.))
		if h>.085:
			h+=smoothstep(.085,.116,h)*(.009*f*f-.007*f)
			if style==1: h-=.019*smoothstep(.69,.99,f)
	var p=Vector3((x-tuck)*s,h,z*f)
	return p.rotated(Vector3.RIGHT,tilt)+Vector3(0,-.079,.005)

func ring(mat,profile,brim=false):
	var rows=[]
	for spec in profile:
		var row=[]
		for i in 64: row.append(point(TAU*i/64.,spec[0],spec[1],spec[2],brim))
		rows.append(row)
	panel(mat,rows,true)

func ribbon(mat,y,h):
	ring(mat,[[.094,.119,y],[.095,.12,y+.001],[.095,.12,y+h-.001],[.094,.119,y+h]])

func cap(felt,edge):
	# Low raked tweed crown, separate crescent bill, piped panel seams.
	var bill=[]
	for j in 6:
		var row=[]
		for i in 31:
			var a=lerpf(-1.3,1.3,i/30.)
			var f=j/5.
			row.append(point(a,.08+.021*f,.096+.055*f,.008-.018*f+.006*sin(a)*sin(a)))
		bill.append(row)
	panel(edge,bill)
	var rows=[]
	for spec in [[.086,.112,0.],[.09,.115,.016],[.105,.144,.034],[.106,.142,.045],[.096,.122,.064],[.08,.094,.082],[.052,.06,.097],[.021,.028,.104],[.0001,.0001,.105]]:
		var row=[]
		for i in 64:
			var a=TAU*i/64.
			var dip=.027*cos(a)*smoothstep(0.,.035,spec[2])*smoothstep(0.,.13,spec[1])
			row.append(point(a,spec[0],spec[1],spec[2]-dip))
		rows.append(row)
	panel(felt,rows,true)
	for index in [0,8,16,24,32,40,48,56]:
		var pipe=[]
		for row in rows.slice(2,-1):
			var p=row[index]
			var dir=(row[(index+1)%64]-row[posmod(index-1,64)]).normalized()
			var norm=(p-Vector3(0,-.079,0)).normalized()
			pipe.append([p+norm*.001-dir*.0012,p+norm*.001+dir*.0012])
		panel(edge,pipe)
	roundel(edge,point(0,0,0,.105),Vector3(.008,.004,.008))

func create(id):
	style=id
	tilt=[0.,.047,.033,-.032,.0,.012,-.012,.021][id]
	var felt=cloth(Look.HATS[style],.82)
	var edge=cloth(Color(Look.HATS[style]).darkened(.29),.61)
	var band=cloth(["000000","100f17","2c2021","341a14","393142","363836","243356","4c281a"][id],.35)
	var gold=cloth("d8a957",.25,.57)
	if style==5:
		cap(felt,edge)
		ring(edge,[[.087,.113,-.004],[.09,.115,.008]])
		return finish()
	var x=[0.,.15,.159,.127,.135,0.,.151,.186][id]
	var z=x+.021
	ring(felt,[[.085,.106,-.005],[x-.002,z-.002,-.005],[x,z,-.003],[x,z,.001],[x-.002,z-.002,.002],[.085,.106,.002]],true)
	ring(edge,[[x+.0004,z+.0004,-.003],[x+.0004,z+.0004,.0005]],true)
	var crown=[[.093,.118,0.],[.093,.118,.032]]
	match style:
		1,2,7:
			crown.append_array([[.089,.113,.076],[.085,.11,.111],[.082,.105,.123],[.066,.089,.128],[.049,.068,.109],[.033,.048,.1],[.0001,.0001,.099]])
		3:
			for i in 13:
				var a=i*1.57/12.
				crown.append([.093*cos(a),.118*cos(a),.035+.085*sin(a)])
		4: crown.append_array([[.092,.117,.076],[.102,.127,.166],[.102,.127,.17],[.098,.123,.174],[.0001,.0001,.174]])
		6: crown.append_array([[.093,.118,.094],[.09,.115,.1],[.086,.111,.102],[.0001,.0001,.102]])
	ring(felt,crown)
	ribbon(band,.004,.032 if style!=7 else .021)
	if style==6:
		ring(cloth("a73234"),[[.096,.121,.014],[.096,.121,.025]])
	elif style in [1,2,4]:
		# The folded ribbon sits on the left above the brim.
		for side in [-1,1]:
			roundel(band,Vector3(.095,-.059,.005+side*.026),Vector3(.006,.014,.026))
		roundel(gold,Vector3(.101,-.059,.005),Vector3(.003,.006,.006))
	elif style==7:
		for i in 14:
			roundel(gold,point(TAU*i/14.,.095,.12,.014),Vector3.ONE*.004,8)
	return finish()
