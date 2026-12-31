extends RefCounted
# Permanent catalogue IDs. First eight bracelets, then eight leather straps.
const FIRST=56
const SERIES=[
	["Escapade","Steel links","Lagoon skeleton",1800,"899faf","d7f5ff","36485a",false,"046269","f5b959"],
	["Gatsby","Champagne links","Deco skeleton",3900,"c38c45","ffe6a7","664227",false,"14332c","f8c764"],
	["Tempest","Titanium links","Storm skeleton",6200,"5e6879","d6e9fd","242935",false,"273857","71cfff"],
	["Rosetta","Rose gold links","Garnet skeleton",8800,"d88d71","ffd2ae","633138",false,"7b1937","ffc69b"],
	["Glacier","Platinum links","Ice skeleton",13500,"aabac9","f5ffff","556478",false,"195379","8feeff"],
	["Volcan","Black steel links","Ember skeleton",19750,"44434b","d8c8bd","191820",false,"502621","ff7944"],
	["Solstice","Gold bracelet","Solar skeleton",29500,"e7af48","ffefad","76501c",false,"152e55","f3bd4a"],
	["Majestic","Two-tone links","Imperial skeleton",52000,"d4a25a","fff2c1","afb8cb",false,"462858","deb0ff"],
	["Tempo","Tan leather","Bronze skeleton",2450,"bf7846","ffdf9f","b76633",false,"4a2a21","ffa154"],
	["Marais","Pine leather","Jade skeleton",4750,"c79751","ffdd93","123c32",false,"06503e","77edc6"],
	["Cobalt","Navy leather","Marine skeleton",7400,"aab4c4","ffffff","182c4b",false,"103e85","f9c26a"],
	["Belladonna","Plum leather","Violet skeleton",11900,"bb806a","ffd0ae","46233d",false,"492458","f89cb3"],
	["Cortina","Ivory leather","Alpine skeleton",16500,"9cabb7","ffffff","f8e8c9",false,"264744","c2faf3"],
	["Matador","Oxblood leather","Ruby skeleton",23800,"c59045","ffdf91","731524",false,"760f1d","ffb24e"],
	["Équinoxe","Espresso leather","Lunar skeleton",36500,"b3adab","fff1db","3c221d",false,"24213d","bbacff"],
	["Minuit","Onyx leather","Midnight skeleton",59500,"ddae57","fff0ae","15141b",false,"121624","ffce64"]
]

# Coordinates on the 1024-unit dial shared by the engraver and the live movement.
static func centres(n):
	var result=[]
	for p in [Vector2(-165,134),Vector2(55,191),Vector2(-217,-59)]:
		var v=p.rotated([0.,.35,.73,-.26][n%4])
		if (n/4)%2: v.y=-v.y
		result.append(v)
	return result
