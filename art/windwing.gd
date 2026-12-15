extends "res://art/craft.gd"

# A fan of stitched canvas panels over a pair of bowed spars.
const WOOD := Color("6a3827")
const GOLD := Color("ffbd50")
const CLOTH := Color("ffedbf")


func point(side: float, u: float, v: float) -> Vector3:
	return Vector3(side*u*1.84,2.93-.48*u*u+.122*sin(PI*v)-.18*v,
		.81-u*.86-v*(1.69-1.07*u)+.104*sin(PI*u*5.)*v)


func build(parent: Node3D) -> MeshInstance3D:
	for side in [-1.,1.]:
		for i in 10:
			var a := i*.1
			var b := (i+1)*.1
			rod(point(side,a,0),point(side,b,0),.032,WOOD)
			for j in 7:
				var c := j/7.
				var d := (j+1)/7.
				var hue := CLOTH if (i/2)%2==0 else Color("1b8585")
				if j==0 or j==6: hue = Color("db4d2b")
				if j==1 or j==5: hue = GOLD
				quad(point(side,a,c),point(side,b,c),point(side,b,d),point(side,a,d),hue)
				if i%2==0: rod(point(side,a,c),point(side,a,d),.012,WOOD,5)
		var grip := Vector3(.28*side,2.164,.11)
		rod(grip,point(side,.82,0),.018,WOOD)
		rod(grip,point(side,.8,1.),.013,GOLD)
		rod(grip,point(side,.22,.34),.021,WOOD)
		rod(grip+Vector3.FORWARD*.18,grip+Vector3.BACK*.15,.034,WOOD)
		hoop(grip,Vector3.RIGHT,.128,.018,GOLD)
	return mount(parent,"Windwing")
