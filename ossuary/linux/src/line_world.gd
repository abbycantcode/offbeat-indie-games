extends "res://line.gd"

# Shared native and WebGL world, collision and character rigs.
var art=preload("res://atmosphere.gd").new()
var colony=preload("res://colony.gd").new()

func _ready():
	# Load the extra models before construct() instantiates any station.
	var kit=preload("res://media/aftergrowth.glb").instantiate()
	for part in kit.get_children():parts[part.name]=part.mesh
	kit.free()
	super._ready()

func batch(id,t):
	if id.begins_with("Tower"):
		super.batch("Tenements",t)
		super.batch("Tenements",t.rotated_local(Vector3.UP,PI*.5))
	if id=="Bloom" and t.origin.y>=-.02 and t.origin.x>0. and t.origin.x<22.:
		super.batch("Garden",t)
	else:super.batch(id,t)

func new_actor(i):
	var f=super.new_actor(i)
	f.head.mesh=parts.Receiver
	if i<16:
		f.vesper=model("Vesper",f.head)
		f.vesper.hide()
	if i%3!=2:
		var jacket=model("Oilskin",f.body)
		jacket.visibility_range_end=19.
	var extra=model("Mantle",f.body)
	extra.visibility_range_end=21.
	for j in [1,5,2,6]:
		extra=model("Sinew",f.joints[j])
		extra.visibility_range_end=13.
	colony.rig(self,f)
	return f

func spawn(f,where,rush,emerging,big=false):
	super.spawn(f,where,rush,emerging,big)
	colony.reset(self,f)

func animate_actor(f,dt,pace):
	super.animate_actor(f,dt,pace)
	if f.has("vesper"):
		f.vesper.visible=f.big
		if f.big:f.vesper.rotation.z=.036*sin(f.step*1.32)+.025*cos(elapsed*3.)
	# A listening tic. The crown's centre stays on the hit volume.
	var listening=clampf(f.alert*.45,0.,1.)
	var phase_t=elapsed*2.76+f.index*3.127
	f.head.rotation.z+=.25*listening*sin(phase_t*.63)+.048*pow(abs(sin(phase_t)),28.)*sin(phase_t*31.)
	f.head.scale=Vector3(1.+.074*listening,1.+.046*cos(phase_t),1.)
	for side in 2:
		var fore=f.joints[1+4*side]
		fore.rotation.y=.25*sin(phase_t+side*2.)+.16*sin(f.step*.54)

	colony.pose(self,f,dt,pace)

# Keep the small exhibits in the same station coordinates as the campaign.
func legal(p,enemy=false):
	var q=super.legal(p,enemy)
	if stage>=6 or stage==1:return q
	var solid=art.SOLIDS[stage]
	var offset=(q-art.MARKS[stage]).rotated(Vector3.UP,-art.ANGLE[stage])
	var edge=solid*.5+Vector3(.32,0,.32)
	if absf(offset.x)<edge.x and absf(offset.z)<edge.z:
		if edge.x-absf(offset.x)<edge.z-absf(offset.z):
			offset.x=edge.x*(1. if offset.x>=0. else -1.)
		else:offset.z=edge.z*(1. if offset.z>=0. else -1.)
		q=art.MARKS[stage]+offset.rotated(Vector3.UP,art.ANGLE[stage])
	return q

func blocked(origin,direction,reach):
	if super.blocked(origin,direction,reach):return true
	if stage>=6 or inside():return false
	if stage<art.relief.boards.size():
		var relative=art.relief.boards[stage].transform.affine_inverse()
		var sheet=AABB(Vector3(-1.21,-.8,-.06),Vector3(2.42,1.6,.18))
		if sheet.intersects_segment(relative*origin,relative*(origin+direction*reach))!=null:return true
	if stage==1:return false
	var size=art.SOLIDS[stage]
	var tr=Transform3D(Basis(Vector3.UP,art.ANGLE[stage]),art.MARKS[stage]).affine_inverse()
	var bounds=AABB(-size*Vector3(.5,0,.5),size)
	return bounds.intersects_segment(tr*origin,tr*(origin+direction*reach))!=null

func discharge():
	art.strikes.contacts.clear()
	super.discharge()

func sing():
	art.strikes.contacts.clear()
	super.sing()

func impact(f,power,silent):
	var ok=not boss_active or phase_lock<=0.
	super.impact(f,power,silent)
	if ok and not silent:art.strikes.contacts.append(cloud_at)
	if ok:art.scatter(cloud_at,camera.global_basis.z,crit,fatal)
	if ok and not fatal and f.has("joints"):colony.hit(self,f)
	if ok and fatal and f.has("joints"):
		art.salvage.topple(f,-camera.global_basis.z*(.85 if silent else 2.64 if crit else 1.76))

func world_event(fx):
	if fx=="tin":art.toss(self)
	if fx=="step" and walking and not inside() and altitude<.1:
		art.puddle=Vector4(pos.x,pos.z,0.,1.)
	if fx in ["choir","report"]:
		art.shot(self,fx=="choir")
