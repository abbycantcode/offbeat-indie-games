extends RefCounted
# Variant is derived from a patrol's slot, so saves and retries keep the face.
func rig(g,f):
	f.hooks=[]
	f.gills=[]
	f.response=Vector2.ZERO
	f.snap=Vector2.ZERO
	f.opening=0.
	f.kind=0
	for s in 2:
		var hand=g.model("Hook",f.joints[1+s*4],Vector3(0,-.45,.037))
		hand.visibility_range_end=12.
		f.hooks.append(hand)
		if f.index<16:
			var fan=g.model("Bladder",f.head,Vector3(-.069 if s==0 else .069,.008,0.))
			fan.visibility_range_end=22.
			f.gills.append(fan)
			fan.hide()

func reset(g,f):
	f.response=Vector2.ZERO
	f.snap=Vector2.ZERO
	f.opening=0.
	f.breathing=false
	f.stride_index=0
	if f.index>=16:return
	f.kind=0 if f.big else (f.index+g.stage+1)%3
	f.head.mesh=g.parts[["Receiver","Rosette","Brine"][f.kind]]
	f.vesper.visible=f.big
	for fan in f.gills:fan.visible=f.kind==1

func hit(g,f):
	var local=f.body.global_basis.orthonormalized().inverse()*g.camera.global_basis.z
	var side=signf(local.x) if absf(local.x)>.12 else (-1. if f.index%2 else 1.)
	var force=(1.48 if g.crit else 1.)*(.67 if f.big else 1.)
	f.snap=Vector2(-7.8,side*5.5)*force

func pose(g,f,dt,pace):
	var run=clampf(pace*.53,0.,1.)
	var charge=clampf(f.wind/(.93 if f.big else .54),0.,1.)
	var claw=smoothstep(.89,1.38,f.recover)
	var pulse=g.elapsed*3.1+f.index*3.517
	var pitch_t=sin(pulse*.71)
	if dt>0. and g.walking and f.at.distance_squared_to(g.pos)<74.:
		if f.wind>0. and not f.breathing:
			var vent=f.head.to_global(Vector3(0,-.056,.31))
			var plume=f.head.global_basis*Vector3(.14,.13,.71)
			if g.prefs.motion:
				var tone=Vector3(.32,.95,.72) if f.kind==2 else Vector3(1.,.71,.33)
				g.art.strikes.paint(g.art.strikes.STEAM,vent,tone,.82*f.size,.54,plume)
			if f.kind==2:g.mix.sound("hiss",.26,1.52,vent)
		f.breathing=f.wind>0.
		var beat=floori((f.step+.71)/PI)
		if f.stride_index!=beat and run>.48 and (f.big or f.index%3==0):
			g.mix.sound("step",.22 if f.big else .13,.61 if f.big else 1.21,f.body.global_position)
		f.stride_index=beat
	# Independent damped neck, shoulders and wrists. Never move the hit centre.
	for k in ceili(dt*160.):
		var step=dt/ceili(dt*160.)
		f.snap+=(-238.*f.response-17.*f.snap)*step
		f.response+=f.snap*step
	var twist=f.response.y
	var aware=smoothstep(0.,1.6,f.alert)
	var spread=clampf(.09+.37*aware+.63*charge+.62*claw+.08*pitch_t-.65*f.stagger,0.,1.)
	f.opening=lerpf(f.opening,spread,1.-exp(-dt*(13. if spread>f.opening else 6.)))
	f.head.rotation.x+=f.response.x-.25*charge+.062*f.opening
	f.head.rotation.y+=twist-.17*sin(f.step*.51)*run
	if f.kind==2:
		f.head.rotation.z+=.19*pitch_t-.21*charge
		f.head.rotation.x+=.16+.087*sin(pulse*2.)
	for j in 2:
		var s=-1 if j==0 else 1
		var phase=pulse+j*1.61
		if f.kind==1:
			var fan=f.gills[j]
			var angle=.86*(1.-f.opening)+.084*sin(phase*1.36)
			fan.rotation=Vector3(.083*sin(phase),-s*angle,s*(.37*f.opening+.1*sin(phase)))
			fan.scale=Vector3(s,1.,1.)
		var arm=f.joints[j*4]
		var fore=f.joints[j*4+1]
		var fingers=f.hooks[j]
		if f.kind==2:
			# The heavier, wet hood pulls the left shoulder down on every other step.
			var drag=maxf(0.,sin(f.step-.24))*run
			arm.rotation.x+=s*drag*.37
			fore.rotation.x-=.23*drag
			f.joints[j*4+2].rotation.x-=.14*drag
			f.joints[j*4+3].rotation.x+=.19*drag
			arm.rotation.z+=s*.19*drag
		var lead=1. if (j+f.index)%2 else -.4
		arm.rotation.y=twist*.64+s*(.089*sin(f.step)+.23*charge-.35*claw)
		arm.rotation.x+=.17*sin(f.step-.43+j*PI)*run+lead*(.44*charge-.59*claw)-f.response.x*.72
		arm.rotation.z+=s*(.45*absf(twist)+.26*claw+.076*run)
		fore.rotation.x+=lead*(.3*claw-.5*charge)+.15*sin(phase)*aware
		fingers.rotation=Vector3(-.32*run-.65*charge+.85*claw+.21*cos(phase),s*(.22+.4*aware),s*(.09+.19*sin(phase*1.16))+twist)
