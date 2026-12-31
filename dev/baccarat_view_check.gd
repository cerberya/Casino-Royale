extends SceneTree
var g
func _initialize():
	run.call_deferred()

func tap(slot,side):
	var spot=g.four.chip(slot,side)
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=true
	event.position=g.cam.unproject_position(g.bac_table.to_global(spot))
	g.hud.cursor=event.position
	g._input(event)

func run():
	g=load("res://casino.tscn").instantiate()
	root.add_child(g)
	g.playing_test=true
	g.start_mode("gambit")
	g.enter_zone("casino")
	g.fade=0.
	g.choose_view("baccarat")
	while g.transitioning: await process_frame
	g.bank.stake_idx=3
	for side in [2,0,1]:
		tap(1,side)
		assert(g.bank.baccarat_side==side)
		assert(g.bac_pot.position.is_equal_approx(g.four.chip(1,side)))
	tap(0,0)
	assert(g.bank.baccarat_side==1)
	var pictures=DisplayServer.get_name()!="headless"
	g.hud.cursor=Vector2(-1,-1)
	if pictures: await g.shot("baccarat_betting",.3)
	g.deal_baccarat([[0,1],[1,13],[0,26],[1,41],[0,16],[1,4]])
	tap(1,2)
	assert(g.bank.baccarat_side==1)
	g.hud.cursor=Vector2(-1,-1)
	while g.bank.active(): await process_frame
	assert(g.bac_cards.size()==6 and g.bank.profit==475)
	assert(g.Bank.points(g.four.dealt[0])==7 and g.Bank.points(g.four.dealt[1])==9)
	print("Baccarat wager spots, deal lock, third cards and banker commission passed")
	if pictures:
		await g.shot("baccarat_four",.35)
		await preload("res://scripts/concierge_tour.gd").new().baccarat_party(g)
	quit()
