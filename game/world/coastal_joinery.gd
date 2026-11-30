extends RefCounted
## Flat-faceted joinery for the worked coast. All coordinates are metres in the
## yard's local frame. A complete assembly shares one draw surface and cutoff.
const Paint := preload("res://actors/painted_surface.gd")
const Pigment := preload("res://assets/environment/materials/MAT_Pigment_Vertex.tres")
const OAK := Color("#8c6244")
const END := Color("#b99a70")
const PALE := Color("#d6c294")
const TAR := Color("#494c47")
const JADE := Color("#4e837a")
const COPPER := Color("#b7794e")
const IVORY := Color("#ded0a6")
const INDIGO := Color("#576f7b")
const WINE := Color("#a45f56")
var paint := Paint.new()
var world
var placement: Transform3D

func _init(island, xy: Vector2, yaw: float) -> void:
	world=island
	placement=Transform3D(Basis(Vector3.UP,yaw),world._point(xy.x,xy.y))

func root_at(x: float,z: float) -> Vector3:
	var w:=placement*Vector3(x,0,z)
	return Vector3(x,world.ground_height(w.x,w.z)-placement.origin.y,z)

func solid(x: float,z: float,r: float,h: float) -> void:
	var p:=placement*root_at(x,z)
	if world._road_distance(Vector2(p.x,p.z))>2.55+r:
		world.block_disc(p,r,h)

func flush(owner: Node3D, label: String, reach: float) -> void:
	var mesh:=paint.brush.commit()
	if mesh.get_surface_count()==0:
		return
	mesh.surface_set_material(0,Pigment)
	var part:=MeshInstance3D.new()
	part.name=label
	part.mesh=mesh
	part.transform=placement
	part.visibility_range_end=reach
	part.visibility_range_end_margin=5.0
	owner.add_child(part)

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color, both:=false) -> void:
	paint.face(a,b,c,tint)
	paint.face(a,c,d,tint)
	if both:
		paint.face(c,b,a,tint)
		paint.face(d,c,a,tint)

func beam(a: Vector3,b: Vector3,span: float,thick: float,tint:=OAK,guide:=Vector3.UP) -> void:
	var along:=(b-a).normalized()
	if absf(along.dot(guide))>.966:
		guide=Vector3.FORWARD
	var u:=guide.cross(along).normalized()*span*.5
	var v:=along.cross(u).normalized()*thick*.5
	var ring: Array[Vector3]=[-u-v,u-v,u+v,-u+v]
	for i in 4:
		var j:=(i+1)%4
		quad(a+ring[i],b+ring[i],b+ring[j],a+ring[j],tint.darkened(.055*(i%3)))
	quad(a+ring[0],a+ring[1],a+ring[2],a+ring[3],tint.lightened(.08))
	quad(b+ring[3],b+ring[2],b+ring[1],b+ring[0],tint.lightened(.11))

func rope(a: Vector3,b: Vector3,r: float,c:=PALE,bow:=.0) -> void:
	if bow<=0:
		paint.cord(a,b,r,c)
		return
	var m:=a.lerp(b,.53)-Vector3.UP*bow
	paint.sweep([a,a.lerp(m,.56)-Vector3.UP*bow*.15,m,m.lerp(b,.48)-Vector3.UP*bow*.18,b],
		[Vector2.ONE*r,Vector2.ONE*r,Vector2.ONE*r,Vector2.ONE*r,Vector2.ONE*r],[c],5,
		Vector3.UP if absf((b-a).normalized().y)<.85 else Vector3.RIGHT)

func pole(x: float,z: float,h: float,r:=.10,tint:=OAK) -> Vector3:
	var a:=root_at(x,z)
	var b:=Vector3(x,h,z)
	paint.sweep([a-Vector3.UP*.12,b-Vector3.UP*.15,b],
		[Vector2(r,r*.87),Vector2(r*.76,r*.69),Vector2(r*.70,r*.65)],[tint,tint.lightened(.13)],7)
	return b

func hoop(center: Vector3, rx: float, ry: float, normal: Vector3, width: float, c: Color, steps:=12) -> void:
	var u:=Vector3.UP.cross(normal)
	if u.length_squared()<.01: u=Vector3.RIGHT
	u=u.normalized()
	var v:=normal.cross(u).normalized()
	var n:=normal.normalized()*width*.46
	for i in steps:
		var a:=TAU*i/steps
		var b:=TAU*(i+1)/steps
		var o:=u*rx*cos(a)+v*ry*sin(a)
		var p:=u*rx*cos(b)+v*ry*sin(b)
		var inside:=u*(rx-width)*cos(a)+v*(ry-width)*sin(a)
		var next:=u*(rx-width)*cos(b)+v*(ry-width)*sin(b)
		quad(center+o+n,center+p+n,center+next+n,center+inside+n,c,true)
		quad(center+o-n,center+o+n,center+p+n,center+p-n,c.darkened(.09),true)
		quad(center+inside-n,center+next-n,center+p-n,center+o-n,c.darkened(.08),true)

func panel(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color, stripe: Color, n:=9, dip:=.12) -> void:
	# Adjacent cloth widths turn at the seam; a rolled edge and narrow dyed tapes catch the sun.
	for i in n:
		var f:=float(i)/n
		var t:=float(i+1)/n
		var p:=a.lerp(b,f)-Vector3.UP*sin(PI*f)*dip
		var q:=a.lerp(b,t)-Vector3.UP*sin(PI*t)*dip
		var s:=d.lerp(c,f)-Vector3.UP*sin(PI*f)*dip*1.6
		var r:=d.lerp(c,t)-Vector3.UP*sin(PI*t)*dip*1.6
		var color:=stripe if i%5==1 else tint.lerp(stripe,.14*(i%3))
		quad(p,q,r,s,color,true)
		quad(s,r,r-Vector3.UP*(.09+.04*cos(t*PI)),s-Vector3.UP*(.09+.04*cos(f*PI)),color.darkened(.12),true)

func crate(at: Vector3,size: Vector3,kind: int) -> void:
	var x:=size.x*.5
	var z:=size.z*.5
	var h:=size.y
	for i: float in [-1.,1.]:
		for j: float in [-1.,1.]:
			var p:=at+Vector3(i*(x-.04),0,j*(z-.04))
			beam(p,p+Vector3.UP*h,.082,.092,END)
		for j in 3:
			var y:=(j+.47)*h/3
			beam(at+Vector3(-x,y,i*z),at+Vector3(x,y+.009*sin(j),i*z),.047,h*.227,
				[OAK,END,JADE,INDIGO][(kind+j/2)%4])
			beam(at+Vector3(i*x,y,-z),at+Vector3(i*x,y,z),.046,h*.225,END.darkened(j*.055))
	for i in 5:
		var z0:=lerpf(-z+.07,z-.07,i*.25)
		beam(at+Vector3(-x+.04,.055,z0),at+Vector3(x-.04,.055,z0),size.z*.17,.055,TAR)
	beam(at+Vector3(-x+.06,.09,-z-.029),at+Vector3(x-.06,h-.09,-z-.029),.063,.096,END)

func wheel(center: Vector3,r: float,normal: Vector3,tint:=JADE) -> void:
	hoop(center,r,r,normal,.112,TAR,18)
	hoop(center+normal*.014,r*.87,r*.87,normal,.072,tint,18)
	var u:=Vector3.UP.cross(normal).normalized()
	for j in 10:
		var a:=j*TAU/10
		beam(center+normal*.02,center+(u*cos(a)+Vector3.UP*sin(a))*(r-.10),.053,.054,END)
	rope(center-normal*.12,center+normal*.17,.13,OAK)

func vessel(at: Vector3,r: float,h: float,body: Color, top: Color) -> void:
	var y:=Vector3.UP*h
	paint.sweep([at,at+y*.13,at+y*.62,at+y*.92,at+y],
		[Vector2.ONE*r*.67,Vector2.ONE*r*.81,Vector2.ONE*r,Vector2.ONE*r*.92,Vector2.ONE*r*.88],
		[body.darkened(.13),body,body.lightened(.07),top],12)
	for f: float in [.21,.77]:
		hoop(at+y*f,r*(.87 if f<.5 else .98),r*(.87 if f<.5 else .98),Vector3.UP,.046,top)

func rack(a: Vector3,b: Vector3,height: float,rows: int,tint: Color) -> void:
	var ap:=pole(a.x,a.z,height,.12,END)
	var bp:=pole(b.x,b.z,height-.037,.12,OAK)
	var span:=(bp-ap).normalized()
	for j in rows:
		var h:=.25+j*(height-.37)/maxi(1,rows-1)
		beam(Vector3(ap.x,h,ap.z),Vector3(bp.x,h-.045,bp.z),.093,.12,tint.lerp(END,.15*(j%3)))
	var n:=span.cross(Vector3.UP)*.065
	beam(Vector3(ap.x,.26,ap.z)+n,Vector3(bp.x,height-.12,bp.z)+n,.084,.10,END)

func table(center: Vector3, size: Vector2,h: float,tint: Color) -> void:
	for x: float in [-.44,.44]:
		for z: float in [-.39,.39]:
			var p:=center+Vector3(x*size.x,0,z*size.y)
			beam(root_at(p.x,p.z)-Vector3.UP*.06,p+Vector3.UP*h,.11,.11,OAK)
	for i in 6:
		var z:=(i-2.5)*size.y/6.
		beam(center+Vector3(-size.x*.5,h,z),center+Vector3(size.x*.5,h,z),size.y*.151,.083,tint.lerp(END,(i%3)*.12))

func pennant(a:Vector3,b:Vector3,drop:float,tint:Color) -> void:
	var low:=a.lerp(b,.66)+Vector3(.16,-drop,.04)
	paint.face(a,b,low,tint)
	paint.face(low,b,a,tint)
	var pleat:=a.lerp(b,.32)+Vector3(.07,-drop*.40,.023)
	paint.face(a,pleat,low,tint.darkened(.14))
	paint.face(low,pleat,a,tint.darkened(.14))
