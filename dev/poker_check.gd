extends SceneTree
const H=preload("res://scripts/holdem.gd")
const Bank=preload("res://scripts/bank.gd")

func _initialize():
	run.call_deferred()

func run():
	var cases=[
		[0,14,29,45,7,22,37],
		[0,13,29,45,7,22,37],
		[0,13,29,42,7,22,37],
		[0,13,26,45,7,22,37],
		[0,14,28,42,4,22,37],
		[0,1,2,3,6,22,37],
		[0,13,26,45,6,19,37],
		[0,13,26,39,6,19,37],
		[0,1,2,3,4,22,37],
		[0,12,11,10,9,22,37]]
	for j in cases.size():
		assert(H.category(H.best(cases[j]))==j)
	assert(H.best(cases[4])==H.score(4,[5]))
	assert(H.best(cases[6])==H.score(6,[14,7]))
	assert(H.best(cases[7])==H.score(7,[14,12]))
	var h=H.new()
	var bank=Bank.new()
	h.rng.seed=221
	var split=0
	var all_in=0
	for n in 1600:
		var initial=[250,333,500,2000,10000,20000][n%6]
		bank.balance=initial
		h.start(bank)
		assert(h.state=="small" and h.cards.size()==8)
		var seen=h.deck.duplicate()
		for pair in h.cards: seen+=pair
		seen.sort()
		assert(seen==range(52))
		for j in 300:
			if h.state=="settled": break
			if n%13==0 and j==5: h.finish()
			elif h.turn():
				h.move_player("raise" if h.can_raise() and n%3==1 else ("fold" if n%11==3 else "call"))
			else: h.step()
			if "raise" in h.cue or "bet" in h.cue:
				assert(h.cue[2]=="usd"+str(h.price))
				assert(h.line.contains(Bank.money(h.price)))
			assert(bank.balance>=0)
			assert(h.paid.max()<=h.cap and h.paid.min()>=0)
			assert(bank.wager==h.paid[0])
		assert(h.state=="settled" and !h.winners.is_empty() and !bank.active())
		assert(h.pot==h.paid.reduce(func(a,b):return a+b))
		assert(bank.balance==initial+bank.profit)
		if h.winners.size()>1: split+=1
		if h.paid[0]==h.cap: all_in+=1
		for i in 8:
			if h.folded[i]: assert(!h.winners.has(i))
			elif h.ranks[i]>=0: assert(h.paid[i]==h.paid.max())
	assert(all_in>100 and split>0)
	print("Verified 1,600 hands including ",split," split pots and ",all_in," all-ins.")
	var game=load("res://casino.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.enter_zone("bar")
	game.choose_view("holdem")
	var p=game.poker
	assert(p.expand(["raise","usd333","allin"])==["raise","n3","hundred","and","n30","n3","dollars","allin"])
	assert(p.expand(["bet","usd1"])==["bet","n1","dollar"])
	for value in 80000:
		for word in p.expand(["usd"+str(value+1)]): assert(p.sounds.has(word) and p.sounds[word].get_length()>0)
	print("Verified every dollar amount from $1 through $80,000.")
	game.playing_test=false
	p.tick(game,.02)
	assert(p.voice.playing)
	game.pause_game(true)
	assert(p.voice.stream_paused)
	game.pause_game(false)
	assert(!p.voice.stream_paused)
	game.action("deal")
	for i in 320:
		p.tick(game,.05)
		if p.hand.state=="play" and !p.queue and !p.voice.playing: break
		await create_timer(.05).timeout
	assert(p.hand.state=="play" and p.hand.history.size()==3)
	assert(!p.voice.playing and !p.queue)
	game.action("isla")
	assert(p.muted)
	game.leave()
	game.playing_test=true
	await create_timer(.4).timeout
	print("Voice playback, pause, both spoken blinds, mute and leave passed.")
	quit()
