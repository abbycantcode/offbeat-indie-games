extends RefCounted
# The live game and the Sequencer exporter both evaluate this camera track.
# Positions and targets are local to the station. FOV is vertical in degrees.
const FPS=30
const LENGTHS=[114,114,114,114,114,114,144]
const LENS=[39.,43.,38.,42.,43.,44.,46.]
const NAMES=["Cistern","The Mill","Ossuary","Lazaret","Glasshouse","Furnace","West Bank"]
const SOUND=["hiss","canvas","drawer","stretcher","shiver","pulse","interlock"]
const CUES=[.85,1.12,1.6,1.4,1.2,.84,2.]
# Two cubic curves per shot, one for the dolly and one for the look target.
const PATHS=[
	[Vector3(2.76,1.21,-1.78),Vector3(3.28,1.16,-1.34),Vector3(4.16,1.52,-1.55),Vector3(4.84,1.82,-2.12),
	 Vector3(3.36,1.06,-2.93),Vector3(3.46,1.07,-3.25),Vector3(4.14,1.72,-4.1),Vector3(6.9,2.04,-9.32)],
	[Vector3(5.04,3.61,-2.3),Vector3(5.44,3.48,-2.34),Vector3(6.35,3.04,-2.74),Vector3(6.86,1.61,-3.13),
	 Vector3(5.73,3.8,-3.9),Vector3(6.09,3.88,-4.28),Vector3(7.28,2.75,-6.32),Vector3(7.98,1.99,-11.)],
	[Vector3(4.31,.63,-1.68),Vector3(4.16,.98,-1.87),Vector3(3.87,1.53,-1.63),Vector3(4.57,1.99,-2.1),
	 Vector3(3.56,.68,-2.78),Vector3(3.49,.9,-3.04),Vector3(4.77,1.69,-4.71),Vector3(7.,2.86,-9.)],
	[Vector3(3.58,1.06,-2.31),Vector3(4.55,1.21,-2.12),Vector3(5.46,1.66,-2.26),Vector3(6.56,1.9,-3.01),
	 Vector3(4.22,.94,-3.69),Vector3(4.26,1.03,-3.92),Vector3(5.45,1.55,-5.27),Vector3(9.55,1.77,-10.)],
	[Vector3(3.93,2.51,-1.43),Vector3(4.15,2.63,-1.46),Vector3(4.36,2.48,-2.32),Vector3(4.56,1.33,-3.58),
	 Vector3(2.93,2.41,-2.72),Vector3(3.1,2.3,-3.05),Vector3(4.47,1.69,-5.),Vector3(8.95,1.56,-10.)],
	[Vector3(5.2,.66,-2.76),Vector3(5.,1.03,-2.94),Vector3(5.43,1.32,-3.21),Vector3(6.94,1.88,-4.83),
	 Vector3(4.46,.65,-4.14),Vector3(4.33,.94,-4.39),Vector3(6.35,2.16,-6.02),Vector3(11.05,2.08,-12.71)],
	[Vector3(-1.43,9.95,-4.19),Vector3(-.73,9.2,-4.37),Vector3(.75,9.1,-3.57),Vector3(1.28,8.43,-2.68),
	 Vector3(-.29,9.34,-9.),Vector3(-.25,9.31,-9.),Vector3(.82,9.46,-9.),Vector3(.12,9.27,-9.)]
]
var active=false
var index=0
var age=0.
var duration=0.
var cue=false
var original
var fov=60.

static func sample(i,u):
	var p=PATHS[i]
	var t=lerpf(u,smoothstep(0.,1.,u),.55)
	var eye=p[0].bezier_interpolate(p[1],p[2],p[3],t)
	var aim=p[4].bezier_interpolate(p[5],p[6],p[7],t)
	return [eye,aim]

func start(g):
	if not g.prefs.motion or not g.prefs.arrivals:return
	index=g.stage
	active=true
	age=0.
	cue=false
	duration=float(LENGTHS[index])/FPS
	original=g.camera.global_transform
	fov=g.camera.fov
	g.hud.location=0.
	g.look=Vector2.ZERO
	g.cab.show()
	g.cab_light.show()
	g.camera.fov=LENS[index]
	tick(g,0.)

func finish(g):
	if not active:return
	active=false
	if index==6:g.art.set_signal(5.)
	g.camera.global_transform=original
	g.camera.fov=fov
	g.cab.visible=g.walking
	g.cab_light.visible=g.walking
	g.look=Vector2.ZERO
	g.hud.transition=.25
	if g.phase=="dock":
		g.note_time=0.
		g.hud.state.note=""

func tick(g,dt):
	age+=dt
	if age>=duration:
		finish(g)
		return
	var pose=sample(index,age/duration)
	var base=g.stations[index].node.global_transform
	g.camera.global_position=base*pose[0]
	g.camera.look_at(base*pose[1])
	if index==6:g.art.set_signal(age)
	elif not cue and age>=CUES[index]:
		cue=true
		g.mix.sound(SOUND[index],.32,.89,base*PATHS[index][4])
	g.animate_city(g.distance,g.tide,0.,g.online,index,dt)
	for f in g.foes:
		if f.alive:g.animate_actor(f,0.,0.)
	g.art.tick(g,dt)

func draw_on(h):
	var alpha=1.-smoothstep(.0,.18 if index==6 else .31,minf(age,duration-age))
	var reveal=smoothstep(.13,.88,age)
	var y=572+(1.-reveal)*21.
	for i in 36:
		h.rect(0,397+i*7,1280,7,Color(.01,.023,.027,smoothstep(0.,30.,i)*.57))
	h.rect(0,0,1280,69,Color.BLACK)
	h.rect(0,651,1280,69,Color.BLACK)
	h.rect(66,y-81,3,88,Color(h.AMBER,reveal))
	h.text("0%d   /   %04d M"%[index+1,(index+1)*192],87,y-69,15,Color(h.AMBER,reveal))
	h.text(NAMES[index].to_upper(),84,y+2,68,Color(h.PAPER,reveal),h.TITLE)
	h.line(67,605,67+297*reveal,605,Color(h.AMBER,reveal*.75))
	if index!=6:
		h.text("X    LEAVE CAB" if h.g.pad.enabled else "E    LEAVE CAB",1212,608,14,h.PAPER,h.CODE,2)
	if h.g.prefs.captions and h.g.mix.radio_text!="":
		h.text(h.g.mix.radio_text,640,693,21,h.PAPER,h.COND,1)
	h.rect(0,0,1280,720,Color(h.INK,alpha))
