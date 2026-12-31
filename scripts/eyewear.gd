extends "res://scripts/garment_mesh.gd"
## Patterns use the portrait's millimetres, with +Z toward the nose.
const Look=preload("res://scripts/appearance.gd")
const Glass=preload("res://scripts/sunglass.gdshader")
const PILOT=[[10,1716],[16,1723],[33,1726],[53,1725],[64,1720],[68,1709],[67,1696],[61,1686],[51,1682],[39,1683],[24,1690],[14,1701]]
const CLASSIC=[[10,1717],[14,1722],[33,1725],[59,1724],[68,1721],[69,1713],[66,1696],[62,1689],[53,1686],[32,1686],[21,1689],[15,1697]]
var wire:bool
var frame:StandardMaterial3D
var trim:StandardMaterial3D
var tips:StandardMaterial3D

func lens_point(p):
	var z=115.-.0046*p.x*p.x-.005*pow(p.y-1712.,2)+.066*(p.y-1712.)
	return Vector3(p.x,p.y,z)

# Sweep elliptical sections along the rims, bridges and hinged temples.
func tube(mat,path,r,depth,axis,closed=false):
	var rows=[]
	var n=path.size()
	for i in n:
		var t=(path[(i+1)%n if closed else mini(n-1,i+1)]-path[posmod(i-1,n) if closed else maxi(0,i-1)]).normalized()
		var u=axis.slide(t).normalized()
		var v=t.cross(u)
		var radius=r if closed or wire else r*(1.-.3*smoothstep(25.,80.,90.-path[i].z))
		var row=[]
		for j in 10:
			var a=TAU*j/10.
			row.append((path[i]+u*depth*cos(a)+v*radius*sin(a))*.001)
		rows.append(row)
	if closed: rows.append(rows[0])
	panel(mat,rows,true)

func front(side,lens):
	var anchors=[]
	for p in (PILOT if wire else CLASSIC): anchors.append(Vector2(side*p[0],p[1]))
	var outline=[]
	var n=anchors.size()
	for i in n:
		for j in 5:
			outline.append(anchors[i].cubic_interpolate(anchors[(i+1)%n],anchors[posmod(i-1,n)],anchors[(i+2)%n],j/5.))
	var rings=[]
	var rim=[]
	for f in [.0001,.25,.5,.75,1.]:
		var row=[]
		for p in outline:
			var v=lens_point(Vector2(side*39.,1706).lerp(p,f))
			row.append(v*.001)
			if f==1.: rim.append(v)
		rings.append(row)
	panel(lens,rings,true,side<0)
	tube(frame,rim,1.22 if wire else 3.,1.35 if wire else 2.6,Vector3.BACK,true)
	if wire:
		roundel(frame,Vector3(side*.0108,1.705,.109),Vector3(.002,.0046,.0036))
		tube(frame,[Vector3(side*11,1710,114),Vector3(side*11,1707,110)],1.,1.,Vector3.RIGHT)
	else:
		# Thick polished top edge and two small metal pins.
		var brow=[]
		for p in outline.slice(0,21): brow.append(lens_point(p)+Vector3.UP*1.3)
		tube(frame,brow,3.2,2.75,Vector3.BACK)
		for x in [63.,66.]:
			roundel(trim,(lens_point(Vector2(side*x,1722))+Vector3.BACK*2.8)*.001,Vector3.ONE*.0011,10)

func temple(s):
	var start=lens_point(Vector2(66*s,1716 if wire else 1719))
	var hinge=Vector3(73*s,start.y,92)
	var end=Vector3(s*84,1714,-6)
	tube(frame,[start,Vector3(70*s,start.y,96),hinge,Vector3(78*s,1716,76),Vector3(82*s,1715,52),
		Vector3(84*s,1714,30),Vector3(84*s,1714,10),end],1.52 if wire else 4.,1.55 if wire else 2.6,Vector3.RIGHT)
	roundel(trim,hinge*.001,Vector3(.0024,.0029,.0033))
	tube(tips,[Vector3(84*s,1714,23),Vector3(84*s,1714,3),end,Vector3(s*84,1711,-14),Vector3(82*s,1695,-30)],2.65,2.,Vector3.RIGHT)
	roundel(tips,Vector3(.082*s,1.695,-.03),Vector3.ONE*.0021)

func create(id):
	wire=id<=4
	frame=cloth(Look.FRAMES[id],.23,.68 if wire else .08)
	trim=cloth("ffe4a2" if id in [1,2,3,6,7] else "ced7df",.19,.67)
	tips=cloth("342021" if id in [2,6] else "1c1820",.34)
	var lens=ShaderMaterial.new()
	lens.shader=Glass
	lens.set_shader_parameter("tint",Color(Look.LENSES[id]))
	lens.set_shader_parameter("density",[0.,.98,.76,.55,.89,.995,.85,.6][id])
	for side in [-1.,1.]:
		front(side,lens)
		temple(side)
	if wire:
		tube(frame,[Vector3(-24,1725,113),Vector3(-13,1726,115),Vector3(0,1726,116),Vector3(13,1726,115),Vector3(24,1725,113)],1.3,1.4,Vector3.UP)
		tube(frame,[Vector3(-10,1713,115),Vector3(-7,1716,116),Vector3(0,1718,117),Vector3(7,1716,116),Vector3(10,1713,115)],1.8,1.85,Vector3.UP)
	else:
		tube(frame,[Vector3(-15,1716,114),Vector3(-9,1718,115),Vector3(0,1719,116),Vector3(9,1718,115),Vector3(15,1716,114)],3.9,4.2,Vector3.UP)
	return finish()
