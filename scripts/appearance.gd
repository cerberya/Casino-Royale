extends RefCounted
# Integer steps keep local profiles and party poses identical.
enum { TONE, WARMTH, EYES, LIGHT, SHIRT, JACKET, PANTS, HAT, TIE, HAIR, BEARD, HAIR_COLOR, SHADES, WORN }
const DEFAULT=[46,50,0,42,0,0,0,0,0,0,0,0,0,0]
const MAXIMUM=[100,100,6,100,7,7,7,7,7,7,7,7,7,1]
const CUTS=["Bald","Buzz cut","Side part","Quiff","Slick back","Curls","Afro","Curtains"]
const BEARDS=["Shaved","Stubble","Mustache","Goatee","Boxed","Full beard","Handlebar","Chin strap"]
const DYES=["43291c","1c1820","77472a","ad5130","b78751","e4c184","797579","d6cec2"]
const DYE_NAMES=["Espresso","Jet black","Chestnut","Auburn","Honey","Blond","Pewter","Silver"]
const GROOM=[HAIR,BEARD,HAIR_COLOR]
const SKIN=["ffe3d0","efbc98","c88058","905035","603421","351e1a"]
const IRIS=["86452c","ca822c","929345","508957","348b90","3c78b9","8594a1"]
const EYE_NAMES=["Brown","Amber","Hazel","Green","Teal","Blue","Grey"]
const SHIRTS=["ffffff","9ac7dc","80af9e","be7583","394360","d0dfee","83263c","27232b"]
const SHIRT_NAMES=["Ivory","Sky blue","Sage","Rose","Midnight","Bengal stripe","Burgundy","Black"]
const SUITS=["26243d","1d1a23","f3e7d1","233853","b18359","696777","70203c","134a40"]
const JACKET_NAMES=["No jacket","Black tuxedo","Ivory dinner jacket","Navy pinstripe","Camel blazer","Glen check","Bordeaux velvet","Pine double-breasted"]
const PANT_NAMES=["Midnight","Black satin stripe","Ivory","Navy pinstripe","Camel","Glen check","Bordeaux","Pine"]
const HATS=["000000","292531","ecd7a2","643927","181624","6b7564","f0c27b","9b623d"]
const HAT_NAMES=["No hat","Felt fedora","Panama","Bowler","Top hat","Tweed cap","Straw boater","Western"]
const TIES=["000000","181520","952338","0e584a","862035","24375e","c08b42","232030"]
const TIE_NAMES=["Open collar","Black bow tie","Ruby bow tie","Emerald bow tie","Claret silk tie","Navy club tie","Gold silk tie","Black tie"]
const SUN_NAMES=["None","Aviator · Onyx","Aviator · Cognac","Aviator · Yellow","Aviator · Smoke","Classic · Black","Classic · Walnut","Classic · Honey"]
const LENSES=["000000","151821","854421","ffc137","445467","0c0d15","69341c","e59a24"]
const FRAMES=["000000","efc57a","e6ae5e","fff0b4","b3c2cd","19171c","4c271e","20191c"]
const ROWS=[JACKET,SHIRT,PANTS,TIE,HAT,SHADES]
const TITLES=["Suit jacket","Shirt","Pants","Neckwear","Hat","Sunglasses"]
const ITEMS=[JACKET_NAMES,SHIRT_NAMES,PANT_NAMES,TIE_NAMES,HAT_NAMES,SUN_NAMES]
const PALETTES=[SUITS,SHIRTS,SUITS,TIES,HATS,LENSES]

static func checked(data):
	if !(data is Array): return DEFAULT.duplicate()
	if data.size() in [5,9,12]: data=data+DEFAULT.slice(data.size())
	if data.size()!=DEFAULT.size(): return DEFAULT.duplicate()
	var out=[]
	for i in data.size():
		var x=data[i]
		if typeof(x) not in [TYPE_INT,TYPE_FLOAT] or !is_finite(x) or x!=floor(x) or x<0 or x>MAXIMUM[i]:
			return DEFAULT.duplicate()
		out.append(int(x))
	if !out[SHADES]: out[WORN]=0
	return out

static func complexion(values):
	var f=values[TONE]*.05
	var n=mini(floori(f),SKIN.size()-2)
	var c=Color(SKIN[n]).lerp(Color(SKIN[n+1]),f-n)
	var warmth=(values[WARMTH]-50)*.02
	return Color(minf(1.,c.r*(1.+.055*warmth)),c.g*(1.+.071*warmth),c.b*(1.-.225*warmth))

static func eyes(values):
	var color=Color(IRIS[values[EYES]])
	var f=(values[LIGHT]-50)*.02
	return color.lightened(f*.43) if f>0 else color.darkened(-f*.65)

static func shirt(values):
	return Color(SHIRTS[values[SHIRT]])

static func sleeve(values):
	return Color(SUITS[values[JACKET]]) if values[JACKET] else Color("eee6dd")*shirt(values)
