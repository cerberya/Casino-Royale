extends RefCounted

const Holdem=preload("res://scripts/holdem.gd")
const ANGLES=[0,-.83,-1.54,-2.14,-2.74,2.51,1.68,.85]
const LIVERY=["174839","672637","133852","5b332c","143c42","5d2046","203552","4b3031"]
var hand=Holdem.new()
var table
var live
var face
var lips
var voice
var sounds={}
var queue=[]
var muted=false
var delay=0.0
var patrons=[]
var numbers=[]
var talking=false

func seating(owners=[],local=0):
	for i in 8:
		var slot=(maxi(0,local)+i)%8
		numbers[i].text="%02d"%(slot+1)
		patrons[i].visible=(i!=0 or local<0) and (owners.is_empty() or owners[slot]!=0)

# Standard stakes have complete spoken phrases. Short stacks can end a raise
# on any whole dollar, so compose those amounts from the same recording.
static func count_words(n):
	var words=[]
	if n>=1000:
		words=count_words(n/1000)+["thousand"]
		n%=1000
		if n>0 and n<100: words.append("and")
	if n>=100:
		words+=["n"+str(n/100),"hundred"]
		n%=100
		if n: words.append("and")
	if n>=20:
		words.append("n"+str(n/10*10))
		n%=10
	if n: words.append("n"+str(n))
	return words

func expand(words):
	var output=[]
	for key in words:
		if key.begins_with("usd") and !sounds.has(key):
			var n=int(key.substr(3))
			output+=count_words(n)+["dollar" if n==1 else "dollars"]
		else: output.append(key)
	return output

func oval(n,ratio=.62):
	n.scale.z*=ratio
	return n

func build(g,root):
	table=g.group(root,Vector3(0,0,4.25),"The Vesper • Texas Hold’em")
	g.zone_obstacle(root,Vector2(0,4.25),Vector2(2.97,2.18))
	g.zone_spot(root,"holdem",Vector3(0,1,4.25),"Play Texas Hold’em",3.88)
	var base=g.group(table)
	for x in [-.98,.98]:
		g.cyl(base,Vector3(x,.09,0),.44,.14,g.bronze,.8)
		g.cyl(base,Vector3(x,.43,0),.235,.66,g.wood,1.36)
		for j in 14:
			g.rod(base,Vector3(x,.11,0)+Vector3(.23,0,0).rotated(Vector3.UP,TAU*j/14),Vector3(x,.8,0)+Vector3(.31,0,0).rotated(Vector3.UP,TAU*j/14),.023,g.gold)
	var felt=ShaderMaterial.new()
	felt.shader=preload("res://scripts/vesper.gdshader")
	for row in [[.802,2.03,.19,g.wood],[.733,2.05,.033,g.gold],[.89,2.08,.041,g.gold],[.929,2.08,.065,g.ebony],[.968,1.962,.026,felt]]:
		oval(g.cyl(base,Vector3(0,row[0],0),row[1],row[2],row[3],1,80))
	oval(g.hoop(base,Vector3(0,.964,0),2.021,.117,g.mat("471222",.06,.45)))
	for edge in [1.953,2.089]:
		oval(g.hoop(base,Vector3(0,1.059,0),edge,.005,g.gold))
	for j in 192:
		var a=TAU*j/192.
		var trim=g.box(base,Vector3(2.021*sin(a),1.081,1.253*cos(a)),Vector3(.028,.003,.003),g.mat("d49b5c"))
		trim.rotation.y=atan2(.62*sin(a),cos(a))
	for i in 8:
		var a=ANGLES[i]
		var plaque=g.group(base,Vector3(2.021*sin(a),1.082,1.253*cos(a)))
		plaque.rotation.y=atan2(.62*sin(a),cos(a))
		g.cyl(plaque,Vector3.ZERO,.064,.008,g.gold,1.,8)
		g.cyl(plaque,Vector3.UP*.005,.054,.005,g.ebony,1.,8)
		g.label3(plaque,Vector3.UP*.009,"%02d"%(i+1),.059,"ffdc96").rotation.x=-PI/2
	for radius in [1.88,1.854,1.13,1.106]:
		oval(g.hoop(base,Vector3(0,.982,0),radius,.006,g.gold))
	for i in [-2,-1,0,1,2]:
		var slot=g.group(base,Vector3(i*.268,.983,0))
		g.box(slot,Vector3.ZERO,Vector3(.239,.002,.337),g.mat("a48b51"))
		g.box(slot,Vector3.UP*.002,Vector3(.231,.002,.329),g.mat("103f36"))
		g.label3(slot,Vector3.UP*.0036,"◆",.067,"ba914f").rotation.x=-PI/2
	for s in [-1,1]:
		for j in 3:
			var x=s*(.59+.058*j)
			g.label3(base,Vector3(x,.986,.461),"◆",.057-.008*j,"f5c57f").rotation.x=-PI/2
		g.hoop(base,Vector3(s*.915,.985,0),.121,.004,g.gold)
		g.label3(base,Vector3(s*.915,.986,0),"CR",.112,"f1c477").rotation.x=-PI/2
	g.label3(base,Vector3(0,.986,.461),"T E X A S    H O L D ’ E M",.082,"f5c57f").rotation.x=-PI/2
	g.label3(base,Vector3(0,.986,-.45),"T H E    V E S P E R",.075,"f5c57f").rotation.x=-PI/2
	g.hospitality.vesper.marquee(g,base)
	for i in 8:
		var a=ANGLES[i]
		var seat=g.group(base,Vector3(2.46*sin(a),0,1.66*cos(a)),"Seat %d"%(i+1))
		seat.rotation.y=PI+atan2(.77*sin(a),cos(a))
		g.cyl(seat,Vector3(0,.09,0),.333,.102,g.bronze,.78)
		g.cyl(seat,Vector3(0,.33,0),.078,.46,g.gold)
		g.cyl(seat,Vector3(0,.55,0),.335,.167,g.wine)
		g.hoop(seat,Vector3(0,.495,0),.332,.016,g.gold)
		g.box(seat,Vector3(0,.87,-.299),Vector3(.632,.697,.13),g.wood)
		g.box(seat,Vector3(0,.88,-.289),Vector3(.593,.712,.162),g.wine)
		for s in [-1,1]:
			g.rod(seat,Vector3(.302*s,.548,-.29),Vector3(.302*s,1.23,-.29),.029,g.gold)
			g.orb(seat,Vector3(.302*s,1.23,-.29),Vector3.ONE*.043,g.gold)
		g.hospitality.vesper.chair(g,seat)
		var number=g.label3(seat,Vector3(0,.985,-.434),"%02d"%(i+1),.127,"ffdfac")
		number.rotation.y=PI
		numbers.append(number)
		var guest=g.group(table,seat.position,"Patron")
		guest.rotation.y=seat.rotation.y
		patron(g,guest,i)
		g.batch(guest)
		guest.visible=i!=0
		patrons.append(guest)
		var point=Vector3(1.684*sin(a),.982,1.026*cos(a))
		for k in 3:
			var p=point+Vector3(.221+.092*k,0,0).rotated(Vector3.UP,a)
			g.pile(base,p,[0,1,4][k],3+(i+k*2)%5,.043,.014)
	g.batch(base)
	dealer()
	live=g.group(table,Vector3.ZERO,"Current hand")
	voice=AudioStreamPlayer.new()
	g.add_child(voice)
	voice.volume_db=-7
	for key in ["chat","join","dismiss","wait","usd50","usd100","usd150","usd200","usd250","usd300","usd400","usd500","usd600","usd750","usd800","usd1000","usd1500","usd2000","usd2500","usd3000","usd4000","usd5000","usd7500","usd10000","usd15000","usd20000","usd30000","usd40000","usd60000","usd80000","n1","n2","n3","n4","n5","n6","n7","n8","n9","n10","n11","n12","n13","n14","n15","n16","n17","n18","n19","n20","n30","n40","n50","n60","n70","n80","n90","hundred","thousand","and","dollar","dollars"]+["welcome","deal","sb","bb","check","fold","bet","call","raise","allin","yourturn","flop","turn","river","show","wins","split"]:
		sounds[key]=load("res://art/isla_"+key+".wav")
	for j in 10:
		for key in (["rank"+str(j),"seat"+str(j)] if j<8 else ["rank"+str(j)]):
			sounds[key]=load("res://art/isla_"+key+".wav")

func patron(g,seat,i):
	var coat=g.mat(LIVERY[i],.11,.6)
	var metal=[g.bronze,g.silk,g.gold,g.marble][i%4]
	for s in [-1,1]:
		g.rod(seat,Vector3(.14*s,.71,0),Vector3(.14*s,.67,.47),.093,g.ebony)
		g.rod(seat,Vector3(.14*s,.67,.47),Vector3(.14*s,.144,.52),.065,coat)
		g.orb(seat,Vector3(.14*s,.125,.59),Vector3(.095,.095,.173),g.ebony)
		g.rod(seat,Vector3(.225*s,1.225,0),Vector3(.304*s,.924,.14),.088,coat)
		g.orb(seat,Vector3(.304*s,.924,.14),Vector3.ONE*.086,metal)
		g.rod(seat,Vector3(.304*s,.924,.14),Vector3(.185*s,1.116,.503),.078,coat,.79)
		g.rod(seat,Vector3(.211*s,1.075,.436),Vector3(.19*s,1.105,.492),.067,g.silk,.94)
		g.orb(seat,Vector3(.193*s,1.15,.471),Vector3.ONE*.017,g.gold)
		g.orb(seat,Vector3(.177*s,1.102,.553),Vector3(.082,.05,.101),metal)
	g.cyl(seat,Vector3(0,.97,0),.179,.61,coat,1.49).scale.z*=.67
	g.cyl(seat,Vector3(0,1.197,.139),.024,.177,g.silk,3.7)
	g.cyl(seat,Vector3(0,1.338,0),.081,.191,g.gold)
	for s in [-1,1]:
		g.rod(seat,Vector3(0,1.237,.19),Vector3(.085*s,1.237,.19),.018,g.ebony,2.53)
	var head=g.group(seat,Vector3(0,1.532+.031*(i%3),.034))
	head.rotation.x=.115
	head.rotation.y=.2*sin(i*2.3)
	g.cyl(head,Vector3.ZERO,.18,.335,metal,.98,12)
	g.cyl(head,Vector3(0,-.17,0),.16,.077,g.ebony,1.07,12)
	g.box(head,Vector3(0,.012,.148),Vector3(.294,.111,.09),g.ebony)
	for s in [-1,1]:
		g.orb(head,Vector3(.075*s,.014,.198),Vector3(.043,.024,.018),g.neon if i%2 else g.teal)
		g.orb(head,Vector3(.18*s,.021,0),Vector3(.044,.093,.072),g.bronze)
	for x in range(-2,3):
		g.box(head,Vector3(x*.027,-.096,.179),Vector3(.011,.052,.015),g.ebony)
	g.cyl(head,Vector3(0,.167,0),.207,.043,g.bronze)
	if i%3:
		g.cyl(head,Vector3(0,.208,0),.267,.032,coat)
		g.cyl(head,Vector3(0,.299,0),.174,.19,coat,.87)
		g.cyl(head,Vector3(0,.244,0),.181,.057,g.ebony)
		g.box(head,Vector3(.093,.246,.158),Vector3(.039,.039,.016),g.gold).rotation.z=PI*.25
	else: g.orb(head,Vector3(0,.182,0),Vector3(.18,.117,.18),metal)

func dealer():
	var body=preload("res://art/staff/isla.glb").instantiate()
	table.add_child(body)
	body.name="Isla • house dealer"
	body.position=Vector3(0,0,-1.52)
	face=body.find_child("IslaHead",true,false)
	lips=face.get_node("IslaLips")


func sit():
	hand.state="idle"
	hand.line="I’m Isla. Take a wee seat and we’ll get the cards dealt."
	hand.speaker=-1
	say(["welcome"])

func leave(online=false):
	if !online: hand.finish()
	talking=false
	queue.clear()
	voice.stop()
	voice.stream_paused=false
	clear()
	hand.state="idle"

func clear():
	for node in live.get_children():
		live.remove_child(node)
		node.queue_free()

func say(words):
	voice.stop()
	queue=expand(words) if !muted else []
	delay=.39 if muted else .12

func play(g,id):
	if id=="isla":
		muted=!muted
		if muted: say([])
		return
	if id=="deal" and g.bank.can_bet():
		if g.bank.limited and g.bank.balance>=g.TARGET: return
		hand.start(g.bank)
		g.sfx("card")
	elif hand.turn():
		if id=="place" and !hand.can_raise(): return
		hand.move_player({"place":"raise","deal":"call","fold":"fold"}[id])
	else: return
	refresh(g)

func refresh(g):
	say(hand.cue)
	if hand.cue and hand.cue[-1] in ["flop","turn","river","show"]: g.sfx("card",-3)
	if hand.cue.any(func(key): return key in ["raise","bet","call","allin","sb","bb"]) or hand.state=="settled": g.sfx("chip",-4)
	clear()
	for j in hand.board.size():
		card(g,live,Vector3((j-2)*.268,.989,0),hand.board[j],.225)
	for i in 8:
		if i not in hand.seats: continue
		var a=ANGLES[posmod(i-hand.local,8)]
		var p=g.group(live,Vector3(1.49*sin(a),0,.908*cos(a)))
		p.rotation.y=a
		if !hand.folded[i]:
			for j in 2:
				var id=hand.cards[i][j] if i==hand.local or hand.ranks[i]>=0 else 52
				card(g,p,Vector3(.146*j-.073,.991+.002*j,0),id,.142).rotation.y=.09-.18*j
		if i==hand.dealer:
			g.cyl(p,Vector3(-.227,1.001,0),.068,.021,g.gold)
			g.cyl(p,Vector3(-.227,1.009,0),.059,.012,g.silk)
			g.label3(p,Vector3(-.227,1.016,0),"D",.076,"24171f").rotation.x=-PI/2
		if hand.paid[i]:
			g.pile(p,Vector3(.159,.983,-.146),2+i%6,mini(8,ceili(2.*hand.paid[i]/hand.unit)),.047,.016)
	if hand.pot>0 and hand.state!="settled":
		var count=clampi(ceili(hand.pot/float(hand.unit)),1,25)
		for k in 5:
			var height=clampi(count-k*5,0,5)
			if height: g.pile(live,Vector3((k-2)*.086,.983,-.266),[0,1,3,4,5][k],height,.04,.013)

func card(g,parent,point,id,w):
	return g.sheet(parent,point,w,w*1.4,g.tex("card%02d"%id,1,1,.12,true))

func tick(g,dt):
	var speaking=voice.playing and !voice.stream_paused
	var target=0.
	if g.seat=="holdem" and hand.speaker>=0: target=.84*sin(ANGLES[posmod(hand.speaker-hand.local,8)])
	face.rotation.y=lerp_angle(face.rotation.y,target,dt*4.7)
	face.rotation.x=.038*sin(g.clock*2.2)+(.08*sin(g.clock*5) if speaking else 0.)
	lips.scale.y=1.+(1.4*abs(sin(g.clock*21)) if speaking else 0.)
	if g.seat!="holdem": return
	if speaking: return
	if queue:
		var key=queue.pop_front()
		voice.stream=sounds[key]
		if !g.playing_test: voice.play()
		return
	delay-=dt
	if g.play_mode!="party" and delay<=0 and g.bank.state=="holdem" and !hand.turn():
		hand.step()
		refresh(g)
