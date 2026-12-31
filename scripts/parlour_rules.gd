extends RefCounted
# Squares run a8 to h1. Positive men play up the board. The third move
# field is the promotion choice. A checker jump is one move in a chain.
const PAWN=1
const KNIGHT=2
const BISHOP=3
const ROOK=4
const QUEEN=5
const KING=6
const DIR=[-9,-7,7,9,-8,8,-1,1]
const JUMPS=[-17,-15,-10,-6,6,10,15,17]
const START=[4,2,3,5,6,3,2,4]
const WORTH=[0,100,320,335,510,915,0]
var draughts=false
var cells=[]
var side=1
var rights=15
var ep=-1
var chain=-1
var quiet=0
var ply=0
var result=""
var history={}
var last=[]
var log=[]

func _init(checkers=false):
	draughts=checkers
	cells.resize(64)
	for i in 64:
		var y=i/8
		var x=i%8
		cells[i]=0
		if draughts:
			if (x+y)%2: cells[i]=-1 if y<3 else (1 if y>4 else 0)
		elif y==0 or y==7: cells[i]=START[x]*(-1 if !y else 1)
		elif y==1 or y==6: cells[i]=-1 if y==1 else 1
	history[key()]=1

func key():
	return str([cells,side,rights,ep,chain])

func square(i):
	return "abcdefgh"[i%8]+str(8-i/8)

func inside(a,b,reach=1):
	return b>=0 and b<64 and absi(a%8-b%8)<=reach

func attacked(i,by):
	for d in JUMPS:
		if inside(i,i+d,2) and cells[i+d]==KNIGHT*by: return true
	for d in DIR:
		var j=i+d
		var diagonal=absi(d) in [7,9]
		while inside(j-d,j):
			var p=cells[j]*by
			if p:
				if p==QUEEN or p==(BISHOP if diagonal else ROOK): return true
				if j==i+d and (p==KING or (diagonal and p==PAWN and d*by>0)): return true
				break
			j+=d
	return false

func checked(who):
	return attacked(cells.find(KING*who),-who)

func pawn(out,i,j):
	if j<8 or j>=56:
		for p in [QUEEN,ROOK,BISHOP,KNIGHT]: out.append([i,j,p])
	else: out.append([i,j,0])

func castles(out,i):
	var home=60 if side==1 else 4
	if i!=home or attacked(i,-side): return
	for sign_x in [-1,1]:
		var bit=(1 if sign_x==1 else 2)*(1 if side==1 else 4)
		if !(rights&bit): continue
		if cells[i+sign_x] or cells[i+sign_x*2]: continue
		if sign_x<0 and cells[i-3]: continue
		if cells[i+(3 if sign_x>0 else -4)]!=ROOK*side or attacked(i+sign_x,-side): continue
		out.append([i,i+sign_x*2,0])

func options(i,out):
	var p=cells[i]*side
	if p==PAWN:
		var j=i-side*8
		if !cells[j]:
			pawn(out,i,j)
			if i/8==(6 if side==1 else 1) and !cells[j-side*8]: out.append([i,j-side*8,0])
		for k in [j-1,j+1]:
			if inside(i,k) and (cells[k]*side<0 or k==ep): pawn(out,i,k)
		return
	if p==KING and rights: castles(out,i)
	for d in (JUMPS if p==KNIGHT else DIR):
		var diagonal=absi(d) in [7,9]
		if (p==BISHOP and !diagonal) or (p==ROOK and diagonal): continue
		var j=i+d
		while inside(j-d,j,2 if p==KNIGHT else 1):
			if cells[j]*side>=0 and cells[j]: break
			out.append([i,j,0])
			if cells[j] or p==KING or p==KNIGHT: break
			j+=d

func checker_moves():
	var takes=[]
	var steps=[]
	for i in 64:
		if cells[i]*side<=0 or (chain>=0 and i!=chain): continue
		for d in [-9,-7,7,9]:
			if cells[i]*side==1 and d*side>0: continue
			var j=i+d
			if !inside(i,j): continue
			if !cells[j] and chain<0: steps.append([i,j,0])
			if cells[j]*side<0 and inside(j,j+d) and !cells[j+d]: takes.append([i,j+d,0])
	return takes if takes else steps

func legal():
	if result: return []
	if draughts: return checker_moves()
	var moves=[]
	var raw=[]
	for i in 64:
		if cells[i]*side>0: options(i,raw)
	var king=cells.find(side*KING)
	for m in raw:
		var i=m[0]
		var j=m[1]
		var piece=cells[i]
		var victim=cells[j]
		var passing=j==ep and piece==side*PAWN
		cells[j]=piece
		cells[i]=0
		if passing: cells[j+8*side]=0
		if !attacked(j if i==king else king,-side): moves.append(m)
		cells[i]=piece
		cells[j]=victim
		if passing: cells[j+8*side]=-side*PAWN
	return moves

func push(m):
	var i=m[0]
	var j=m[1]
	var p=cells[i]*side
	var take=cells[j]!=0
	var old_ep=ep
	ep=-1
	chain=-1
	cells[j]=cells[i]
	cells[i]=0
	quiet+=1
	ply+=1
	if draughts:
		take=absi(i-j)>9
		if take: cells[(i+j)/2]=0
		if take or p==1: quiet=0
		if p==1 and (j<8 or j>=56): cells[j]=side*2
		elif take:
			chain=j
			if checker_moves(): return
			chain=-1
	else:
		if take or p==PAWN: quiet=0
		if p==PAWN:
			if j==old_ep: cells[j+side*8]=0
			if absi(i-j)==16: ep=(i+j)/2
			if m[2]: cells[j]=side*m[2]
		if p==KING:
			rights&=12 if side==1 else 3
			if absi(i-j)==2:
				var corner=i+(3 if j>i else -4)
				cells[(i+j)/2]=cells[corner]
				cells[corner]=0
		for corner in [63,56,7,0]:
			if i==corner or j==corner: rights&=~(1<<[63,56,7,0].find(corner))
	side=-side

func colour(who):
	return ("Red" if draughts else "Ivory") if who==1 else "Black"

func sparse():
	var bishops=[]
	var knights=0
	for i in 64:
		match absi(cells[i]):
			1,4,5: return false
			2: knights+=1
			3: bishops.append((i/8+i%8)%2)
	return knights+bishops.size()<=1 or (knights==0 and bishops.min()==bishops.max())

func play(m):
	if !(m is Array) or m not in legal(): return false
	var who=side
	var taking=absi(m[0]-m[1])>9 if draughts else (cells[m[1]] or (m[1]==ep and absi(cells[m[0]])==1))
	var line=square(m[0])+(" × " if taking else " – ")+square(m[1])
	if m[2]: line+="="+"  NBRQ"[m[2]]
	last=m.duplicate()
	push(m)
	var pos=key()
	history[pos]=history.get(pos,0)+1
	var check=!draughts and checked(side)
	if legal().is_empty():
		result=colour(who)+" wins" if draughts else (colour(who)+" checkmates" if check else "Stalemate")
	elif !draughts and sparse(): result="Draw · insufficient material"
	elif history[pos]>=3: result="Draw · repetition"
	elif quiet>=(80 if draughts else 100): result="Draw · no progress"
	log.append([who,line+("+" if check else "")])
	if log.size()>8: log.pop_front()
	return true

# Search with compact reversible snapshots. A multi-jump keeps the same player.
func evaluate():
	var score=0
	for i in 64:
		var p=cells[i]
		if !p: continue
		var progress=(7-i/8) if p>0 else i/8
		var centre=14-absi(7-(i%8)*2)-absi(7-(i/8)*2)
		var price=100 if draughts else WORTH[absi(p)]
		if draughts and absi(p)==2: price=180
		if absi(p)==1: price+=progress*5
		score+=signi(p)*(price+(centre*2 if absi(p)!=KING else -centre))
	return side*score

func search(depth,alpha,beta,choice):
	if depth<=0 and chain<0: return evaluate()
	var moves=legal()
	if !moves: return -100000-depth if draughts or checked(side) else 0
	var best=-1000000
	var save=[cells,side,rights,ep,chain,quiet,ply]
	for m in moves:
		cells=cells.duplicate()
		push(m)
		var value=search(depth-1,alpha,beta,null) if side==save[1] else -search(depth-1,-beta,-alpha,null)
		cells=save[0]
		side=save[1]
		rights=save[2]
		ep=save[3]
		chain=save[4]
		quiet=save[5]
		ply=save[6]
		if value>best:
			best=value
			if choice!=null:
				choice.clear()
				choice.append_array(m)
		alpha=maxi(alpha,best)
		if alpha>=beta: break
	return best

func npc():
	var choice=[]
	search(4 if draughts else 2,-1000000,1000000,choice)
	return choice
