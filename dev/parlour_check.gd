extends SceneTree
const Rules=preload("res://scripts/parlour_rules.gd")
func perft(r,n):
	var options=r.legal()
	if n==1: return options.size()
	var total=0
	for m in options:
		var c=Rules.new()
		c.cells=r.cells.duplicate()
		c.side=r.side
		c.rights=r.rights
		c.ep=r.ep
		c.push(m)
		total+=perft(c,n-1)
	return total
func _initialize():
	var r=Rules.new()
	assert(perft(r,3)==8902)
	assert(r.play([53,45,0]) and r.play([12,28,0]) and r.play([54,38,0]))
	assert(r.npc()==[3,39,0])
	assert(r.play([3,39,0]) and r.result=="Black checkmates")
	r=Rules.new()
	for m in [[52,36,0],[8,16,0],[36,28,0],[11,27,0],[28,19,0]]:
		assert(r.play(m))
	assert(!r.cells[27])
	r=Rules.new()
	for m in [[52,36,0],[8,16,0],[62,45,0],[16,24,0],[61,52,0],[9,17,0],[60,62,0]]:
		assert(r.play(m))
	assert(r.cells[61]==4 and r.cells[62]==6 and r.rights==12)
	r=Rules.new()
	r.cells.fill(0)
	r.cells[60]=6
	r.cells[4]=-6
	r.cells[8]=1
	assert(r.play([8,0,2]) and r.cells[0]==2 and r.result)
	print("Chess perft depth 3, mate, en passant, castling and promotion passed")
	r=Rules.new(true)
	assert(r.legal().size()==7 and r.npc() in r.legal())
	r.cells.fill(0)
	r.cells[40]=1
	r.cells[33]=-1
	r.cells[19]=-1
	r.cells[42]=1
	assert(r.play([40,26,0]) and r.side==1 and r.chain==26)
	assert(!r.play([42,35,0]) and r.play([26,12,0]) and r.result=="Red wins")
	r=Rules.new(true)
	r.cells.fill(0)
	r.cells[10]=1
	r.cells[1]=-1
	assert(r.play([10,3,0]) and r.cells[3]==2)
	print("Checkers NPC, mandatory chain and crowning passed")
	quit()
