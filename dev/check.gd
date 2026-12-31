extends SceneTree

const Bank=preload("res://scripts/bank.gd")
var game
var failed=[]
var count=0

func check(ok,label):
	count+=1
	if !ok and !failed.has(label):
		print("FAIL: ",label)
		failed.append(label)

func _initialize():
	run.call_deferred()

func key(k,pressed):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.physical_keycode=k
	ev.pressed=pressed
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

func tap(k):
	key(k,true)
	key(k,false)

func look(x,y):
	var ev=InputEventMouseMotion.new()
	ev.relative=Vector2(x,y)
	ev.screen_relative=ev.relative
	game._input(ev)

func advance(n):
	for i in n: game._process(1.0/60)

func walk(k,n):
	key(k,true)
	advance(n)
	key(k,false)

func run():
	check(Bank.total([0,13,8])==21,"Aces promote once")
	check(Bank.total([0,13,12])==12,"Aces demote")
	check(Bank.total([8,9,10])==29,"Rank values")
	check(Bank.money(20000)=="$20,000","Bank format")
	var b=Bank.new()
	b.rng.seed=88
	for i in 4000:
		b.balance=20000
		b.start_hand()
		var pack=b.player+b.dealer+b.deck
		pack.sort()
		check(pack==range(52),"Deck contains exactly one of every card")
		check(b.balance==19750 or b.state=="settled","Deduct stake once")
		if b.state=="play":
			match i%3:
				0: b.hit(true)
				1: b.hit()
		if b.state=="play": b.stand()
		while b.state=="dealer": b.dealer_step()
		var p=Bank.total(b.player)
		var d=Bank.total(b.dealer)
		var expected=0
		if b.player.size()==2 and p==21:
			expected=375 if d!=21 or b.dealer.size()!=2 else 0
		elif b.dealer.size()==2 and d==21: expected=-250
		elif p>21: expected=-b.wager
		elif d>21 or p>d: expected=b.wager
		elif d>p: expected=-b.wager
		check(b.balance==20000+expected,"Blackjack net including doubles, naturals, pushes")
	b.balance=0
	b.start_hand()
	b.spin()
	check(!b.active() and b.balance==0,"Empty balance blocked")
	for n in range(37):
		check(Bank.ORDER.has(n),"Wheel order")
		for j in 13:
			var payout=Bank.payout(j,n,0)
			if !n: check(payout==(36 if j==9 else 0),"0 only wins on 0")
			elif j<6: check(payout+Bank.payout(j^1,n,0)==2,"Opposite bets")
			elif j<=8: check(payout==(3 if 12*(j-6)<n and n<=12*(j-5) else 0),"Dozens")
			elif j==9: check(payout==0,"Straight")
			else: check(payout==(3 if (3-n%3)%3==j-10 else 0),"Roulette rows")
	more_rules()
	game=load("res://casino.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	resort_checks()
	game.enter_zone("casino")
	check(game.bank.balance==20000,"Initial bank")
	var original=game.walk
	walk(KEY_W,182)
	walk(KEY_A,83)
	walk(KEY_W,27)
	print("Walked from ",original," to ",game.walk," interaction ",game.focus)
	check(game.focus=="blackjack","WASD to blackjack")
	walk(KEY_W,40)
	check(game.walk.z>=game.BJ.z+1.08,"Table blocks movement")
	tap(KEY_E)
	advance(45)
	check(game.seat=="blackjack","Enter blackjack")
	tap(KEY_T)
	advance(24)
	check(game.watch_up and game.relaxed.visible and !game.tap_palm.visible,"Check watch while seated")
	look(270,-130)
	advance(3)
	check(game.cam.rotation.y<-.5 and game.cam.rotation.x>0,"Look around while checking the watch seated")
	click_handle(Vector2(720,405),true)
	advance(23)
	check(game.tap_palm.visible and !game.tap_hand.visible,"Return to tap pose")
	check(game.cam.rotation.is_equal_approx(game.aim_rot),"Resume table framing")
	game.bank.rng.seed=46
	tap(KEY_SPACE)
	check(game.bank.state=="play","Space deals")
	tap(KEY_C)
	advance(112)
	check(game.lit and game.smoke.size()>0,"Light")
	tap(KEY_C)
	advance(10)
	check(game.drag_t>0 and !game.lighting,"Take a drag")
	var hand_count=game.bank.player.size()
	tap(KEY_H)
	tap(KEY_H)
	advance(20)
	check(game.tap_count==1 and game.tap_hand.visible and game.lit,"First tap with cigarette")
	advance(16)
	check(game.tap_count==2 and game.bank.player.size()==hand_count,"Second tap precedes deal")
	advance(29)
	check(game.bank.player.size()==hand_count+1 and !game.tap_hand.visible,"Hit draws exactly one card")
	tap(KEY_X)
	check(!game.lit and !game.cigarette.visible,"Put out")
	tap(KEY_E)
	advance(45)
	check(game.seat=="floor" and !game.bank.active(),"E settles and leaves")
	walk(KEY_S,32)
	walk(KEY_D,83)
	key(KEY_SHIFT,true)
	walk(KEY_W,80)
	key(KEY_SHIFT,false)
	print("Aisle to ATM ",game.walk," interaction ",game.focus)
	check(game.focus=="atm","Walk up center aisle")
	tap(KEY_E)
	advance(45)
	var money=game.bank.balance
	for j in 20: tap(KEY_3)
	check(game.bank.balance==money+200000,"Repeat withdrawals")
	for i in 4:
		var previous=game.bank.balance
		tap(KEY_1+i)
		check(game.bank.balance==previous+[500,2000,10000,100000][i],"ATM shortcut "+str(i+1))
	await process_frame
	await process_frame
	var before_click=game.bank.balance
	click_handle(Vector2(994,701),true)
	check(game.bank.balance==before_click+100000,"Click the $100,000 ATM button")
	click_handle(Vector2(132,188),true)
	check(!game.atm_sound_on and game.music_on and game.draw_sound_on,"Mute just the ATM")
	tap(KEY_4)
	check(game.bank.balance==before_click+200000,"Withdraw $100,000 while muted")
	click_handle(Vector2(132,188),true)
	check(game.atm_sound_on,"Restore ATM sound")
	tap(KEY_E)
	advance(45)
	walk(KEY_S,125)
	walk(KEY_D,83)
	check(game.focus=="roulette","Walk to roulette")
	tap(KEY_E)
	advance(45)
	check(game.seat=="roulette","Enter roulette")
	for n in 37:
		var p=game.ROU+Vector3(.604,1.03,0)
		var px=65 if !n else 157+int((n-1)/3)*99
		var py=196 if !n else 84+((3-n%3)%3)*112
		p.x+=(px/1400.0-.5)*1.594
		p.z+=(py/620.0-.5)*1.012
		game.felt_click(game.cam.unproject_position(p))
		check(game.bank.number==n and game.bank.pick==9,"Pick any number from felt")
		var balance=game.bank.balance
		tap(KEY_SPACE)
		check(game.bank.state=="spin","Start spin")
		game.bank.result=n
		game.ball_finish=game.ball_start+TAU*5+fposmod(TAU*Bank.ORDER.find(n)/37-game.spin_origin-game.ball_start,TAU)
		game.animate_wheel(4.25)
		var v=game.marble_ball.position
		var landed=posmod(roundi(atan2(v.x,-v.z)*37/TAU),37)
		check(Bank.ORDER[landed]==n,"Physical ball matches pocket")
		check(game.bank.balance==balance+35*game.bank.wager,"Payout matches clicked pocket")
	check_multi()
	tap(KEY_E)
	advance(43)
	check_baccarat()
	check_slots()
	var before=game.walk
	tap(KEY_ESCAPE)
	walk(KEY_D,50)
	check(game.walk==before and game.paused,"Esc pauses")
	tap(KEY_ESCAPE)
	game.yaw=0
	game.pitch=-.082
	var m=InputEventMouseMotion.new()
	m.relative=Vector2(350,-653)
	m.screen_relative=m.relative
	Input.parse_input_event(m)
	Input.flush_buffered_events()
	print("Look: ",game.yaw,", ",game.pitch,", paused ",game.paused,", changing ",game.transitioning,", at ",game.seat)
	check(game.yaw<-.7 and game.pitch>1,"Mouse look")
	print("Gameplay checks: ",count," | failed groups: ",failed)
	game.music.stop()
	for s in game.sound_players: s.stop()
	await create_timer(.18).timeout
	quit(0 if failed.is_empty() else 1)

func more_rules():
	var b=Bank.new()
	for i in 1000:
		var row=[Bank.STRIP[i/100],Bank.STRIP[(i/10)%10],Bank.STRIP[i%10]]
		var rate=0
		if row[0]==row[1] and row[1]==row[2]: rate=[50,8,12,16,16,25][row[0]]
		elif row.count(3)==2: rate=3
		elif row[0]==3: rate=1
		check(Bank.reel_rate(row)==rate,"Slot combinations")
	b.balance=499
	check(b.add_chip(0,0) and !b.add_chip(3,0) and b.on_felt()==250,"Block roulette overdraw")
	b.reset()
	for n in 37:
		b.balance=20000
		b.add_chip(0,-1)
		b.add_chip(3,-1)
		b.stake_idx=1
		b.add_chip(9,7)
		b.stake_idx=2
		b.spin()
		var gross=(500 if n in Bank.REDS else 0)+(500 if n%2 else 0)+(3600 if n==7 else 0)
		check(b.balance==19400 and b.wager==600,"Bet individual chip sizes")
		check(!b.add_chip(9,n),"Spinning locks bets")
		b.result=n
		b.land()
		b.land()
		check(b.balance==19400+gross,"Sum every winning bet once")
		b.reset()
	var third_sets=["0123456789","0123456789","0123456789","012345679","234567","4567","67",""]
	for v in 8:
		for k in 10: check(Bank.banker_draws(v,k)==third_sets[v].contains(str(k)),"Banker rules")
		check(Bank.banker_draws(v,-1)==(v<6),"Banker on player stand")
	b.rng.seed=104
	var distributions=[0,0,0]
	for i in 1400:
		b.balance=20000
		b.baccarat_side=i%3
		b.start_baccarat()
		var p=(Bank.pip(b.deck[0])+Bank.pip(b.deck[2]))%10
		var d=(Bank.pip(b.deck[1])+Bank.pip(b.deck[3]))%10
		var size=4
		if max(p,d)<8:
			var draw=p<6
			var third=Bank.pip(b.deck[4])
			if draw:
				size+=1
				p=(p+third)%10
			if (third_sets[d].contains(str(third)) if draw else d<=5):
				d=(d+Bank.pip(b.deck[size]))%10
				size+=1
		check(b.deal_order.size()==size,"Four to six card deals")
		distributions[size-4]+=1
		b.settle_baccarat()
		var side=2 if p==d else (0 if p>d else 1)
		var net=[250,237.5,2000][side] if b.baccarat_side==side else (0 if side==2 else -250)
		check(b.balance==20000+net and Bank.points(b.dealer)==d and Bank.points(b.player)==p,"Baccarat settlements")
	check(!distributions.has(0),"Every deal length")
	b.balance=15
	b.start_baccarat()
	b.pull()
	check(!b.active() and b.balance==15,"Cannot overdraw at slots or baccarat")

func check_multi():
	game.action("pick0")
	game.action("pick3")
	check(game.bank.chips.size()==2 and game.bank.on_felt()==500,"Red plus odd")
	tap(KEY_BACKSPACE)
	check(game.bank.on_felt()==250,"Undo a single chip")
	tap(KEY_DELETE)
	check(game.bank.on_felt()==0,"Clear chips")
	var red=game.cam.unproject_position(game.ROU+game.chip_position(0,-1))
	var odd=game.cam.unproject_position(game.ROU+game.chip_position(3,-1))
	game.felt_click(red)
	game.felt_click(odd)
	game.felt_click(red,true)
	check(game.bank.chips==[[3,-1,250]],"Right-click returns an individual chip")
	game.felt_click(red)
	tap(KEY_SPACE)
	advance(269)
	check(game.bank.state=="settled","Multi-bet spin finishes")
	tap(KEY_R)
	check(game.bank.chips.size()==2 and game.bank.on_felt()==500,"Rebet entire spin")

func check_baccarat():
	# Walk south from roulette to Vivienne, turn and sit down.
	game.yaw=PI
	walk(KEY_W,86)
	check(game.focus=="baccarat","Approach baccarat on foot")
	tap(KEY_E)
	advance(45)
	check(game.seat=="baccarat","Enter baccarat")
	tap(KEY_2)
	tap(KEY_SPACE)
	advance(202)
	check(game.bank.state=="settled" and game.bank.baccarat_side==1 and game.bac_cards.size()>=4,"Play banker to completion")
	tap(KEY_3)
	tap(KEY_SPACE)
	advance(21)
	tap(KEY_E)
	advance(45)
	check(game.seat=="floor" and !game.bank.active() and game.bac_cards.size()==0,"Leave during baccarat")

func click_handle(point,down):
	var mouse=InputEventMouseButton.new()
	mouse.position=point
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.pressed=down
	game._input(mouse)

func check_slots():
	check(game.cabinets.size()==8,"All eight cabinets")
	for i in game.cabinets.size():
		var cabinet=game.cabinets[i]
		game.walk=cabinet.to_global(Vector3(0,1.755,2.6))
		game.yaw=cabinet.global_rotation.y
		walk(KEY_W,12)
		check(game.focus=="slots" and game.nearby_machine==i,"Select correct cabinet from either wall")
		tap(KEY_E)
		advance(43)
		check(game.seat=="slots" and game.current_machine==i,"Sit at selected machine")
		var m=game.machines[i]
		var point=game.cam.unproject_position(m.knob.global_position)
		var balance=game.bank.balance
		click_handle(point,true)
		if i%2==0:
			var motion=InputEventMouseMotion.new()
			motion.position=point+Vector2.DOWN*72
			game._input(motion)
		click_handle(point,false)
		tap(KEY_SPACE)
		advance(18)
		check(game.bank.state=="reels" and balance-game.bank.balance==game.bank.stake() and m.lever.rotation.x>1,"Click or drag one lever, no double charge")
		advance(84)
		check(game.stops==1,"Sequential reel stops")
		advance(35)
		check(game.stops==2,"Second reel")
		advance(41)
		check(game.stops==3 and game.bank.state=="settled","Final reel")
		var visible=[]
		for drum in m.drums:
			visible.append(Bank.STRIP[posmod(roundi(drum.rotation.x*10/TAU),10)])
		check(game.bank.balance==balance+(Bank.reel_rate(visible)-1)*game.bank.wager,"Paid symbols match physical reels")
		tap(KEY_SPACE)
		advance(24)
		tap(KEY_E)
		advance(45)
		check(game.seat=="floor" and !game.bank.active(),"Settle slot when leaving")

func approach(x,z):
	var delta=game.roots[game.zone].to_global(Vector3(x,game.walk.y,z))-game.walk
	game.yaw=atan2(-delta.x,-delta.z)
	walk(KEY_W,roundi(delta.length()*60/2.72))

func transport(destination,mouse=false):
	check(game.focus==destination,"Focus "+destination+" in "+game.zone)
	if game.focus!=destination:
		print("Near ",game.roots[game.zone].to_local(game.walk)," target ",game.focus)
	if mouse: click_handle(Vector2(720,405),true)
	else: tap(KEY_E)
	if game.seat=="lift":
		advance(32)
		tap(KEY_3 if destination=="suite" else KEY_1)
	advance(50)
	check(game.zone==destination and game.passage=="" and game.fade==0,"Enter "+destination)

func resort_checks():
	check(game.screen=="title" and game.fade>0 and game.zone=="limo","Limo fades in from black")
	advance(128)
	check(game.fade==0,"Title visible")
	game.party.relay.domain=""
	game.action("party")
	check(game.screen=="party","Party lobby")
	tap(KEY_ESCAPE)
	tap(KEY_UP)
	tap(KEY_ENTER)
	check(game.screen=="arrival" and game.bank.balance==20000,"Single player from the menu")
	advance(181)
	check(game.limo.door.rotation.y>1 and game.screen=="arrival","Exit the limo")
	advance(233)
	check(game.zone=="foyer" and game.screen=="play" and game.fade==0,"Walk through front doors")
	check_wrist()
	walk(KEY_W,190)
	check(game.roots.foyer.to_local(game.walk).z>=1.18,"Central statue blocks walking")
	approach(-3.2,1.5)
	approach(-3.25,-7.69)
	transport("casino")
	approach(-3.75,6.91)
	check(game.focus=="toss","Walk to coin")
	tap(KEY_E)
	advance(45)
	check(game.seat=="toss","Sit at coin")
	tap(KEY_R)
	check(!game.bank.active() and game.bank.balance==20000,"R requires a previous toss")
	for pick in [1,0]:
		var p=game.cam.unproject_position(game.oracle.root.to_global(Vector3(.8*(2*pick-1),1.074,0)))
		click_handle(p,true)
		check(game.bank.toss_side==pick,"Click a side on the Coin Toss felt")
		for landed in 2:
			tap(KEY_1+pick)
			var before=game.bank.balance
			tap(KEY_SPACE)
			tap(KEY_SPACE)
			tap(KEY_2-pick)
			advance(40)
			check(game.bank.state=="toss" and game.bank.balance==before-250 and game.bank.toss_side==pick,"Lock side and wager")
			game.bank.result=landed
			advance(68)
			check(game.bank.balance==before+(750 if pick==landed else -250),"Coin pays 3 to 1")
			check(game.oracle.coin.basis.y.y*(1-2*landed)>.99,"Landed coin matches result")
	var last_balance=game.bank.balance
	tap(KEY_2)
	tap(KEY_MINUS)
	tap(KEY_R)
	tap(KEY_R)
	check(game.bank.state=="toss" and game.bank.toss_side==0 and game.bank.wager==250 and game.bank.balance==last_balance-250,"R repeats last side and stake exactly once")
	advance(108)
	var restored=game.bank.balance
	game.bank.balance=100
	tap(KEY_R)
	check(!game.bank.active() and game.bank.balance==100,"R rejects unaffordable rebet")
	game.bank.balance=restored
	click_handle(game.cam.unproject_position(game.oracle.coin.global_position),true)
	check(game.bank.state=="toss","Click coin to flip")
	tap(KEY_E)
	advance(47)
	check(!game.bank.active() and game.seat=="floor","Leaving settles a flip")
	approach(0,8.9)
	transport("foyer")
	approach(3.25,-6.5)
	approach(3.25,-7.69)
	transport("coin")
	approach(4.15,5.14)
	approach(4.15,6.52)
	check(game.focus=="atm","Walk to Lounge ATM")
	click_handle(Vector2(720,405),true)
	advance(40)
	var coin_balance=game.bank.balance
	tap(KEY_4)
	check(game.seat=="atm" and game.cam.position.distance_to(game.atms.coin.global_position)<2.7 and game.bank.balance==coin_balance+100000,"Lounge ATM camera and withdrawal")
	tap(KEY_E)
	advance(46)
	game.yaw=PI
	walk(KEY_W,35)
	check(game.walk.z<6.9,"Lounge ATM blocks walking")
	approach(0,6.19)
	approach(0,7.33)
	transport("foyer")
	approach(2.45,-3.83)
	approach(-6.08,-3.83)
	approach(-7.35,-6.43)
	transport("bar")
	walk(KEY_W,56)
	check(game.focus=="holdem","Walk to the poker table")
	tap(KEY_E)
	advance(45)
	check(game.seat=="holdem" and game.poker.sounds.size()>=97,"Sit and load Isla’s lines")
	var h=game.poker.hand
	h.rng.seed=21
	var before_poker=game.bank.balance
	tap(KEY_SPACE)
	for j in 150:
		advance(20)
		if h.turn():
			if h.can_raise() and h.street==0: tap(KEY_B)
			else: tap(KEY_SPACE)
		if h.state=="settled": break
	check(h.board.size()==5 and h.state=="settled" and h.winners and game.bank.balance==before_poker+game.bank.profit,"Hold’em showdown and bankroll")
	tap(KEY_SPACE)
	for j in 160:
		advance(10)
		if h.turn(): break
	tap(KEY_F)
	check(h.folded[0],"Fold from keyboard")
	tap(KEY_E)
	advance(48)
	check(game.seat=="floor" and !game.bank.active() and !game.poker.queue,"Leave poker safely")
	approach(2.82,8.13)
	game.yaw=PI
	advance(2)
	check(game.focus=="atm","Reach poker ATM")
	tap(KEY_E)
	advance(43)
	check(game.seat=="atm" and game.cam.position.distance_to(game.atms.bar.global_position)<2.7,"Face poker ATM")
	var cash=game.bank.balance
	tap(KEY_4)
	check(game.bank.balance==cash+100000,"Withdraw at poker ATM")
	tap(KEY_E)
	advance(48)
	approach(3.26,7.31)
	approach(3.26,-.85)
	approach(0,-.85)
	game.yaw=0
	advance(2)
	check(game.focus=="order","Approach bartender")
	tap(KEY_E)
	advance(45)
	check(game.seat=="order","Order at the bar")
	var balance=game.bank.balance
	for i in 4:
		tap(KEY_1+i)
		advance(102)
		check(game.service.index==i and game.service.filled>0 and game.service.filled<1,"Pour "+str(i))
		advance(32)
		check(game.service.stage=="served" and game.service.glass.visible,"Serve "+str(i))
		if i==3: break
		tap(KEY_SPACE)
		tap(KEY_G)
		advance(119)
		check(game.service.stage=="held" and game.service.filled==.75 and game.service.remaining==3,"Partial sip "+str(i))
		if i==0:
			for n in 3:
				tap(KEY_G)
				advance(98)
			check(game.service.stage=="idle" and game.service.filled==0 and !game.service.holder.visible,"Finish four sips")
	check(balance==game.bank.balance,"Complimentary service")
	tap(KEY_E)
	advance(49)
	check(game.service.carrying() and game.service.holder.get_parent()==game.cam and game.service.remaining==4,"Take martini from bar")
	approach(3.28,-.85)
	approach(3.28,8.31)
	approach(0,9.42)
	game.yaw=PI
	advance(3)
	transport("foyer")
	var first_pos=game.walk
	tap(KEY_G)
	walk(KEY_W,32)
	check(game.walk.distance_to(first_pos)>1 and game.service.stage=="sip","Walk and sip after changing rooms")
	advance(80)
	tap(KEY_T)
	advance(34)
	check(!game.service.holder.visible and game.watch_up,"Lower drink to check watch")
	tap(KEY_T)
	advance(36)
	tap(KEY_C)
	advance(26)
	check(!game.service.holder.visible and game.cigarette.visible,"Lower drink for cigarette")
	advance(110)
	tap(KEY_X)
	check(game.service.holder.visible and game.service.remaining==3,"Return drink to hand")
	game.walk=first_pos
	approach(-5.87,-3.79)
	approach(6.01,-3.79)
	approach(7.33,-6.51)
	transport("suite",true)
	approach(0,-6.41)
	check(game.roots.suite.to_local(game.walk).z<-6.1,"Walk out onto patio")
	walk(KEY_W,29)
	check(game.roots.suite.to_local(game.walk).z>=-6.44,"Patio railing")
	approach(0,4.69)
	approach(-3.75,3.64)
	check(game.focus=="save","Phone reachable")
	game.save_path="res://dev/session-%d.json"%OS.get_process_id()
	game.bank.balance=18572.5
	game.bank.stake_idx=4
	click_handle(Vector2(720,405),true)
	check(FileAccess.file_exists(game.save_path),"Save at the phone")
	approach(0,5.84)
	game.yaw=PI
	advance(2)
	transport("foyer")
	game.front_door()
	check(!game.service.carrying(),"No drink in menu")
	game.action("continue")
	check(game.service.carrying() and game.service.index==3 and game.service.remaining==3,"Continue with partially finished martini")
	check(game.zone=="suite" and game.bank.balance==18572.5 and game.bank.stake_idx==4,"Continue restores balance and wager in suite")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.front_door()
	tap(KEY_3)
	tap(KEY_SPACE)
	advance(48)
	check(game.bank.balance==10000 and game.bank.limited and game.zone=="foyer","Survive and skip arrival")
	game.enter_zone("suite")
	game.save_game()
	game.front_door()
	game.action("continue")
	check(game.zone=="suite" and game.bank.balance==10000 and game.bank.limited,"Continue preserves Survive restrictions")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.front_door()
	game.start_mode("survive")
	tap(KEY_SPACE)
	advance(48)
	approach(-3.15,1.75)
	approach(-3.25,-7.77)
	transport("casino")
	walk(KEY_W,340)
	check(game.focus=="atm","Approach ATM on Survive")
	tap(KEY_E)
	game.bank.withdraw(10000)
	game.bank.withdraw(100000)
	tap(KEY_4)
	check(game.seat=="floor" and game.bank.balance==10000,"Survive disables ATM")
	game.enter_zone("coin")
	approach(4.15,5.14)
	approach(4.15,6.52)
	tap(KEY_E)
	tap(KEY_4)
	check(game.focus=="atm" and game.seat=="floor" and game.bank.balance==10000,"Survive blocks Lounge ATM")
	game.enter_zone("casino")
	game.choose_view("toss")
	advance(43)
	game.bank.stake_idx=7
	tap(KEY_SPACE)
	advance(15)
	check(game.bank.balance==0 and game.screen=="play","All in is still live")
	game.bank.result=0
	advance(99)
	check(game.screen=="finish" and game.bank.balance==40000,"Survive victory")
	game.action("again")
	tap(KEY_SPACE)
	advance(51)
	game.enter_zone("casino")
	game.choose_view("toss")
	advance(43)
	game.bank.stake_idx=7
	tap(KEY_SPACE)
	game.bank.result=1
	advance(110)
	check(game.screen=="finish" and game.bank.balance==0,"Survive bust")
	tap(KEY_ENTER)
	check(game.screen=="title","Go home")
	game.start_mode("gambit")
	tap(KEY_SPACE)
	advance(46)

func check_wrist():
	tap(KEY_T)
	advance(27)
	check(game.watch_up and game.tap_hand.get_parent()==game.cam and game.wrist_phase==1 and game.relaxed.visible,"T raises wrist")
	var start=game.walk
	var start_pitch=game.pitch
	look(240,-90)
	walk(KEY_W,12)
	check(game.walk.distance_to(start)>.4 and game.cam.rotation.y<-.5 and game.cam.rotation.x>start_pitch+.15,"Walk and look around while reading watch")
	look(-240,90)
	game.walk=start
	game.watch.set_dial({"hour":0,"minute":3,"second":4,"day":1})
	check(game.watch.readout=="12:03:04 AM" and game.watch.date.text=="01","Midnight")
	game.watch.set_dial({"hour":14,"minute":30,"second":0,"day":29})
	check(game.watch.readout=="2:30:00 PM" and is_equal_approx(game.watch.minute.rotation.z,-PI) and is_equal_approx(game.watch.hour.rotation.z,-5*PI/12),"Analog watch positions")
	game.watch.sync_clock()
	check(game.watch.clock_parts.hour==Time.get_datetime_dict_from_system(false).hour,"Local OS time")
	tap(KEY_T)
	advance(31)
	check(!game.watch_up and !game.tap_hand.visible and game.tap_hand.get_parent()==game.b_table,"Lower wrist")
	tap(KEY_V)
	tap(KEY_N)
	check(!game.chatter_on and !game.draw_sound_on and game.music_on,"Independent sound toggles")
	tap(KEY_V)
	tap(KEY_N)
	tap(KEY_C)
	advance(105)
	check(game.lit and game.drags_used==0,"Lighting doesn't spend a drag")
	var length=game.paper.scale.y
	for n in 5:
		tap(KEY_C)
		advance(110)
		check(game.paper.scale.y<length and game.drags_used==n+1,"Paper shortens after each drag")
		length=game.paper.scale.y
	tap(KEY_C)
	check(game.drags_used==5 and game.drag_t==0 and is_equal_approx(length,game.STUB_LENGTH),"Sixth drag blocked")
	tap(KEY_X)
	check(!game.lit and game.drags_used==0 and is_equal_approx(game.paper.scale.y,game.PAPER_LENGTH),"Reset at extinguish")
