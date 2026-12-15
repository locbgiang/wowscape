extends "res://art/craft.gd"

const Cast = preload("res://art/cast.gd")
const DARK := Color("472d2a")
const PINE := Color("945335")
const OAK := Color("bc8051")
const FLAX := Color("e1b976")
const IRON := Color("414355")
const CANVAS := Color("f8dfa4")
const CLAY := Color("c45731")
const SEA := Color("217e8b")
const SHRUB := Color("608a38")
var site: Node3D


func place(parent:Node3D,title:String,at:Vector3,yaw:=0.) -> void:
	site = Node3D.new()
	site.name = title
	site.position = at
	site.rotation.y = yaw
	parent.add_child(site)


func solid(at:Vector3, size:Vector3) -> void:
	var block := StaticBody3D.new()
	block.position = at
	site.add_child(block)
	var collider := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = size
	collider.shape = bounds
	block.add_child(collider)


func resident(id:String,at:Vector3,angle:float,words:String) -> void:
	var body := StaticBody3D.new()
	body.name = id
	body.position = at
	body.rotation.y = angle
	body.set_meta("greeting",words)
	body.add_to_group("townsfolk")
	site.add_child(body)
	var shape := CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = .315
	shape.position.y = 1
	body.add_child(shape)
	body.add_child(Cast.create(id))


func basket(p:Vector3,r:float,fruit:Color) -> void:
	rod(p,p+Vector3.UP*r*1.1,r*.78,PINE,11,r)
	for i in 7:
		hoop(p+Vector3.UP*r*(.08+.17*i),Vector3.UP,r*(.8+i*.036),r*.065,FLAX if i%3==0 else OAK,10)
	for i in 17:
		var radius := sqrt(i/17.)*r*.84
		var spot := p+Vector3(cos(i*2.4)*radius,r*(1.42-.015*i),sin(i*2.4)*radius)
		cushion(spot,Vector3.ONE*r*.229,fruit.lightened(rng.randf_range(0,.14)),5)


func fish(p:Vector3, hue:Color) -> void:
	cushion(p,Vector3(.092,.067,.296),hue)
	cushion(p+Vector3(-.029,.052,.174),Vector3.ONE*.018,DARK,5)
	tri(p+Vector3(0,0,-.208),p+Vector3(.138,.025,-.414),p+Vector3(-.138,.025,-.414),hue)
	tri(p,p+Vector3(0,.12,-.081),p-Vector3.BACK*.165,SEA)


func stall(parent:Node3D,seafood:bool) -> void:
	var dye := SEA if seafood else CLAY
	if seafood:
		place(parent,"Fish auction",Vector3(-4.18,0,6.03),-1.24)
		resident("Nessa",Vector3(.21,0,-.25),-.2,"Shrimp west of the pier, herring and trout to the east. Maris buys cooked fish at the inn.")
	else:
		place(parent,"Market garden",Vector3(18.26,0,3.27),-1.98)
		resident("Alden",Vector3(-.21,0,-.23),.2,"We mill barley here and send the flour down to the Sailor’s Rest. The kitchen gardens are across the lane.")
	solid(Vector3(0,.46,.53),Vector3(3.58,.92,.824))
	for x in [-1.73,1.73]:
		for z in [-.91,1.02]:
			var p := Vector3(x,0,z)
			rod(p,p+Vector3.UP*2.69,.088,DARK,8,.062)
			rod(p+Vector3.UP*1.93,p+Vector3(-.51*signf(x),2.48,0),.056,PINE)
			for j in 4:
				hoop(p+Vector3.UP*(2.284+j*.045),Vector3.UP,.081,.024,FLAX,9)
		rod(Vector3(x,2.56,-1.1),Vector3(x,3.15,-.16),.062,PINE)
		rod(Vector3(x,3.15,-.16),Vector3(x,2.48,1.42),.062,PINE)
	for z in [-.96,1.18]:
		rod(Vector3(-1.94,2.477,z),Vector3(1.94,2.477,z),.079,OAK)
	# Stitched sailcloth, sagging between ridge pole and eaves.
	for i in 15:
		var x := (i-7.5)*.277
		var strip := dye if i%3 else CANVAS
		for s in [-1,1]:
			var a := Vector3(x,3.14,-.16)
			var b := a+Vector3.RIGHT*.278
			for j in range(1,7):
				var t := j/6.
				var c := Vector3(x,3.14-t*.76-.134*sin(PI*t)+.04*sin(i*1.66)*t,-.16+t*(1.64 if s>0 else -1.19))
				var d := c+Vector3(.278,t*.04*(sin((i+1)*1.66)-sin(i*1.66)),0)
				quad(a,b,d,c,strip)
				a=c
				b=d
			var fringe := (a+b)*.5-Vector3.UP*(.185+.063*cos(i*1.8))
			tri(a,b,fringe,strip)
			rod(a,fringe,.011,FLAX,4)
			rod(b,fringe,.011,FLAX,4)
	for j in 5:
		plank(Vector3(-1.77,.16+j*.171,.93),Vector3(1.77,.16+j*.171,.93),.108,.162,PINE.lightened(.023*j))
		plank(Vector3(-1.812,.914,.25+j*.18),Vector3(1.812,.914,.25+j*.18),.175,.09,OAK)
	for i in 4:
		var x := (i-1.5)*.811
		var mid := Vector3(x,.964,.591)
		if seafood:
			for j in 4:
				fish(mid+Vector3((j-1.5)*.174,.066,.03),[Color("89bcc5"),Color("e4af85"),Color("8db5ae")][(i+j)%3])
			for side in [-1,1]:
				plank(mid+Vector3(.39*side,.052,-.405),mid+Vector3(.39*side,.052,.405),.047,.158,DARK)
		else:
			basket(mid,.336,[Color("be3523"),SHRUB,Color("7a4155"),Color("f6ae2b")][i])
		basket(Vector3(x,0,-.94),.353,FLAX if seafood else SHRUB)
	for s in [-1,1]:
		basket(Vector3(s*1.52,0,1.27),.338,CLAY if s>0 else SHRUB)
	if seafood:
		net(Vector3(-1.68,2.48,-.91),3.36,1.5)
		for j in 6:
			var p := Vector3((j-2.5)*.51,2.387,-.914)
			rod(p,p+Vector3.DOWN*.62,.015,FLAX,5)
			cushion(p+Vector3.DOWN*.58,Vector3(.089,.244,.068),Color("c7a084"))
	mount(site,"Market canvas and stock")


func net(origin:Vector3,span:float,drop:float) -> void:
	for j in 2:
		for i in range(-7,ceili(span/.18)+7):
			var last := Vector3.INF
			for k in 9:
				var t := k/8.
				var x := i*.18 + (k*.09 if j else -k*.09)
				if x<0 or x>span: continue
				var sag := sin(PI*x/span)
				var p := origin+Vector3(x,-t*drop-.27*sag,.18*sag*sin(PI*t))
				if last.is_finite():
					rod(last,p,.009,FLAX,3)
				last = p
				if j==0 and k==0 and i%3==0:
					cushion(p,Vector3.ONE*.077,CLAY if i%2 else CANVAS,6)


func winch(parent:Node3D) -> void:
	place(parent,"Tide crane",Vector3(-6.04,0,10.85),-.33)
	solid(Vector3(0,.75,0),Vector3(.65,1.5,.65))
	var pivot := Vector3.UP*3.78
	var end := Vector3(0,3.43,3.09)
	rod(Vector3.ZERO,pivot,.227,DARK,9,.156)
	rod(Vector3(0,3.2,-.72),end,.142,PINE,8,.108)
	rod(Vector3.UP*1.34,Vector3(0,3.34,2.19),.12,OAK,7)
	for i in 4:
		hoop(Vector3.UP*(3.02+.12*i),Vector3.UP,.209,.052,IRON if i==0 else FLAX)
	rod(pivot,end,.029,FLAX)
	rod(pivot,Vector3(0,.1,-1.36),.038,FLAX)
	rod(end,end-Vector3.UP*1.68,.028,FLAX)
	hoop(end-Vector3.UP*1.79,Vector3.RIGHT,.137,.032,IRON)
	for s in [-1,1]:
		rod(Vector3(.51*s,0,0),Vector3.UP*.99,.116,PINE)
		var p := Vector3(.252*s,1.46,0)
		hoop(p,Vector3.RIGHT,.393,.046,OAK)
		for j in 4:
			var axis := Vector3(0,cos(j*PI/4),sin(j*PI/4))*.487
			rod(p-axis,p+axis,.028,DARK)
	for i in 3:
		var p := Vector3(1.64+i*.632,0,-.38)
		rod(p,p+Vector3.UP*2.38,.061,PINE)
	net(Vector3(1.64,2.36,-.38),1.264,1.59)
	mount(site,"Pulley and drying rack")


func cart(parent:Node3D, at:Vector3, angle:float, ore:bool) -> void:
	place(parent,"Ore wagon" if ore else "Miller wagon",at,angle)
	solid(Vector3(0,.57,0),Vector3(1.42,1.14,1.83))
	for i in 8:
		var x := (i-3.5)*.155
		plank(Vector3(x,.581,-.98),Vector3(x,.581,.98),.151,.089,PINE)
	for s in [-1,1]:
		for j in 4:
			var y := .697+j*.158
			var x:float = s*(.61+j*.034)
			plank(Vector3(x,y,-.96),Vector3(x,y,.96),.078,.138,OAK if j%2 else PINE)
			plank(Vector3(-absf(x),y,s*.89),Vector3(absf(x),y,s*.89),.075,.14,PINE)
		rod(Vector3(.48*s,.52,.72),Vector3(.46*s,.095,2.14),.056,DARK)
		var hub := Vector3(.79*s,.516,0)
		hoop(hub,Vector3.RIGHT,.475,.065,DARK,18)
		hoop(hub,Vector3.RIGHT,.524,.031,IRON,18)
		rod(hub-Vector3.RIGHT*.114,hub+Vector3.RIGHT*.114,.119,OAK,10)
		for j in 12:
			var a := j*PI/6.
			rod(hub,hub+Vector3(0,cos(a),sin(a))*.49,.033,PINE,5)
		for end in [-.79,.79]:
			rod(Vector3(s*.667,.5,end),Vector3(s*.76,1.29,end),.046,DARK,5)
	if ore:
		for i in 35:
			var p := Vector3(rng.randf_range(-.517,.517),1.134+rng.randf_range(-.065,.135),rng.randf_range(-.743,.743))
			cushion(p,Vector3(.196,.198,.219),[Color("59727a"),Color("994c2f"),Color("544749")][i%3],5)
	else:
		for i in 4:
			var p := Vector3((i%2-.5)*.53,1.014,(floori(i*.5)-.5)*.746)
			cushion(p,Vector3(.353,.545,.385),CANVAS)
			rod(p+Vector3.UP*.423,p+Vector3.UP*.624,.068,FLAX,8,.154)
			hoop(p+Vector3.UP*.49,Vector3.UP,.089,.026,DARK)
	mount(site,"Spoked cart")


func mine(parent:Node3D) -> void:
	place(parent,"Ore landing",Vector3(-68,0,-6.08))
	resident("Oren",Vector3(1.82,0,-.27),2.54,"Copper and tin go to Bram at the bend in the west road. Pickaxes are free at Pip’s shop.")
	for s in [-1,1]:
		for x in [-.74,.74]:
			rod(Vector3(x,0,s*.91),Vector3(x,4.33,s*.49),.14,DARK,7)
			rod(Vector3(x,.54,s*.85),Vector3(x,2.9,-s*.66),.069,OAK,6)
		rod(Vector3(-.96,4.29,s*.49),Vector3(.96,4.29,s*.49),.141,PINE)
		for y in [.6,2.91]:
			rod(Vector3(-.87,y,s*.73),Vector3(.87,y,s*.73),.093,PINE)
	rod(Vector3(0,4.4,-.72),Vector3(0,4.4,.72),.096,IRON)
	var axle := Vector3(0,4.4,0)
	hoop(axle,Vector3.BACK,.576,.092,OAK,18)
	for j in 10:
		var angle := TAU*j/10
		rod(axle,axle+Vector3(sin(angle),cos(angle),0)*.59,.037,DARK)
	rod(axle+Vector3.UP*.57,Vector3(3.33,1,0),.034,FLAX)
	rod(axle-Vector3.RIGHT*.562,Vector3(-.562,.53,0),.036,FLAX)
	rod(Vector3(-.562,.41,0),Vector3(-.562,1.29,0),.34,IRON,11,.468)
	for i in 3:
		hoop(Vector3(-.562,.47+.37*i,0),Vector3.UP,.373+i*.051,.037,OAK)
	for i in 14:
		var x := -5.52+.5*i
		plank(Vector3(x,.062,-2.35),Vector3(x,.062,-.89),.16,.077,PINE)
	for z in [-2.11,-1.13]:
		rod(Vector3(-5.75,.125,z),Vector3(1.33,.125,z),.056,IRON,6)
	solid(Vector3(0,1.22,0),Vector3(1.61,2.44,1.89))
	mount(site,"Headframe")
