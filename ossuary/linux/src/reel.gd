extends RefCounted
# Short in-engine transmission. All positions apart from the tracking shot
# are in the same coordinates as the station's collision plan.
const CUTS=[0.,5.4,10.5,15.2,19.3,23.7,27.2,31.1,36.]
var t=0.
var shot=-1
var end_after=false
var opacity=1.
var u=0.
var shots=0
var closeup
var g

func start(game,auto_exit=false):
	g=game
	end_after=auto_exit
	g.writing=false
	g.mix.hush()
	g.art.reset()
	g.setup()
	g.open_menu("reel")
	g.get_viewport().disable_3d=false
	g.mix.sound("pulse",.41,.77)
	g.mix.clips.push_back("platform")
	g.capture(false)
	t=0.
	shot=-1
	opacity=1.
	g.hud.fade=0.
	g.hud.state.clear()

func stop():
	if end_after:
		g.shutdown()
		return
	g.mix.hush()
	g.setup()
	g.hand.hide()
	g.sleeve.hide()
	g.camera.fov=60.
	g.night=0.
	g.shine=0.
	g.open_menu("title")

func stage(n):
	g.stage=n
	g.distance=n*192.
	g.reset_leg()
	g.phase="dock"
	g.walking=true
	g.cab.show()
	g.draw_time=0.
	g.wings[n].root.show()
	g.populate()
	for f in g.foes:
		f.body.hide()
		f.alive=false
	g.invuln=50.
	g.pitch=0.
	g.yaw=0.
	g.pos=Vector3(5.2,0,-1.22)
	g.animate_city(g.distance,.14,.15,false,n,0.)
	g.art.reset()

func cut(index):
	shot=index
	g.hand.hide()
	g.sleeve.hide()
	match shot:
		0:
			g.walking=false
			g.cab.show()
			g.cab_light.show()
			g.speed=9.
			g.mix.sound("storm",.37)
		1:
			stage(0)
			g.mix.sound("brake",.43)
			g.mix.clips.push_back("vale0")
		2:
			g.pos=Vector3(5.1,0,-2.1)
			closeup=g.foes[0]
			g.spawn(closeup,Vector3(5.2,0,-5.4),true,false)
			closeup.turn=-.55
			closeup.alert=1.8
		3:
			g.mix.sound("howl",.55,.84)
			g.lamp_on=true
			g.pos=g.wings[0].points.S
			g.online=true
			g.wings[0].door.hide()
			g.mix.sound("hiss",.67)
		4:
			stage(4)
			g.pos=Vector3(6.41,0,-3.17)
			g.yaw=-.27
			g.pitch=-.04
			g.choir=true
			g.choir_mag=30
			g.weapon=3
			shots=0
			for i in 3:
				var f=g.foes[i]
				g.spawn(f,Vector3(8.4+i*.63,0,-10.34-i*1.6),true,false)
			g.mix.sound("warden",.69)
		5:
			stage(5)
			g.mix.sound("cantor",.42)
			g.mix.sound("pulse",.53,.9)
		6:
			g.start_boss()
			g.mix.sound("matriarch",.83)
		7:
			g.mix.sound("interlock",.6)
			g.mix.sound("storm",.47,.89)

func frame(from,to,fov):
	var tr=g.stations[g.stage].node.global_transform
	g.camera.global_position=tr*from
	g.camera.look_at(tr*to)
	g.camera.fov=fov

func tick(dt):
	t+=dt
	if t>=CUTS.back():
		stop()
		return
	if t>=CUTS[shot+1]:cut(shot+1)
	var start_at=CUTS[shot]
	var stop_at=CUTS[shot+1]
	var age=t-start_at
	u=age/(stop_at-start_at)
	opacity=1.-smoothstep(0.,.43,minf(age,stop_at-t))
	var ease=smoothstep(0.,1.,u)
	if shot==0:
		g.distance=-134.+age*8.
		g.train.transform=g.rail(g.distance)
		g.camera.position=g.local_at(g.distance+8.1-1.27*u,1.42-u*2.48,1.65+ease*2.11)
		g.camera.look_at(g.local_at(g.distance,.54+.73*ease,1.92))
		g.camera.fov=42.
		g.clack+=dt*8.
		if g.clack>5.:
			g.mix.sound("clack",.43)
			g.clack-=5.
	if shot==1:
		frame(Vector3(4.92+u*.67,.42+1.48*ease,-1.3-u*1.6),Vector3(4.3+u*2.4,.2+ease*2.44,-3.59-u*6.),53.)
	if shot==2:
		closeup.turn=lerpf(-.55,.12,smoothstep(.34,.57,u))
		closeup.wind=.31*smoothstep(.47,.91,u)
		closeup.step+=dt*.84
		g.animate_actor(closeup,dt,.05)
		frame(Vector3(4.58+u*.93,1.44+u*.35,-2.43-u*1.31),Vector3(5.23,1.67,-5.12),38.-5.*u)
	if shot==3:
		g.pos=g.wings[0].points.S+Vector3(0,0,1.31-u*2.4)
		g.pitch=-.16+.17*ease
		g.yaw=.33*(1.-ease)
		g.update_cam(dt)
		g.camera.fov=54.
	elif shot==4:
		g.night=0.
		g.shine=0.
		g.lamp_on=false
		g.pitch=-.065
		g.yaw=-.26+.05*u
		g.sighted=age>.75
		g.platform_tick(dt)
		g.pursuit(dt)
		g.update_cam(dt)
		g.hand_tick(dt,0.,0.)
		if shots<11 and age>1.67+.152*shots:
			g.sing()
			g.art.shot(g,true)
			shots+=1
		g.update_burst(dt)
	elif shot==5:
		frame(Vector3(4.88+u*1.62,1.74,-7.-u*7.2),Vector3(7.,2.18,-34.),54.)
	elif shot==6:
		g.boss_tick(dt)
		frame(g.arena_entry+Vector3(1.6-2.3*u,1.25+u*1.7,-3.3-4.*u),g.arena_entry+Vector3(0,3.62,-14.3),53.)
	elif shot==7:
		opacity=1.
	g.show_track(not g.inside())
	g.animate_city(g.distance,.16,.13,false,g.stage,dt)
	for event in g.event_queue:g.mix.dispatch(event,g)
	g.event_queue.clear()
	g.art.tick(g,dt)

func draw_on(h):
	var ink=h.INK
	if shot==7:
		h.rect(0,0,1280,720,ink)
		h.weather()
		h.emblem(640,207)
		var alpha=smoothstep(.0,.26,u)
		h.text("THE OSSUARY LINE",640,405+28.*(1.-alpha),117,Color(h.PAPER,alpha),h.TITLE,1)
		h.text("W E S T    B A N K      /      1 3 4 4    M",640,481,16,Color(h.AMBER,alpha),h.CODE,1)
		h.rect(0,0,1280,720,Color(ink,smoothstep(.78,1.,u)))
	else:
		h.rect(0,0,1280,85,Color.BLACK)
		h.rect(0,635,1280,85,Color.BLACK)
		h.rect(0,0,1280,720,Color(Color.BLACK,opacity))
		if g.prefs.captions and g.mix.radio_text!="":
			h.text(g.mix.radio_text,640,683,22,h.PAPER,h.COND,1)
		if shot==0:
			h.text("WEST BANK    /    LAST DEPARTURE",76,576,15,Color(h.PAPER,1.-opacity),h.CODE)
			h.line(76,593,76+218*u,593,Color(h.AMBER,1.-opacity),2.)
	if not end_after and t<3.:h.text("B   SKIP" if g.pad.enabled else "ESC   SKIP",1236,48,13,h.SOFT,h.CODE,2)
